import SwiftUI

/// Three-step podium (README §5.10). Rank 1 centered and tallest with a gold
/// halo, rank 2 (silver) left, rank 3 (bronze) right.
struct PodiumView: View {
    let top3: [Standing]      // expects up to 3, sorted by rank

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            step(for: 2, height: 56, avatar: 52, chip: 22)
            step(for: 1, height: 88, avatar: 64, chip: 30)
            step(for: 3, height: 44, avatar: 50, chip: 22)
        }
        .frame(maxWidth: .infinity)
    }

    private func standing(rank: Int) -> Standing? {
        top3.first { $0.rank == rank }
    }

    @ViewBuilder
    private func step(for rank: Int, height: CGFloat, avatar: CGFloat, chip: CGFloat) -> some View {
        let medal = medalColor(rank)
        VStack(spacing: 8) {
            if let s = standing(rank: rank) {
                ZStack {
                    if rank == 1 {
                        Circle()
                            .fill(RadialGradient(colors: [medal.opacity(0.35), .clear],
                                                 center: .center, startRadius: 0, endRadius: avatar))
                            .frame(width: avatar * 1.9, height: avatar * 1.9)
                    }
                    AvatarView(initial: s.avatarInitial, size: avatar,
                               isMe: s.isMe, borderColor: medal, borderWidth: rank == 1 ? 3 : 2,
                               colorSeed: s.avatarColorSeed)
                }
                Text(s.pseudo)
                    .font(AppFont.text(12.5, weight: .bold))
                    .foregroundStyle(medal)
                    .lineLimit(1)
                Text(Fmt.int(s.points))
                    .font(AppFont.score(rank == 1 ? 16 : 14, weight: .bold))
                    .foregroundStyle(medal)
            }

            // The step itself.
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(stepFill(rank))
                .overlay(alignment: .top) {
                    Rectangle().fill(medal.opacity(0.9)).frame(height: 2)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .frame(height: height)
                .overlay(
                    Text("\(rank)")
                        .font(AppFont.score(chip, weight: .bold))
                        .foregroundStyle(medal),
                    alignment: .top
                )
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
    }

    private func medalColor(_ rank: Int) -> Color {
        switch rank {
        case 1: return Palette.gold
        case 2: return Palette.silver
        default: return Palette.bronze
        }
    }

    private func stepFill(_ rank: Int) -> LinearGradient {
        if rank == 1 {
            return LinearGradient(colors: [Palette.gold.opacity(0.18), Color(hex: 0x152F5C)],
                                  startPoint: .top, endPoint: .bottom)
        }
        return LinearGradient(colors: [Color(hex: 0x152F5C), Color(hex: 0x122B54)],
                              startPoint: .top, endPoint: .bottom)
    }
}
