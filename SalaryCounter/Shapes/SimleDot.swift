//
//  SimleDot.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-09-18.
//

import SwiftUI

struct SimleDot: View {
    
    // Create a static arc of dots
    let dotCount = 8
    let radius: CGFloat = 50
    let arcAngle: CGFloat = .pi * 2/3 // 2/3 Half-circle
    var dotColor: Color
    
    var body: some View {
        
            ZStack {
                ForEach(Array(0..<dotCount), id: \.self) { index in
                    let angle = arcAngle * CGFloat(index) / CGFloat(dotCount - 1)
                    // Adjust the angle to start from the bottom left and end at the bottom right
                    let adjustedAngle = angle + .pi / 6 // Rotate by 30 degrees
                    // Compute x and y positions using trigonometry
                                       let xPos = radius * cos(adjustedAngle)
                                       let yPos = radius * sin(adjustedAngle)

                    Circle()
                        .fill(dotColor)
                        .frame(width: 10, height: 10)
                        .position(CGPoint(x: xPos + radius, y: yPos + radius))
                        .offset(y: -radius - 5)
                }
            }
            .frame(width: 2 * radius, height: radius) // Set the frame size based on the radius
        }
 
}

#Preview {
    SimleDot(dotColor: .white.opacity(0.2))
}
