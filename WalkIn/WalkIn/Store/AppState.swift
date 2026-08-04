import Foundation
import SwiftUI
import Observation

/// Where the onboarding flow currently is / whether it is done.
enum AuthStage: Equatable {
    case welcome
    case signedIn      // Apple auth done, still onboarding
    case authenticated // onboarding complete, main app visible
}

/// High-level HealthKit authorization outcome the UI reacts to.
enum HealthAuthState: Equatable {
    case unknown        // never asked
    case authorized     // at least steps granted
    case denied         // user refused — app must still work (screen 1k)
    case unavailable    // HealthKit not available (e.g. iPad / simulator constraints)
}

/// App-wide observable state (README §7.4). Drives navigation and the header.
@Observable
final class AppState {
    // Identity / flow
    var authStage: AuthStage = .welcome
    var pseudo: String = "Arthuro"
    var dailyGoal: Int = WalkInRules.defaultGoal
    var memberSince: Date = Calendar.current.date(from: DateComponents(year: 2026, month: 3, day: 1)) ?? Date()

    // Health
    var healthAuth: HealthAuthState = .unknown
    var lastSyncDate: Date?
    /// When true the app is showing demo data (simulator / review / permission off).
    var usingDemoData: Bool = false

    // Today / week
    var today: DayEntry = .empty(Calendar.current.startOfDay(for: Date()))
    var week: [DayEntry] = []          // 7 entries, Monday…Sunday
    var todaySessions: [WalkSession] = []

    // Streak
    var streak: StreakState = .placeholder

    // Derived
    var weeklyPoints: Int { week.reduce(0) { $0 + $1.points } }
    var weeklyKcal: Int { week.reduce(0) { $0 + $1.kcal } }
    var ringProgress: Double {
        guard dailyGoal > 0 else { return 0 }
        return min(1, Double(today.steps) / Double(dailyGoal))
    }

    /// Whether the sync is considered stale (drives the error banner, screen 1k).
    var syncIsStale: Bool {
        guard let last = lastSyncDate else { return false }
        return Date().timeIntervalSince(last) > 6 * 3_600
    }

    var relativeSync: String {
        guard let last = lastSyncDate else { return "jamais" }
        let minutes = Int(Date().timeIntervalSince(last) / 60)
        if minutes < 1 { return "à l'instant" }
        if minutes < 60 { return "il y a \(minutes) min" }
        return "il y a \(minutes / 60) h"
    }
}
