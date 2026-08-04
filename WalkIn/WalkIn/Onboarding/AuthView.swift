import SwiftUI
import AuthenticationServices

/// Sign in with Apple (README §5.2). No password, no form.
struct AuthView: View {
    @Environment(AppState.self) private var app
    @Environment(\.colorScheme) private var colorScheme
    var onSignedIn: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()
            Text("Un compte\nen un geste")
                .font(AppFont.score(32, weight: .bold))
                .tracking(-0.9)
                .foregroundStyle(Palette.textPrimary)
                .lineSpacing(2)
            Text("Pas de mot de passe, pas de formulaire. Ton pseudo se choisit juste après.")
                .font(AppFont.text(15, weight: .regular))
                .foregroundStyle(Palette.textSecondaryLight)
                .lineSpacing(4)
                .padding(.top, 14)

            Spacer()

            SignInWithAppleButton(.signIn) { request in
                request.requestedScopes = [.fullName]
            } onCompletion: { result in
                handle(result)
            }
            .signInWithAppleButtonStyle(.white)
            .frame(height: 54)
            .clipShape(RoundedRectangle(cornerRadius: Layout.buttonRadius, style: .continuous))

            Text("WalkIn est gratuit, sans pub et sans revente de données.")
                .font(AppFont.text(12.5, weight: .medium))
                .foregroundStyle(Palette.textTertiary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 14)
                .padding(.bottom, 34)
        }
        .padding(.horizontal, Layout.onboardingMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(ScreenBackground())
        .navigationBarBackButtonHidden(false)
        .toolbar(.hidden, for: .navigationBar)
    }

    private func handle(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let auth):
            if let credential = auth.credential as? ASAuthorizationAppleIDCredential {
                app.pseudo = credential.fullName?.givenName ?? app.pseudo
                // Persisting `credential.user` (opaque id) is the backend's job.
            }
            app.authStage = .signedIn
            onSignedIn()
        case .failure:
            // Sign-in is required to create an account; staying on this screen
            // lets the user retry. No blaming copy (README §1, tone).
            break
        }
    }
}
