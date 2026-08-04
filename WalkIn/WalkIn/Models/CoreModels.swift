import Foundation

// MARK: - Business constants (README §4)

enum WalkInRules {
    /// A day counts as active from this many steps (server constant, adjustable).
    static let activeDayThreshold = 2_000

    /// 1 step = 1 point. Nothing else.
    static func points(forSteps steps: Int) -> Int { steps }

    /// Calories fallback when HealthKit active energy is unavailable.
    /// `kcal = steps × 0.04 × (weight_kg / 70)`, or 0.04/step if weight unknown.
    static func fallbackKcal(steps: Int, weightKg: Double?) -> Int {
        let perStep = 0.04 * ((weightKg ?? 70) / 70)
        return Int((Double(steps) * perStep).rounded())
    }

    static let goalOptions = [5_000, 8_000, 12_000]
    static let defaultGoal = 8_000
}

// MARK: - Daily goal

struct DailyGoalOption: Identifiable, Hashable {
    var id: Int { steps }
    let steps: Int
    let title: String
    let subtitle: String

    static let all: [DailyGoalOption] = [
        .init(steps: 5_000, title: "Tranquille", subtitle: "Une vie active normale"),
        .init(steps: 8_000, title: "Régulier", subtitle: "Le plus choisi"),
        .init(steps: 12_000, title: "Ambitieux", subtitle: "Tu marches déjà beaucoup"),
    ]
}

// MARK: - Health day / session

/// One day of aggregated health data (the only thing ever sent to a backend).
struct DayEntry: Identifiable, Hashable {
    var id: Date { date }
    let date: Date
    var steps: Int
    var kcal: Int
    var distanceMeters: Double
    var movingSeconds: Int

    var points: Int { WalkInRules.points(forSteps: steps) }
    var isActiveDay: Bool { steps >= WalkInRules.activeDayThreshold }

    static func empty(_ date: Date) -> DayEntry {
        DayEntry(date: date, steps: 0, kcal: 0, distanceMeters: 0, movingSeconds: 0)
    }
}

/// A HealthKit workout/segment, surfaced read-only in the day detail.
struct WalkSession: Identifiable, Hashable {
    let id: UUID
    let emoji: String
    let title: String
    let start: Date
    let durationMinutes: Int
    let steps: Int
    /// True for the synthetic "rest of the day / isolated steps" row.
    var isRemainder: Bool = false
}

// MARK: - Streak

struct StreakState: Hashable {
    var current: Int
    var best: Int
    var lastActiveDate: Date?
    /// Per-week intensity 0…1 for the 12-week history (README §5.11).
    var history: [Double]
    var lostAt: Date?

    static let placeholder = StreakState(
        current: 12, best: 28, lastActiveDate: Date(),
        history: [0.9, 0.7, 1.0, 0.5, 0.8, 0.95, 0.4, 0.6, 1.0, 0.75, 0.88, 0.92],
        lostAt: nil)
}

// MARK: - Divisions

enum Division: Int, CaseIterable, Comparable, Identifiable {
    case bronze, argent, or, platine, diamant
    var id: Int { rawValue }

    var name: String {
        switch self {
        case .bronze: return "Bronze"
        case .argent: return "Argent"
        case .or: return "Or"
        case .platine: return "Platine"
        case .diamant: return "Diamant"
        }
    }

    var emoji: String {
        switch self {
        case .bronze: return "🥉"
        case .argent: return "🥈"
        case .or: return "🏆"
        case .platine: return "💎"
        case .diamant: return "💠"
        }
    }

    static func < (lhs: Division, rhs: Division) -> Bool { lhs.rawValue < rhs.rawValue }
}

// MARK: - Leagues

enum LeagueKind: String, Hashable {
    case privateLeague = "private"
    case publicLeague = "public"

    var label: String { self == .privateLeague ? "Privée" : "Publique" }
}

struct League: Identifiable, Hashable {
    let id: UUID
    var name: String
    var kind: LeagueKind
    var emoji: String
    var division: Division
    var memberCount: Int
    var inviteCode: String?
    /// e.g. "sous-groupe 1/1" or "groupe 3/6".
    var subgroupLabel: String
    var endsAt: Date
    /// Accent border tint for the leagues list card.
    var isHighlighted: Bool
}

/// A single row in a league ranking.
struct Standing: Identifiable, Hashable {
    let id: UUID
    var rank: Int
    var previousRank: Int
    var pseudo: String
    var points: Int
    var kcal: Int
    var subtitle: String?
    var isMe: Bool
    var avatarColorSeed: Int

    /// ▲n / ▼n / – vs. yesterday's snapshot.
    var delta: Int { previousRank - rank }
}

// MARK: - Badges

struct Badge: Identifiable, Hashable {
    var id: String { key }
    let key: String
    let emoji: String
    let title: String
    let isUnlocked: Bool
}

extension Badge {
    /// The reference set from README §5.11 (real definitions to be validated).
    static let reference: [Badge] = [
        .init(key: "streak7", emoji: "🔥", title: "Streak 7 j", isUnlocked: true),
        .init(key: "steps10k", emoji: "👟", title: "10 k pas", isUnlocked: true),
        .init(key: "before8", emoji: "🌅", title: "Avant 8 h", isUnlocked: true),
        .init(key: "podium", emoji: "🏆", title: "Podium", isUnlocked: true),
        .init(key: "fullWeeks4", emoji: "🔁", title: "4 semaines pleines", isUnlocked: true),
        .init(key: "streak30", emoji: "🔥", title: "Streak 30 j", isUnlocked: false),
        .init(key: "platine", emoji: "💎", title: "Platine", isUnlocked: false),
        .init(key: "eveningWalk", emoji: "🌙", title: "Marche du soir", isUnlocked: false),
    ]
}

// MARK: - Tips (README §5.12)

struct Tip: Identifiable, Hashable {
    let id = UUID()
    let emoji: String
    let title: String
    let detail: String
    let stepGain: Int?
    let kcal: Int?
}

struct TipSection: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let tips: [Tip]
}
