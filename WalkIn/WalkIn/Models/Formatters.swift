import Foundation

/// Number / date formatting used across the UI.
///
/// The design uses French thin-space grouping for large numbers (`52 040`,
/// `1,42 M`). Formatters are cached because creating them is expensive.
enum Fmt {
    private static let grouped: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.groupingSeparator = "\u{202F}" // narrow no-break space
        f.locale = Locale(identifier: "fr_FR")
        return f
    }()

    /// `52040` → `52 040`.
    static func int(_ value: Int) -> String {
        grouped.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    /// Compact large counts: `1_420_000` → `1,42 M`, `56_800` → `56 800`.
    static func compact(_ value: Int) -> String {
        if value >= 1_000_000 {
            let millions = Double(value) / 1_000_000
            let s = String(format: "%.2f", millions).replacingOccurrences(of: ".", with: ",")
            return "\(s) M"
        }
        return int(value)
    }

    /// Distance in meters → `4,9 km`.
    static func distance(_ meters: Double) -> String {
        let km = meters / 1000
        let s = String(format: "%.1f", km).replacingOccurrences(of: ".", with: ",")
        return "\(s) km"
    }

    /// Seconds → `1 h 12` / `38 min`.
    static func duration(_ seconds: Int) -> String {
        let minutes = seconds / 60
        if minutes >= 60 {
            return "\(minutes / 60) h \(String(format: "%02d", minutes % 60))"
        }
        return "\(minutes) min"
    }

    /// Ordinal rank in French: `3e`, `11e`, `1er`.
    static func rank(_ n: Int) -> String { n == 1 ? "1er" : "\(n)e" }

    private static let dayLong: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "fr_FR")
        f.dateFormat = "EEEE d MMMM"
        return f
    }()

    /// `Dimanche 3 août` (capitalised weekday).
    static func longDay(_ date: Date) -> String {
        dayLong.string(from: date).capitalizedSentence
    }

    private static let time: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "fr_FR")
        f.dateFormat = "HH 'h' mm"
        return f
    }()

    /// `08 h 15`.
    static func clock(_ date: Date) -> String { time.string(from: date) }

    /// ISO week number, local calendar.
    static func weekNumber(_ date: Date = Date()) -> Int {
        Calendar.iso8601Monday.component(.weekOfYear, from: date)
    }

    /// Countdown like `2j 14h`.
    static func countdown(to date: Date, from now: Date = Date()) -> String {
        let seconds = max(0, Int(date.timeIntervalSince(now)))
        let days = seconds / 86_400
        let hours = (seconds % 86_400) / 3_600
        if days > 0 { return "\(days)j \(hours)h" }
        let minutes = (seconds % 3_600) / 60
        return "\(hours)h \(minutes)m"
    }
}

extension String {
    var capitalizedSentence: String {
        guard let first = first else { return self }
        return first.uppercased() + dropFirst()
    }
}

extension Calendar {
    /// Calendar whose week starts Monday (league weeks reset Monday 00:00, README §4.4).
    static let iso8601Monday: Calendar = {
        var c = Calendar(identifier: .iso8601)
        c.firstWeekday = 2 // Monday
        return c
    }()

    /// Monday 00:00 of the week containing `date`, in the local timezone.
    func startOfWeekMonday(for date: Date) -> Date {
        let comps = dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return Calendar.iso8601Monday.date(from: comps) ?? date
    }
}
