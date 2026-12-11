import ActivityKit
import SwiftUI
import WidgetKit

struct PetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PetActivityAttributes.self) { context in
            HStack(spacing: 14) {
                CartoonPetView(
                    species: context.state.species,
                    mood: context.state.mood,
                    isSleeping: context.state.isSleeping,
                    size: 62
                )

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("\(context.state.name) Lv.\(context.state.level)")
                            .font(.headline)
                        Spacer()
                        if let end = context.state.focusEndTime, end > Date() {
                            Text(end, style: .timer)
                                .font(.caption.bold().monospacedDigit())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.orange.opacity(0.22), in: Capsule())
                        } else {
                            Text(context.state.mood.label)
                                .font(.caption.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.orange.opacity(0.2), in: Capsule())
                        }
                    }

                    Text(context.state.statusText)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 12) {
                        Text("🍖 \(context.state.hunger)%")
                        Text("💖 \(context.state.happiness)%")
                        Text("⚡ \(context.state.energy)%")
                    }
                    .font(.caption2.monospacedDigit())
                }
            }
            .padding()
            .activityBackgroundTint(context.state.theme.gradientColors.first ?? Color(red: 1.0, green: 0.95, blue: 0.88))
            .activitySystemActionForegroundColor(.orange)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    CartoonPetView(
                        species: context.state.species,
                        mood: context.state.mood,
                        isSleeping: context.state.isSleeping,
                        size: 48
                    )
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 2) {
                        if let end = context.state.focusEndTime, end > Date() {
                            Text(end, style: .timer)
                                .font(.caption.bold().monospacedDigit())
                                .foregroundStyle(.orange)
                        } else {
                            Text("🍖 \(context.state.hunger)%")
                            Text("💖 \(context.state.happiness)%")
                        }
                    }
                    .font(.caption2.monospacedDigit())
                    .padding(.top, 4)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Text("\(context.state.name) Lv.\(context.state.level)：\(context.state.statusText)")
                            .font(.caption)
                            .lineLimit(1)
                        Spacer()
                        Text("⚡ \(context.state.energy)%")
                            .font(.caption2.monospacedDigit())
                    }
                }
            } compactLeading: {
                CartoonPetView(
                    species: context.state.species,
                    mood: context.state.mood,
                    isSleeping: context.state.isSleeping,
                    size: 24,
                    compact: true
                )
            } compactTrailing: {
                if let end = context.state.focusEndTime, end > Date() {
                    Text(end, style: .timer)
                        .font(.caption2.monospacedDigit())
                        .frame(maxWidth: 44)
                } else {
                    Text(context.state.isSleeping ? "💤" : context.state.mood.badgeText)
                        .font(.caption2)
                }
            } minimal: {
                CartoonPetView(
                    species: context.state.species,
                    mood: context.state.mood,
                    isSleeping: context.state.isSleeping,
                    size: 22,
                    compact: true
                )
            }
        }
    }
}
