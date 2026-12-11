import SwiftUI
import WidgetKit

@main
struct CloudPetWidgetBundle: WidgetBundle {
    var body: some Widget {
        PetHomeWidget()
        PetLiveActivity()
    }
}
