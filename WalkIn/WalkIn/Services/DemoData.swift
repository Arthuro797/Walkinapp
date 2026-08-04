import Foundation

/// Deterministic demo dataset.
///
/// The iOS simulator does not generate steps, and Apple review needs a way to
/// see the app populated (README §7.2 / §8). This mirrors the reference numbers
/// used in the maquettes so the UI matches the handoff exactly.
enum DemoData {
    /// A plausible 7-day week ending today, summing to ~52 040 weekly points.
    static func week(endingToday today: Date = Date()) -> [DayEntry] {
        let cal = Calendar.iso8601Monday
        let monday = cal.startOfWeekMonday(for: today)
        // Mon…Sun step counts (sum = 52 040).
        let steps = [7_820, 6_240, 9_110, 4_980, 8_360, 9_290, 6_240]
        return (0..<7).map { offset in
            let date = cal.date(byAdding: .day, value: offset, to: monday) ?? monday
            let s = steps[offset]
            return DayEntry(
                date: cal.startOfDay(for: date),
                steps: s,
                kcal: WalkInRules.fallbackKcal(steps: s, weightKg: nil),
                distanceMeters: Double(s) * 0.72,
                movingSeconds: Int(Double(s) * 0.68))
        }
    }

    /// Today's detail (6 240 steps → 248 kcal, per README §4.2).
    static func today(_ date: Date = Date()) -> DayEntry {
        let cal = Calendar.current
        return DayEntry(
            date: cal.startOfDay(for: date),
            steps: 6_240,
            kcal: 248,
            distanceMeters: 4_900,
            movingSeconds: 72 * 60)
    }

    /// Sessions surfaced in the day detail (README §5.7).
    static func todaySessions(_ date: Date = Date()) -> [WalkSession] {
        let cal = Calendar.current
        func at(_ h: Int, _ m: Int) -> Date {
            cal.date(bySettingHour: h, minute: m, second: 0, of: date) ?? date
        }
        return [
            WalkSession(id: UUID(), emoji: "🚶", title: "Trajet bureau",
                        start: at(8, 15), durationMinutes: 21, steps: 2_140),
            WalkSession(id: UUID(), emoji: "👟", title: "Marche du midi",
                        start: at(12, 40), durationMinutes: 38, steps: 3_180),
            WalkSession(id: UUID(), emoji: "🏠", title: "Le reste de la journée",
                        start: at(0, 0), durationMinutes: 0, steps: 920, isRemainder: true),
        ]
    }
}
