import Foundation
import SwiftUI
import WidgetKit

enum PetSpecies: String, Codable, CaseIterable, Identifiable {
    case cat
    case dog
    case rabbit
    case panda

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cat: return "小橘猫"
        case .dog: return "小柴犬"
        case .rabbit: return "垂耳兔"
        case .panda: return "团子熊"
        }
    }

    var iconEmoji: String {
        switch self {
        case .cat: return "🐱"
        case .dog: return "🐶"
        case .rabbit: return "🐰"
        case .panda: return "🐼"
        }
    }
}

enum RoomTheme: String, Codable, CaseIterable, Identifiable {
    case cream
    case sakura
    case mint
    case night

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cream: return "奶油暖阳"
        case .sakura: return "樱花甜梦"
        case .mint: return "森林薄荷"
        case .night: return "星空夜色"
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .cream:
            return [Color(red: 1.0, green: 0.96, blue: 0.90), Color(red: 0.99, green: 0.90, blue: 0.82)]
        case .sakura:
            return [Color(red: 1.0, green: 0.93, blue: 0.95), Color(red: 0.99, green: 0.84, blue: 0.89)]
        case .mint:
            return [Color(red: 0.91, green: 0.98, blue: 0.94), Color(red: 0.82, green: 0.95, blue: 0.88)]
        case .night:
            return [Color(red: 0.16, green: 0.19, blue: 0.30), Color(red: 0.24, green: 0.22, blue: 0.38)]
        }
    }

    var isDark: Bool { self == .night }
}

enum PetMood: String, Codable {
    case happy
    case hungry
    case sleepy
    case playful

    var label: String {
        switch self {
        case .happy: return "开心"
        case .hungry: return "饿了"
        case .sleepy: return "困了"
        case .playful: return "想玩"
        }
    }

    var badgeText: String {
        switch self {
        case .happy: return "♥"
        case .hungry: return "🍖"
        case .sleepy: return "💤"
        case .playful: return "✨"
        }
    }
}

struct PetItem: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let emoji: String
    let price: Int
    let hungerGain: Int
    let happinessGain: Int
    let energyGain: Int
    let description: String

    static let catalog: [PetItem] = [
        PetItem(id: "snack", name: "小饼干", emoji: "🍪", price: 15, hungerGain: 20, happinessGain: 8, energyGain: 0, description: "松脆香甜，补充少量饱食度"),
        PetItem(id: "feast", name: "豪华便当", emoji: "🍱", price: 35, hungerGain: 45, happinessGain: 20, energyGain: 5, description: "营养均衡的大餐，心情也变好"),
        PetItem(id: "toy", name: "毛线球", emoji: "🧶", price: 25, hungerGain: -5, happinessGain: 30, energyGain: -8, description: "超解压的玩具，快乐值飙升"),
        PetItem(id: "candy", name: "元气糖果", emoji: "🍬", price: 30, hungerGain: 5, happinessGain: 15, energyGain: 35, description: "快速恢复精力，元气满满")
    ]
}

struct PetDiaryEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    let text: String

    init(id: UUID = UUID(), date: Date = Date(), text: String) {
        self.id = id
        self.date = date
        self.text = text
    }
}

struct PetState: Codable, Equatable {
    var name: String
    var species: PetSpecies
    var theme: RoomTheme
    var hunger: Int
    var happiness: Int
    var energy: Int
    var isSleeping: Bool
    var level: Int
    var exp: Int
    var coins: Int
    var inventory: [String: Int]
    var diary: [PetDiaryEntry]
    var lastCheckInDay: String?
    var focusEndTime: Date?
    var lastUpdated: Date

    static let defaultPet = PetState(
        name: "团子",
        species: .cat,
        theme: .cream,
        hunger: 80,
        happiness: 85,
        energy: 90,
        isSleeping: false,
        level: 1,
        exp: 0,
        coins: 60,
        inventory: ["snack": 2],
        diary: [PetDiaryEntry(text: "来到了你的手机小窝，请多多关照~")],
        lastCheckInDay: nil,
        focusEndTime: nil,
        lastUpdated: Date()
    )

    var expToNextLevel: Int { level * 100 }

    var stageTitle: String {
        switch level {
        case 1...2: return "幼崽期"
        case 3...5: return "元气期"
        case 6...9: return "调皮期"
        default: return "守护星"
        }
    }

    var isFocusing: Bool {
        if let end = focusEndTime {
            return end > Date()
        }
        return false
    }

    var mood: PetMood {
        if isSleeping || energy < 25 { return .sleepy }
        if hunger < 35 { return .hungry }
        if happiness < 45 { return .playful }
        return .happy
    }

