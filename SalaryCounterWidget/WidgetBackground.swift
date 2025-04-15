import SwiftUI

struct WidgetBackground: ShapeStyle, View {
    let widgetName: String
    
    // Retrieve user-selected colors from UserDefaults (or use the default ones)
    var colors: [Color] {
        if let colorData = UserDefaults(suiteName: "group.salarycounter")?.object(forKey: "backgroundColor_\(widgetName)") as? [CGFloat], colorData.count >= 3 {
            // Assuming colorData is a single color, adjust this logic if using multiple colors
            //print("Custom colors found for \(entry.widgetFace.id): \(colorData)") // Debugging: show custom colors
            return [Color(UIColor(red: colorData[0], green: colorData[1], blue: colorData[2], alpha: 1))]
        } else {
            let defaultColors = WidgetBackground.defaultColorsForWidgetFace(widgetName)
            //print("No custom colors found. Using default colors for \(entry.widgetFace.id): \(defaultColors)") // Debugging: show default colors
            return defaultColors
        }
    }

    
    // Determine gradient type based on widget face
    var gradientType: String {
        switch widgetName {
        case "Gold Coin":
            return "Radial" // Use radial gradient for these types
        case "Money Money", "Progress Dot", "Progress Ring", "Progress Bar":
            return "Linear" // Use linear gradient for these types
        default:
            return "Linear" // Default to linear gradient
        }
    }
    
    // Function to provide default colors for each widget face
    static func defaultColorsForWidgetFace(_ id: String) -> [Color] {
        switch id {
        case "Progress Ring":
            return [Color(hex: 0x2FB90E), Color(hex: 0x2FB90E)]
        case "Money Money":
            return [Color(hex: 0x8A56DE), Color(hex: 0x8A56DE)]
        case "Progress Dot":
            return [Color(hex: 0xE87645), Color(hex: 0xE87645)]
        case "Progress Bar":
            return [Color.black, Color.black]
        case "Gold Coin":
            return [Color(hex: 0xB800AC), Color.white]
        case "Dollars":
            return [Color(hex: 0x7F7DFF), Color(hex: 0x7F7DFF)]
        case "CLI":
            return [Color(hex:0x1B1B1D),Color(hex:0x1B1B1D)]
        default:
            return [Color.clear, Color.clear] // Safe fallback if no match
        }
    }
    
    // Resolve the appropriate background style based on the gradient type
    func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
        if gradientType == "Radial" {
            //print("Using radial gradient for \(entry.widgetFace.id)") // Debugging
            return AnyShapeStyle(
                RadialGradient(
                    gradient: Gradient(colors: colors),
                    center: UnitPoint(x: 0.7, y: 0.3),
                    startRadius: 5,
                    endRadius: 100
                )
               
            )
        } else {
           // print("Using linear gradient for \(entry.widgetFace.id)") // Debugging
            return AnyShapeStyle(
                LinearGradient(
                    colors: colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }
    
    var body: some View {
        Rectangle()
            .fill(resolve(in: .init()))
            .cornerRadius(12)
            .onAppear {
               // print("Widget background appeared for \(entry.widgetFace.id)") // Debugging
            }
    }
}
