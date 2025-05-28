//
//  ProgressBar3View.swift
//  SalaryCounter
//
//  Created by Jeong on 2025/5/16.
//

import SwiftUI

struct ProgressBar3: View {
    var width: CGFloat
    var progress: CGFloat // Value between 0 and 1
   
    
    
    var body: some View {
        ZStack(alignment: .leading) {
            // Background bar
            Rectangle()
                .frame(width: width, height: 20)
               
                .foregroundColor(Color.orange.opacity(0.2))
                .cornerRadius(10)
               
              
            
            // Foreground bar (progress)
            Rectangle()
                .frame(width: progress * width, height: 20)
                .cornerRadius(10)
                .foregroundColor(Color.orange)
                .animation(.linear, value: progress) // Optional animation
            
            // Circle at the end of the progress bar
            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 20))
                .foregroundStyle(.white)
                .offset(x: progress * width - 20) // Adjusting position to be at the end of the bar
                .animation(.linear, value: progress) // Animates with the progress
        }
        
    }
}


struct ProgressBar3_Previews: PreviewProvider {
    static var previews: some View {
        ProgressBar3(width: 75, progress: 0.5)
            .preferredColorScheme(.dark)
    }
}

