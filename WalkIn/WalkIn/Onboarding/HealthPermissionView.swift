import SwiftUI

/// Pre-permission explainer shown *before* the system HealthKit sheet
/// (README §5.3). This screen is what passes App Review — it states exactly
/// what is read and why, and the app must stay usable if the user declines.
struct HealthPermissionView: View {
    @Environment(AppState.self) private var app
    var onDone: () -> Void
    @State private var requesting = false

    private let items: [(emoji: String, title: String, detail: String)] = [
        ("👟", "Pas quotidiens", "La base de tes points. 1 pas = 1 point."),
        ("🏃", "Séances de marche et de sport", "Pour détailler ta journée séance par séance."),
        ("🔒", "Et rien de plus", "Pas de localisation, pas de fréquence cardiaque."),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            IconPill(size: 66, radius: 20, fill: AnyShapeStyle(Palette.navySteel)) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(Palette.flameOrange)
            }
            .padding(.top, 20)

            Text("WalkIn lit tes pas\ndans Santé")
                .font(AppFont.score(28, weight: .bold))
                .tracking(-0.7)
                .foregroundStyle(Palette.textPrimary)
                .lineSpacing(2)
                .padding(.top, 22)
            Text("Voilà exactement ce qu'on demande, et pourquoi.")
                .font(AppFont.text(15, weight: .regular))
                .foregroundStyle(Palette.textSecondaryLight)
                .padding(.top, 12)

            VStack(spacing: 12) {
                ForEach(items, id: \.title) { item in
                    HStack(alignment: .top, spacing: 14) {
                        IconPill(size: 34) { Text(item.emoji).font(.system(size: 17)) }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(item.title)
                                .font(AppFont.text(15, weight: .heavy))
                                .foregroundStyle(Palette.textPrimary)
                            Text(item.detail)
                                .font(AppFont.text(13.5, weight: .regular))
                                .foregroundStyle(Palette.textSecondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .card(radius: 16, padding: 15)
                }
            }
            .padding(.top, 26)

            Spacer()

            Button {
                request()
            } label: {
                Text(requesting ? "…" : "Autoriser l'accès")
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(requesting)

            Button("Plus tard") {
                app.healthAuth = .denied
                onDone()
            }
            .buttonStyle(SecondaryButtonStyle())
            .padding(.bottom, 30)
        }
        .padding(.horizontal, Layout.onboardingMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func request() {
        requesting = true
        Task {
            let state = await HealthKitManager.shared.requestAuthorization()
            app.healthAuth = state
            requesting = false
            onDone()
        }
    }
}
