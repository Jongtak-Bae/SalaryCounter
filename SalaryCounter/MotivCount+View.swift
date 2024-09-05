//
//  SongProductShop.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-09-02.
//

import StoreKit
import SwiftUI

struct MotivCountPlusView: View {
    
    
    var body: some View {
        //motivcount+ product view
        
        VStack {
            Text("Welcome to my store")
                .font(.title)
            ProductView(id:"002")
           
            .productViewStyle(.compact)
            .padding()
        }
    }
}

#Preview {
    MotivCountPlusView()
}
