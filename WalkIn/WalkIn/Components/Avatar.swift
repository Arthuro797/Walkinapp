import SwiftUI

/// Circular avatar. The current user gets the blue gradient; other members get
/// a neutral navy fill with their initial (README §3).
struct AvatarView: View {
    var initial: String
    var size: CGFloat
    var isMe: Bool = false
    var borderColor: Color? = nil
    var borderWidth: CGFloat = 2
    var colorSeed: Int = 0

    var body: some View {
        ZStack {
            if isMe {
                Circle().fill(Palette.userAvatar)
            } else {
                Circle().fill(seededFill)
            }
            Text(initial.prefix(1).uppercased())
                .font(AppFont.text(size * 0.42, weight: .bold))
                .foregroundStyle(.white.opacity(0.92))
        }
        .frame(width: size, height: size)
        .overlay(
            Circle().strokeBorder(borderColor ?? .clear, lineWidth: borderColor == nil ? 0 : borderWidth)
        )
    }

    // A subtle deterministic tint per member so the list isn't monotone.
    private var seededFill: Color {
        let hues: [UInt32] = [0x1D3A6B, 0x24406F, 0x1B3564, 0x203A63, 0x28406C]
        return Color(hex: hues[abs(colorSeed) % hues.count])
    }
}

extension Standing {
    var avatarInitial: String { String(pseudo.prefix(1)) }
}
