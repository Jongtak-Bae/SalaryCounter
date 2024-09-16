import SwiftUI
import WidgetKit

struct PaywallView: View {
    @ObservedObject var storeManager: StoreManager
    @Environment(\.presentationMode) var presentationMode
  
    var body: some View {
        NavigationView {
            
            VStack(spacing: 20) {
                Spacer()
                // App Icon
                Image("appiconimage") // Replace with your app's icon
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
                        .font(.headline)
                        .padding(.top, 8)
                        .padding(.bottom, 24)
                }
                
                
                VStack(spacing: 24) {
                    Text(Image(systemName: "checkmark"))
                        .font(.headline)
                        .foregroundColor(Color(hex: 0xFFA740))
                    +
                    Text("Unlimited widget styles")
                        .font(.headline)
                    
                    Text(Image(systemName: "checkmark"))
                        .font(.headline)
                        .foregroundColor(Color(hex: 0xFFA740))
                    +
                    Text("Lock screen widget")
                        .font(.headline)
                    
                    Text(Image(systemName: "checkmark"))
                        .font(.headline)
                        .foregroundColor(Color(hex: 0xFFA740))
                    +
                    Text("Future updates")
                        .font(.headline)
                }
                .padding(.top, 8)
                
                Spacer()
                
                // Transaction feedback
                if storeManager.hasPremiumAccess {
                    SuccessBannerView()
                    
                    
                    
                }else {
                    // Default case to show buttons before any transaction occurs
                    PurchaseButtons(storeManager: storeManager)
                }
                
                if let error = storeManager.purchaseError {
                    Text("Error: \(error)")
                        .foregroundColor(.red)
                        .font(.subheadline)
                }
            }
            .padding(.horizontal)
        
            
            
            .onAppear {
                storeManager.fetchProducts()
                print(storeManager.hasPremiumAccess)
                
            }
        }
    }
    
    struct SuccessBannerView: View {
        @Environment(\.dismiss) var dismiss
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
            // Purchase button
            if let product = storeManager.products.first {
                Button(action: {
                    storeManager.purchaseProduct(product)
                }) {
                    Text("$\(product.price) One time purchase")
                        .font(.headline)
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
