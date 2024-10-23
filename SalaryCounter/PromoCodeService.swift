import FirebaseFirestore
import FirebaseAuth

class PromoCodeService {
    private let db = Firestore.firestore()

    // Function to redeem promo code
    func redeemPromoCode(_ code: String, completion: @escaping (Result<Bool, Error>) -> Void) {
        // Ensure the user is authenticated
        guard let userID = Auth.auth().currentUser?.uid else {
            completion(.failure(NSError(domain: "AuthError", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated."])))
            return
        }

        // Reference to the document with the promo code
        let promoCodeRef = db.collection("promoCodes").document(code)
        
        print("Trying to redeem promo code:", code) // Debugging print statement


        // Fetch the promo code document
        promoCodeRef.getDocument { document, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            if let document = document, document.exists {
                let data = document.data()
                let isRedeemed = data?["isRedeemed"] as? Bool ?? false

                if isRedeemed {
                    // If the promo code is already redeemed, return error
                    completion(.failure(NSError(domain: "PromoCodeError", code: 409, userInfo: [NSLocalizedDescriptionKey: "Promo code already redeemed."])))
                } else {
                    // Mark the promo code as redeemed by this user
                    promoCodeRef.updateData([
                        "isRedeemed": true,
                        "redeemedBy": userID
                    ]) { err in
                        if let err = err {
                            completion(.failure(err))
                        } else {
                            // Successfully redeemed the promo code
                            UserDefaults(suiteName: "group.salarycounter")?.set(true, forKey: "hasPremiumAccess")
                            completion(.success(true))
                        }
                    }
                }
            } else {
                // If promo code does not exist, return error
               
                   print("Promo code not found")
                completion(.failure(NSError(domain: "PromoCodeError", code: 404, userInfo: [NSLocalizedDescriptionKey: "Promo code not found."])))
            }
        }
    }
}
