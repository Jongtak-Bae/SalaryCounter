import SwiftUI
import WidgetKit
import StoreKit
// import ActivityKit  // Commented out - Live Activity not configured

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
    @State private var newlyAddedWidgetIndex: Int? = nil

    var body: some View {
        TabView {
            MyWidgetTab(earningModel: earningModel, storeManager: storeManager, newlyAddedWidgetIndex: $newlyAddedWidgetIndex)
                .tabItem {
                    Label("My Widget", systemImage: "widget.small")
                }

            GalleryTab(earningModel: earningModel, storeManager: storeManager, newlyAddedWidgetIndex: $newlyAddedWidgetIndex)
                .tabItem {
                    Label("Gallery", systemImage: "square.stack.3d.up")
                }

            SettingsTab(earningModel: earningModel, storeManager: storeManager)
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .accentColor(Color("Primary"))
        .onAppear {
            performMigrationIfNeeded()
            WidgetCenter.shared.reloadAllTimelines()
            configureTabBarAppearance()

            // Live Activity - Commented out
            // Task {
            //     if await LiveActivityManager.shared.shouldStartLiveActivityNow() {
            //         if Activity<SalaryCounterWidgetAttributes>.activities.isEmpty {
            //             try? await LiveActivityManager.shared.startLiveActivity()
            //         }
            //     } else {
            //         await LiveActivityManager.shared.endLiveActivity()
            //     }
            // }
        }
    }

    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()

        // Active tab (selected) - Adaptive Primary Color
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(named: "Primary")
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(named: "Primary")!
        ]

        // Inactive tab (normal) - Grey
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.gray
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.gray
        ]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    private func performMigrationIfNeeded() {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let migrationKey = "hasPerformedWidgetIntentMigration_v2"

        guard defaults?.bool(forKey: migrationKey) != true else {
            return // Already migrated
        }

        // Get user's collection of faces
        let selectedFaces = defaults?.array(forKey: "selectedWidgetViewList") as? [String] ?? []

        // Use first non-empty face, or default to Progress Ring
        let activeFace = selectedFaces.first(where: { !$0.isEmpty }) ?? "Progress Ring"

        // Set as active face
        defaults?.set(activeFace, forKey: "activeWidgetFace")

        // Mark migration complete
        defaults?.set(true, forKey: migrationKey)
    }
}
// MARK: - My Widget Tab
struct MyWidgetTab: View {
    @ObservedObject var earningModel: EarningModel
    @ObservedObject var storeManager: StoreManager
    @Binding var newlyAddedWidgetIndex: Int?
    @State private var selectedWidgetViewList: [String] = []
    @State private var showCustomWidgetView: Bool = false
    @State private var currentWidgetViewName: String = ""
    @State private var widgetColors: [String: [Color]] = [:]
    @State private var selectedColor: Color = .black
    @State private var activeWidgetFace: String = ""
    @State private var selectedCarouselIndex: Int = 0
    @State private var scrolledID: Int? = nil
    @State private var isFirstAppear: Bool = true
    @State private var needsInitialScroll: Bool = true
    @State private var animatingWidgetIndex: Int? = nil

