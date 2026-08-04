import SwiftUI

/// The signature streak flame (README §6), continuous-scale variant.
///
/// Geometry is reproduced verbatim from the handoff paths on a 44×56 viewBox.
/// Size, gradient and halo change by streak tier. The breathing animation is
/// disabled when `accessibilityReduceMotion` is on.
struct StreakFlame: View {
    let streak: Int
    /// Overrides the natural tier size when a specific footprint is needed.
    var scale: CGFloat = 1

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breathing = false

    private var tier: FlameTier { FlameTier.tier(for: streak) }

    var body: some View {
        let w = tier.size.width * scale
        let h = tier.size.height * scale
        ZStack {
            if let halo = tier.halo {
                Circle()
                    .fill(RadialGradient(colors: [halo, .clear],
                                         center: .center, startRadius: 0, endRadius: w))
                    .frame(width: w * 2.1, height: w * 2.1)
                    .opacity(breathing ? 0.8 : 0.45)
            }

            ZStack {
                FlameOutline()
                    .fill(tier.outlineGradient)
                if let core = tier.coreColor {
                    FlameCore()
                        .fill(core)
                }
            }
            .frame(width: w, height: h)

            if streak == 0 {
                SmokeWisps()
                    .frame(width: w, height: h)
                    .offset(y: -h * 0.55)
            }
        }
        .scaleEffect(breathing ? 1.045 : 1)
        .offset(y: breathing ? -1.5 : 0)
        .onAppear {
            guard !reduceMotion, streak > 0 else { return }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                breathing = true
            }
        }
        .accessibilityLabel(streak == 0 ? "Streak remis à zéro"
                            : "Streak de \(streak) jour\(streak > 1 ? "s" : "")")
    }
}

// MARK: - Tiers

private struct FlameTier {
    let size: CGSize
    let outlineGradient: LinearGradient
    let coreColor: Color?
    let halo: Color?

    static func tier(for streak: Int) -> FlameTier {
        func grad(_ colors: [Color]) -> LinearGradient {
            LinearGradient(colors: colors, startPoint: .bottom, endPoint: .top)
        }
        switch streak {
        case 0:
            return FlameTier(size: CGSize(width: 56, height: 72),
                             outlineGradient: grad([Color(hex: 0x25406F)]),
                             coreColor: Color(hex: 0x2E4C80), halo: nil)
        case 1...3:
            return FlameTier(size: CGSize(width: 26, height: 34),
                             outlineGradient: grad([Color(hex: 0x4A6491)]),
                             coreColor: nil, halo: nil)
        case 4...7:
            return FlameTier(size: CGSize(width: 34, height: 44),
                             outlineGradient: grad([Color(hex: 0xC4562A), Color(hex: 0xFF6B2C)]),
                             coreColor: nil, halo: nil)
        case 8...29:
            return FlameTier(size: CGSize(width: 46, height: 58),
                             outlineGradient: grad([Color(hex: 0xFF3D00), Color(hex: 0xFF9B2C)]),
                             coreColor: Color(hex: 0xFFDE8A).opacity(0.9), halo: nil)
        default: // 30+
            return FlameTier(size: CGSize(width: 60, height: 76),
                             outlineGradient: grad([Color(hex: 0xFF3D00), Color(hex: 0xFFC93C), Color(hex: 0xFFF3C4)]),
                             coreColor: Color.white.opacity(0.85),
                             halo: Color(hex: 0xFFC93C, alpha: 0.35))
        }
    }
}

// MARK: - Paths (README §6 geometry, viewBox 0 0 44 56)

private struct FlameOutline: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let s = CGAffineTransform(scaleX: rect.width / 44, y: rect.height / 56)
        p.move(to: CGPoint(x: 22, y: 1))
        p.addCurve(to: CGPoint(x: 40, y: 33), control1: CGPoint(x: 31, y: 14), control2: CGPoint(x: 40, y: 20))
        p.addCurve(to: CGPoint(x: 22, y: 55), control1: CGPoint(x: 40, y: 45), control2: CGPoint(x: 31, y: 55))
        p.addCurve(to: CGPoint(x: 4, y: 33), control1: CGPoint(x: 13, y: 55), control2: CGPoint(x: 4, y: 45))
        p.addCurve(to: CGPoint(x: 22, y: 1), control1: CGPoint(x: 4, y: 22), control2: CGPoint(x: 14, y: 15))
        p.closeSubpath()
        return p.applying(s)
    }
}

private struct FlameCore: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let s = CGAffineTransform(scaleX: rect.width / 44, y: rect.height / 56)
        p.move(to: CGPoint(x: 22, y: 21))
        p.addCurve(to: CGPoint(x: 31, y: 39), control1: CGPoint(x: 27, y: 29), control2: CGPoint(x: 31, y: 32))
        p.addCurve(to: CGPoint(x: 22, y: 50), control1: CGPoint(x: 31, y: 46), control2: CGPoint(x: 27, y: 50))
        p.addCurve(to: CGPoint(x: 13, y: 39), control1: CGPoint(x: 17, y: 50), control2: CGPoint(x: 13, y: 46))
        p.addCurve(to: CGPoint(x: 22, y: 21), control1: CGPoint(x: 13, y: 34), control2: CGPoint(x: 18, y: 28))
        p.closeSubpath()
        return p.applying(s)
    }
}

/// Two soft smoke wisps for the lost-streak state (screen 1j).
private struct SmokeWisps: View {
    var body: some View {
        HStack(spacing: 6) {
            wisp.rotationEffect(.degrees(-12))
            wisp.rotationEffect(.degrees(10))
        }
        .foregroundStyle(Color(hex: 0x2E4C80).opacity(0.5))
    }
    private var wisp: some View {
        Capsule().frame(width: 4, height: 16).blur(radius: 1.5)
    }
}
