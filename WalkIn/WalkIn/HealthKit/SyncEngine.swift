import Foundation
import HealthKit

/// Pulls HealthKit aggregates into `AppState`, or falls back to demo data.
///
/// The engine owns the "is there real data?" decision: HealthKit will not tell
/// us whether *read* access was granted, so we probe. If a week's worth of
/// queries yields zero steps and zero workouts (simulator, or permission
/// refused), we surface the demo dataset and mark `usingDemoData` so the UI can
/// show the review-friendly numbers and the sync-error affordances (screen 1k).
@MainActor
final class SyncEngine {
    private let health: HealthKitManager
    private unowned let state: AppState
    private let weight: Double?

    init(state: AppState, health: HealthKitManager = .shared, weightKg: Double? = nil) {
        self.state = state
        self.health = health
        self.weight = weightKg
    }

    /// Refresh today + the current week + today's sessions.
    func refresh() async {
        let cal = Calendar.current
        let now = Date()
        let weekMonday = Calendar.iso8601Monday.startOfWeekMonday(for: now)
        let weekEnd = cal.date(byAdding: .day, value: 7, to: weekMonday) ?? now

        guard health.isAvailable else {
            loadDemo()
            state.healthAuth = .unavailable
            return
        }

        // Fetch daily aggregates for the week.
        async let stepsByDay = health.dailySums(identifier: .stepCount, unit: .count(),
                                                start: weekMonday, end: weekEnd)
        async let kcalByDay = health.dailySums(identifier: .activeEnergyBurned, unit: .kilocalorie(),
                                               start: weekMonday, end: weekEnd)
        async let distByDay = health.dailySums(identifier: .distanceWalkingRunning, unit: .meter(),
                                               start: weekMonday, end: weekEnd)

        let steps = await stepsByDay
        let kcal = await kcalByDay
        let dist = await distByDay

        let totalSteps = steps.values.reduce(0, +)
        // No data at all → simulator or refused access. Use demo data.
        if totalSteps <= 0 {
            loadDemo()
            state.healthAuth = health.stepAuthorizationStatus() == .sharingDenied ? .denied : .authorized
            return
        }

        state.usingDemoData = false
        state.healthAuth = .authorized

        var week: [DayEntry] = []
        for offset in 0..<7 {
            let day = cal.startOfDay(for: cal.date(byAdding: .day, value: offset, to: weekMonday) ?? weekMonday)
            let s = Int((steps[day] ?? 0).rounded())
            let measuredKcal = kcal[day].map { Int($0.rounded()) }
            let k = (measuredKcal ?? 0) > 0 ? measuredKcal! : WalkInRules.fallbackKcal(steps: s, weightKg: weight)
            week.append(DayEntry(
                date: day, steps: s, kcal: k,
                distanceMeters: dist[day] ?? 0,
                movingSeconds: 0))
        }
        state.week = week

        let todayStart = cal.startOfDay(for: now)
        state.today = week.first(where: { $0.date == todayStart }) ?? .empty(todayStart)

        // Today's sessions from workouts.
        let workouts = await health.workouts(start: todayStart, end: now)
        var sessions: [WalkSession] = []
        var accountedSteps = 0
        for workout in workouts {
            let s = await health.steps(in: workout)
            accountedSteps += s
            sessions.append(WalkSession(
                id: workout.uuid,
                emoji: emoji(for: workout.workoutActivityType),
                title: title(for: workout.workoutActivityType),
                start: workout.startDate,
                durationMinutes: Int(workout.duration / 60),
                steps: s))
        }
        let remainder = max(0, state.today.steps - accountedSteps)
        if remainder > 0 {
            sessions.append(WalkSession(
                id: UUID(), emoji: "🏠", title: "Le reste de la journée",
                start: todayStart, durationMinutes: 0, steps: remainder, isRemainder: true))
        }
        state.todaySessions = sessions
        state.lastSyncDate = now
        recomputeStreak()
    }

    // MARK: Demo fallback

    private func loadDemo() {
        state.usingDemoData = true
        state.week = DemoData.week()
        state.today = DemoData.today()
        state.todaySessions = DemoData.todaySessions()
        state.lastSyncDate = Date()
        state.streak = .placeholder
    }

    // MARK: Streak

    /// Consecutive active days (≥ threshold), today included once reached.
    private func recomputeStreak() {
        let cal = Calendar.current
        let sorted = state.week.sorted { $0.date > $1.date }
        var current = 0
        for entry in sorted {
            if entry.isActiveDay { current += 1 } else { break }
        }
        state.streak.current = current
        state.streak.best = max(state.streak.best, current)
        state.streak.lastActiveDate = sorted.first(where: { $0.isActiveDay })?.date
        _ = cal
    }

    // MARK: Workout labelling

    private func emoji(for type: HKWorkoutActivityType) -> String {
        switch type {
        case .running: return "🏃"
        case .hiking: return "🥾"
        default: return "👟"
        }
    }

    private func title(for type: HKWorkoutActivityType) -> String {
        switch type {
        case .running: return "Course"
        case .hiking: return "Randonnée"
        default: return "Marche"
        }
    }
}
