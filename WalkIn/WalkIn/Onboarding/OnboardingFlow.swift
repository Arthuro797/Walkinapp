import SwiftUI

/// Full-screen modal onboarding, shown until `authStage == .authenticated`
/// (README §7.4). Ordered: welcome → auth → health → goal → first league.
struct OnboardingFlow: View {
    @Environment(AppState.self) private var app
    @State private var path: [OnboardingStep] = []

    var body: some View {
        NavigationStack(path: $path) {
            WelcomeView(onContinue: { path.append(.auth) })
                .navigationDestination(for: OnboardingStep.self) { step in
                    switch step {
                    case .auth:
                        AuthView(onSignedIn: { path.append(.health) })
                    case .health:
                        HealthPermissionView(onDone: { path.append(.goal) })
                    case .goal:
                        GoalView(onContinue: { path.append(.leagueStart) })
                    case .leagueStart:
                        LeagueStartView(onFinish: { app.authStage = .authenticated })
                    }
                }
        }
        .tint(Palette.electricBlue)
    }
}

enum OnboardingStep: Hashable {
    case auth, health, goal, leagueStart
}
