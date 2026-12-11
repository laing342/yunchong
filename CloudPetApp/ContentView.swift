import SwiftUI

struct ContentView: View {
    @StateObject private var vm = PetViewModel()
    @Environment(\.scenePhase) private var scenePhase
    @State private var showSettings = false
    @State private var bounce = false
    @State private var bubbleText: String?

    var body: some View {
        TabView {
            homeTab
                .tabItem {
                    Label("小窝", systemImage: "house.fill")
                }

            shopTab
                .tabItem {
                    Label("商店", systemImage: "bag.fill")
                }

            focusDiaryTab
                .tabItem {
                    Label("陪伴", systemImage: "timer")
                }
        }
        .tint(.orange)
        .overlay(alignment: .top) {
            if let toast = vm.toastMessage {
                Text(toast)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
                    .shadow(radius: 4)
                    .padding(.top, 56)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: vm.toastMessage)
        .sheet(isPresented: $showSettings) {
            PetSettingsSheet(
                currentName: vm.pet.name,
                currentSpecies: vm.pet.species,
                currentTheme: vm.pet.theme
            ) { newName, newSpecies, newTheme in
                vm.updateProfile(name: newName, species: newSpecies, theme: newTheme)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                vm.refresh()
            }
        }
    }

    private var homeTab: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: vm.pet.theme.gradientColors,
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        headerCard
                        petStage
                        statsCard
                        actionBar
                        islandButton
                    }
                    .padding()
                }
            }
            .navigationTitle("云宠")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HStack(spacing: 4) {
                        Text("🪙 \(vm.pet.coins)")
                            .font(.subheadline.bold().monospacedDigit())
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.ultraThinMaterial, in: Capsule())
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                    }
                }
            }
        }
    }

    private var headerCard: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(vm.pet.name)
                            .font(.title3.bold())
                        Text("Lv.\(vm.pet.level) \(vm.pet.stageTitle)")
                            .font(.caption2.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.orange.opacity(0.18), in: Capsule())
                    }
                    Text(vm.pet.statusText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(vm.pet.mood.label)
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.ultraThinMaterial, in: Capsule())
            }

            ProgressView(value: Double(vm.pet.exp), total: Double(vm.pet.expToNextLevel))
                .tint(.amberOrOrange)
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var petStage: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)

            VStack(spacing: 10) {
                ZStack {
                    CartoonPetView(
                        species: vm.pet.species,
                        mood: vm.pet.mood,
                        isSleeping: vm.pet.isSleeping,
                        size: 160
                    )
                    .scaleEffect(bounce ? 1.08 : 1.0)
                    .offset(y: bounce ? -6 : 0)

                    if let bubbleText {
                        Text(bubbleText)
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.white, in: Capsule())
                            .foregroundStyle(.black)
                            .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                            .offset(y: -92)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .onTapGesture {
                    let quote = vm.tapPet()
                    triggerBounce(quote: quote)
                }

                Text("轻点\(vm.pet.name)可以摸摸它、听它说话")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 24)
        }
        .frame(minHeight: 240)
    }

    private var statsCard: some View {
        VStack(spacing: 10) {
            StatRow(title: "饱食度", value: vm.pet.hunger, icon: "fork.knife", color: .orange)
            StatRow(title: "心情值", value: vm.pet.happiness, icon: "heart.fill", color: .pink)
            StatRow(title: "精力值", value: vm.pet.energy, icon: "bolt.fill", color: .mint)
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var actionBar: some View {
        HStack(spacing: 12) {
            ActionButton(title: "喂食", icon: "fish.fill", color: .orange) {
                vm.feed()
                triggerBounce(quote: "真香！饱饱的~")
            }
            ActionButton(title: "陪玩", icon: "tennisball.fill", color: .pink) {
                vm.play()
                triggerBounce(quote: "好耶，最喜欢玩了！")
            }
            ActionButton(
                title: vm.pet.isSleeping ? "唤醒" : "睡觉",
                icon: vm.pet.isSleeping ? "sun.max.fill" : "moon.zzz.fill",
                color: .indigo
            ) {
                vm.toggleSleep()
            }
        }
    }

    private var islandButton: some View {
        VStack(spacing: 6) {
            Button {
                vm.toggleDynamicIsland()
            } label: {
                HStack {
                    Image(systemName: vm.isIslandActive ? "sparkles.tv.fill" : "sparkles.tv")
                    Text(vm.isIslandActive ? "宠物正在灵动岛休息（点击收回）" : "放进灵动岛 / 锁屏桌面")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(vm.isIslandActive ? Color.black.opacity(0.85) : Color.orange, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .foregroundStyle(.white)
            }

            if let error = vm.islandError {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private var shopTab: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("每日打卡领零花钱")
                                .font(.headline)
                            Text("每天可领取 40 金币 + 25 经验")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("签到") {
                            vm.checkIn()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.orange)
                    }
                    .padding(.vertical, 4)
                }

                Section("我的背包（点击使用）") {
                    let ownedItems = PetItem.catalog.filter { vm.pet.inventory[$0.id, default: 0] > 0 }
                    if ownedItems.isEmpty {
                        Text("背包空空的，去下面买点零食或玩具吧~")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(ownedItems) { item in
                            HStack {
                                Text("\(item.emoji) \(item.name)")
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                Text("x\(vm.pet.inventory[item.id, default: 0])")
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(.secondary)
                                Button("使用") {
                                    vm.useItem(item)
                                }
                                .buttonStyle(.bordered)
                                .tint(.orange)
                            }
                        }
                    }
                }

                Section("萌宠商店（当前：🪙 \(vm.pet.coins)）") {
                    ForEach(PetItem.catalog) { item in
                        HStack {
                            Text(item.emoji)
                                .font(.title2)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name)
                                    .font(.subheadline.weight(.semibold))
                                Text(item.description)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("🪙 \(item.price)") {
                                vm.buyItem(item)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.orange)
                        }
                    }
                }

                Section("小窝主题换肤") {
                    ForEach(RoomTheme.allCases) { theme in
                        HStack {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(LinearGradient(colors: theme.gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 28, height: 28)
                            Text(theme.displayName)
                            Spacer()
                            if vm.pet.theme == theme {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.orange)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            vm.setTheme(theme)
                        }
                    }
                }
            }
            .navigationTitle("商店与装扮")
        }
    }

    private var focusDiaryTab: some View {
        NavigationStack {
            List {
                Section("专注陪伴（同步灵动岛倒计时）") {
                    if let end = vm.pet.focusEndTime, end > Date() {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("\(vm.pet.name)正在安静陪你专注")
                                    .font(.headline)
                                Spacer()
                                Text(end, style: .timer)
                                    .font(.title3.bold().monospacedDigit())
                                    .foregroundStyle(.orange)
                            }
                            Button("提前结束", role: .destructive) {
                                vm.stopFocus()
                            }
                            .buttonStyle(.bordered)
                        }
                        .padding(.vertical, 4)
                    } else {
                        Text("选择专注时长，完成后奖励 25 金币和 30 经验：")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 10) {
                            ForEach([15, 25, 45], id: \.self) { mins in
                                Button("\(mins) 分钟") {
                                    vm.startFocus(minutes: mins)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.orange)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("宠物成长日记") {
                    ForEach(vm.pet.diary) { entry in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.text)
                                .font(.subheadline)
                            Text(entry.date, style: .relative)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
            .navigationTitle("陪伴与日记")
        }
    }

    private func triggerBounce(quote: String) {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.5)) {
            bounce = true
            bubbleText = quote
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeOut(duration: 0.25)) {
                bounce = false
                if bubbleText == quote {
                    bubbleText = nil
                }
            }
        }
    }
}

private extension Color {
    static let amberOrOrange = Color.orange
}

private struct StatRow: View {
    let title: String
    let value: Int
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 20)
            Text(title)
                .font(.subheadline)
                .frame(width: 52, alignment: .leading)
            ProgressView(value: Double(value), total: 100)
                .tint(color)
            Text("\(value)%")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 38, alignment: .trailing)
        }
    }
}

private struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(color.opacity(0.16), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .foregroundStyle(color)
        }
    }
}

private struct PetSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var species: PetSpecies
    @State private var theme: RoomTheme
    let onSave: (String, PetSpecies, RoomTheme) -> Void

    init(
        currentName: String,
        currentSpecies: PetSpecies,
        currentTheme: RoomTheme,
        onSave: @escaping (String, PetSpecies, RoomTheme) -> Void
    ) {
        _name = State(initialValue: currentName)
        _species = State(initialValue: currentSpecies)
        _theme = State(initialValue: currentTheme)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("宠物信息") {
                    TextField("宠物名字", text: $name)
                    Picker("宠物品种", selection: $species) {
                        ForEach(PetSpecies.allCases) { item in
                            Text("\(item.iconEmoji) \(item.displayName)").tag(item)
                        }
                    }
                }
                Section("小窝主题") {
                    Picker("背景风格", selection: $theme) {
                        ForEach(RoomTheme.allCases) { item in
                            Text(item.displayName).tag(item)
                        }
                    }
                }
            }
            .navigationTitle("宠物设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        onSave(name, species, theme)
                        dismiss()
                    }
                }
            }
        }
    }
}
