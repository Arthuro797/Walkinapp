import Foundation
import SwiftData

/// Local cache so the app opens instantly and works offline (README §7.1).
///
/// Only aggregated daily data is persisted — never raw HealthKit samples.
/// Health data is deliberately kept out of iCloud/CloudKit (Apple rule,
/// README §8), so this store is on-device only.

@Model
final class CachedDay {
    /// Start-of-day, used as the natural key.
    @Attribute(.unique) var date: Date
    var steps: Int
    var kcal: Int
    var distanceMeters: Double
    var movingSeconds: Int

    init(date: Date, steps: Int, kcal: Int, distanceMeters: Double, movingSeconds: Int) {
        self.date = date
        self.steps = steps
        self.kcal = kcal
        self.distanceMeters = distanceMeters
        self.movingSeconds = movingSeconds
    }

    var entry: DayEntry {
        DayEntry(date: date, steps: steps, kcal: kcal,
                 distanceMeters: distanceMeters, movingSeconds: movingSeconds)
    }
}

@Model
final class UserProfile {
    @Attribute(.unique) var id: UUID
    /// Opaque Sign in with Apple user identifier (never an email).
    var appleUserId: String?
    var pseudo: String
    var dailyGoal: Int
    var createdAt: Date
    /// Optional body mass (kg) used only for the kcal fallback.
    var weightKg: Double?
    var bestStreak: Int

    init(id: UUID = UUID(),
         appleUserId: String? = nil,
         pseudo: String,
         dailyGoal: Int = WalkInRules.defaultGoal,
         createdAt: Date = Date(),
         weightKg: Double? = nil,
         bestStreak: Int = 0) {
        self.id = id
        self.appleUserId = appleUserId
        self.pseudo = pseudo
        self.dailyGoal = dailyGoal
        self.createdAt = createdAt
        self.weightKg = weightKg
        self.bestStreak = bestStreak
    }
}

enum PersistenceSchema {
    static let models: [any PersistentModel.Type] = [CachedDay.self, UserProfile.self]
}