    @AppStorage("hasPremiumAccess", store: UserDefaults(suiteName: "group.salarycounter")) var hasPremiumAccess: Bool = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(earningModel: EarningModel, storeManager: StoreManager, newlyAddedWidgetIndex: Binding<Int?>) {
        self.earningModel = earningModel
        self.storeManager = storeManager
        self._newlyAddedWidgetIndex = newlyAddedWidgetIndex

        // Load widget list and active face BEFORE view renders
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        let widgetList = defaults?.object(forKey: "selectedWidgetViewList") as? [String] ?? ["Progress Ring"]
        let activeFace = defaults?.string(forKey: "activeWidgetFace") ?? "Progress Ring"

        // Set initial state values
        _selectedWidgetViewList = State(initialValue: widgetList)
        _activeWidgetFace = State(initialValue: activeFace)

        // Calculate initial scroll position
        if let activeIndex = widgetList.firstIndex(of: activeFace) {
            _scrolledID = State(initialValue: activeIndex)
            _selectedCarouselIndex = State(initialValue: activeIndex)
            _currentWidgetViewName = State(initialValue: widgetList[activeIndex])
        } else if !widgetList.isEmpty {
            _scrolledID = State(initialValue: 0)
            _selectedCarouselIndex = State(initialValue: 0)
            _currentWidgetViewName = State(initialValue: widgetList[0])
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
               

                // Horizontal carousel
                widgetCarousel
                    .padding(.top, 100)
                    .padding(.bottom, 20)

                // Set as Current button
                setAsCurrentButton
                    .padding(.bottom)

                // Customize button
                customizeButton

                Spacer()
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    if hasPremiumAccess {
                        premiumNavigationTitle
                    }
                }
            }
            .sheet(isPresented: $showCustomWidgetView) { customWidgetView }
            .onReceive(timer) { _ in earningModel.updateEarnings() }
            .onAppear {
                // Reload widget list from UserDefaults every time tab appears
                getSelectedWidgetListInUserDefaults(selectedWidgetViewList: selectedWidgetViewList)

                if isFirstAppear {
                    // Initialize colors for current widget
                    updateSelectedColor(currentWidgetName: currentWidgetViewName)
                    isFirstAppear = false
                } else {
                    // Check if a new widget was added from Gallery
                    if let newWidgetIndex = newlyAddedWidgetIndex {
                        // Scroll to the newly added widget with animation
                        animatingWidgetIndex = newWidgetIndex
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            scrolledID = newWidgetIndex
                            selectedCarouselIndex = newWidgetIndex
                        }

                        // Clear the flag after a delay
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            newlyAddedWidgetIndex = nil
                            animatingWidgetIndex = nil
                        }
                    }
                }

                // Reload timelines on every appear
                WidgetCenter.shared.reloadAllTimelines()
            }
            .onDisappear {
                // Save current state when leaving tab
            }
        }
    }


    // MARK: - Views
    private var widgetCarousel: some View {
        ZStack {
            // Stationary border frame
            RoundedRectangle(cornerRadius: 37)
                .stroke(Color.gray.opacity(0.2), lineWidth: 11)
                .frame(width: 247, height: 247)
                .allowsHitTesting(false)

            // Carousel with peeking
            GeometryReader { geometry in
                let screenWidth = geometry.size.width
                let widgetWidth: CGFloat = 200
                let spacing: CGFloat = 30
                let sideInset = (screenWidth - widgetWidth) / 2

                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: spacing) {
                        ForEach(Array(selectedWidgetViewList.enumerated()), id: \.offset) { index, widgetViewName in
                            carouselWidgetView(for: widgetViewName, at: index)
                                .frame(width: widgetWidth)
                                .id(index)
                                .onTapGesture {
                                    withAnimation {
                                        scrolledID = index
                                        selectedCarouselIndex = index
                                    }
                                }
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $scrolledID, anchor: .center)
                .safeAreaInset(edge: .leading, spacing: 0) {
                    Color.clear.frame(width: sideInset)
                }
                .safeAreaInset(edge: .trailing, spacing: 0) {
                    Color.clear.frame(width: sideInset)
                }
                .onChange(of: scrolledID) { _, newID in
                    if let newID = newID, selectedWidgetViewList.indices.contains(newID) {
                        selectedCarouselIndex = newID
                        currentWidgetViewName = selectedWidgetViewList[newID]
                        updateSelectedColor(currentWidgetName: currentWidgetViewName)
                    } else if let newID = newID, !selectedWidgetViewList.isEmpty {
                        // ScrolledID is out of bounds, reset to last valid index
                        let validIndex = min(newID, selectedWidgetViewList.count - 1)
                        DispatchQueue.main.async {
                            scrolledID = validIndex
                        }
                    }
                }
                .onChange(of: selectedWidgetViewList.count) { oldCount, newCount in
                    // When list size changes, ensure scrolledID is valid
                    if let currentScrollID = scrolledID, currentScrollID >= newCount, newCount > 0 {
                        let validIndex = newCount - 1
                        DispatchQueue.main.async {
                            scrolledID = validIndex
                            selectedCarouselIndex = validIndex
                        }
                    }
                }
            }
            .frame(height: 280)
        }
    }

    private func carouselWidgetView(for widgetViewName: String, at index: Int) -> some View {
        let isCentered = scrolledID == index
        let shadowRadius: CGFloat = isCentered ? 20 : 4
        let scale: CGFloat = isCentered ? 1.3 : 1.1
        let isAnimating = animatingWidgetIndex == index

        return AnimatedWidgetCard(
            entry: SalaryCounterWidgetEntry(
                date: Date(),
                isPremium: hasPremiumAccess,
                isOff: earningModel.isOff,
                startTime: earningModel.startTime,
                endTime: earningModel.endTime,
                currentEarned: earningModel.currentEarned,
                progress: earningModel.progress,
                showCongratulations: earningModel.showCongratulations,
                widgetFace: WidgetFace(id: widgetViewName),
                forceDefaultTheme: false),
            widgetViewName: widgetViewName,
            scale: scale,
            shadowRadius: shadowRadius,
            isCentered: isCentered,
            isAnimating: isAnimating
        )
        .onAppear {
            widgetColors[widgetViewName] = getWidgetBackgroundinUserDefaults(widgetName: widgetViewName)
        }
    }

    private var setAsCurrentButton: some View {
        let isCurrentlyActive = selectedWidgetViewList.indices.contains(selectedCarouselIndex) &&
                                selectedWidgetViewList[selectedCarouselIndex] == activeWidgetFace

        return Button(action: {
            if selectedWidgetViewList.indices.contains(selectedCarouselIndex) {
                let selectedWidget = selectedWidgetViewList[selectedCarouselIndex]
                setActiveWidgetFace(selectedWidget)
                activeWidgetFace = selectedWidget
            }
        }) {
            Text("Set as Current")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(Color("White"))
                .padding(.horizontal, 24)
                .padding(.vertical, 17)
                .background(isCurrentlyActive ? Color.gray : Color("Primary"))
                .cornerRadius(16)
        }
        .sensoryFeedback(.success, trigger: activeWidgetFace)
        .disabled(isCurrentlyActive)
        .opacity(isCurrentlyActive ? 0.6 : 1.0)
    }

    private var customizeButton: some View {
        Button(action: {
            if selectedWidgetViewList.indices.contains(selectedCarouselIndex) {
                currentWidgetViewName = selectedWidgetViewList[selectedCarouselIndex]
                // Ensure selectedColor is updated before showing customize view
                updateSelectedColor(currentWidgetName: currentWidgetViewName)
                showCustomWidgetView = true
            }
        }) {
            HStack(spacing: 4) {
                Image(systemName: "paintbrush.pointed.fill")
                Text("Customize")
            }
            .font(.system(size: 16))
            .foregroundColor(.black)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(hex: 0xE8E8E8))
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Color(hex: 0xD0D0D0), lineWidth: 1)
            )
            .cornerRadius(22)
        }
    }

    private var premiumNavigationTitle: some View {
        HStack(spacing: 0) {
            Text("MotivCount")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Color("Primary"))
            Text("+")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Color(hex: 0xFFA740))
        }
    }
    
    private var customWidgetView: some View {
        CustomWidgetView(
            widgetName: $currentWidgetViewName,
            selectedColor: $selectedColor,
            onDelete: {
                removeWidgetFromSelected(currentWidgetViewName: currentWidgetViewName)
                updateSelectedWidgetListInUserDefaults()
            },
            canDelete: canDeleteCurrentWidget
        )
        .onDisappear {
            getCurrentWidgetBackground(currentWidgetName: currentWidgetViewName)
        }
    }

    private var canDeleteCurrentWidget: Bool {
        // Count non-empty widgets
        let nonEmptyWidgets = selectedWidgetViewList.filter { !$0.isEmpty }
        return nonEmptyWidgets.count > 1
    }


    // MARK: - Functions
    private func initializeOnAppear() {
        getSelectedWidgetListInUserDefaults(selectedWidgetViewList: selectedWidgetViewList)

        // Save default widget list if it's the first time
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        if defaults?.object(forKey: "selectedWidgetViewList") == nil {
            updateSelectedWidgetListInUserDefaults()
        }

        getCurrentWidgetBackground(currentWidgetName: currentWidgetViewName)
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func resetCarouselToActiveWidget() {
        // Find the index of the active widget face
        let targetIndex: Int
        if let activeIndex = selectedWidgetViewList.firstIndex(of: activeWidgetFace) {
            targetIndex = activeIndex
        } else {
            // Fallback to first widget if active not found
            targetIndex = 0
        }

        // Defer until after view layout is complete with a longer delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            selectedCarouselIndex = targetIndex
            scrolledID = targetIndex
            if selectedWidgetViewList.indices.contains(targetIndex) {
                currentWidgetViewName = selectedWidgetViewList[targetIndex]
                updateSelectedColor(currentWidgetName: currentWidgetViewName)
            }
        }
    }

    private func updateSelectedWidgetListInUserDefaults() {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        defaults?.set(selectedWidgetViewList, forKey: "selectedWidgetViewList")
    }

    private func getSelectedWidgetListInUserDefaults(selectedWidgetViewList: [String]) {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        self.selectedWidgetViewList = defaults?.object(forKey: "selectedWidgetViewList") as? [String] ?? ["Progress Ring"]
    }

    private func getWidgetBackgroundinUserDefaults(widgetName: String) -> [Color] {
        // Check if theme is selected, otherwise use default theme
        if let themeRawValue = UserDefaults(suiteName: "group.salarycounter")?.string(forKey: "widgetTheme_\(widgetName)"),
           let theme = WidgetTheme(rawValue: themeRawValue) {
            let themeColor = theme.colors(for: widgetName).background
            return [themeColor, themeColor]
        } else {
            let defaultTheme = WidgetTheme.defaultTheme(for: widgetName)
            let defaultColor = defaultTheme.colors(for: widgetName).background
            return [defaultColor, defaultColor]
        }
    }

    private func getCurrentWidgetBackground(currentWidgetName: String) {
        widgetColors[currentWidgetName] = [selectedColor, selectedColor]
    }

    private func updateSelectedColor(currentWidgetName: String) {
        // Load color from widgetColors cache, or fetch from UserDefaults if not cached
        if let cachedColor = widgetColors[currentWidgetName]?.first {
            selectedColor = cachedColor
        } else {
            // Not in cache, load from UserDefaults and cache it
            let loadedColors = getWidgetBackgroundinUserDefaults(widgetName: currentWidgetName)
            widgetColors[currentWidgetName] = loadedColors
            selectedColor = loadedColors.first ?? Color("Primary")
        }
    }

    private func removeWidgetFromSelected(currentWidgetViewName widgetToDelete: String) {
        // Find the index of the widget being deleted
        guard let deletedIndex = selectedWidgetViewList.firstIndex(of: widgetToDelete) else {
            return
        }

        // Calculate the new scroll position BEFORE deleting
        let newScrollIndex: Int
        if deletedIndex == selectedCarouselIndex {
            // Deleting the currently viewed widget
            if deletedIndex > 0 {
                // Scroll to previous widget
                newScrollIndex = deletedIndex - 1
            } else if selectedWidgetViewList.count > 1 {
                // If deleting first widget, stay at index 0 (which will show the next widget)
                newScrollIndex = 0
            } else {
                // Only one widget, will be handled after deletion
                newScrollIndex = 0
            }
        } else if deletedIndex < selectedCarouselIndex {
            // Deleting a widget before the current one, adjust index down by 1
            newScrollIndex = selectedCarouselIndex - 1
        } else {
            // Deleting a widget after the current one, keep current index
            newScrollIndex = selectedCarouselIndex
        }

        // Remove the widget
        var tempList = selectedWidgetViewList
        tempList.removeAll(where: { $0 == widgetToDelete })
        selectedWidgetViewList = tempList

        // Update scroll position with animation
        if !selectedWidgetViewList.isEmpty {
            let finalIndex = min(newScrollIndex, selectedWidgetViewList.count - 1)

            withAnimation(.easeInOut(duration: 0.3)) {
                scrolledID = finalIndex
                selectedCarouselIndex = finalIndex
            }

            // Update current widget name and color
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [self] in
                if self.selectedWidgetViewList.indices.contains(finalIndex) {
                    self.currentWidgetViewName = self.selectedWidgetViewList[finalIndex]
                    self.updateSelectedColor(currentWidgetName: self.currentWidgetViewName)
                }
            }
        }

        // If deleted widget was the active one, set new active widget
        if activeWidgetFace == widgetToDelete {
            if let firstWidget = selectedWidgetViewList.first, !firstWidget.isEmpty {
                setActiveWidgetFace(firstWidget)
                activeWidgetFace = firstWidget
            }
        }
    }
}

