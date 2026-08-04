import Foundation
import HealthKit

/// Read-only HealthKit access (README §7.2).
///
/// Design rules baked in here:
///  • Reads only steps, active energy, walking/running distance and workouts.
///  • **Never** requests CoreLocation and never reads `HKWorkoutRoute`.
///  • No writes → no `NSHealthUpdateUsageDescription` needed.
///  • Totals come from `HKStatisticsCollectionQuery` so multiple sources
///    (iPhone + Apple Watch) are de-duplicated by HealthKit, not summed by hand.
///  • Background updates via `HKObserverQuery` + `enableBackgroundDelivery`.
@MainActor
final class HealthKitManager {
    static let shared = HealthKitManager()

    let store = HKHealthStore()
    private var observersStarted = false

    // Types we read. Kept intentionally minimal — see README §5.3 ("rien de plus").
    private var readTypes: Set<HKObjectType> {
        var set: Set<HKObjectType> = []
        if let steps = HKObjectType.quantityType(forIdentifier: .stepCount) { set.insert(steps) }
        if let energy = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) { set.insert(energy) }
        if let dist = HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning) { set.insert(dist) }
        set.insert(HKObjectType.workoutType())
        return set
    }

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    // MARK: Authorization

    /// Present the system permission sheet. Returns the resulting coarse state.
    /// HealthKit never tells us if *read* access was granted (privacy), so we
    /// infer authorization by probing whether a query returns data downstream;
    /// here we only distinguish "asked / not available".
    func requestAuthorization() async -> HealthAuthState {
        guard isAvailable else { return .unavailable }
        do {
            try await store.requestAuthorization(toShare: [], read: readTypes)
            // We can read the *sharing* status of our own writes, but not reads.
            // Treat "asked" as authorized and let the data probe decide (see
            // `SyncEngine.refresh`), which flips to `.denied` when nothing comes back.
            return .authorized
        } catch {
            return .denied
        }
    }

    /// Best-effort read authorization status for the step type.
    func stepAuthorizationStatus() -> HKAuthorizationStatus {
        guard let steps = HKObjectType.quantityType(forIdentifier: .stepCount) else {
            return .notDetermined
        }
        return store.authorizationStatus(for: steps)
    }

    // MARK: Daily statistics (de-duplicated)

    /// Sum of a cumulative quantity per day over `[start, end)`.
    /// Uses a statistics collection so overlapping sources are merged correctly.
    func dailySums(
        identifier: HKQuantityTypeIdentifier,
        unit: HKUnit,
        start: Date,
        end: Date
    ) async -> [Date: Double] {
        guard let type = HKQuantityType.quantityType(forIdentifier: identifier) else { return [:] }
        let cal = Calendar.current
        let anchor = cal.startOfDay(for: start)
        var interval = DateComponents(); interval.day = 1

        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsCollectionQuery(
                quantityType: type,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum,
                anchorDate: anchor,
                intervalComponents: interval)

            query.initialResultsHandler = { _, results, _ in
                var byDay: [Date: Double] = [:]
                results?.enumerateStatistics(from: start, to: end) { stat, _ in
                    if let sum = stat.sumQuantity() {
                        byDay[cal.startOfDay(for: stat.startDate)] = sum.doubleValue(for: unit)
                    }
                }
                continuation.resume(returning: byDay)
            }
            store.execute(query)
        }
    }

    // MARK: Workouts (walking / running sessions)

    /// Walking & running workouts in `[start, end)`, newest first.
    func workouts(start: Date, end: Date) async -> [HKWorkout] {
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        let walking = HKQuery.predicateForWorkouts(with: .walking)
        let running = HKQuery.predicateForWorkouts(with: .running)
        let hiking = HKQuery.predicateForWorkouts(with: .hiking)
        let activity = NSCompoundPredicate(orPredicateWithSubpredicates: [walking, running, hiking])
        let combined = NSCompoundPredicate(andPredicateWithSubpredicates: [predicate, activity])
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)

        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: .workoutType(),
                predicate: combined,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sort]
            ) { _, samples, _ in
                continuation.resume(returning: (samples as? [HKWorkout]) ?? [])
            }
            store.execute(query)
        }
    }

    /// Step count attributed to a single workout's time window.
    func steps(in workout: HKWorkout) async -> Int {
        let sums = await dailySums(
            identifier: .stepCount, unit: .count(),
            start: workout.startDate, end: workout.endDate)
        return Int(sums.values.reduce(0, +).rounded())
    }

    // MARK: Background delivery

    /// Register observer queries so the app is woken when new data lands.
    /// Call once after authorization. `onChange` runs on the main actor.
    func startBackgroundDelivery(onChange: @escaping @MainActor () -> Void) {
        guard isAvailable, !observersStarted else { return }
        observersStarted = true

        guard let steps = HKObjectType.quantityType(forIdentifier: .stepCount) else { return }
        let observer = HKObserverQuery(sampleType: steps, predicate: nil) { _, completion, _ in
            Task { @MainActor in onChange() }
            completion()
        }
        store.execute(observer)
        store.enableBackgroundDelivery(for: steps, frequency: .hourly) { _, _ in }
    }
}
