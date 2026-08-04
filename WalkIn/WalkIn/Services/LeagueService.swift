import Foundation

/// Abstraction over the leagues backend (README §7.3).
///
/// The MVP ships with an in-memory implementation seeded from the handoff's
/// reference data. A Supabase (or CloudKit) implementation can conform to this
/// same protocol and be swapped in without touching the UI — the app only ever
/// talks to `LeagueServing`.
protocol LeagueServing {
    /// Leagues the current user belongs to.
    func myLeagues() async -> [League]
    /// One page of standings for a league (README §5.10 paginates by 20).
    func standings(for leagueId: UUID, page: Int, pageSize: Int) async -> (rows: [Standing], hasMore: Bool)
    /// Public leagues matching a search query (README §5.9).
    func searchPublic(query: String) async -> [League]
    /// Join a private league by its 6-char invite code. Returns the league or nil.
    func join(inviteCode: String) async -> League?
    /// Create a new league (README §10, open point — minimal implementation).
    func create(name: String, kind: LeagueKind) async -> League
}

/// In-memory league service using the exact reference dataset from README §5.10.
actor MockLeagueService: LeagueServing {
    static let shared = MockLeagueService()

    // Stable IDs so navigation/selection is deterministic across the session.
    private let plugHeurId = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
    private let nantesId = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!

    private lazy var leagues: [League] = [
        League(id: plugHeurId, name: "Ligue Plug'Heur", kind: .privateLeague, emoji: "🏆",
               division: .or, memberCount: 28, inviteCode: "PLUGHR",
               subgroupLabel: "sous-groupe 1/1",
               endsAt: Self.endOfWeek(), isHighlighted: true),
        League(id: nantesId, name: "Marcheurs de Nantes", kind: .publicLeague, emoji: "🌳",
               division: .argent, memberCount: 142, inviteCode: nil,
               subgroupLabel: "groupe 3/6",
               endsAt: Self.endOfWeek(), isHighlighted: false),
    ]

    private let publicDirectory: [League] = [
        League(id: UUID(), name: "Marcheurs de Nantes", kind: .publicLeague, emoji: "🌳",
               division: .argent, memberCount: 142, inviteCode: nil,
               subgroupLabel: "6 sous-groupes", endsAt: Self.endOfWeek(), isHighlighted: false),
        League(id: UUID(), name: "Premiers pas", kind: .publicLeague, emoji: "🌱",
               division: .bronze, memberCount: 38, inviteCode: nil,
               subgroupLabel: "objectif 5 000", endsAt: Self.endOfWeek(), isHighlighted: false),
        League(id: UUID(), name: "Pause déj", kind: .publicLeague, emoji: "💼",
               division: .argent, memberCount: 87, inviteCode: nil,
               subgroupLabel: "lun-ven", endsAt: Self.endOfWeek(), isHighlighted: false),
    ]

    // Reference standings for Ligue Plug'Heur (README §5.10, week 32).
    private let plugHeurStandings: [Standing] = [
        Standing(id: UUID(), rank: 1, previousRank: 2, pseudo: "LouisElMejor", points: 68_940, kcal: 2_758,
                 subtitle: "Winner en cours · 3 j en tête", isMe: false, avatarColorSeed: 1),
        Standing(id: UUID(), rank: 2, previousRank: 1, pseudo: "Emilio", points: 58_120, kcal: 2_325,
                 subtitle: "6 080 pas d'avance sur toi", isMe: false, avatarColorSeed: 2),
        Standing(id: UUID(), rank: 3, previousRank: 5, pseudo: "Arthuro", points: 52_040, kcal: 2_082,
                 subtitle: "Toi · streak 12 j", isMe: true, avatarColorSeed: 3),
        Standing(id: UUID(), rank: 4, previousRank: 3, pseudo: "Simphiwe", points: 50_880, kcal: 2_035,
                 subtitle: "1 160 pas derrière toi", isMe: false, avatarColorSeed: 4),
        Standing(id: UUID(), rank: 5, previousRank: 8, pseudo: "Nadia", points: 47_310, kcal: 1_892,
                 subtitle: "Dernière place qui monte", isMe: false, avatarColorSeed: 5),
        Standing(id: UUID(), rank: 6, previousRank: 6, pseudo: "Théo", points: 44_620, kcal: 1_785,
                 subtitle: nil, isMe: false, avatarColorSeed: 6),
        Standing(id: UUID(), rank: 7, previousRank: 5, pseudo: "Marion", points: 41_050, kcal: 1_642,
                 subtitle: nil, isMe: false, avatarColorSeed: 7),
        Standing(id: UUID(), rank: 8, previousRank: 9, pseudo: "Yacine", points: 36_480, kcal: 1_459,
                 subtitle: "Zone de relégation", isMe: false, avatarColorSeed: 8),
        Standing(id: UUID(), rank: 9, previousRank: 6, pseudo: "Clara", points: 32_190, kcal: 1_288,
                 subtitle: nil, isMe: false, avatarColorSeed: 9),
        Standing(id: UUID(), rank: 10, previousRank: 10, pseudo: "Ibrahim", points: 27_850, kcal: 1_114,
                 subtitle: nil, isMe: false, avatarColorSeed: 10),
    ]

    func myLeagues() async -> [League] { leagues }

    func standings(for leagueId: UUID, page: Int, pageSize: Int) async -> (rows: [Standing], hasMore: Bool) {
        let all: [Standing]
        if leagueId == plugHeurId {
            all = plugHeurStandings
        } else {
            all = Self.syntheticStandings(count: 30)
        }
        let start = page * pageSize
        guard start < all.count else { return ([], false) }
        let end = min(start + pageSize, all.count)
        return (Array(all[start..<end]), end < all.count)
    }

    func searchPublic(query: String) async -> [League] {
        guard !query.isEmpty else { return publicDirectory }
        return publicDirectory.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    func join(inviteCode: String) async -> League? {
        let code = inviteCode.uppercased()
        if let existing = leagues.first(where: { $0.inviteCode == code }) { return existing }
        // Accept any well-formed 6-char code by materialising a new league.
        guard code.count == 6 else { return nil }
        let league = League(id: UUID(), name: "Ligue \(code)", kind: .privateLeague, emoji: "🎯",
                            division: .bronze, memberCount: 1, inviteCode: code,
                            subgroupLabel: "sous-groupe 1/1", endsAt: Self.endOfWeek(),
                            isHighlighted: false)
        leagues.append(league)
        return league
    }

    func create(name: String, kind: LeagueKind) async -> League {
        let code = Self.generateInviteCode()
        let league = League(id: UUID(), name: name, kind: kind, emoji: "➕",
                            division: .bronze, memberCount: 1,
                            inviteCode: kind == .privateLeague ? code : nil,
                            subgroupLabel: "sous-groupe 1/1", endsAt: Self.endOfWeek(),
                            isHighlighted: false)
        leagues.append(league)
        return league
    }

    // MARK: Helpers

    private static func endOfWeek() -> Date {
        let cal = Calendar.iso8601Monday
        let monday = cal.startOfWeekMonday(for: Date())
        let nextMonday = cal.date(byAdding: .day, value: 7, to: monday) ?? Date()
        // Sunday 23:59.
        return cal.date(byAdding: .minute, value: -1, to: nextMonday) ?? nextMonday
    }

    private static func generateInviteCode() -> String {
        let alphabet = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        // Deterministic-enough for a mock (no Foundation random dependency needed).
        var code = ""
        var seed = Int(Date().timeIntervalSince1970)
        for _ in 0..<6 {
            seed = (seed &* 1103515245 &+ 12345) & 0x7fffffff
            code.append(alphabet[seed % alphabet.count])
        }
        return code
    }

    private static func syntheticStandings(count: Int) -> [Standing] {
        (1...count).map { i in
            Standing(id: UUID(), rank: i, previousRank: i, pseudo: "Membre \(i)",
                     points: max(3_000, 60_000 - i * 1_900),
                     kcal: max(120, (60_000 - i * 1_900) / 25),
                     subtitle: nil, isMe: false, avatarColorSeed: i)
        }
    }
}
