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
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("hasPremiumAccess", store: UserDefaults(suiteName: "group.salarycounter")) var hasPremiumAccess: Bool = false
    @Binding var currentEarned: Double
    @Binding var selectedWidgetViewList: [String]
    @Binding var progress: Double
    @Binding var startTime: Date
    @Binding var endTime: Date
    
    @State var showAlert = false
    @State private var showStorePayWall: Bool  = false
    //all widget view names
    let widgetViewListGallery = [
        "Progress Ring",
        "Money Money",
        "Progress Dot",
        "Progress Bar",
        "Gold Coin",
        "Dollars"
    ]
    
    private let adaptiveColumn = [GridItem(.adaptive(minimum: 158))]//define the width of the grid view
// MARK: - Body view
    var body: some View {
        NavigationView{
            ScrollView(.vertical){
                VStack(alignment: .leading) {
                    Text("Select a Widget")
                        .padding()
                        .font(.title3)
                        .fontWeight(.bold)
                                        
                    LazyVGrid(columns: adaptiveColumn, spacing: 36){
                        
                        ForEach(Array(widgetViewListGallery.enumerated()), id: \.offset) { index, widgetViewName in
                            VStack {
                                SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(
                                    date: Date(),
                                    isPremium:hasPremiumAccess,
                                    isOff: false,
                                    startTime: startTime,
                                    endTime: endTime,
                                    currentEarned: currentEarned,
                                    progress: progress,
                                    showCongratulations: false,
                                    widgetFace: WidgetFace(id: widgetViewName))
                                )
                                .sensoryFeedback(.increase, trigger: selectedWidgetViewList)
                                .frame(width: 158, height: 158)
                                .background(WidgetBackground.init(entry: SalaryCounterWidgetEntry(
                                    date: Date(),
                                    isPremium:hasPremiumAccess,
                                    isOff: false,
                                    startTime: startTime,
                                    endTime: endTime,
                                    currentEarned: currentEarned,
                                    progress: progress,
                                    showCongratulations: false,
                                    widgetFace: WidgetFace(id: widgetViewName))
                                ))
                                .cornerRadius(21)
                                .onTapGesture {
                                    addToSelectedWidgetList(itemIndex:index, widgetViewName:widgetViewName)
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
                }.padding()
                Spacer()
            }.alert(isPresented: $showAlert, content: {
                Alert(title: Text("You already added in this widget"))
            })
            .background(Color.black.opacity(0.05))
            .onAppear(){
                //WidgetCenter.shared.reloadAllTimelines()
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading){
                        Button{
                            presentationMode.wrappedValue.dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .foregroundColor(Color("Primary"))
                        }
                            
                 
                    }
                }
        }
        .sheet(isPresented: $showStorePayWall) {
            PaywallView(storeManager: StoreManager(), showStorePayWall: $showStorePayWall)
            
        }
        
        
        
    }
 // MARK: - Functions
    private func updateSelectedWidgetListInUserDefaults() {
        
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        defaults?.set(selectedWidgetViewList, forKey: "selectedWidgetViewList")
        
    }
    
    private func addToSelectedWidgetList(itemIndex: Int, widgetViewName: String){
     
        if !selectedWidgetViewList.contains(where: { $0 == widgetViewName }){ // check if user already added in the view
            if itemIndex < 3 {//frist three widget faces are free
                selectedWidgetViewList.append(widgetViewName)
                updateSelectedWidgetListInUserDefaults()
                presentationMode.wrappedValue.dismiss()
            } else if hasPremiumAccess {
                selectedWidgetViewList.append(widgetViewName)
                updateSelectedWidgetListInUserDefaults()
                presentationMode.wrappedValue.dismiss()
            }else {
                checkPremiumAccess()
            }
        } else {
            showAlert = true
        }
    }
    private func checkPremiumAccess() {
        if hasPremiumAccess {
            //print("already purchased")
            showStorePayWall = false
        } else {
            showStorePayWall = true // Trigger sheet presentation
        }
    }
}
#Preview {
    GalleryView(
        storeManager: StoreManager(), currentEarned: .constant(0.0),
                selectedWidgetViewList: .constant(["Progress Bar"]),
                progress: .constant(0.5),
                startTime: .constant(Date()),
                endTime: .constant(Date()),
                showAlert: false
                )
}

