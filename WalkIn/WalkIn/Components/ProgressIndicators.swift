import SwiftUI

/// Day-step ring (README §5.6): 52 pt trace, 7 pt stroke, arrow start at −90°.
struct StepRing: View {
    let progress: Double
    var diameter: CGFloat = 52
    var lineWidth: CGFloat = 7

    var body: some View {
        ZStack {
            Circle()
                .stroke(Palette.innerSurface, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.001, min(1, progress)))
                .stroke(Palette.electricBlue,
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.6), value: progress)
        }
        .frame(width: diameter, height: diameter)
        .accessibilityLabel("Progression du jour")
        .accessibilityValue("\(Int(progress * 100)) %")
    }
}

/// Horizontal progress bar (README §3): 8 pt tall, radius 5, navy track, blue gradient fill.
struct ProgressBar: View {
    let progress: Double
    var height: CGFloat = Layout.progressBarHeight
    var fill: LinearGradient = Palette.progressFill

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.innerSurface)
                Capsule()
                    .fill(fill)
                    .frame(width: geo.size.width * max(0, min(1, progress)))
                    .animation(.easeOut(duration: 0.5), value: progress)
            }
        }
        .frame(height: height)
    }
}

/// The ▲n / ▼n / – position-delta chip (README §4.4).
struct DeltaChip: View {
    let delta: Int
    var compact: Bool = false

    private var color: Color {
        if delta > 0 { return Palette.green }
        if delta < 0 { return Palette.red }
        return Palette.textSecondary
    }
    private var symbol: String {
        if delta > 0 { return "▲" }
        if delta < 0 { return "▼" }
        return "–"
    }
    private var text: String {
        delta == 0 ? symbol : "\(symbol) \(abs(delta))"
    }

    var body: some View {
        Text(text)
            .font(AppFont.text(compact ? 11.5 : 12.5, weight: .bold))
            .foregroundStyle(color)
            .padding(.horizontal, compact ? 6 : 8)
            .padding(.vertical, compact ? 2 : 3)
            .background(
                Capsule().fill(color.opacity(0.14))
            )
            .accessibilityLabel(delta == 0 ? "position stable"
                                : delta > 0 ? "monte de \(delta)" : "descend de \(abs(delta))")
    }
}
