//
//  WidgetBackground.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-09-14.
//

import SwiftUI
//Store each widget View UI background
struct WidgetBackground: ShapeStyle, View {
    let entry: SalaryCounterWidgetEntry
    
    var colors: [Color] {
        switch entry.widgetFace.id{
        case "Progress Ring":
            return [Color(hex: 0x46C527), Color(hex: 0x34A318)]
        case "Money Money":
            return [Color(hex: 0x8A56DE), Color(hex: 0x6F3FBE)]
        case "Progress Dot":
            return [Color(hex: 0xE87645), Color(hex: 0xD85821)]
        case "Progress Bar":
            return [Color.black, Color.black]
        case "Gold Coin":
            return [Color(hex: 0xB800AC), Color.white]
        case "Dollars":
            return [Color(hex: 0x7F7DFF), Color(hex: 0x7F7DFF)]
        default:
            //return[Color.pink, Color.pink]
            return [Color.clear, Color.clear] // Safe fallback if no match
        }
    }
    
    var gradientType: String {
        switch entry.widgetFace.id {
        case "Gold Coin":
            return "Radial" // Use radial gradient for these types
        case "Money Money", "Progress Dot", "Progress Ring", "Progress Bar":
            return "Linear" // Use linear gradient for these types
        default:
            return "Linear" // Default to linear gradient
        }
    }
    
    func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
        if gradientType == "Radial" {
            return AnyShapeStyle(
                RadialGradient(
                    gradient: Gradient(colors: colors),
                    center:  UnitPoint(x: 0.7, y: 0.3),
                    startRadius: 5,
                    endRadius: 100)
               
            )
        } else {
            return AnyShapeStyle(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
        }
    }
}
