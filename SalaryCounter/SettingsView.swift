//
//  SettingsView.swift
//  SalaryCounter
//
//  Created by peizhe9 on 2024-08-18.
//

import SwiftUI
import StoreKit

struct SettingsView: View {
    @Environment(\.openURL) var openURL
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.requestReview) var requestReview
    @Binding var showGuideinSetting: Bool
    @State private var versionNumber: String = ""
    
    
    
  
    func getAppVersion()->(){
        if let text = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            versionNumber = text
                    }
        
        
    }
    
    func writeReview()->URL {
        // Replace the placeholder value below with the App Store ID for your app.
        // You can find the App Store ID in your app's product URL.
        let url = "https://apps.apple.com/app/idYour App Store ID?action=write-review"


        guard let writeReviewURL = URL(string: url) else {
            fatalError("Expected a valid URL")
        }
        return writeReviewURL
   
    }
    
    var body: some View {
        NavigationStack{
            VStack{
                VStack{
                    Image("appiconimage")
                        .resizable()
                        .frame(width: 48, height: 48)
                        .cornerRadius(14)
                    Text("version \(versionNumber)")
                        .foregroundColor(Color("Secondary"))
                }
                List {
                    Section(header: Text("Helps")){
                        NavigationLink{
                            GuideView(showGuideinSetting: $showGuideinSetting)
                                .onAppear(){
                                    showGuideinSetting = true
                                }
                            
                            
                        } label: {
                            HStack() {
                                Image(systemName: "plus.square.fill")
                                    .resizable()
                                    .frame(width: 26, height: 26)
                                    .foregroundStyle(.white, .blue)
                                
                                Text("Home Screen Widget")
                                    .foregroundColor(Color("Primary"))
                                
                            }
                        }
                            
                           
                            NavigationLink{
                                Guide2View(showGuideinSetting: $showGuideinSetting)
                                    .onAppear(){
                                        showGuideinSetting = true
                                    }
                            } label: {
                                HStack() {
                                    Image(systemName: "platter.2.filled.ipad.landscape")
                                        .resizable()
                                        .frame(width: 26, height: 26)
                                        .foregroundStyle(.green)
                                    
                                    Text("StandBy Widget")
                                        .foregroundColor(Color("Primary"))
                                    
                                }
                            }
                            
                            
                            
                            
                          
                        }
                    Section{
                        
                        Link(destination: writeReview(), label: {
                            HStack {
                                ZStack {
                                    Image(systemName: "square.fill")
                                        .resizable()
                                        .foregroundColor(.pink)
                                    Image(systemName: "hand.thumbsup.fill")
                                    .foregroundColor(.white)}
                                .frame(width: 26, height: 26)
                            
                                Text("Rate Us")
                                    .foregroundColor(Color("Primary"))
                              
                            }
                        })
                       
                    }
                    Section{
                        Link(destination: URL(string: "https://sites.google.com/view/motivcountprivacypolicy/home")!, label: {
                            HStack() {
                                Image(systemName: "hand.raised.square.fill")
                                    .resizable()
                                    .frame(width: 26, height: 26)
                                    .foregroundStyle(.white, .blue)
                                
                                Text("Privacy Policy")
                                    .foregroundColor(Color("Primary"))
                                
                            }
                            
                        })
                        
                        Link(destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!, label: {
                            HStack {
                                ZStack {
                                    Image(systemName: "square.fill")
                                        .resizable()
                                        .foregroundColor(.green)
                                    Image(systemName: "doc.plaintext")
                                    .foregroundColor(.white)}
                                .frame(width: 26, height: 26)
                                
                                
                                Text("Terms & Conditions")
                                    .foregroundColor(Color("Primary"))
                                
                                
                                
                            }
                        }
                        )
                   
                        
                    }
                    
                    
                    Section{
                        HStack() {
                            ZStack {
                                Image(systemName: "square.fill")
                                    .resizable()
                                    .foregroundColor(.purple)
                                Image(systemName: "envelope")
                                .foregroundColor(.white)}
                            .frame(width: 26, height: 26)
                            
                            Text("Contact")
                                .foregroundColor(Color("Primary"))
                            Text("motivcount.app@gmail.com")
                                .foregroundColor(Color("Primary"))
                            
                        }
                    }
                    
                        
                        
                        
                        
                        //Send Email feedback.
                        //                    HStack {
                        //                        ZStack {
                        //                            Image(systemName: "square.fill")
                        //                                .resizable()
                        //                                .foregroundColor(.orange)
                        //                            Image(systemName: "envelope")
                        //                            .foregroundColor(.white)}
                        //                        .frame(width: 26, height: 26)
                        //
                        //                        Text("Send Feeback")
                        //
                        //                    }
                        
                    
                    
                    
                }
                .listStyle(.insetGrouped)
                
                .navigationBarItems(
                    leading: Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .foregroundColor(Color("Primary"))
                    }
                )
                //.navigationTitle("Settings")
                
               
            }
            
            
        }
        .onAppear(){
            getAppVersion()
        }
        
    }
}
    #Preview {
        SettingsView(
            showGuideinSetting: .constant(false)
            
        )
    }

