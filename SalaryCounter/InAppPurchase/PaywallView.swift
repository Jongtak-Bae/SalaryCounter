import SwiftUI
import WidgetKit

struct PaywallView: View {
    @ObservedObject var storeManager: StoreManager
    @Environment(\.presentationMode) var presentationMode
    @Binding var showStorePayWall: Bool
    @AppStorage("hasPremiumAccess", store: UserDefaults(suiteName: "group.salarycounter")) var hasPremiumAccess: Bool = false
    var isInSettings: Bool = false
    
    var body: some View {

        VStack{
            
            
            
            VStack(spacing: 0) {
                // Decorative header with crown and symbols
                ZStack(alignment: .top) {
                    // Gradient background extending to top
                    GeometryReader { geometry in
                        if #available(iOS 18.0, *) {
                            MeshGradient(
                                width: 3,
                                height: 3,
                                points: [
                                    [0.0, 0.0], [0.8, 0.0], [1.0, 0.0],
                                    [0.0, 0.5], [0.2, 0.5], [1.0, 0.5],
                                    [0.0, 1.0], [0.5, 1.0], [1.0, 1.0]
                                ],
                                colors: [
                                    Color(red: 255/255, green: 168/255, blue: 0/255).opacity(0.1),
                                    Color(red: 236/255, green: 156/255, blue: 177/255).opacity(0.2),
                                    Color(red: 236/255, green: 212/255, blue: 218/255).opacity(0.1),
                                    Color(red: 255/255, green: 168/255, blue: 0/255).opacity(0.1),
                                    Color(red: 236/255, green: 156/255, blue: 177/255).opacity(0.2),
                                    Color(red: 132/255, green: 248/255, blue: 245/255).opacity(0.05),
                                    Color(red: 236/255, green: 212/255, blue: 218/255).opacity(0),
                                    Color(red: 227/255, green: 201/255, blue: 231/255).opacity(0.0),
                                    Color(red: 217/255, green: 189/255, blue: 244/255).opacity(0)
                                ]
                            )
                            .frame(maxWidth: .infinity)
                            .frame(height: 150 + geometry.safeAreaInsets.top + 50)
                            .offset(y: -geometry.safeAreaInsets.top - 50)
                        } else {
                            // Fallback on earlier versions
                        }
                    }
                    .ignoresSafeArea()
                    
                    Image("app-icons-with-symbols")
                        .offset(x:20, y: 0)
                }
                .frame(height: 150)
                
                // Title section
                VStack(spacing: 4) {
                    HStack(spacing: 0) {
                        Text("MotivCount")
                            .font(.system(size: 39, weight: .semibold))
                            .foregroundColor(.primary)
                        Text("+")
                            .font(.system(size: 39, weight: .semibold))
                            .foregroundColor(Color(hex: 0xFFA740))
                    }
                    
                    Text(NSLocalizedString("Access to all features", comment: ""))
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.primary)
                }
                .padding()
                .padding(.bottom)
                // Features list
                VStack(alignment: .leading, spacing: 28) {
                    FeatureRow(icon: "checkmark.circle.fill", text: "Enjoy all widget faces")
                    FeatureRow(icon: "checkmark.circle.fill", text: "Lock screen widgets")
                    FeatureRow(icon: "checkmark.circle.fill", text: "Change app icons")
                    FeatureRow(icon: "checkmark.circle.fill", text: "Future updates")
                }
                .padding(24)
                .frame(maxWidth: 360)
                .background( RoundedRectangle(cornerRadius: 16)
                    .fill(.background.quaternary)
                )
            }
            .padding(.top, 24)
            
            // Privacy and Terms
            HStack(spacing: 4) {
                Link(destination: URL(string: "https://sites.google.com/view/motivcountprivacypolicy/home")!) {
                    Text("Privacy Policy")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                }
                Text("|")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.secondary)
                Link(destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!) {
                    Text("Terms & Conditions")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.top, 12)
            
            Spacer()
            //Button Groups
            VStack(spacing: 16) {
                // Restore Purchase
                Button(action: {
                    storeManager.restorePurchases()
                }) {
                    Text(NSLocalizedString("Restore Purchase", comment: ""))
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(hex: 0x007AFF))
                }
                .padding(.top, 24)
                
                // Purchase button
                if storeManager.isLoading {
                    ProgressView()
                        .frame(maxWidth: 300)
                        .frame(height: 54)
                } else if let product = storeManager.products.first {
                    Button(action: {
                        storeManager.purchaseProduct(product)
                    }) {
                        Text("\(getLocalCurrencySymbol() ?? "$")\(product.price) \(NSLocalizedString("One time purchase", comment: ""))")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(Color("White"))
                            .frame(maxWidth: 300)
                            .padding(.vertical, 17)
                            .background(Color("Primary"))
                            .cornerRadius(16)
                    }
                } else {
                    Text(NSLocalizedString("Loading product info...", comment: ""))
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                        .padding(.top, 24)
                }
            }
            
            
            
            
        }

        .ignoresSafeArea(edges: .top)
        .toolbar(.hidden, for: .tabBar)
        .background(.background.secondary)

        .onAppear {
            storeManager.fetchProducts()
        }
        .onChange(of: storeManager.hasPremiumAccess) {
            if storeManager.hasPremiumAccess {
                showStorePayWall = false
            }
        }
    }
}




// MARK: - Supporting Views
struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Color(hex: 0x37A91B))

            Text(NSLocalizedString(text, comment: ""))
                .font(.title3)
                .foregroundColor(.primary)
                .tracking(-0.43)

            Spacer()
        }
    }
}


// MARK: - Preview
#Preview {
    Group{
        
        PaywallView(storeManager: StoreManager(), showStorePayWall: .constant(true))
            .preferredColorScheme(.light)
    }
    
}
