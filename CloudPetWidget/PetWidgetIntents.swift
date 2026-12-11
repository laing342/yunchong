import ActivityKit
import AppIntents
import Foundation

struct FeedPetIntent: AppIntent {
    static var title: LocalizedStringResource = "喂食宠物"
    static var description = IntentDescription("在桌面小组件直接给宠物喂食")

    func perform() async throws -> some IntentResult {
        var pet = PetStore.load()
        pet.feed()
        PetStore.save(pet, reloadWidgets: true)
        await syncLiveActivity(with: pet)
        return .result()
    }
}

struct PlayPetIntent: AppIntent {
    static var title: LocalizedStringResource = "陪宠物玩"
    static var description = IntentDescription("在桌面小组件直接陪宠物玩耍")

    func perform() async throws -> some IntentResult {
        var pet = PetStore.load()
        pet.play()
        PetStore.save(pet, reloadWidgets: true)
        await syncLiveActivity(with: pet)
        return .result()
    }
}

struct TouchPetIntent: AppIntent {
    static var title: LocalizedStringResource = "摸摸宠物"
    static var description = IntentDescription("在桌面小组件直接摸摸宠物")

    func perform() async throws -> some IntentResult {
        var pet = PetStore.load()
        pet.pet()
        PetStore.save(pet, reloadWidgets: true)
        await syncLiveActivity(with: pet)
        return .result()
    }
}

struct ToggleSleepIntent: AppIntent {
    static var title: LocalizedStringResource = "睡觉或唤醒"
    static var description = IntentDescription("在桌面小组件让宠物睡觉或醒来")

    func perform() async throws -> some IntentResult {
        var pet = PetStore.load()
        pet.toggleSleep()
        PetStore.save(pet, reloadWidgets: true)
        await syncLiveActivity(with: pet)
        return .result()
    }
}

private func syncLiveActivity(with pet: PetState) async {
    let state = PetActivityAttributes.ContentState(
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
    let content = ActivityContent(state: state, staleDate: nil)
    for activity in Activity<PetActivityAttributes>.activities {
        await activity.update(content)
    }
}
