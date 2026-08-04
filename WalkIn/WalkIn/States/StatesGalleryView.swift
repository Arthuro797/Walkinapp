import SwiftUI

/// A QA gallery to preview the annex states (README §5.13) on device without
/// having to reproduce each trigger. Reachable from Settings.
struct StatesGalleryView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                link("Aucune ligue (1i)") { EmptyLeagueState() }
                link("Streak perdu (1j)") { LostStreakState() }
                link("Fin de semaine (1l)") { WeekEndState() }
                link("Célébration d'import (1h)") {
                    VStack { Spacer(); ImportCelebrationCard(addedSteps: 4_820, kcal: 193).padding() }
                        .background(ScreenBackground())
                }
            }
            .padding(Layout.screenMargin)
        }
        .background(ScreenBackground())
        .navigationTitle("États annexes")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func link<Destination: View>(_ title: String, @ViewBuilder destination: @escaping () -> Destination) -> some View {
        NavigationLink {
            destination().toolbar(.hidden, for: .navigationBar)
        } label: {
            HStack {
                Text(title).font(AppFont.text(14, weight: .semibold)).foregroundStyle(Palette.textPrimary)
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Palette.textSecondary)
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Palette.navySteel))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Palette.cardBorder, lineWidth: 1))
        }
    }
}
