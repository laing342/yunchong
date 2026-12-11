import ActivityKit
import Foundation

struct PetActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var name: String
        var species: PetSpecies
        var theme: RoomTheme
        var level: Int
        var hunger: Int
        var happiness: Int
        var energy: Int
        var isSleeping: Bool
        var mood: PetMood
        var statusText: String
        var focusEndTime: Date?
    }

    var petId: String
}
