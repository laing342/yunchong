import SwiftUI

struct CartoonPetView: View {
    let species: PetSpecies
    let mood: PetMood
    let isSleeping: Bool
    var size: CGFloat = 120
    var compact: Bool = false

    private var primaryColor: Color {
        switch species {
        case .cat: return Color(red: 1.0, green: 0.72, blue: 0.44)
        case .dog: return Color(red: 0.94, green: 0.63, blue: 0.36)
        case .rabbit: return Color(red: 1.0, green: 0.96, blue: 0.97)
        case .panda: return Color(red: 0.98, green: 0.98, blue: 0.99)
        }
    }

    private var bellyColor: Color {
        switch species {
        case .panda: return Color(red: 0.22, green: 0.22, blue: 0.25)
        default: return Color(red: 1.0, green: 0.96, blue: 0.90)
        }
    }

    private var cheekColor: Color {
        Color(red: 1.0, green: 0.58, blue: 0.62).opacity(0.65)
    }

    private var outlineColor: Color {
        Color(red: 0.26, green: 0.19, blue: 0.16)
    }

    var body: some View {
        ZStack {
            if !compact {
                tailView
                    .offset(x: size * 0.34, y: size * 0.22)

                Ellipse()
                    .fill(primaryColor)
                    .overlay(Ellipse().stroke(outlineColor, lineWidth: max(1.5, size * 0.025)))
                    .frame(width: size * 0.56, height: size * 0.42)
                    .offset(y: size * 0.26)

                Ellipse()
                    .fill(species == .panda ? bellyColor.opacity(0.85) : bellyColor)
                    .frame(width: size * 0.34, height: size * 0.26)
                    .offset(y: size * 0.28)
            }

            earsView
                .offset(y: compact ? -size * 0.27 : -size * 0.30)

            RoundedRectangle(cornerRadius: size * 0.35, style: .continuous)
                .fill(primaryColor)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.35, style: .continuous)
                        .stroke(outlineColor, lineWidth: max(1.5, size * 0.025))
                )
                .frame(width: size * (compact ? 0.86 : 0.76), height: size * (compact ? 0.74 : 0.64))
                .offset(y: compact ? size * 0.04 : -size * 0.02)

            speciesMarkings

            faceView
                .offset(y: compact ? size * 0.08 : size * 0.02)

