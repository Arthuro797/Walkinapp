import SwiftUI

/// League detail (README §5.10): division banner, podium, promotion/relegation
/// zones and paginated standings.
struct LeagueDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let league: League

    @State private var standings: [Standing] = []
    @State private var page = 0
    @State private var hasMore = false
    @State private var loading = false

    private let pageSize = 20

    private var podium: [Standing] { Array(standings.prefix(3)) }
    private var rest: [Standing] { Array(standings.dropFirst(3)) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                divisionBanner
                if !podium.isEmpty { PodiumView(top3: podium) }

                promotionSeparator
                standingsList
                relegationSeparator

                if hasMore {
                    Button(loading ? "Chargement…" : "Charger les 18 suivants") { loadMore() }
                        .buttonStyle(SecondaryButtonStyle())
                        .disabled(loading)
                }
            }
            .padding(.horizontal, Layout.screenMargin)
            .padding(.bottom, 96)
        }
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
        .task { await load() }
    }

    // MARK: Header

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            CircleBackButton { dismiss() }
            VStack(alignment: .leading, spacing: 2) {
                Text(league.name)
                    .font(AppFont.score(21, weight: .bold))
                    .foregroundStyle(Palette.textPrimary)
                Text("\(league.kind.label) · \(league.memberCount) membres · \(league.subgroupLabel)")
                    .font(AppFont.text(12, weight: .medium))
                    .foregroundStyle(Palette.textSecondary)
            }
            Spacer()
            Image(systemName: "ellipsis")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Palette.textSecondary)
                .frame(width: 36, height: 36)
        }
    }

    // MARK: Division banner

    private var divisionBanner: some View {
        HStack(spacing: 12) {
            DivisionBadge(division: league.division, size: 40)
            VStack(alignment: .leading, spacing: 3) {
                Text("Division \(league.division.name)")
                    .font(AppFont.text(15, weight: .heavy))
                    .foregroundStyle(Palette.textPrimary)
                Text("1 winner dimanche 23 h 59 · top 5 montent, 3 derniers descendent")
                    .font(AppFont.text(11.5, weight: .medium))
                    .foregroundStyle(Palette.textSecondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(Fmt.countdown(to: league.endsAt))
                    .font(AppFont.score(15, weight: .bold))
                    .foregroundStyle(Palette.gold)
                Text("restants")
                    .font(AppFont.text(10.5, weight: .semibold))
                    .foregroundStyle(Palette.textSecondary)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Palette.gold.opacity(0.09))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Palette.gold.opacity(0.3), lineWidth: 1)
        )
    }

    // MARK: Zone separators

    private var promotionSeparator: some View {
        ZoneSeparator(color: Palette.green, label: "ZONE DE MONTÉE",
                      trailing: "pas · kcal de la semaine")
    }

    private var relegationSeparator: some View {
        ZoneSeparator(color: Palette.red, label: "ZONE DE RELÉGATION", trailing: nil)
    }

    // MARK: Standings

    private var standingsList: some View {
        VStack(spacing: 8) {
            ForEach(standings) { row in
                StandingRow(row: row,
                            isPromotion: row.rank <= 5,
                            isRelegation: row.rank > standings.count - 3 && standings.count >= 8)
            }
        }
    }

    // MARK: Data

    private func load() async {
        let result = await MockLeagueService.shared.standings(for: league.id, page: 0, pageSize: pageSize)
        standings = result.rows
        hasMore = result.hasMore
        page = 0
    }

    private func loadMore() {
        guard !loading else { return }
        loading = true
        Task {
            let next = page + 1
            let result = await MockLeagueService.shared.standings(for: league.id, page: next, pageSize: pageSize)
            standings.append(contentsOf: result.rows)
            hasMore = result.hasMore
            page = next
            loading = false
        }
    }
}

// MARK: - Zone separator

private struct ZoneSeparator: View {
    let color: Color
    let label: String
    let trailing: String?

    var body: some View {
        HStack(spacing: 8) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(label)
                .font(AppFont.text(11, weight: .bold))
                .tracking(1.1)
                .foregroundStyle(color)
            Rectangle().fill(Palette.cardBorder).frame(height: 1)
            if let trailing {
                Text(trailing)
                    .font(AppFont.text(10.5, weight: .semibold))
                    .foregroundStyle(Palette.textSecondary)
            }
        }
    }
}

// MARK: - Standing row

private struct StandingRow: View {
    let row: Standing
    let isPromotion: Bool
    let isRelegation: Bool

    private var rankColor: Color {
        if row.isMe { return Palette.electricBlue }
        if row.rank <= 3 { return Palette.gold }
        return Palette.textPrimary
    }
    private var edgeColor: Color {
        if row.isMe { return Palette.electricBlue }
        if isPromotion { return Palette.green.opacity(0.6) }
        if isRelegation { return Palette.red.opacity(0.6) }
        return .clear
    }

    var body: some View {
        HStack(spacing: 12) {
            Text("\(row.rank)")
                .font(AppFont.score(row.rank <= 3 ? 22 : 18, weight: .bold))
                .foregroundStyle(rankColor)
                .frame(width: 28, alignment: .leading)
            DeltaChip(delta: row.delta, compact: true)
            AvatarView(initial: row.avatarInitial, size: 34, isMe: row.isMe, colorSeed: row.avatarColorSeed)
            VStack(alignment: .leading, spacing: 2) {
                Text(row.pseudo)
                    .font(AppFont.text(14, weight: row.isMe ? .heavy : .semibold))
                    .foregroundStyle(Palette.textPrimary)
                if let subtitle = row.subtitle {
                    Text(subtitle)
                        .font(AppFont.text(11, weight: .medium))
                        .foregroundStyle(Palette.textSecondary)
                        .lineLimit(1)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 1) {
                Text(Fmt.int(row.points))
                    .font(AppFont.score(14.5, weight: .bold))
                    .foregroundStyle(Palette.textPrimary)
                Text("\(Fmt.int(row.kcal)) kcal")
                    .font(AppFont.text(10.5, weight: .medium))
                    .foregroundStyle(Palette.textTertiary)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 20)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(row.isMe ? Palette.electricBlue.opacity(0.13) : Color.clear)
        )
        .overlay(alignment: .leading) {
            Rectangle().fill(edgeColor).frame(width: 3)
                .clipShape(RoundedRectangle(cornerRadius: 2))
        }
    }
}
