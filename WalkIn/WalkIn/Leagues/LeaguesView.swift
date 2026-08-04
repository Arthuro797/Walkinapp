import SwiftUI

/// "Mes ligues" (README §5.8). A user can belong to several leagues; their
/// points count in all of them.
struct LeaguesView: View {
    @State private var leagues: [League] = []
    @State private var topByLeague: [UUID: [Standing]] = [:]
    @State private var route: LeaguesRoute?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text("Mes ligues").screenTitle().font(AppFont.score(26, weight: .bold))
                    Spacer()
                    Button { route = .join } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 38, height: 38)
                            .background(Circle().fill(Palette.electricBlue))
                    }
                    .accessibilityLabel("Rejoindre une ligue")
                }

                ForEach(leagues) { league in
                    LeagueSummaryCard(league: league, top3: Array((topByLeague[league.id] ?? []).prefix(3))) {
                        route = .detail(league)
                    }
                }

                DashedCallout {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Deux ligues, c'est déjà bien")
                            .font(AppFont.text(15, weight: .heavy))
                            .foregroundStyle(Palette.textPrimary)
                        Text("Tes points comptent dans toutes celles que tu rejoins.")
                            .font(AppFont.text(13, weight: .regular))
                            .foregroundStyle(Palette.textSecondary)
                        Button("En rejoindre une autre") { route = .join }
                            .buttonStyle(PrimaryButtonStyle())
                            .padding(.top, 4)
                    }
                }
            }
            .padding(.horizontal, Layout.screenMargin)
            .padding(.top, 8)
            .padding(.bottom, 96)
        }
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
        .task {
            leagues = await MockLeagueService.shared.myLeagues()
            for league in leagues {
                let result = await MockLeagueService.shared.standings(for: league.id, page: 0, pageSize: 20)
                topByLeague[league.id] = result.rows
            }
        }
        .navigationDestination(item: $route) { route in
            switch route {
            case .join: JoinLeagueView()
            case .detail(let league): LeagueDetailView(league: league)
            }
        }
    }
}

enum LeaguesRoute: Hashable, Identifiable {
    case join
    case detail(League)
    var id: String {
        switch self {
        case .join: return "join"
        case .detail(let l): return "detail-\(l.id)"
        }
    }
}

// MARK: - Summary card

private struct LeagueSummaryCard: View {
    let league: League
    let top3: [Standing]
    var onTap: () -> Void

    private var me: Standing? { top3.first(where: { $0.isMe }) }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    IconPill(size: 40, radius: 12,
                             fill: AnyShapeStyle(league.division == .or ? AnyShapeStyle(Palette.goldDivision)
                                                 : AnyShapeStyle(Palette.avatarNeutral))) {
                        Text(league.emoji).font(.system(size: 19))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(league.name)
                            .font(AppFont.text(15.5, weight: .heavy))
                            .foregroundStyle(Palette.textPrimary)
                        Text(metaLine)
                            .font(AppFont.text(11.5, weight: .medium))
                            .foregroundStyle(Palette.textSecondary)
                    }
                    Spacer()
                    if let me {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(Fmt.rank(me.rank))
                                .font(AppFont.score(18, weight: .bold))
                                .foregroundStyle(Palette.textPrimary)
                            DeltaChip(delta: me.delta, compact: true)
                        }
                    }
                }

                if !top3.isEmpty {
                    VStack(spacing: 6) {
                        ForEach(top3) { row in
                            HStack(spacing: 8) {
                                Text("\(row.rank)")
                                    .font(AppFont.score(12.5, weight: .bold))
                                    .foregroundStyle(row.isMe ? Palette.electricBlue : Palette.textSecondary)
                                    .frame(width: 16)
                                Text(row.isMe ? "Toi" : row.pseudo)
                                    .font(AppFont.text(12.5, weight: row.isMe ? .heavy : .medium))
                                    .foregroundStyle(Palette.textPrimary)
                                Spacer()
                                Text(Fmt.int(row.points))
                                    .font(AppFont.score(12.5, weight: .bold))
                                    .foregroundStyle(Palette.textSecondary)
                            }
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(row.isMe ? Palette.electricBlue.opacity(0.13) : .clear)
                            )
                        }
                    }
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Palette.innerSurface))
                }
            }
            .padding(17)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.navySteel))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(league.isHighlighted ? Palette.gold.opacity(0.28) : Palette.cardBorder,
                                  lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var metaLine: String {
        let kindPart = league.kind == .publicLeague ? "Publique" : "Division \(league.division.name)"
        let group = league.kind == .publicLeague ? " · \(league.subgroupLabel)" : ""
        return "\(kindPart) · \(league.memberCount) membres\(group) · fin dans \(Fmt.countdown(to: league.endsAt))"
    }
}
