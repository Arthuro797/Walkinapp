import SwiftUI

/// Welcome — 3 swipeable slides that state the value (README §5.1).
struct WelcomeView: View {
    var onContinue: () -> Void
    @State private var page = 0

    private let slides = WelcomeSlide.all

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("WalkIn")
                .font(AppFont.score(19, weight: .bold))
                .foregroundStyle(Palette.textPrimary)
                .padding(.top, 20)

            TabView(selection: $page) {
                ForEach(Array(slides.enumerated()), id: \.offset) { index, slide in
                    slideView(slide).tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Page indicators
            HStack(spacing: 6) {
                ForEach(0..<slides.count, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(i == page ? Palette.electricBlue : Color.white.opacity(0.18))
                        .frame(width: 22, height: 5)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 18)

            Button(page == slides.count - 1 ? "Créer mon compte" : "Continuer") {
                if page < slides.count - 1 {
                    withAnimation { page += 1 }
                } else {
                    onContinue()
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.bottom, 34)
        }
        .padding(.horizontal, Layout.onboardingMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(ScreenBackground())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    @ViewBuilder
    private func slideView(_ slide: WelcomeSlide) -> some View {
        VStack(spacing: 26) {
            Spacer()
            slide.visual
            VStack(spacing: 14) {
                Text(slide.title)
                    .font(AppFont.score(32, weight: .bold))
                    .tracking(-0.9)
                    .foregroundStyle(Palette.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                Text(slide.subtitle)
                    .font(AppFont.text(15, weight: .regular))
                    .foregroundStyle(Palette.textSecondaryLight)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

private struct WelcomeSlide {
    let title: String
    let subtitle: String
    let visual: AnyView

    static let all: [WelcomeSlide] = [
        WelcomeSlide(
            title: "Marche.\nCumule.\nGrimpe.",
            subtitle: "1 pas = 1 point. Tes points font le classement. Chaque lundi, tout repart.",
            visual: AnyView(
                StreakFlame(streak: 30)
                    .frame(width: 98, height: 126)
            )),
        WelcomeSlide(
            title: "Des ligues\navec tes potes",
            subtitle: "Ligue privée entre amis ou ligue publique de ta ville. Montée, descente, et le classement en direct.",
            visual: AnyView(MiniPodium())),
        WelcomeSlide(
            title: "Ton rythme\ncompte autant",
            subtitle: "Le streak récompense la régularité, pas la performance. Tu choisis ton objectif, WalkIn s'y adapte.",
            visual: AnyView(EqualBars())),
    ]
}

/// Small 3-step podium illustration for slide 2.
private struct MiniPodium: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            bar(height: 40, color: Palette.silver)
            bar(height: 66, color: Palette.gold)
            bar(height: 30, color: Palette.bronze)
        }
        .frame(height: 80)
    }
    private func bar(height: CGFloat, color: Color) -> some View {
        RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(color.opacity(0.25))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(color, lineWidth: 1.5))
            .frame(width: 46, height: height)
    }
}

/// Two equal bars (5 000 = 15 000) for slide 3.
private struct EqualBars: View {
    var body: some View {
        HStack(spacing: 18) {
            labeledBar("5 000")
            Text("=").font(AppFont.score(24, weight: .bold)).foregroundStyle(Palette.textSecondary)
            labeledBar("15 000")
        }
    }
    private func labeledBar(_ label: String) -> some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Palette.progressFill)
                .frame(width: 70, height: 84)
            Text(label).font(AppFont.score(14, weight: .bold)).foregroundStyle(Palette.textPrimary)
        }
    }
}
