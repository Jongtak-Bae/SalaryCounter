import SwiftUI
import WidgetKit

struct PaywallView: View {
    @ObservedObject var storeManager: StoreManager
    @Environment(\.presentationMode) var presentationMode
    @Binding var showStorePayWall: Bool
    var isInSettings: Bool = false
    var body: some View {
        NavigationView {
            
            VStack(spacing: 20) {
                Spacer()
                // App Icon
                Image("appiconimage")
                    .resizable()
                    .frame(width: 100, height: 100)
                    .cornerRadius(21)
                    .padding(.top)
                // App Name and Description
                VStack(spacing: 8){
                    
                    Text("MotivCount")
                        .font(.system(size: 30, weight: .bold))
                    +
                    Text("+")
                        .foregroundColor(Color(hex: 0xFFA740))
                        .font(.system(size: 30, weight: .bold))
                    
                    Text("Access to all features")
                        .font(.subheadline)
                        .padding(.bottom, 24)
                        .foregroundColor(.gray)
                }
                
                
                VStack(spacing: 24) {
                    Text(Image(systemName: "checkmark"))
                        .font(.headline)
                        .foregroundColor(Color(hex: 0xFFA740))
                    +
                    Text(" Unlimited widget styles")
                        .font(.headline)
                    
                    Text(Image(systemName: "checkmark"))
                        .font(.headline)
                        .foregroundColor(Color(hex: 0xFFA740))
                    +
                    Text(" Lock screen widget")
                        .font(.headline)
                    
                    Text(Image(systemName: "checkmark"))
                        .font(.headline)
                        .foregroundColor(Color(hex: 0xFFA740))
                    +
                    Text(" Future updates")
                        .font(.headline)
                }
                .padding(.top, 8)
                
                Spacer()
                
                // Transaction feedback
              
                    if storeManager.hasPremiumAccess {
                        SuccessBannerView(showStorePayWall: $showStorePayWall)
                    }else {
                        // Default case to show buttons before any transaction occurs
                        PurchaseButtons(storeManager: storeManager)
                    }
//                if let error = storeManager.purchaseError {
//                    Text("Error: \(error)")
//                        .foregroundColor(.red)
//                        .font(.subheadline)
//                }
                HStack{
                    Link(destination: URL(string: "https://sites.google.com/view/motivcountprivacypolicy/home")!) {
                        Text("Privacy Policy")
                            .foregroundColor(.gray)
                            .font(.caption)
                    }
                    Text("|")
                        .foregroundColor(.gray)
                        .font(.caption)
        
                    Link(destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!) {
                        Text("Terms & Conditions")
                            .foregroundColor(.gray)
                            .font(.caption)
                    }
                }
                .padding(.bottom)
                
                
            }
            .padding(.horizontal)
            .toolbar{
                if !isInSettings {
                    ToolbarItem(placement: .topBarLeading){
                        Image(systemName: "xmark")
                            .onTapGesture {
                                presentationMode.wrappedValue.dismiss()
                            }
                    }
                }
                
            }
            
            
            .onAppear {
                storeManager.fetchProducts()
                print(storeManager.hasPremiumAccess)
                
            }
        }
    }
  // MARK: - Subviews
    struct SuccessBannerView: View {
        @Binding var showStorePayWall: Bool
        var body: some View {
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                Text("Purchase successful!")
                    .font(.headline)
                Text("You can enjoy the full features now")
                    .font(.footnote)
                    .foregroundColor(.gray)
                
                // Dismiss button
                          Button(action: {
                              showStorePayWall = false
                          }) {
                              Text("Done")
                                  .font(.headline)
                                  .frame(maxWidth: .infinity)
                                  .padding()
                                  .background(Color("Primary"))
                                  .foregroundColor(Color("White"))
                                  .cornerRadius(10)
                          }
                          .padding(.top, 16)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.gray.opacity(0.5), lineWidth: 1)
            )
           
        }
    }
 
    struct PurchaseButtons: View {
        @ObservedObject var storeManager = StoreManager()
        var body: some View {
            if storeManager.isLoading {
                ProgressView("Loading...")
            } else {
                // Purchase button
                if let product = storeManager.products.first {
                    Button(action: {
                        storeManager.purchaseProduct(product)
                    }) {
                        HStack {
                            Text(getLocalCurrencySymbol() ?? "$")
                                .font(.headline) +
                            Text("\(product.price)")
                                .font(.headline)
                                
                            Text("One time purchase")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color("Primary"))
                        .foregroundColor(Color("White"))
                        .cornerRadius(10)
                        
                    }
                    .padding(.horizontal)
                } else {
                    Text("Loading product info...")
                        .font(.subheadline)
                }
            }
         
            
            // Restore Purchase button
            Button(action: {
                storeManager.restorePurchases()
            }) {
                Text("Restore Purchase")
                    .font(.headline)
                    .padding()
                    .foregroundColor(.blue)
            }
        }
    }
   
}
// MARK: - Preview
#Preview {
    let storeManager = StoreManager()
        storeManager.hasPremiumAccess = false// Simulate successful purchase
    return PaywallView(storeManager: storeManager, showStorePayWall: .constant(true))
    
}
