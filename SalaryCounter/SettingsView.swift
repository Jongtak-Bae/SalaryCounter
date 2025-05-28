//
//  SettingsView.swift
//  SalaryCounter
//
//  Created by peizhe9 on 2024-08-18.
//

import SwiftUI
import StoreKit

struct SettingsView: View {
    // MARK: - Properties
    @Environment(\.openURL) var openURL
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var storeManager: StoreManager
    
    @State private var showPayWallinSetting: Bool = false
    @State private var versionNumber: String = ""
    
    @Binding var showGuideinSetting: Bool
    
    // MARK: - Body
    var body: some View {
        NavigationStack{
                List {
                   //logo + version
                    VStack{
                        Image("appiconimage")
                            .resizable()
                            .frame(width: 48, height: 48)
                            .cornerRadius(14)
                        Text("version \(versionNumber)")
                            .foregroundColor(Color("Secondary"))
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowBackground(Color.clear)  // Remove the default background
                    
                    //premium + promo code
                    Section{
            
                        NavigationLink{
                            PaywallView(storeManager: storeManager, showStorePayWall: .constant(false), isInSettings: true)
                        } label: {
                            Row(icon: "dollarsign.circle.fill", iconColor: .orange, title: "MotivCount+")
                        }
                        
                        NavigationLink{
                            PromoCodeView()
                        } label: {
                            Row(icon: "app.gift.fill", iconColor: .red, title: "Promo Code")
                           
                        }
                    }
                    
                    
                    // Helps
                    Section(header: Text("Helps")){
                        NavigationLink{
                            GuideView(showGuideinSetting: $showGuideinSetting)
                                .onAppear(){
                                    showGuideinSetting = true
                                }
                        } label: {
                            Row(icon: "plus.square.fill", iconColor: .blue, title: "Home Screen Widget")
                        }
                        NavigationLink{
                            Guide2View(showGuideinSetting: $showGuideinSetting)
                                .onAppear(){
                                    showGuideinSetting = true
                                }
                        } label: {
                            Row(icon: "platter.2.filled.ipad.landscape", iconColor: .green, title: "StandBy Widget")
                        }
                    }
                    //rate us
                    Section{
                        Link(destination: writeReview(), label: {
                            Row(icon: "hand.thumbsup.circle.fill", iconColor: .pink, title: "Rate Us")
                        
                        })
                        
                    }
                    Section{
                        //Privacy Policy
                        Link(destination: URL(string: "https://sites.google.com/view/motivcountprivacypolicy/home")!, label: {
                            
                            Row(icon: "hand.raised.square.fill", iconColor: .blue, title: "Privacy Policy")
                        } )
                        //Terms & Condtions
                        Link(destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!, label: {
                            Row(icon: "doc.circle.fill", iconColor: .green, title: "Terms & Conditions")
                           
                        }
                        )
                        
                    }
                    Section{
                        //Support link
                        HStack{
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
                           
                        //Follow me on X
                        Link(destination: URL(string: "https://x.com/JeongtaeBae")!, label: {
                            Row(icon: "", iconColor: Color("Primary"), title: "Follow me on X", trailing: "@JeongTaeBae", customIcon: "icons-twitterx")
                           
                        })
                        //Ins link
                        Link(destination: URL(string: "https://www.instagram.com/jeongpei/")!, label: {
                            Row(icon: "", iconColor: .pink, title:"Instagram",trailing: "@JeongPei", customIcon: "icons8-instagram")
                        })
                       
                    }
                    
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
                
          
            
        }
        .onAppear(){
            getAppVersion()
        }
    }
    
    
    // MARK: Functions
    private func getAppVersion()->(){
        if let text = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            versionNumber = text
        }
    }
    
    private func writeReview()->URL {
        let appID = "6670250582"
        let url = "https://apps.apple.com/app/id\(appID)?action=write-review"
        guard let writeReviewURL = URL(string: url) else {
            fatalError("Expected a valid URL")
        }
        return writeReviewURL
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

// MARK: - Preview
#Preview {
    SettingsView(
        storeManager: StoreManager(), showGuideinSetting: .constant(false)
        
    )
    .preferredColorScheme(.dark)
}


