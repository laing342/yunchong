import ActivityKit
import Foundation
import SwiftUI

@MainActor
final class PetViewModel: ObservableObject {
    @Published var pet: PetState
    @Published var isIslandActive: Bool = false
    @Published var islandError: String?
    @Published var toastMessage: String?

    private let quotes = [
        "今天也要元气满满哦~",
        "主人摸摸头，最喜欢你啦！",
        "有没有偷偷想我呀？",
        "该喝水休息一下啦~",
        "在灵动岛看世界好有趣！",
        "陪你一起加油鸭！"
    ]

    init() {
        self.pet = PetStore.load()
        self.isIslandActive = !Activity<PetActivityAttributes>.activities.isEmpty
    }

    func refresh() {
        pet = PetStore.load()
        isIslandActive = !Activity<PetActivityAttributes>.activities.isEmpty
    }

    func feed() {
        pet.feed()
        saveAndSync()
    }

    func play() {
        pet.play()
        saveAndSync()
    }

    func tapPet() -> String {
        pet.pet()
        saveAndSync()
        return quotes.randomElement() ?? "💖"
    }

    func toggleSleep() {
        pet.toggleSleep()
        saveAndSync()
    }

    func checkIn() {
        if pet.checkInToday() {
            saveAndSync()
            showToast("签到成功！+40 金币，+25 经验")
        } else {
            showToast("今天已经签过到啦，明天再来吧~")
        }
    }

    func buyItem(_ item: PetItem) {
        if pet.buyItem(item) {
            saveAndSync()
            showToast("已购买 \(item.emoji)\(item.name)")
        } else {
            showToast("金币不足，快去互动或专注赚金币吧！")
        }
    }

    func useItem(_ item: PetItem) {
        if pet.useItem(item) {
            saveAndSync()
            showToast("使用了 \(item.emoji)\(item.name)！")
        }
    }

    func startFocus(minutes: Int) {
        pet.isSleeping = false
        pet.focusEndTime = Date().addingTimeInterval(TimeInterval(minutes * 60))
        pet.addDiary("开启了 \(minutes) 分钟专注陪伴模式！")
        saveAndSync()
        if !isIslandActive {
            startDynamicIsland()
        }
        showToast("专注陪伴已开启，加油！")
    }

    func stopFocus() {
        pet.focusEndTime = nil
        pet.addDiary("提前结束了本次专注。")
        saveAndSync()
    }

    func updateProfile(name: String, species: PetSpecies, theme: RoomTheme) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            pet.name = trimmed
        }
        pet.species = species
        pet.theme = theme
        pet.lastUpdated = Date()
        saveAndSync()
    }

    func setTheme(_ theme: RoomTheme) {
        pet.theme = theme
        saveAndSync()
    }

    func toggleDynamicIsland() {
        if isIslandActive {
            stopDynamicIsland()
        } else {
            startDynamicIsland()
        }
    }

    private func startDynamicIsland() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            islandError = "请在系统设置中开启“实时活动”权限"
            return
        }
        islandError = nil
        let attributes = PetActivityAttributes(petId: "main-pet")
        let content = ActivityContent(state: makeContentState(), staleDate: nil)
        do {
            _ = try Activity.request(attributes: attributes, content: content, pushType: nil)
            isIslandActive = true
        } catch {
            islandError = "灵动岛启动失败：\(error.localizedDescription)"
        }
    }

    private func stopDynamicIsland() {
        Task {
            for activity in Activity<PetActivityAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            isIslandActive = false
        }
    }

    private func saveAndSync() {
        PetStore.save(pet)
        syncDynamicIsland()
    }

    private func syncDynamicIsland() {
        let state = makeContentState()
        Task {
            let content = ActivityContent(state: state, staleDate: nil)
            for activity in Activity<PetActivityAttributes>.activities {
                await activity.update(content)
            }
        }
    }

    private func makeContentState() -> PetActivityAttributes.ContentState {
        PetActivityAttributes.ContentState(
            name: pet.name,
            species: pet.species,
            theme: pet.theme,
            level: pet.level,
            hunger: pet.hunger,
            happiness: pet.happiness,
            energy: pet.energy,
            isSleeping: pet.isSleeping,
            mood: pet.mood,
            statusText: pet.statusText,
            focusEndTime: pet.focusEndTime
        )
    }

    private func showToast(_ msg: String) {
        toastMessage = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { [weak self] in
            if self?.toastMessage == msg {
                self?.toastMessage = nil
            }
        }
    }
}
