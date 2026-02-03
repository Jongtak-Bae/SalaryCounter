//
//  GalleryView.swift
//  SalaryCounter
//
//  Created by peizhe9 on 2024-08-08.
//

import SwiftUI
import WidgetKit

struct GalleryView: View {
    @ObservedObject var storeManager: StoreManager
    @ObservedObject var earningModel: EarningModel
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("hasPremiumAccess", store: UserDefaults(suiteName: "group.salarycounter")) var hasPremiumAccess: Bool = false
    //@Binding var currentEarned: Double
    @Binding var selectedWidgetViewList: [String]
    //@Binding var progress: Double
   @Binding var startTime: Date
    @Binding var endTime: Date
    @Binding var newlyAddedWidgetIndex: Int?

    @State private var showStorePayWall: Bool = false
    @State private var showPreview: Bool = false
    @State private var selectedWidgetName: String = ""
    @State private var selectedWidgetIndex: Int = 0

    // Device-aware widget size
    private let widgetSize = WidgetSizeHelper.getSmallWidgetSize()
    private let cornerRadius = WidgetSizeHelper.getWidgetCornerRadius()

    // New release widgets
    let newReleaseWidgets = ["Digi Pet"]

    // All widget view names (complete list)
    let allWidgetsList = [
        "Progress Ring",    // 0 - Free
        "Money Money",      // 1 - Free
        "Progress Dot",     // 2 - Free
        "Progress Bar",     // 3 - Premium
        "Gold Coin",        // 4 - Premium
        "Dollars",          // 5 - Premium
        "Vintage",          // 6 - Premium
        "Game Life",        // 7 - Premium
        "CLI",              // 8 - Premium
        "Digi Pet"          // 9 - Premium (New Release)
    ]

    // Computed property to use device-aware widget size
    private var adaptiveColumn: [GridItem] {
        [GridItem(.adaptive(minimum: widgetSize))]
    }
// MARK: - Body view
    var body: some View {
        NavigationStack {
            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 24) {
                    // New Release Section
                    newReleaseSection

                    // All Widgets Section
                    allWidgetsSection
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom)
            }
            .navigationTitle("Gallery")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showStorePayWall) {
            PaywallView(storeManager: storeManager, showStorePayWall: $showStorePayWall)
        }
        .sheet(isPresented: $showPreview) {
            WidgetGalleryPreviewView(
                earningModel: earningModel,
                widgetName: selectedWidgetName,
                widgetIndex: selectedWidgetIndex,
                hasPremiumAccess: hasPremiumAccess,
                selectedWidgetViewList: $selectedWidgetViewList,
                startTime: $startTime,
                endTime: $endTime,
                onAddWidget: {
                    addToSelectedWidgetList(itemIndex: selectedWidgetIndex, widgetViewName: selectedWidgetName)
                },
                onShowPaywall: {
                    showPreview = false
                    showStorePayWall = true
                }
            )
        }
    }
  // MARK: - Views
    private var newReleaseSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("New Release")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color("Primary"))

            LazyVGrid(columns: adaptiveColumn, spacing: 36) {
                ForEach(newReleaseWidgets, id: \.self) { widgetViewName in
                    if let globalIndex = allWidgetsList.firstIndex(of: widgetViewName) {
                        widgetItem(
                            widgetViewName: widgetViewName,
                            globalIndex: globalIndex,
                            isPremiumRequired: !hasPremiumAccess && globalIndex >= 3
                        )
                    }
                }
            }
        }
    }

    private var allWidgetsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("All Widgets")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color("Primary"))

            LazyVGrid(columns: adaptiveColumn, spacing: 36) {
                ForEach(Array(allWidgetsList.enumerated()), id: \.offset) { index, widgetViewName in
                    widgetItem(
                        widgetViewName: widgetViewName,
                        globalIndex: index,
                        isPremiumRequired: !hasPremiumAccess && index >= 3
                    )
                }

                // "More coming soon" placeholder
                VStack {
                    ZStack {
                        Text("More coming \nsoon :)")
                            .foregroundColor(Color("Secondary"))
                            .frame(width: widgetSize, height: widgetSize)
                            .padding()

                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke()
                            .frame(width: widgetSize, height: widgetSize)
                            .foregroundColor(Color("Secondary"))
                    }

                    Text(" ")
                }
            }
        }
    }

    private func widgetItem(widgetViewName: String, globalIndex: Int, isPremiumRequired: Bool) -> some View {
        VStack {
            SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(
                date: Date(),
                isPremium: hasPremiumAccess,
                isOff: false,
                startTime: startTime,
                endTime: endTime,
                currentEarned: earningModel.currentEarned,
                progress: earningModel.progress,
                showCongratulations: false,
                widgetFace: WidgetFace(id: widgetViewName),
                forceDefaultTheme: true)
            )
            .sensoryFeedback(.increase, trigger: selectedWidgetViewList)
            .frame(width: widgetSize, height: widgetSize)
            .background(
                WidgetTheme.theme1.colors(for: widgetViewName).backgroundView()
            )
            .cornerRadius(cornerRadius)
            .onTapGesture {
                selectedWidgetName = widgetViewName
                selectedWidgetIndex = globalIndex
                showPreview = true
            }

            if isPremiumRequired {
                Text(Image(systemName: "lock.fill"))
                    .foregroundColor(Color("Secondary"))
                +
                Text(NSLocalizedString(widgetViewName, comment: ""))
            } else {
                Text(NSLocalizedString(widgetViewName, comment: ""))
            }
        }
    }

 // MARK: - Functions
    private func updateSelectedWidgetListInUserDefaults() {
        
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        defaults?.set(selectedWidgetViewList, forKey: "selectedWidgetViewList")
        
    }
    
    private func addToSelectedWidgetList(itemIndex: Int, widgetViewName: String){
        if !selectedWidgetViewList.contains(where: { $0 == widgetViewName }){ // check if user already added in the view
            selectedWidgetViewList.append(widgetViewName)
            updateSelectedWidgetListInUserDefaults()

            // Set the newly added widget index for animation
            newlyAddedWidgetIndex = selectedWidgetViewList.count - 1
        }
        // Widget is added to collection but NOT set as current/active
        // User must manually "Set as Current" from My Widget tab
    }
}


