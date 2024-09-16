import StoreKit
import SwiftUI
import WidgetKit
class StoreManager: ObservableObject {
    @Published var products: [Product] = []  // Holds available products
    @Published var hasPremiumAccess: Bool = UserDefaults.standard.bool(forKey: "hasPremiumAccess")
    @Published var purchaseError: String?

    init() {
        // Fetch products on init
        fetchProducts()

        // Start listening for transaction updates
        listenForTransactionUpdates()
    }

    // Fetch available products
    func fetchProducts() {
        Task {
            do {
                let storeProducts = try await Product.products(for: ["com.jeongpei.motivcount.motivcountplus"])
                DispatchQueue.main.async {
                    self.products = storeProducts
                }
            } catch {
                print("Failed to load products: \(error)")
            }
        }
    }

    // Initiate a purchase
    func purchaseProduct(_ product: Product) {
        Task {
            do {
                let result = try await product.purchase()
                
                switch result {
                case .success(let verification):
                    if case .verified(let transaction) = verification {
                        DispatchQueue.main.async {
                            self.hasPremiumAccess = true
                            let defaults = UserDefaults(suiteName: "group.salarycounter")
                            defaults?.set(true, forKey: "hasPremiumAccess")
                               
                            WidgetCenter.shared.reloadAllTimelines()// refresh widget after purchase
                           
                        }
                        await transaction.finish()
                    } else {
                        print("Purchase failed verification.")
                    }
                    
                case .userCancelled:
                    print("User cancelled the purchase.")
                    
                case .pending:
                    print("Purchase is pending.")
                @unknown default:
                    fatalError()
                }
            } catch {
                print("Purchase failed: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self.purchaseError = error.localizedDescription
                }
            }
        }
    }

    // Restore purchases
    func restorePurchases() {
        Task {
            do {
                try await AppStore.sync()
                for await result in Transaction.currentEntitlements {
                    if case .verified(let transaction) = result, transaction.productID == "com.jeongpei.motivcount.motivcountplus" {
                        DispatchQueue.main.async {
                            self.hasPremiumAccess = true
                            UserDefaults.standard.set(true, forKey: "hasPremiumAccess")
                            print("Purchase restored!")
                        }
                    }
                }
            } catch {
                print("Failed to restore purchases: \(error)")
                DispatchQueue.main.async {
                    self.purchaseError = error.localizedDescription
                }
            }
        }
    }

    // Listen for transaction updates
    func listenForTransactionUpdates() {
        Task {
            for await transaction in Transaction.updates {
                if case .verified(let verifiedTransaction) = transaction {
                    // Ensure the transaction is finished and handle premium access
                    if verifiedTransaction.productID == "com.jeongpei.motivcount.motivcountplus" {
                        DispatchQueue.main.async {
                            self.hasPremiumAccess = true
                            UserDefaults.standard.set(true, forKey: "hasPremiumAccess")
                            print("Transaction updated, premium access granted.")
                        }
                        await verifiedTransaction.finish()
                    }
                }
            }
        }
    }
}
