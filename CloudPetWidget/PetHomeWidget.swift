import AppIntents
import SwiftUI
import WidgetKit

struct PetEntry: TimelineEntry {
    let date: Date
    let pet: PetState
}

struct PetTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> PetEntry {
        PetEntry(date: Date(), pet: .defaultPet)
    }

    func getSnapshot(in context: Context, completion: @escaping (PetEntry) -> Void) {
        completion(PetEntry(date: Date(), pet: PetStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PetEntry>) -> Void) {
        let now = Date()
        let currentPet = PetStore.load()
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now.addingTimeInterval(1800)
        let entries = [
            PetEntry(date: now, pet: currentPet),
            PetEntry(date: nextRefresh, pet: currentPet.decayed(at: nextRefresh))
        ]
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct PetHomeWidget: Widget {
    let kind: String = "PetHomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PetTimelineProvider()) { entry in
            PetWidgetEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: entry.pet.theme.gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
        }
        .configurationDisplayName("云宠桌面")
        .description("把Q版萌宠放到主屏幕或锁屏，随时喂食、陪玩、摸摸头。")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular])
    }
}

private struct PetWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PetEntry

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumView
        case .systemLarge:
            largeView
        case .accessoryCircular:
            CartoonPetView(
                species: entry.pet.species,
                mood: entry.pet.mood,
                isSleeping: entry.pet.isSleeping,
                size: 46,
                compact: true
            )
        case .accessoryRectangular:
            HStack(spacing: 8) {
                CartoonPetView(
                    species: entry.pet.species,
                    mood: entry.pet.mood,
                    isSleeping: entry.pet.isSleeping,
                    size: 38,
                    compact: true
                )
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(entry.pet.name) Lv.\(entry.pet.level)")
                        .font(.caption.bold())
                    Text("饱食 \(entry.pet.hunger)% · 心情 \(entry.pet.happiness)%")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        default:
            smallView
        }
    }

    private var smallView: some View {
        VStack(spacing: 6) {
            HStack {
                Text("\(entry.pet.name)")
                    .font(.caption.bold())
                Spacer()
                Text("Lv.\(entry.pet.level)")
                    .font(.caption2.bold())
                    .foregroundStyle(.secondary)
            }

            CartoonPetView(
                species: entry.pet.species,
                mood: entry.pet.mood,
                isSleeping: entry.pet.isSleeping,
                size: 76
            )

            HStack(spacing: 8) {
                Button(intent: FeedPetIntent()) {
                    Label("喂食", systemImage: "fish.fill")
                        .font(.caption2.bold())
                        .labelStyle(.iconOnly)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .background(Color.orange.opacity(0.22), in: Capsule())
                }
                .buttonStyle(.plain)

                Button(intent: PlayPetIntent()) {
                    Label("陪玩", systemImage: "heart.fill")
                        .font(.caption2.bold())
                        .labelStyle(.iconOnly)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .background(Color.pink.opacity(0.20), in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .foregroundStyle(.primary)
        }
        .foregroundStyle(entry.pet.theme.isDark ? .white : .primary)
    }

    private var mediumView: some View {
        HStack(spacing: 14) {
            CartoonPetView(
                species: entry.pet.species,
                mood: entry.pet.mood,
                isSleeping: entry.pet.isSleeping,
                size: 102
            )

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(entry.pet.name)
                        .font(.headline)
                    Text("Lv.\(entry.pet.level)")
                        .font(.caption2.bold())
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Color.orange.opacity(0.20), in: Capsule())
                }

                VStack(alignment: .leading, spacing: 4) {
                    miniStat("饱食", value: entry.pet.hunger, color: .orange)
                    miniStat("心情", value: entry.pet.happiness, color: .pink)
                    miniStat("精力", value: entry.pet.energy, color: .mint)
                }

                HStack(spacing: 8) {
                    Button(intent: FeedPetIntent()) {
                        Label("喂食", systemImage: "fish.fill")
                            .font(.caption2.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.orange.opacity(0.22), in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Button(intent: PlayPetIntent()) {
                        Label("陪玩", systemImage: "tennisball.fill")
                            .font(.caption2.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.pink.opacity(0.20), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .foregroundStyle(entry.pet.theme.isDark ? .white : .primary)
    }

    private var largeView: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(entry.pet.name)
                            .font(.title3.bold())
                        Text("Lv.\(entry.pet.level) · \(entry.pet.stageTitle)")
                            .font(.caption2.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.orange.opacity(0.20), in: Capsule())
                    }
                    Text(entry.pet.statusText)
                        .font(.caption)
                        .opacity(0.75)
                }
                Spacer()
                Text("🪙 \(entry.pet.coins)")
                    .font(.caption.bold().monospacedDigit())
            }

            CartoonPetView(
                species: entry.pet.species,
                mood: entry.pet.mood,
                isSleeping: entry.pet.isSleeping,
                size: 132
            )

            VStack(spacing: 5) {
                miniStat("饱食", value: entry.pet.hunger, color: .orange)
                miniStat("心情", value: entry.pet.happiness, color: .pink)
                miniStat("精力", value: entry.pet.energy, color: .mint)
            }

            HStack(spacing: 8) {
                widgetActionButton(intent: FeedPetIntent(), title: "喂食", icon: "fish.fill", color: .orange)
                widgetActionButton(intent: PlayPetIntent(), title: "陪玩", icon: "tennisball.fill", color: .pink)
                widgetActionButton(intent: TouchPetIntent(), title: "摸摸", icon: "hand.wave.fill", color: .teal)
                widgetActionButton(
                    intent: ToggleSleepIntent(),
                    title: entry.pet.isSleeping ? "唤醒" : "睡觉",
                    icon: entry.pet.isSleeping ? "sun.max.fill" : "moon.zzz.fill",
                    color: .indigo
                )
            }
        }
        .foregroundStyle(entry.pet.theme.isDark ? .white : .primary)
    }

    private func widgetActionButton<I: AppIntent>(intent: I, title: String, icon: String, color: Color) -> some View {
        Button(intent: intent) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.caption2.bold())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(color.opacity(0.20), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func miniStat(_ title: String, value: Int, color: Color) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.caption2)
                .opacity(0.75)
            ProgressView(value: Double(value), total: 100)
                .tint(color)
            Text("\(value)%")
                .font(.caption2.monospacedDigit())
                .opacity(0.75)
        }
    }
}
