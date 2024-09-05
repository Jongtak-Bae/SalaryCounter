import SwiftUI
import StoreKit


class Store: ObservableObject {
    @Published var isPurchased: Bool = false
    var product: Product?
    
    func loadProduct() async {
        do {
            let products = try await Product.products(for: ["002"])
            self.product = products.first
        } catch {
            print("Failed to load product: \(error)")
        }
    }
    
    func checkPurchaseStatus() async {
        do {
            for await result in Transaction.currentEntitlements {
                switch result {
                case .verified(let transaction):
                    if transaction.productID == "002" {
                        isPurchased = true
                        UserDefaults.standard.set(true, forKey: "isPurchased")
                    }
                case .unverified(_, _):
                    print("Unverified transaction")
                }
            }
        } catch {
            print("Failed to check purchase status: \(error)")
        }
    }
    
    init() {
        isPurchased = UserDefaults.standard.bool(forKey: "isPurchased")
    }
}
