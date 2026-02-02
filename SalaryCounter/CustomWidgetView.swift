//
//  CustomWidgetView.swift
//  MotivCount
//
//  Created by Jeong on 2024-10-11.
//

import SwiftUI
import WidgetKit

struct CustomWidgetView: View {
    @Environment(\.presentationMode) var presentationMode
    @Binding var widgetName: String
    // State variable to track the selected theme
    @State private var selectedTheme: WidgetTheme?
    @Binding var selectedColor: Color

    var onDelete: (() -> Void)?
    var canDelete: Bool = true

    // MARK: - Body
    var body: some View {
        NavigationView{ // the toolbar won't appear if it is not inside navigationView
            VStack(spacing: 0) {
                // Widget name title
                Text(NSLocalizedString(widgetName, comment: ""))
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primary)
                    .padding(.top, 24)
                    .padding(.bottom, 32)

                // The widget preview
                SalaryCounterWidgetView(entry: SalaryCounterWidgetEntry(
                    date: Date(),
                    isPremium:false,
                    isOff: false,
                    startTime: Date(),
                    endTime: Date(),
                    currentEarned: 20.0,
                    progress: 0.5,
                    showCongratulations: false,
                    widgetFace: WidgetFace(id: widgetName),
                    forceDefaultTheme: false
                )
                )
                .frame(width: 158, height: 158)
                .background(
                    Group {
                        if let theme = selectedTheme {
                            theme.colors(for: widgetName).backgroundView()
                        } else {
                            WidgetTheme.defaultTheme(for: widgetName).colors(for: widgetName).backgroundView()
                        }
                    }
                )
                .cornerRadius(28)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 4)
                .scaleEffect(1.3)
                .padding(.bottom, 40)

                Divider()
                    .padding(.horizontal)

                colorOptions

                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(Color.primary.opacity(0.6))
                            .frame(width: 32, height: 32)
                            .background(Color.primary.opacity(0.08))
                            .clipShape(Circle())
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(role: .destructive, action: {
                            if canDelete {
                                onDelete?()
                                presentationMode.wrappedValue.dismiss()
                            }
                        }) {
                            Label("Delete Widget", systemImage: "trash")
                        }
                        .disabled(!canDelete)
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundStyle(Color("Primary"))
                    }
                }
            }
        }
        .onAppear {
            // Load previously selected theme for this widget type
            if let savedTheme = loadSelectedTheme(for: widgetName) {
                selectedTheme = savedTheme
                selectedColor = savedTheme.colors(for: widgetName).background
            } else {
                // No saved theme, check for legacy color
                if let savedColor = loadSelectedColor(for: widgetName) {
                    selectedColor = savedColor
                } else {
                    // No saved theme or color, use first available theme as default
                    let firstTheme = WidgetTheme.availableThemes(for: widgetName).first ?? .theme1
                    selectedTheme = firstTheme
                    selectedColor = firstTheme.colors(for: widgetName).background
                }
            }
        }

    }
    // MARK: - SubView
    
    
    private var colorOptions: some View {
        Group {
            // List of theme options - now available for ALL widgets
            let availableThemes = WidgetTheme.availableThemes(for: widgetName)

            HStack(spacing: 32) {
                ForEach(availableThemes) { theme in
                    let themeColors = theme.colors(for: widgetName)
                    let isSelected = selectedTheme == theme

                    ZStack {
                        Circle()
                            .fill(themeColors.previewColor)
                            .frame(width: 52, height: 52)
                            .overlay(
                                Circle()
                                    .strokeBorder(Color.black, lineWidth: isSelected ? 6 : 0)
                            )

                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                                .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                        }
                    }
                    .onTapGesture {
                        selectedTheme = theme
                        selectedColor = themeColors.background
                        saveSelectedTheme(theme: theme, for: widgetName)
                    }
                }
            }
            .padding(.top, 32)
            .padding(.horizontal)
        }
    }
    
    // MARK: - Functions
    // Save the selected theme for a specific widget type
    func saveSelectedTheme(theme: WidgetTheme, for widgetName: String) {
        UserDefaults(suiteName: "group.salarycounter")?.set(theme.rawValue, forKey: "widgetTheme_\(widgetName)")
        // Save theme colors for widget to use
        let themeColors = theme.colors(for: widgetName)
        let uiColor = UIColor(themeColors.background)
        if let colorComponents = uiColor.cgColor.components {
            UserDefaults(suiteName: "group.salarycounter")?.set(colorComponents, forKey: "backgroundColor_\(widgetName)")
        }
        WidgetCenter.shared.reloadAllTimelines()
    }

    // Load the saved theme for a specific widget type
    func loadSelectedTheme(for widgetName: String) -> WidgetTheme? {
        if let themeRawValue = UserDefaults(suiteName: "group.salarycounter")?.string(forKey: "widgetTheme_\(widgetName)"),
           let theme = WidgetTheme(rawValue: themeRawValue) {
            return theme
        }
        return nil
    }

    // Legacy: Save the selected color for a specific widget type
    func saveSelectedColor(color: Color, for widgetName: String) {
        let uiColor = UIColor(color)
        if let colorComponents = uiColor.cgColor.components {
            UserDefaults(suiteName: "group.salarycounter")?.set(colorComponents, forKey: "backgroundColor_\(widgetName)")
        }
    }

    // Legacy: Load the saved color for a specific widget type
    func loadSelectedColor(for widgetName: String) -> Color? {
        if let colorComponents = UserDefaults(suiteName: "group.salarycounter")?.object(forKey: "backgroundColor_\(widgetName)") as? [CGFloat],
           colorComponents.count >= 3 { // Ensure we have RGB components
            return Color(UIColor(red: colorComponents[0], green: colorComponents[1], blue: colorComponents[2], alpha: colorComponents.count == 4 ? colorComponents[3] : 1))
        }
        return nil
    }
    
    
    // Compare if two colors are the same
    func areColorsEqual(_ color1: Color, _ color2: Color) -> Bool {
        let uiColor1 = UIColor(color1)
        let uiColor2 = UIColor(color2)

        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0

        uiColor1.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        uiColor2.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)

        return abs(r1 - r2) < 0.01 && abs(g1 - g2) < 0.01 && abs(b1 - b2) < 0.01 && abs(a1 - a2) < 0.01
    }
    
    func resetBgToDefault(){
        // Clear theme selection
        selectedTheme = nil
        UserDefaults(suiteName: "group.salarycounter")?.removeObject(forKey: "widgetTheme_\(widgetName)")
        UserDefaults(suiteName: "group.salarycounter")?.removeObject(forKey: "backgroundColor_\(widgetName)")

        // Reset to default widget color from default theme
        let defaultTheme = WidgetTheme.defaultTheme(for: widgetName)
        selectedColor = defaultTheme.colors(for: widgetName).background

        WidgetCenter.shared.reloadAllTimelines()
    }
    
}

#Preview {
    CustomWidgetView(
        widgetName: .constant("Progress Bar"),
        selectedColor: .constant(.green),
        onDelete: {
            print("Widget deleted")
        },
        canDelete: true
    )
}
