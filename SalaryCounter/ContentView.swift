import SwiftUI
import WidgetKit
import StoreKit

struct ContentView: View {
    @AppStorage("showWelcome") var showWelcome: Bool = true

    var body: some View {
        if showWelcome {
            WelcomeView(showWelcome: $showWelcome)
        } else {
            MainTabView()
                .onAppear {
                    WidgetCenter.shared.reloadAllTimelines()
                }
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @StateObject private var earningModel = EarningModel()
    @StateObject var storeManager = StoreManager()

    var body: some View {
        TabView {
            MyWidgetTab(earningModel: earningModel, storeManager: storeManager)
                .tabItem {
                    Label("My Widget", systemImage: "square.grid.2x2")
                }

            GalleryTab(earningModel: earningModel, storeManager: storeManager)
                .tabItem {
                    Label("Gallery", systemImage: "square.stack.3d.up")
                }

            SettingsTab(earningModel: earningModel, storeManager: storeManager)
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }
}
// MARK: - My Widget Tab
struct MyWidgetTab: View {
    @ObservedObject var earningModel: EarningModel
    @ObservedObject var storeManager: StoreManager
    @State private var selectedWidgetViewList: [String] = []
    @State private var showCustomWidgetView: Bool = false
    @State private var currentWidgetViewName: String = ""
    @State private var widgetColors: [String: [Color]] = [:]
    @State private var selectedColor: Color = .black

    @AppStorage("hasPremiumAccess", store: UserDefaults(suiteName: "group.salarycounter")) var hasPremiumAccess: Bool = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let adaptiveColumn = [GridItem(.adaptive(minimum: 150))]

    

    var body: some View {
        NavigationStack {
            ScrollView {
                widgetListView
            }
            .navigationTitle("My Widget")
            .sheet(isPresented: $showCustomWidgetView) { customWidgetView }
            .onReceive(timer) { _ in earningModel.updateEarnings() }
            .onAppear {
                initializeOnAppear()
            }
        }
    }
    
    
    // MARK: - Views
    private var widgetListView: some View {
        Group {
            if selectedWidgetViewList.count == 1 {
                addButtonView
            } else {
                LazyVGrid(columns: adaptiveColumn, spacing: 36) {
                    ForEach(selectedWidgetViewList.dropFirst(), id: \.self) { widgetViewName in
                        widgetView(for: widgetViewName)
                    }
                }
            }
        }
    }
    
    private var addButtonView: some View {
        NavigationLink(destination: GalleryView(
            storeManager: storeManager,
            earningModel: earningModel,
            selectedWidgetViewList: $selectedWidgetViewList,
            startTime: $earningModel.startTime,
            endTime: $earningModel.endTime
        )) {
            HStack {
                ZStack {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(Color("Secondary"))
                        .font(.largeTitle)
                    RoundedRectangle(cornerRadius: 25.0)
                        .stroke(style: StrokeStyle(lineWidth: 2, dash: [5]))
                        .frame(width: 158, height: 158)
                        .foregroundColor(Color("Secondary"))
                }
                .padding()
                Spacer()
            }
        }
    }
    
    private func widgetView(for widgetViewName: String) -> some View {
        VStack {
            SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(
                date: Date(),
                isPremium: hasPremiumAccess,
                isOff: earningModel.isOff,
                startTime: earningModel.startTime,
                endTime: earningModel.endTime,
                currentEarned: earningModel.currentEarned,
                progress: earningModel.progress,
                showCongratulations: earningModel.showCongratulations,
                widgetFace: WidgetFace(id: widgetViewName)))
            .frame(width: 158, height: 158)
            .background(LinearGradient(colors: widgetColors[widgetViewName] ?? [.black], startPoint: .topLeading, endPoint: .bottomTrailing))
            .cornerRadius(21)
            .contextMenu { removeWidgetMenu(widgetViewName: widgetViewName) }
            .onTapGesture { selectWidget(widgetViewName: widgetViewName) }
            .onAppear { widgetColors[widgetViewName] = getWidgetBackgroundinUserDefaults(widgetName: widgetViewName) }

            Text(NSLocalizedString(widgetViewName, comment: ""))
        }
    }
    
    private func removeWidgetMenu(widgetViewName: String) -> some View {
        Button {
            removeWidgetFromSelected(currentWidgetViewName: widgetViewName)
            updateSelectedWidgetListInUserDefaults()
        } label: {
            Label("Remove Widget", systemImage: "trash")
        }
    }
    
    private var customWidgetView: some View {
        CustomWidgetView(
            widgetName: $currentWidgetViewName,
            selectedColor: $selectedColor
        )
        .onDisappear {
            getCurrentWidgetBackground(currentWidgetName: currentWidgetViewName)
        }
    }


    // MARK: - Functions
    private func initializeOnAppear() {
        getSelectedWidgetListInUserDefaults(selectedWidgetViewList: selectedWidgetViewList)
        getCurrentWidgetBackground(currentWidgetName: currentWidgetViewName)
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func selectWidget(widgetViewName: String) {
        currentWidgetViewName = widgetViewName
        showCustomWidgetView = true
        updateSelectedColor(currentWidgetName: widgetViewName)
    }

    private func removeWidgetFromSelected(currentWidgetViewName: String) {
        var tempList = selectedWidgetViewList
        tempList.removeAll(where: { $0 == currentWidgetViewName })
        selectedWidgetViewList = tempList
    }

    private func updateSelectedWidgetListInUserDefaults() {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        defaults?.set(selectedWidgetViewList, forKey: "selectedWidgetViewList")
    }

    private func getSelectedWidgetListInUserDefaults(selectedWidgetViewList: [String]) {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        self.selectedWidgetViewList = defaults?.object(forKey: "selectedWidgetViewList") as? [String] ?? [""]
    }

    private func getWidgetBackgroundinUserDefaults(widgetName: String) -> [Color] {
        if let colorData = UserDefaults(suiteName: "group.salarycounter")?.object(forKey: "backgroundColor_\(widgetName)") as? [CGFloat], colorData.count >= 3 {
            return [Color(UIColor(red: colorData[0], green: colorData[1], blue: colorData[2], alpha: 1))]
        } else {
            let defaultColors = WidgetBackground.defaultColorsForWidgetFace(widgetName)
            return defaultColors
        }
    }

    private func getCurrentWidgetBackground(currentWidgetName: String) {
        widgetColors[currentWidgetName] = [selectedColor, selectedColor]
    }

    private func updateSelectedColor(currentWidgetName: String) {
        selectedColor = widgetColors[currentWidgetName]?.first ?? .orange
    }
}

// MARK: - Gallery Tab
struct GalleryTab: View {
    @ObservedObject var earningModel: EarningModel
    @ObservedObject var storeManager: StoreManager
    @State private var selectedWidgetViewList: [String] = []

    var body: some View {
        NavigationStack {
            GalleryView(
                storeManager: storeManager,
                earningModel: earningModel,
                selectedWidgetViewList: $selectedWidgetViewList,
                startTime: $earningModel.startTime,
                endTime: $earningModel.endTime
            )
        }
    }
}

// MARK: - Settings Tab
struct SettingsTab: View {
    @ObservedObject var earningModel: EarningModel
    @ObservedObject var storeManager: StoreManager
    @State private var showGuideinSetting: Bool = false
    @State private var showEditSettings: Bool = false
    @AppStorage("hasPremiumAccess", store: UserDefaults(suiteName: "group.salarycounter")) var hasPremiumAccess: Bool = false

    var body: some View {
        NavigationStack {
            List {
                // Edit/Configure Section
                Section {
                    Button {
                        showEditSettings = true
                    } label: {
                        HStack {
                            ZStack {
                                Image(systemName: "slider.horizontal.3")
                                    .resizable()
                                    .foregroundStyle(.blue)
                            }
                            .frame(width: 26, height: 26)

                            Text("Edit Workday")
                                .foregroundColor(Color("Primary"))
                        }
                    }
                }

                // Premium + Promo Code
                Section {
                    if hasPremiumAccess {
                        Row(icon: "dollarsign.circle.fill", iconColor: .orange, title: "MotivCount+", trailing: "Active")
                    } else {
                        NavigationLink {
                            PaywallView(storeManager: storeManager, showStorePayWall: .constant(false), isInSettings: true)
                        } label: {
                            Row(icon: "dollarsign.circle.fill", iconColor: .orange, title: "MotivCount+")
                        }
                    }

                    NavigationLink {
                        PromoCodeView()
                    } label: {
                        Row(icon: "app.gift.fill", iconColor: .red, title: "Promo Code")
                    }
                }

                // Helps
                Section(header: Text("Helps")) {
                    NavigationLink {
                        GuideView(showGuideinSetting: $showGuideinSetting)
                            .onAppear {
                                showGuideinSetting = true
                            }
                    } label: {
                        Row(icon: "plus.square.fill", iconColor: .blue, title: "Home Screen Widget")
                    }

                    NavigationLink {
                        Guide2View(showGuideinSetting: $showGuideinSetting)
                            .onAppear {
                                showGuideinSetting = true
                            }
                    } label: {
                        Row(icon: "platter.2.filled.ipad.landscape", iconColor: .green, title: "StandBy Widget")
                    }
                }

                // Rate Us
                Section {
                    Link(destination: writeReview(), label: {
                        Row(icon: "hand.thumbsup.circle.fill", iconColor: .pink, title: "Rate Us")
                    })
                }

                // Legal
                Section {
                    Link(destination: URL(string: "https://sites.google.com/view/motivcountprivacypolicy/home")!, label: {
                        Row(icon: "hand.raised.square.fill", iconColor: .blue, title: "Privacy Policy")
                    })

                    Link(destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!, label: {
                        Row(icon: "doc.circle.fill", iconColor: .green, title: "Terms & Conditions")
                    })
                }

                // Contact & Social
                Section {
                    HStack {
                        ZStack {
                            Image(systemName: "envelope.circle.fill")
                                .resizable()
                                .foregroundStyle(.purple)
                        }
                        .frame(width: 26, height: 26)

                        Text("Support")
                            .foregroundColor(Color("Primary"))
                        Spacer()
                        Text("motivcount.app@gmail.com")
                    }

                    Link(destination: URL(string: "https://x.com/JeongtaeBae")!, label: {
                        Row(icon: "", iconColor: Color("Primary"), title: "Follow me on X", trailing: "@JeongTaeBae", customIcon: "icons-twitterx")
                    })

                    Link(destination: URL(string: "https://www.instagram.com/jeongpei/")!, label: {
                        Row(icon: "", iconColor: .pink, title: "Instagram", trailing: "@JeongPei", customIcon: "icons8-instagram")
                    })
                }

                // App Version
                VStack {
                    Image("appiconimage")
                        .resizable()
                        .frame(width: 48, height: 48)
                        .cornerRadius(14)
                    Text("version \(getAppVersion())")
                        .foregroundColor(Color("Secondary"))
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .listRowBackground(Color.clear)
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Settings")
            .sheet(isPresented: $showEditSettings) {
                EditView(
                    wage: $earningModel.wage,
                    selectedSalaryType: $earningModel.selectedSalaryType,
                    selectedWorkdays: $earningModel.selectedWorkdays,
                    startTime: $earningModel.startTime,
                    endTime: $earningModel.endTime,
                    earningModel: earningModel
                )
            }
        }
    }

    private func writeReview() -> URL {
        let appID = "6670250582"
        let url = "https://apps.apple.com/app/id\(appID)?action=write-review"
        guard let writeReviewURL = URL(string: url) else {
            fatalError("Expected a valid URL")
        }
        return writeReviewURL
    }

    private func getAppVersion() -> String {
        if let text = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            return text
        }
        return ""
    }
}

// MARK: - Row
struct Row: View {
    var icon: String
    var iconColor: Color
    var title: String

    var trailing: String?
    var customIcon: String?

    var body: some View {
        HStack() {
            ZStack {
                Image(systemName: icon)
                    .resizable()
                    .foregroundStyle(iconColor)
                Image(customIcon ?? "")
                    .resizable()
                    .foregroundStyle(iconColor)
            }
            .frame(width: 26, height: 26)

            Text(title)
                .foregroundColor(Color("Primary"))
            Spacer()
            Text(trailing ?? "")
                .foregroundStyle(Color("Secondary"))
        }
    }
}
