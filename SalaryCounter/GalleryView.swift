//
//  GalleryView.swift
//  SalaryCounter
//
//  Created by peizhe9 on 2024-08-08.
//

import SwiftUI
import WidgetKit

struct GalleryView: View {
    
    @Binding var currentEarned: Double
    @Binding var selectedWidgetViewList: [String]
    @Environment(\.presentationMode) var presentationMode
    @Binding var progress: Double
    @Binding var endTime: Date
    @State var showAlert = false
    let widgetViewListGallery = [
        "Progress Ring", "Money Money", "Progress Dot"
    ]
    
    
    private let adaptiveColumn = [
        GridItem(.adaptive(minimum: 158))
    ]
    
    var body: some View {
        NavigationView{
            ScrollView(.vertical){
                VStack(alignment: .leading) {
                    Text("Select a Widget")
                        .padding()
                        .font(.title3)
                        .fontWeight(.bold)
                    
                    
                    LazyVGrid(columns: adaptiveColumn, spacing: 36){
                        
                        ForEach (widgetViewListGallery, id: \.self){ widgetViewName in
                            VStack{
                                SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(date: Date(), currentEarned: currentEarned, progress: progress, showCongratulations: false, widgetTypes: WidgetType(id: widgetViewName, name: widgetViewName)), id: UUID(), name: widgetViewName)
                                    .sensoryFeedback(.increase, trigger: selectedWidgetViewList)
                                    .frame(width: 158, height: 158)
                                    .background(WidgetBackground.init(entry: SalaryCounterWidgetEntry(date: Date(), currentEarned: 0.0, progress: progress, showCongratulations: false, widgetTypes: WidgetType(id: widgetViewName, name: widgetViewName ))))
                                    
                                    .cornerRadius(21)
                                    
                                    .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                                    .shadow(color: .black.opacity(0.2), radius: 15, x: 0, y: 4)
                                    .onTapGesture {
                                        if(!selectedWidgetViewList.contains(where: {
                                            $0 == widgetViewName
                                        }// chack if the selectedWidgetList already has the same widget
                                                                           )){
                                            selectedWidgetViewList.append(widgetViewName)
                                            updateSelectedWidgetListInUserDefaults()
                                            //print(selectedWidgetViewList)
                                            presentationMode.wrappedValue.dismiss()
                                        }else {
                                            showAlert = true
                                            
                                        }
                                        
                                    }
                                Text(widgetViewName)
                            }
                           
                            
                        }
                        VStack{
                            ZStack{
                                Text("more coming \nsoon :)")
                                    .foregroundColor(Color("Secondary"))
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
            .onAppear(){
                //WidgetCenter.shared.reloadAllTimelines()
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(Color("Primary"))
                }
            )
        }
        
        
        
        
    }
    
    private func updateSelectedWidgetListInUserDefaults() {
        
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        defaults?.set(selectedWidgetViewList, forKey: "selectedWidgetViewList")
       
    }
}

//private func updateEarnings() -> Double {
//       let startTime = Calendar.current.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
//       let hourlyWage: Double = 25.0
//    return EarningsCalculator.calculateCurrentEarned(startTime: startTime, endTime: endTime, hourlyWage: hourlyWage).earned
//   }


//struct GalleryView_Previews: PreviewProvider {
//    
//    static var previews: some View {
//        GalleryView(
//            currentEarned: .constant(250.0),
//            selectedWidgetViewList: .constant([]),
//            progress: .constant(0.5),
//            endTime: .constant(Date())
//        )
//            .preferredColorScheme(.light)
//        
//        
//    }
//}
