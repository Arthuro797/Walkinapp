import SwiftUI

/// Accueil / Dashboard (README §5.6). Strict vertical order:
/// header → hero card → ring+kcal row → "Ma semaine" → "Comment marcher plus".
struct HomeView: View {
    @Environment(AppState.self) private var app
    @State private var route: HomeRoute?
    @State private var leagues: [League] = []

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HomeHeader(pseudo: app.pseudo, streak: app.streak.current)

                if app.syncIsStale {
                    SyncErrorBanner(lastSync: app.relativeSync)
                }

                HeroCard(app: app, league: leagues.first) {
                    if let league = leagues.first { route = .league(league) }
                }

                HStack(spacing: Layout.cardGutter) {
                    RingCard(steps: app.today.steps, goal: app.dailyGoal, progress: app.ringProgress)
                    KcalCard(kcal: app.today.kcal)
                }

                WeekCard(days: app.week, goal: app.dailyGoal, kcal: app.weeklyKcal,
                         sync: app.relativeSync, demo: app.usingDemoData) { day in
                    route = .day(day)
                }

                TipsTeaserCard { route = .tips }
            }
            .padding(.horizontal, Layout.screenMargin)
            .padding(.top, 8)
            .padding(.bottom, 96) // room for the tab bar
        }
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
        .task {
            leagues = await MockLeagueService.shared.myLeagues()
        }
        .navigationDestination(item: $route) { route in
            switch route {
            case .day(let day): DayDetailView(day: day, sessions: app.todaySessions)
            case .league(let league): LeagueDetailView(league: league)
            case .tips: TipsView()
            }
        }
    }
}

enum HomeRoute: Hashable, Identifiable {
    case day(DayEntry)
    case league(League)
    case tips
    var id: String {
        switch self {
        case .day(let d): return "day-\(d.date.timeIntervalSince1970)"
        case .league(let l): return "league-\(l.id)"
        case .tips: return "tips"
        }
    }
}

// MARK: - Header

private struct HomeHeader: View {
    let pseudo: String
    let streak: Int

    private var dateLine: String {
        "\(Fmt.longDay(Date())) · semaine \(Fmt.weekNumber())"
    }

    var body: some View {
        HStack(spacing: 12) {
            AvatarView(initial: pseudo, size: 42, isMe: true)
            VStack(alignment: .leading, spacing: 2) {
                Text(pseudo)
                    .font(AppFont.text(16.5, weight: .heavy))
                    .foregroundStyle(Palette.textPrimary)
                Text(dateLine)
                    .font(AppFont.text(12.5, weight: .medium))
                    .foregroundStyle(Palette.textSecondary)
            }
            Spacer()
            StreakPill(streak: streak)
        }
    }
}

// MARK: - Hero card

private struct HeroCard: View {
    let app: AppState
    let league: League?
    var onLeagueTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("POINTS CETTE SEMAINE")
                        .font(AppFont.text(12.5, weight: .semibold))
                        .tracking(0.5)
                        .foregroundStyle(Palette.textSecondary)
                    Text(Fmt.int(app.weeklyPoints))
                        .font(AppFont.score(46, weight: .bold))
                        .foregroundStyle(Palette.textPrimary)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 6) {
                    DeltaChip(delta: 2)
                    HStack(alignment: .top, spacing: 1) {
                        Text("3").font(AppFont.score(26, weight: .bold))
                        Text("e").font(AppFont.score(14, weight: .bold)).baselineOffset(10)
                    }
                    .foregroundStyle(Palette.textPrimary)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                ProgressBar(progress: 0.62)
                HStack {
                    Text("6 080 pts pour passer devant Emilio")
                        .font(AppFont.text(11.5, weight: .medium))
                        .foregroundStyle(Palette.textSecondary)
                    Spacer()
                    Text("2e").font(AppFont.score(12, weight: .bold)).foregroundStyle(Palette.textSecondary)
                }
            }

            if let league {
                Button(action: onLeagueTap) {
                    HStack(spacing: 12) {
                        DivisionBadge(division: league.division, size: 34)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(league.name)
                                .font(AppFont.text(14.5, weight: .bold))
                                .foregroundStyle(Palette.textPrimary)
                            Text("Division \(league.division.name) · fin dans \(Fmt.countdown(to: league.endsAt))")
                                .font(AppFont.text(11.5, weight: .medium))
                                .foregroundStyle(Palette.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Palette.textSecondary)
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 15, style: .continuous).fill(Palette.innerSurface))
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(radius: Layout.heroRadius, padding: 20)
    }
}

// MARK: - Ring + kcal

private struct RingCard: View {
    let steps: Int
    let goal: Int
    let progress: Double

    var body: some View {
        HStack(spacing: 12) {
            StepRing(progress: progress)
            VStack(alignment: .leading, spacing: 2) {
                Text(Fmt.int(steps))
                    .font(AppFont.score(19, weight: .bold))
                    .foregroundStyle(Palette.textPrimary)
                Text("/ \(Fmt.int(goal)) pas")
                    .font(AppFont.text(12, weight: .medium))
                    .foregroundStyle(Palette.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(radius: Layout.cardRadius, padding: 16)
    }
}

private struct KcalCard: View {
    let kcal: Int
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(Fmt.int(kcal))
                .font(AppFont.score(30, weight: .bold))
                .foregroundStyle(Palette.flameOrange)
            Text("kcal brûlées")
                .font(AppFont.text(12, weight: .medium))
                .foregroundStyle(Palette.textSecondary)
        }
        .frame(width: 118, alignment: .leading)
        .frame(maxHeight: .infinity, alignment: .center)
        .card(radius: Layout.cardRadius, padding: 16)
    }
}

// MARK: - Week card

private struct WeekCard: View {
    let days: [DayEntry]
    let goal: Int
    let kcal: Int
    let sync: String
    let demo: Bool
    var onTapDay: (DayEntry) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Ma semaine").font(AppFont.text(16, weight: .heavy)).foregroundStyle(Palette.textPrimary)
                Spacer()
                Text("1 pas = 1 point")
                    .font(AppFont.text(11.5, weight: .semibold))
                    .foregroundStyle(Palette.textSecondary)
            }
            WeeklyBars(days: days, goal: goal, onTap: onTapDay)
            Divider().overlay(Palette.cardBorder)
            HStack(spacing: 8) {
                Circle().fill(Palette.green).frame(width: 7, height: 7)
                Text("\(Fmt.int(kcal)) kcal cette semaine · \(demo ? "Démo" : "Apple Santé"), sync \(sync)")
                    .font(AppFont.text(11.5, weight: .medium))
                    .foregroundStyle(Palette.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(radius: Layout.cardRadius, padding: 17)
    }
}

// MARK: - Tips teaser

private struct TipsTeaserCard: View {
    var onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                IconPill(size: 38, radius: 12,
                         fill: AnyShapeStyle(Palette.electricBlue.opacity(0.16))) {
                    Text("💡").font(.system(size: 18))
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("Comment marcher plus")
                        .font(AppFont.text(15, weight: .heavy))
                        .foregroundStyle(Palette.textPrimary)
                    Text("3 occasions calibrées sur ta journée. +2 400 pas sans rien changer d'autre.")
                        .font(AppFont.text(12.5, weight: .regular))
                        .foregroundStyle(Palette.textSecondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Palette.textSecondary)
            }
            .card(radius: Layout.cardRadius, padding: 16)
        }
        .buttonStyle(.plain)
    }
}