// MARK: - Gallery Tab
struct GalleryTab: View {
    @ObservedObject var earningModel: EarningModel
    @ObservedObject var storeManager: StoreManager
    @Binding var newlyAddedWidgetIndex: Int?
    @State private var selectedWidgetViewList: [String] = []

    var body: some View {
        NavigationStack {
            GalleryView(
                storeManager: storeManager,
                earningModel: earningModel,
                selectedWidgetViewList: $selectedWidgetViewList,
                startTime: $earningModel.startTime,
                endTime: $earningModel.endTime,
                newlyAddedWidgetIndex: $newlyAddedWidgetIndex
            )
        }
        .onAppear {
            // Reload widget list from UserDefaults when tab appears
            // This ensures deleted widgets from My Widget tab are reflected here
            loadSelectedWidgetList()
        }
    }

    private func loadSelectedWidgetList() {
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        selectedWidgetViewList = defaults?.object(forKey: "selectedWidgetViewList") as? [String] ?? ["Progress Ring"]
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

//                    NavigationLink {
//                        PromoCodeView()
//                    } label: {
//                        Row(icon: "app.gift.fill", iconColor: .red, title: "Promo Code")
//                    }

                    NavigationLink {
                        AppIconCustomizerView(storeManager: storeManager)
                    } label: {
                        Row(icon: "app.badge.fill", iconColor: .purple, title: "Change App Icon")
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
                    Text(String(format: NSLocalizedString("version %@", comment: ""), getAppVersion()))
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

            Text(NSLocalizedString(title, comment: ""))
                .foregroundColor(Color("Primary"))
            Spacer()
            if let trailing = trailing {
                Text(NSLocalizedString(trailing, comment: ""))
                    .foregroundStyle(Color("Secondary"))
            }
        }
    }
}