            if !compact {
                Text(isSleeping ? "💤" : mood.badgeText)
                    .font(.system(size: size * 0.18))
                    .offset(x: size * 0.38, y: -size * 0.34)
            }
        }
        .frame(width: size, height: size)
    }

    @ViewBuilder
    private var speciesMarkings: some View {
        switch species {
        case .dog:
            Ellipse()
                .fill(bellyColor)
                .frame(width: size * (compact ? 0.62 : 0.54), height: size * (compact ? 0.36 : 0.30))
                .offset(y: compact ? size * 0.16 : size * 0.09)
        case .cat:
            if !compact {
                HStack(spacing: size * 0.04) {
                    Capsule().fill(outlineColor.opacity(0.35)).frame(width: size * 0.03, height: size * 0.09)
                    Capsule().fill(outlineColor.opacity(0.35)).frame(width: size * 0.03, height: size * 0.12)
                    Capsule().fill(outlineColor.opacity(0.35)).frame(width: size * 0.03, height: size * 0.09)
                }
                .offset(y: -size * 0.22)
            }
        case .panda:
            HStack(spacing: size * (compact ? 0.14 : 0.12)) {
                Ellipse()
                    .fill(bellyColor)
                    .frame(width: size * (compact ? 0.20 : 0.18), height: size * (compact ? 0.16 : 0.14))
                    .rotationEffect(.degrees(-18))
                Ellipse()
                    .fill(bellyColor)
                    .frame(width: size * (compact ? 0.20 : 0.18), height: size * (compact ? 0.16 : 0.14))
                    .rotationEffect(.degrees(18))
            }
            .offset(y: compact ? size * 0.05 : -size * 0.02)
        case .rabbit:
            EmptyView()
        }
    }

    @ViewBuilder
    private var earsView: some View {
        switch species {
        case .rabbit:
            HStack(spacing: size * (compact ? 0.22 : 0.20)) {
                rabbitEar.rotationEffect(.degrees(-10))
                rabbitEar.rotationEffect(.degrees(10))
            }
            .offset(y: -size * 0.06)
        case .panda:
            HStack(spacing: size * (compact ? 0.34 : 0.30)) {
                Circle()
                    .fill(bellyColor)
                    .frame(width: size * 0.24, height: size * 0.24)
                Circle()
                    .fill(bellyColor)
                    .frame(width: size * 0.24, height: size * 0.24)
            }
            .offset(y: size * 0.04)
        case .cat, .dog:
            HStack(spacing: size * (compact ? 0.24 : 0.22)) {
                pointedEar.rotationEffect(.degrees(species == .cat ? -14 : -18))
                pointedEar.rotationEffect(.degrees(species == .cat ? 14 : 18))
            }
        }
    }

    private var pointedEar: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.08, style: .continuous)
                .fill(primaryColor)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.08, style: .continuous)
                        .stroke(outlineColor, lineWidth: max(1.5, size * 0.025))
                )
                .frame(width: size * 0.22, height: size * (species == .cat ? 0.24 : 0.20))

            RoundedRectangle(cornerRadius: size * 0.05, style: .continuous)
                .fill(species == .cat ? Color(red: 1.0, green: 0.72, blue: 0.76) : outlineColor.opacity(0.25))
                .frame(width: size * 0.11, height: size * 0.12)
                .offset(y: size * 0.02)
        }
    }

    private var rabbitEar: some View {
        ZStack {
            Capsule()
                .fill(primaryColor)
                .overlay(Capsule().stroke(outlineColor, lineWidth: max(1.5, size * 0.025)))
                .frame(width: size * 0.18, height: size * (compact ? 0.34 : 0.38))

            Capsule()
                .fill(Color(red: 1.0, green: 0.74, blue: 0.78))
                .frame(width: size * 0.09, height: size * (compact ? 0.20 : 0.22))
        }
    }

    @ViewBuilder
    private var tailView: some View {
        switch species {
        case .rabbit, .panda:
            Circle()
                .fill(species == .panda ? bellyColor : primaryColor)
                .overlay(Circle().stroke(outlineColor, lineWidth: max(1.5, size * 0.022)))
                .frame(width: size * 0.14, height: size * 0.14)
        case .cat, .dog:
            Capsule()
                .fill(primaryColor)
                .overlay(Capsule().stroke(outlineColor, lineWidth: max(1.5, size * 0.022)))
                .frame(width: size * 0.22, height: size * 0.09)
                .rotationEffect(.degrees(species == .dog ? -35 : -20))
        }
    }

    private var faceView: some View {
        VStack(spacing: size * 0.03) {
            if species == .dog && !compact {
                HStack(spacing: size * 0.22) {
                    Circle().fill(bellyColor).frame(width: size * 0.06, height: size * 0.06)
                    Circle().fill(bellyColor).frame(width: size * 0.06, height: size * 0.06)
                }
            }

            HStack(spacing: size * (compact ? 0.20 : 0.18)) {
                eyeView
                eyeView
            }

            HStack(spacing: size * 0.08) {
                Circle()
                    .fill(cheekColor)
                    .frame(width: size * 0.10, height: size * 0.07)

                mouthView

                Circle()
                    .fill(cheekColor)
                    .frame(width: size * 0.10, height: size * 0.07)
            }
        }
    }

    @ViewBuilder
    private var eyeView: some View {
        let eyeColor: Color = (species == .panda) ? .white : outlineColor
        if isSleeping || mood == .sleepy {
            Capsule()
                .fill(eyeColor)
                .frame(width: size * 0.10, height: max(2, size * 0.025))
        } else {
            ZStack {
                Circle()
                    .fill(species == .panda ? Color(red: 0.12, green: 0.12, blue: 0.14) : outlineColor)
                    .frame(width: size * (compact ? 0.11 : 0.09), height: size * (compact ? 0.11 : 0.09))
                Circle()
                    .fill(.white)
                    .frame(width: size * 0.035, height: size * 0.035)
                    .offset(x: -size * 0.015, y: -size * 0.015)
            }
        }
    }

    @ViewBuilder
    private var mouthView: some View {
        if mood == .hungry && !isSleeping {
            Circle()
                .fill(Color(red: 0.92, green: 0.45, blue: 0.48))
                .overlay(Circle().stroke(outlineColor, lineWidth: max(1, size * 0.015)))
                .frame(width: size * 0.07, height: size * 0.07)
        } else {
            Text(species == .cat || species == .rabbit ? "ω" : "◡")
                .font(.system(size: size * 0.11, weight: .bold, design: .rounded))
                .foregroundStyle(outlineColor)
        }
    }
}
