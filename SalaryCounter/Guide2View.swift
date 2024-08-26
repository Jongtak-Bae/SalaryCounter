//
//  GuideView.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-08-16.
//

import SwiftUI

struct Guide2View: View {
    
    @Environment(\.presentationMode) var presentationMode
    @Binding var showGuideinSetting: Bool
    var body: some View {
        NavigationView{
            VStack{
                TabView {
                    VStack(spacing: 100){
                        Image("guide2-1", label: Text("guide2-1"))
                        HStack{
                            Image(systemName: "1.circle.fill")
                            Text("Touch and hold an empty area until the apps jiggle")
                        }
                    }
                    VStack(spacing: 100){
                        
                        Image("guide2-2", label: Text("guide2-2"))
                        HStack{
                            Image(systemName: "2.circle.fill")
                            Text("Tap the Add button \(Image(systemName: "plus")) in the upper-left corner.")
                        }
                    }
                    VStack(spacing: 100){
                        
                        Image("guide2-3", label: Text("guide2-3"))
                        HStack{
                            Image(systemName: "3.circle.fill")
                            Text("Search Salary Counter or find from the list, then tap Add Widget.")
                        }
                    }
                    VStack(spacing: 100){
                        
                        Image("guide2-4", label: Text("guide2-4"))
                        HStack{
                            Image(systemName: "4.circle.fill")
                            Text("Touch and hold the widget on the home screen to edit Widget face")
                        }
                    }
                    VStack(spacing: 100){
                        
                        Image("guide2-5", label: Text("guide2-5"))
                        HStack{
                            Image(systemName: "5.circle.fill")
                            Text("Touch and hold the widget on the home screen to edit Widget face")
                        }
                    }
                   
                   
                    
                   
                }
                .tabViewStyle(.page)
                .indexViewStyle(.page(backgroundDisplayMode: .always))
                .padding()
            }
            .onDisappear(){
                showGuideinSetting = false
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading){
                    if !showGuideinSetting {
                        Button{
                            
                            presentationMode.wrappedValue.dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .foregroundColor(Color("Primary"))
                        }
                            
                    }
//                    else {
//                        Button{
//
//                            presentationMode.wrappedValue.dismiss()
//                        } label: {
//                            Image(systemName: "chevron.left")
//                                .foregroundColor(Color("Primary"))
//                        }
//                    }
                    }
                }
            }
            
            
            
//            .navigationBarItems(
//                if true {
//                leading: Button(action: {
//                    presentationMode.wrappedValue.dismiss()
//                }) {
//                    Image(systemName: "xmark")
//                        .foregroundColor(Color("Primary"))
//                }
//                }
//
//            )
        }
       
        
    }


#Preview {
    Guide2View(showGuideinSetting: .constant(false)).preferredColorScheme(.dark)
}
