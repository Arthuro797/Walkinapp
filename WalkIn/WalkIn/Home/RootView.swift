import SwiftUI

/// App entry point after launch. Shows onboarding until authenticated, then the
/// tabbed main app. HealthKit sync kicks off as soon as the app is visible.
struct RootView: View {
    @Environment(AppState.self) private var app
    @State private var didSync = false

    var body: some View {
        Group {
            if app.authStage == .authenticated {
                MainTabView()
                    .transition(.opacity)
            } else {
                OnboardingFlow()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: app.authStage)
        .task(id: app.authStage) {
            guard app.authStage == .authenticated, !didSync else { return }
            didSync = true
            let engine = SyncEngine(state: app)
            await engine.refresh()
            HealthKitManager.shared.startBackgroundDelivery {
                Task { await engine.refresh() }
            }
        }
    }
}

/// Three-tab main app with a custom tab bar (README §5.6).
struct MainTabView: View {
    @State private var tab: AppTab = .home

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case .home: NavigationStack { HomeView() }
                case .leagues: NavigationStack { LeaguesView() }
                case .profile: NavigationStack { ProfileView() }
                }
            }
            .tint(Palette.electricBlue)

            WalkInTabBar(selection: $tab)
        }
        .background(ScreenBackground())
    }
}

enum AppTab: Hashable {
    case home, leagues, profile
    var title: String {
        switch self {
        case .home: return "Accueil"
        case .leagues: return "Ligues"
        case .profile: return "Profil"
        }
    }
    var systemImage: String {
        switch self {
        case .home: return "house.fill"
        case .leagues: return "trophy.fill"
        case .profile: return "person.fill"
        }
    }
}

/// Custom translucent tab bar with the design's exact chrome.
struct WalkInTabBar: View {
    @Binding var selection: AppTab

    var body: some View {
        HStack {
            ForEach([AppTab.home, .leagues, .profile], id: \.self) { tab in
                Button {
                    selection = tab
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.systemImage)
                            .font(.system(size: 20, weight: .medium))
                        Text(tab.title)
                            .font(AppFont.text(10.5, weight: .bold))
                    }
                    .foregroundStyle(selection == tab ? Palette.electricBlue : Palette.textTertiary)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 9)
        .padding(.bottom, 26)
        .background(
            Palette.navy.opacity(0.92)
                .background(.ultraThinMaterial)
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            Rectangle().fill(Palette.cardBorder).frame(height: 1)
        }
    }
}