    var statusText: String {
        if isFocusing { return "\(name)正在安静陪你专注中..." }
        if isSleeping { return "\(name)正在呼呼大睡..." }
        switch mood {
        case .happy: return "\(name)心情超好，蹭了蹭你"
        case .hungry: return "\(name)肚子咕咕叫啦"
        case .sleepy: return "\(name)打了个大哈欠"
        case .playful: return "\(name)想和你一起玩！"
        }
    }

    func decayed(at now: Date = Date()) -> PetState {
        let hours = max(0, now.timeIntervalSince(lastUpdated) / 3600.0)
        var copy = self
        if let end = copy.focusEndTime, end <= now {
            copy.focusEndTime = nil
            copy.gainProgress(expGain: 30, coinGain: 25)
            copy.addDiary("一起完成了专注时光，获得 25 金币和 30 经验！")
        }
        guard hours >= 0.05 else { return copy }

        let hungerDrop = Int(hours * 6.0)
        let happinessDrop = Int(hours * 5.0)
        let energyDelta = isSleeping ? Int(hours * 15.0) : -Int(hours * 4.0)

        copy.hunger = max(0, min(100, hunger - hungerDrop))
        copy.happiness = max(0, min(100, happiness - happinessDrop))
        copy.energy = max(0, min(100, energy + energyDelta))
        if copy.isSleeping && copy.energy >= 100 {
            copy.isSleeping = false
        }
        copy.lastUpdated = now
        return copy
    }

    mutating func feed() {
        isSleeping = false
        hunger = min(100, hunger + 25)
        happiness = min(100, happiness + 10)
        gainProgress(expGain: 12, coinGain: 3)
        addDiary("吃了一顿香喷喷的加餐，饱食度满满！")
        lastUpdated = Date()
    }

    mutating func play() {
        isSleeping = false
        guard energy >= 10 else {
            addDiary("太累了玩不动啦，想先休息一下~")
            return
        }
        happiness = min(100, happiness + 22)
        energy = max(0, energy - 15)
        hunger = max(0, hunger - 8)
        gainProgress(expGain: 15, coinGain: 8)
        addDiary("和你开心地玩耍了一会儿！")
        lastUpdated = Date()
    }

    mutating func pet() {
        isSleeping = false
        happiness = min(100, happiness + 12)
        gainProgress(expGain: 8, coinGain: 2)
        lastUpdated = Date()
    }

    mutating func toggleSleep() {
        isSleeping.toggle()
        if isSleeping {
            energy = min(100, energy + 10)
            addDiary("钻进被窝准备睡觉啦。")
        } else {
            addDiary("伸了个懒腰醒过来啦！")
        }
        lastUpdated = Date()
    }

    mutating func useItem(_ item: PetItem) -> Bool {
        let count = inventory[item.id, default: 0]
        guard count > 0 else { return false }
        inventory[item.id] = count - 1
        isSleeping = false
        hunger = max(0, min(100, hunger + item.hungerGain))
        happiness = max(0, min(100, happiness + item.happinessGain))
        energy = max(0, min(100, energy + item.energyGain))
        gainProgress(expGain: 20, coinGain: 0)
        addDiary("使用了\(item.emoji)\(item.name)，超级满足！")
        lastUpdated = Date()
        return true
    }

    mutating func buyItem(_ item: PetItem) -> Bool {
        guard coins >= item.price else { return false }
        coins -= item.price
        inventory[item.id, default: 0] += 1
        lastUpdated = Date()
        return true
    }

    mutating func checkInToday() -> Bool {
        let today = Self.dayFormatter.string(from: Date())
        guard lastCheckInDay != today else { return false }
        lastCheckInDay = today
        gainProgress(expGain: 25, coinGain: 40)
        addDiary("完成今日打卡，领到了 40 金币零花钱！")
        lastUpdated = Date()
        return true
    }

    mutating func gainProgress(expGain: Int, coinGain: Int) {
        coins += coinGain
        exp += expGain
        while exp >= expToNextLevel {
            exp -= expToNextLevel
            level += 1
            addDiary("升级到 Lv.\(level)（\(stageTitle)）啦！")
        }
    }

    mutating func addDiary(_ text: String) {
        diary.insert(PetDiaryEntry(text: text), at: 0)
        if diary.count > 20 {
            diary = Array(diary.prefix(20))
        }
    }

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
}

enum PetStore {
    static let appGroupID = "group.com.cloudpet.app"
    private static let storageKey = "cloudpet_state_v2"

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? .standard
    }

    static func load() -> PetState {
        guard let data = defaults.data(forKey: storageKey),
              let state = try? JSONDecoder().decode(PetState.self, from: data) else {
            return .defaultPet
        }
        return state.decayed()
    }

    static func save(_ state: PetState, reloadWidgets: Bool = true) {
        if let data = try? JSONEncoder().encode(state) {
            defaults.set(data, forKey: storageKey)
        }
        if reloadWidgets {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}
