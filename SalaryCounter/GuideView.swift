//
//  GuideView.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-08-16.
//

import SwiftUI

struct GuideView: View {
    
    @Environment(\.presentationMode) var presentationMode
    @Binding var showGuideinSetting: Bool
    var body: some View {
        NavigationView{
            VStack{
                TabView {
                    VStack(spacing: 24){
                        Image("onboarding1", label: Text("onboarding1"))
                        HStack{
                            Image(systemName: "1.circle.fill")
                            Text("Press and hold anywhere on your Home Screen")
                        }
                    }
                    VStack(spacing: 24){
                        
                        Image("onboarding2", label: Text("onboarding2"))
                        HStack{
                            Image(systemName: "2.circle.fill")
                            Text("Tap the '\(Image(systemName: "plus"))' buttonon the top left corner")
                        }
                    }
                    VStack(spacing: 24){
                        
                        Image("onboarding3", label: Text("onboarding3"))
                        HStack{
                            Image(systemName: "3.circle.fill")
                            Text("Search MotivCount and tap Add Widget")
                        }
                    }
                    VStack(spacing: 24){
                        
                        Image("onboarding4", label: Text("onboarding4"))
                        HStack{
                            Image(systemName: "4.circle.fill")
                            Text("Press and hold MotivCount widget to edit Widget face")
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
    GuideView(showGuideinSetting: .constant(false)).preferredColorScheme(.dark)
}
