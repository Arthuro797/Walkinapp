import SwiftUI

/// "Marcher plus" (README §5.12) — the encouragement lever. No training plan,
/// just opportunities in the day the user already has. All suggestions are
/// computed from step data only; no location is ever used.
struct TipsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    CircleBackButton { dismiss() }
                    Text("Marcher plus").font(AppFont.score(21, weight: .bold)).foregroundStyle(Palette.textPrimary)
                    Spacer()
                }

                Text("Pas de programme d'entraînement. Des occasions à prendre dans la journée que tu as déjà.")
                    .font(AppFont.text(14, weight: .regular))
                    .foregroundStyle(Palette.textSecondaryLight)
                    .lineSpacing(3)

                todayCard
                ForEach(TipsCatalog.sections) { section in
                    plainSection(section)
                }

                greenCallout
                footer
            }
            .padding(.horizontal, Layout.screenMargin)
            .padding(.bottom, 40)
        }
        .background(ScreenBackground())
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: "Pour aujourd'hui" (blue-bordered)

    private var todayCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Pour aujourd'hui").font(AppFont.text(16, weight: .heavy)).foregroundStyle(Palette.textPrimary)
                Spacer()
                Text("+2 400 pas possibles").font(AppFont.text(12.5, weight: .bold)).foregroundStyle(Palette.electricBlue)
            }
            VStack(spacing: 10) {
                ForEach(TipsCatalog.today) { tip in
                    TipRow(tip: tip, onInnerSurface: true)
                }
            }
        }
        .padding(17)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.navySteel))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Palette.electricBlue.opacity(0.5), lineWidth: 1.5))
    }

    private func plainSection(_ section: TipSection) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(section.title).sectionTitle()
            VStack(spacing: 0) {
                ForEach(Array(section.tips.enumerated()), id: \.element.id) { index, tip in
                    TipRow(tip: tip, onInnerSurface: false)
                        .padding(.vertical, 13)
                    if index < section.tips.count - 1 { Divider().overlay(Palette.cardBorder) }
                }
            }
            .padding(.horizontal, 16)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.navySteel))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Palette.cardBorder, lineWidth: 1))
        }
    }

    private var greenCallout: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("🎯").font(.system(size: 20))
            VStack(alignment: .leading, spacing: 4) {
                Text("Bouger, pas performer")
                    .font(AppFont.text(15, weight: .heavy)).foregroundStyle(Palette.textPrimary)
                Text("3 000 pas de plus par jour, c'est déjà 120 kcal et un streak qui tient. Le reste suit tout seul.")
                    .font(AppFont.text(13, weight: .regular)).foregroundStyle(Palette.textOnNavyLight).lineSpacing(3)
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Palette.green.opacity(0.1)))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Palette.green.opacity(0.3), lineWidth: 1))
    }

    private var footer: some View {
        Text("Ces suggestions sont calculées sur tes pas seuls. WalkIn n'utilise aucune donnée de localisation et reste gratuit.")
            .font(AppFont.text(11.5, weight: .medium))
            .foregroundStyle(Palette.textTertiary)
            .multilineTextAlignment(.leading)
    }
}

// MARK: - Tip row

private struct TipRow: View {
    let tip: Tip
    let onInnerSurface: Bool

    var body: some View {
        HStack(spacing: 12) {
            IconPill(size: 34, fill: AnyShapeStyle(onInnerSurface ? Palette.navySteel : Palette.innerSurface)) {
                Text(tip.emoji).font(.system(size: 16))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(tip.title).font(AppFont.text(14, weight: .bold)).foregroundStyle(Palette.textPrimary)
                Text(tip.detail).font(AppFont.text(11.5, weight: .regular)).foregroundStyle(Palette.textSecondary)
            }
            Spacer(minLength: 8)
            if let gain = tip.stepGain {
                VStack(alignment: .trailing, spacing: 1) {
                    Text("+\(Fmt.int(gain))").font(AppFont.score(14, weight: .bold)).foregroundStyle(Palette.textPrimary)
                    if let kcal = tip.kcal {
                        Text("\(kcal) kcal").font(AppFont.text(10.5, weight: .medium)).foregroundStyle(Palette.flameOrange)
                    }
                }
            }
        }
        .modifier(TipRowSurface(active: onInnerSurface))
    }
}

private struct TipRowSurface: ViewModifier {
    let active: Bool
    func body(content: Content) -> some View {
        if active {
            content.padding(12)
                .background(RoundedRectangle(cornerRadius: 15, style: .continuous).fill(Palette.innerSurface))
        } else {
            content
        }
    }
}

// MARK: - Catalog (README §5.12 copy)

enum TipsCatalog {
    static let today: [Tip] = [
        Tip(emoji: "🚏", title: "Descends un arrêt plus tôt", detail: "7 min de plus sur ton trajet du soir", stepGain: 900, kcal: 36),
        Tip(emoji: "📞", title: "Ton appel de 15 h, debout", detail: "20 min au téléphone en marchant", stepGain: 2_000, kcal: 80),
        Tip(emoji: "🥗", title: "Boucle de 10 min après manger", detail: "Le meilleur moment pour la digestion", stepGain: 1_300, kcal: 52),
    ]

    static let sections: [TipSection] = [
        TipSection(title: "Au bureau", tips: [
            Tip(emoji: "🪜", title: "Les escaliers, deux étages max", detail: "Au-delà, l'ascenseur, sans culpabilité", stepGain: nil, kcal: nil),
            Tip(emoji: "🚰", title: "La fontaine la plus loin", detail: "6 allers-retours par jour ≈ 700 pas", stepGain: nil, kcal: nil),
            Tip(emoji: "🧍", title: "Réunion de 15 min en marchant", detail: "À deux, ça passe mieux qu'en visio", stepGain: nil, kcal: nil),
        ]),
        TipSection(title: "Les jours creux", tips: [
            Tip(emoji: "🌅", title: "10 minutes avant 9 h", detail: "Ton streak est sécurisé pour la journée", stepGain: nil, kcal: nil),
            Tip(emoji: "🎧", title: "Un épisode = une marche", detail: "30 min de podcast ≈ 3 500 pas", stepGain: nil, kcal: nil),
            Tip(emoji: "🛒", title: "Les courses à pied, en deux fois", detail: "Moins lourd, deux fois plus de pas", stepGain: nil, kcal: nil),
        ]),
    ]
}
