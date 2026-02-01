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
    
    @State private var showStorePayWall: Bool = false
    @State private var showPreview: Bool = false
    @State private var selectedWidgetName: String = ""
    @State private var selectedWidgetIndex: Int = 0
    //all widget view names
    let widgetViewListGallery = [
        "Progress Ring",
        "Money Money",
        "Progress Dot",
        "Progress Bar",
        "Gold Coin",
        "Dollars",
        "Vintage",
        "Game Life",
        "CLI"
    ]
    
    private let adaptiveColumn = [GridItem(.adaptive(minimum: 158))]//define the width of the grid view
// MARK: - Body view
    var body: some View {
        NavigationView{
            ScrollView(.vertical){
                VStack(alignment: .leading) {
                    widgetListView
                }
                .padding()
                Spacer()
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
    private var widgetListView: some View {
        LazyVGrid(columns: adaptiveColumn, spacing: 36){
            
            ForEach(Array(widgetViewListGallery.enumerated()), id: \.offset) { index, widgetViewName in
                VStack {
                    SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(
                        date: Date(),
                        isPremium:hasPremiumAccess,
                        isOff: false,
                        startTime: startTime,
                        endTime: endTime,
                        currentEarned: earningModel.currentEarned,
                        progress: earningModel.progress,
                        showCongratulations: false,
                        widgetFace: WidgetFace(id: widgetViewName))
                    )
                    .sensoryFeedback(.increase, trigger: selectedWidgetViewList)
                    .frame(width: 158, height: 158)
                    .background(
                        LinearGradient(colors: WidgetBackground.defaultColorsForWidgetFace(widgetViewName), startPoint: .topLeading, endPoint: .bottomTrailing)
                    )// use default bg no matter what user choose
                    .cornerRadius(21)
                    .onTapGesture {
                        selectedWidgetName = widgetViewName
                        selectedWidgetIndex = index
                        showPreview = true
                    }
                    
                    if hasPremiumAccess || index < 3{
                        Text(NSLocalizedString(widgetViewName, comment: ""))
                    } else {
                        Text(Image(systemName: "lock.fill"))
                            .foregroundColor(Color("Secondary"))
                        +
                        Text(NSLocalizedString(widgetViewName, comment: ""))
                    }
                }
            }
            
            VStack{
                ZStack{
                    
                    Text("more coming \nsoon :)")
                        .foregroundColor(Color("Secondary"))
                        .frame(width: 158, height: 158)
                        .padding()
                        
                    RoundedRectangle(cornerRadius: /*@START_MENU_TOKEN@*/25.0/*@END_MENU_TOKEN@*/)
                        .stroke()
                        .frame(width: 158, height: 158)
                        .foregroundColor(Color("Secondary"))
                }
                
                Text(" ")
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
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}