// MARK: - Animated Widget Card
struct AnimatedWidgetCard: View {
    let entry: SalaryCounterWidgetEntry
    let widgetViewName: String
    let scale: CGFloat
    let shadowRadius: CGFloat
    let isCentered: Bool
    let isAnimating: Bool

    @State private var animationScale: CGFloat = 0

    var body: some View {
        SalaryCounterWidgetView(entry: entry)
            .frame(width: 158, height: 158)
            .background(
                Group {
                    // Check if user has selected a theme for this widget
                    if let themeRawValue = UserDefaults(suiteName: "group.salarycounter")?.string(forKey: "widgetTheme_\(widgetViewName)"),
                       let theme = WidgetTheme(rawValue: themeRawValue) {
                        theme.colors(for: widgetViewName).backgroundView()
                    } else {
                        WidgetTheme.defaultTheme(for: widgetViewName).colors(for: widgetViewName).backgroundView()
                    }
                }
            )
            .cornerRadius(26.58)
            .scaleEffect(scale * animationScale)
            .shadow(color: Color.black.opacity(0.3), radius: shadowRadius, x: 0, y: 4)
            .animation(.easeInOut(duration: 0.3), value: isCentered)
            .onAppear {
                if isAnimating {
                    // Start from 0 and animate to 1
                    animationScale = 0
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.3)) {
                        animationScale = 1
                    }
                } else {
                    // Normal widgets start at full scale
                    animationScale = 1
                }
            }
            .onChange(of: isAnimating) { oldValue, newValue in
                if !newValue && oldValue {
                    // Animation finished, ensure scale is 1
                    animationScale = 1
                }
            }
    }
}

// MARK: - Preview
#Preview("ContentView") {
    ContentView()
}

#Preview("My Widget Tab") {
    let earningModel = EarningModel()
    let storeManager = StoreManager()

    MyWidgetTab(earningModel: earningModel, storeManager: storeManager, newlyAddedWidgetIndex: .constant(nil))
}

#Preview("Main Tab View") {
    MainTabView()
}
