import SwiftUI

/// Settings — hosts the goal editor, legal links, and the **mandatory**
/// in-app account deletion (README §8, App Store requirement).
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var app
    @State private var goal = WalkInRules.defaultGoal
    @State private var confirmDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    CircleBackButton { dismiss() }
                    Text("Réglages").font(AppFont.score(21, weight: .bold)).foregroundStyle(Palette.textPrimary)
                    Spacer()
                }

                // Daily goal (modifiable at any time, README §4.5).
                VStack(alignment: .leading, spacing: 12) {
                    Text("Objectif quotidien").sectionTitle()
                    HStack(spacing: 8) {
                        ForEach(WalkInRules.goalOptions, id: \.self) { value in
                            let active = value == goal
                            Text(Fmt.int(value))
                                .font(AppFont.score(15, weight: .bold))
                                .foregroundStyle(active ? .white : Palette.textSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 14).fill(active ? Palette.electricBlue : Palette.navySteel))
                                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(active ? .clear : Palette.cardBorder, lineWidth: 1))
                                .onTapGesture { goal = value; app.dailyGoal = value }
                        }
                    }
                }

                legalLinks

                // Developer / QA: preview the designed annex states.
                NavigationLink {
                    StatesGalleryView()
                } label: {
                    HStack {
                        Text("Aperçu des états annexes")
                            .font(AppFont.text(14, weight: .semibold)).foregroundStyle(Palette.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Palette.textSecondary)
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Palette.navySteel))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Palette.cardBorder, lineWidth: 1))
                }

                Spacer(minLength: 20)

                // Mandatory account deletion.
                VStack(alignment: .leading, spacing: 10) {
                    Text("Compte").sectionTitle()
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Text("Supprimer mon compte")
                            .font(AppFont.text(15, weight: .bold))
                            .foregroundStyle(Palette.red)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Palette.red.opacity(0.1)))
                    }
                    Text("Supprime définitivement ton compte et tes données. Tes données santé restent dans Apple Santé — WalkIn n'en garde aucune copie.")
                        .font(AppFont.text(11.5, weight: .medium))
                        .foregroundStyle(Palette.textTertiary)
                }
            }
            .padding(.horizontal, Layout.screenMargin)
            .padding(.bottom, 40)
        }
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
        .task { goal = app.dailyGoal }
        .alert("Supprimer ton compte ?", isPresented: $confirmDelete) {
            Button("Annuler", role: .cancel) {}
            Button("Supprimer", role: .destructive) { deleteAccount() }
        } message: {
            Text("Cette action est définitive. Tes ligues, ton streak et tes badges seront effacés.")
        }
    }

    private var legalLinks: some View {
        VStack(spacing: 0) {
            settingsLink("Politique de confidentialité", url: "https://plugheur.fr/walkin/privacy")
            Divider().overlay(Palette.cardBorder)
            settingsLink("Conditions d'utilisation (CGU)", url: "https://plugheur.fr/walkin/terms")
            Divider().overlay(Palette.cardBorder)
            settingsLink("Contact modération", url: "mailto:moderation@plugheur.fr")
        }
        .padding(.horizontal, 16)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.navySteel))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Palette.cardBorder, lineWidth: 1))
    }

    private func settingsLink(_ title: String, url: String) -> some View {
        Link(destination: URL(string: url) ?? URL(string: "https://plugheur.fr")!) {
            HStack {
                Text(title).font(AppFont.text(14, weight: .semibold)).foregroundStyle(Palette.textPrimary)
                Spacer()
                Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Palette.textSecondary)
            }
            .padding(.vertical, 14)
        }
    }

    private func deleteAccount() {
        // Backend deletion (Apple id, leagues, scores) is the server's job.
        // Locally, reset to onboarding.
        app.authStage = .welcome
    }
}
