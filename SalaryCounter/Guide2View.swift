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
                            Text("Lock and charge your phone, put it in landscape orientation.")
                        }
                    }
                    VStack(spacing: 100){
                        
                        Image("guide2-2", label: Text("guide2-2"))
                        HStack{
                            Image(systemName: "2.circle.fill")
                            Text("Press and hold any of the widget")
                        }
                    }
                    VStack(spacing: 100){
                        
                        Image("guide2-3", label: Text("guide2-3"))
                        HStack{
                            Image(systemName: "3.circle.fill")
                            Text("Tap the \(Image(systemName: "plus")) button on the top left corner and search for MotivCount.")
                        }
                    }
                    VStack(spacing: 100){
                        
                        Image("guide2-4", label: Text("guide2-4"))
                        HStack{
                            Image(systemName: "4.circle.fill")
                            Text("Add it to the widget page")
                        }
                    }
                    VStack(spacing: 100){
                        
                        Image("guide2-5", label: Text("guide2-5"))
                        HStack{
                            Image(systemName: "5.circle.fill")
                            Text("Tap the widget again to choose widget faces")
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
