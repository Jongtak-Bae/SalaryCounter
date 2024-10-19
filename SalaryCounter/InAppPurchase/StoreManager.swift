import StoreKit
import SwiftUI
import WidgetKit

class StoreManager: ObservableObject {
    @Published var products: [Product] = []  // Holds available products
    @Published var hasPremiumAccess: Bool = false
    @Published var purchaseError: String?
    @Published var isLoading: Bool = false   // Indicates loading state

    init() {
        // Load stored premium access status
        let defaults = UserDefaults(suiteName: "group.salarycounter")
        self.hasPremiumAccess = defaults?.bool(forKey: "hasPremiumAccess") ?? false

        // Fetch products on init
        fetchProducts()

        // Start listening for transaction updates
        listenForTransactionUpdates()
    }


    // Fetch available products
    func fetchProducts() {
        Task {
            DispatchQueue.main.async {
                self.isLoading = true  // Start loading
            }
            do {
                let storeProducts = try await Product.products(for: ["com.jeongpei.motivcount.motivcountplus"])
                DispatchQueue.main.async {
                    self.products = storeProducts
                    self.isLoading = false  // End loading
                }
            } catch {
                DispatchQueue.main.async {
                    print("Failed to load products: \(error)")
                    self.isLoading = false  // End loading on error
                }
            }
        }
    }

    // Initiate a purchase
    func purchaseProduct(_ product: Product) {
        Task {
            DispatchQueue.main.async {
                self.isLoading = true  // Start loading
            }
            do {
                let result = try await product.purchase()
                
                switch result {
                case .success(let verification):
                    if case .verified(let transaction) = verification {
                        DispatchQueue.main.async {
                            self.hasPremiumAccess = true
                            let defaults = UserDefaults(suiteName: "group.salarycounter")
                            defaults?.set(true, forKey: "hasPremiumAccess")
                            WidgetCenter.shared.reloadAllTimelines()  // Refresh widget after purchase
                            self.isLoading = false  // End loading
                        }
                        await transaction.finish()
                    } else {
                        DispatchQueue.main.async {
                            self.isLoading = false  // End loading if verification fails
                        }
                        print("Purchase failed verification.")
                    }
                    
                case .userCancelled:
                    DispatchQueue.main.async {
                        self.isLoading = false  // End loading on cancel
                    }
                    print("User cancelled the purchase.")
                    
                case .pending:
                    DispatchQueue.main.async {
                        self.isLoading = false  // End loading on pending state
                    }
                    print("Purchase is pending.")
                @unknown default:
                    fatalError()
                }
            } catch {
                DispatchQueue.main.async {
                    self.purchaseError = error.localizedDescription
                    self.isLoading = false  // End loading on error
                }
                print("Purchase failed: \(error.localizedDescription)")
            }
        }
    }

    // Restore purchases
    func restorePurchases() {
        Task {
            DispatchQueue.main.async {
                self.isLoading = true  // Start loading
            }
            do {
                try await AppStore.sync()
                for await result in Transaction.currentEntitlements {
                    if case .verified(let transaction) = result, transaction.productID == "com.jeongpei.motivcount.motivcountplus" {
                        DispatchQueue.main.async {
                            self.hasPremiumAccess = true
                            UserDefaults.standard.set(true, forKey: "hasPremiumAccess")
                            self.isLoading = false  // End loading after restore
                            print("Purchase restored!")
                        }
                    } else {
                        print("No verified transactions found.")
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.purchaseError = error.localizedDescription
                    self.isLoading = false  // End loading on error
                }
                print("Failed to restore purchases: \(error)")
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
