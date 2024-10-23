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
                    
                    Section{
                        
                        NavigationLink{
                            PaywallView(storeManager: storeManager, showStorePayWall: .constant(false), isInSettings: true)
                        } label: {
                            HStack() {
                                Image(systemName: "dollarsign.circle.fill")
                                    .resizable()
                                    .frame(width: 26, height: 26)
                                    .foregroundStyle(.white, .orange)
                                
                                Text("MotivCount+")
                                    .foregroundColor(Color("Primary"))
                                
                            }
                        }
                        
                        NavigationLink{
                            PromoCodeView()
                        } label: {
                            HStack() {
                                Image(systemName: "app.gift.fill")
                                    .resizable()
                                    .frame(width: 26, height: 26)
                                    .foregroundStyle(.red)
                                
                                Text("Promo Code")
                                    .foregroundColor(Color("Primary"))
                                
                            }
                        }
                    }
                    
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
                                        .foregroundColor(.white)
                                }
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
                        //Support link
                        HStack() {
                            ZStack {
                                Image(systemName: "square.fill")
                                    .resizable()
                                    .foregroundColor(.purple)
                                Image(systemName: "envelope")
                                .foregroundColor(.white)}
                            .frame(width: 26, height: 26)
                            
                            Text("Support")
                                .foregroundColor(Color("Primary"))
                            Spacer()
                            Text("motivcount.app@gmail.com")
                                .foregroundStyle(Color("Primary"))
                            
                        }
                        //Follow me on X
                        Link(destination: URL(string: "https://x.com/JeongtaeBae")!, label: {
                            HStack() {
                                ZStack {
                                    Image(systemName: "square.fill")
                                        .resizable()
                                        .foregroundColor(.black)
                                    Image("icons-twitterx")
                                        .resizable()
                                        .foregroundColor(.white)
                                        .frame(width: 16, height: 16)
                                }
                                .frame(width: 26, height: 26)
                                   
                                
                                Text("Follow me on X")
                                    .foregroundColor(Color("Primary"))
                                Spacer()
                                Text("@JeongtaeBae")
                                    .foregroundColor(Color("Secondary"))
                                
                            }
                        })
                        //Ins link
                        Link(destination: URL(string: "https://www.instagram.com/jeongpei/")!, label: {
                            HStack() {
                                    Image("icons8-instagram")
                                        .resizable()
                                        .foregroundStyle(.pink)
                                        .frame(width: 32, height: 32)
                                        .offset(x: -2)
                                
                                Text("Instagram")
                                    .foregroundColor(Color("Primary"))
                                    .offset(x: -4)
                                Spacer()
                                Text("@JeongPei")
                                    .foregroundColor(Color("Secondary"))
                                
                            }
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
    
    // MARK: - Functions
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
// MARK: - Preview
#Preview {
    SettingsView(
        storeManager: StoreManager(), showGuideinSetting: .constant(false)
        
    )
}


