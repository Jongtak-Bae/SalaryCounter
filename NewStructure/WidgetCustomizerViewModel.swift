import SwiftUI

class WidgetCustomizerViewModel: ObservableObject {
    @Published var selectedStyleID: String
    @Published var customizationsPerStyle: [String: WidgetCustomizations]
    private let customizationKeyPrefix = "WidgetCustomization_"

    init(allStyles: [WidgetStyle], defaultStyleID: String) {
        self.selectedStyleID = defaultStyleID
        self.customizationsPerStyle = allStyles.reduce(into: [:]) { dict, style in
            dict[style.id] = WidgetCustomizations()  // Initialize default customizations for each style
        }
        print("init viewModel")
        
    }

    func binding(for styleID: String) -> Binding<WidgetCustomizations> {
        ensureCustomizationExists(for: styleID)
        return Binding(
            get: {
                self.customizationsPerStyle[styleID]!  // Ensure the customization exists
            },
            set: {
                self.customizationsPerStyle[styleID] = $0
            }
        )
    }

    func ensureCustomizationExists(for styleID: String) {
        if customizationsPerStyle[styleID] == nil {
            customizationsPerStyle[styleID] = WidgetCustomizations()
        }
    }
    
    
    // Method to save customizations for a given style
    func saveCustomizations(for styleID: String) {
        guard let customizations = customizationsPerStyle[styleID] else { return }
        
        // Convert customizations to Data and save them to UserDefaults
        if let encoded = try? JSONEncoder().encode(customizations) {
            UserDefaults.standard.set(encoded, forKey: customizationKeyPrefix + styleID)
        }
    }
    
    // Method to load customizations from UserDefaults
    func loadCustomizations(for styleID: String) {
        let key = "customizations_\(styleID)"
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(WidgetCustomizations.self, from: data) {
            customizationsPerStyle[styleID] = decoded
        } else {
            // If not found, initialize with default
            customizationsPerStyle[styleID] = WidgetCustomizations()
        }
    }


}



// MARK: - helpers

enum ColorOption: String, Codable, CaseIterable, Equatable, ShapeStyle{
    case red, green, blue, yellow, custom1, custom2
    
    var color: Color {
        switch self {
        case .red:     return Color(red: 0.9, green: 0.2, blue: 0.2)
        case .green:   return Color(red: 0.2, green: 0.7, blue: 0.3)
        case .blue:    return Color(red: 0.2, green: 0.4, blue: 0.9)
        case .yellow:  return Color(red: 1.0, green: 0.85, blue: 0.1)
        case .custom1: return Color(red: 0.8, green: 0.4, blue: 0.6)
        case .custom2: return Color(red: 0.3, green: 0.9, blue: 0.7)
        }
    }
}

// Enum for available fonts
enum FontOption: String, Codable, CaseIterable {
    case system
    case rounded
    case monospaced
}

// Enum for different progress bar shapes
enum ProgressShape: String,Codable, CaseIterable {
    case circle
    case bar
    case ring
}

// Holds all customizable properties for a widget
struct WidgetCustomizations: Codable, Equatable{
    var backgroundColor: ColorOption = .blue
    var font: FontOption = .system
     var progressShape: ProgressShape = .circle
}

// Dummy WidgetStyle struct with support flags
struct WidgetStyle: Identifiable, Hashable {
    var id: String { _id }
    let _id: String
    let name: String
    let supportsBackground: Bool
    let supportsFont: Bool
    let supportsProgressShape: Bool
    
    static let sampleStyles: [WidgetStyle] = [
        WidgetStyle(_id: "style1", name: "Classic", supportsBackground: true, supportsFont: true, supportsProgressShape: true),
        WidgetStyle(_id: "style2", name: "Minimal", supportsBackground: false, supportsFont: true, supportsProgressShape: false),
        WidgetStyle(_id: "style3", name: "Ringed", supportsBackground: true, supportsFont: false, supportsProgressShape: true),
    ]
}
