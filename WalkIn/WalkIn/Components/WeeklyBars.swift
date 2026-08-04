import SwiftUI

/// "Ma semaine" — 7 tappable vertical bars (README §5.6).
struct WeeklyBars: View {
    let days: [DayEntry]          // Monday…Sunday
    let goal: Int
    var onTap: (DayEntry) -> Void = { _ in }

    private let zoneHeight: CGFloat = 82
    private let weekdayInitials = ["L", "M", "M", "J", "V", "S", "D"]

    private var maxSteps: Int {
        max(goal, days.map(\.steps).max() ?? 1, 1)
    }
    private var todayStart: Date { Calendar.current.startOfDay(for: Date()) }

    var body: some View {
        HStack(alignment: .bottom, spacing: 7) {
            ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
                let isToday = day.date == todayStart
                let ratio = CGFloat(day.steps) / CGFloat(maxSteps)
                VStack(spacing: 6) {
                    Text(Fmt.compact(day.steps))
                        .font(AppFont.score(9.5, weight: .bold))
                        .foregroundStyle(isToday ? Palette.electricBlue : Palette.textSecondary)
                        .lineLimit(1).minimumScaleFactor(0.7)
                    Spacer(minLength: 0)
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(isToday ? AnyShapeStyle(Palette.electricBlue) : AnyShapeStyle(Palette.barInactive))
                        .frame(height: max(6, zoneHeight * ratio))
                    Text(weekdayInitials[index % 7])
                        .font(AppFont.text(11, weight: .semibold))
                        .foregroundStyle(Palette.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: zoneHeight + 34)
                .contentShape(Rectangle())
                .onTapGesture { onTap(day) }
            }
        }
    }
}

/// 12-week streak history bars (README §5.11), colored by intensity.
struct StreakHistoryBars: View {
    let intensities: [Double]     // 0…1 per week
    private let zoneHeight: CGFloat = 74

    var body: some View {
        HStack(alignment: .bottom, spacing: 5) {
            ForEach(Array(intensities.enumerated()), id: \.offset) { _, value in
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(color(for: value))
                    .frame(height: max(6, zoneHeight * CGFloat(max(0.08, value))))
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(height: zoneHeight)
    }

    private func color(for value: Double) -> Color {
        if value <= 0 { return Color(hex: 0x1D3A6B) }   // broken week
        if value > 0.85 { return Palette.gold }
        if value > 0.60 { return Palette.flameOrange }
        return Color(hex: 0xA5461F)
    }
}
