//
//  CustomWidgetView.swift
//  MotivCount
//
//  Created by Jeong on 2024-10-11.
//

import SwiftUI

struct CustomWidgetView: View {
    @Environment(\.presentationMode) var presentationMode
    @Binding var widgetName: String
    // Available colors
    let colors: [Color] = [Color(hex: 0x15A2AD), Color(hex: 0x7F7DFF), Color(hex: 0x8A56DE), Color(hex: 0x46C527), Color(hex: 0xE87645), Color.black]
    // State variable to track the selected color
    @Binding var selectedColor: Color
    
    let columns = [
        GridItem(.flexible(), spacing: 8), // First column
        GridItem(.flexible(), spacing: 8), // Second column
        GridItem(.flexible())  // Third column
    ]
    // MARK: - Body
    var body: some View {
        NavigationView{ // the toolbar won't appear if it is not inside navigationView
            VStack {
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
                    widgetFace: WidgetFace(id: widgetName)
                )
                )
                .frame(width: 158, height: 158)
                .containerBackground(AnyShapeStyle(Color.clear), for: .widget)
                .background(
                    LinearGradient(colors: [selectedColor], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .cornerRadius(21)
                .padding(.top, 48)
                .padding(.bottom, 48)
                
                Divider()
                
                colorOptions
                
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(Color("Primary"))
                        
                    }
                }
            }
        }
        .onAppear {
            // Load previously selected color for this widget type
            if let savedColor = loadSelectedColor(for: widgetName) {
                selectedColor = savedColor
            }
        }
        
    }
    // MARK: - SubView
    
    
    private var colorOptions: some View {
        Group {
            Text("Background Color")
                .padding()
                .foregroundStyle(Color("Secondary"))
            // List of color options presented as circles
            if widgetName != "Gold Coin" && widgetName != "Vintage" && widgetName != "Game Life" && widgetName != "CLI" {
                LazyVGrid(columns: columns, spacing: 24) {
                    ForEach(colors, id: \.self) { color in
                        ZStack {
                            Circle()
                                .fill(color)
                                .frame(width: 50, height: 50)
                                .padding(5)
                                .overlay(
                                    Circle()
                                        .stroke(Color("Primary"), lineWidth: areColorsEqual(selectedColor, color) ? 4 : 0) // Border for selected circle
                                )
                            
                            // Checkmark overlay if this color is selected
                            if areColorsEqual(selectedColor, color) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.white) // You can customize this color
                                    .font(.system(size: 20, weight: .bold)) // Adjust size and weight
                            }
                        }
                        .onTapGesture {
                            // Update the selected color when a circle is tapped
                            selectedColor = color
                            saveSelectedColor(color: color, for: widgetName)
                        }
                    }
                }
                
                .padding()
                Spacer()
                //default colour option
                Button(action: {
                    resetBgToDefault()
                    
                }, label: {
                    Text("Reset to Default")
                        .foregroundStyle(.blue)
                    
                })
            } else {
                Text("This style doesn't support changing background")
                    .foregroundStyle(Color("Secondary"))
                    .padding()
                Spacer()
            }
        }
        
        
    }
    
    // MARK: - Functions
    // Save the selected color for a specific widget type
    func saveSelectedColor(color: Color, for widgetName: String) {
        let uiColor = UIColor(color)
        if let colorComponents = uiColor.cgColor.components {
            UserDefaults(suiteName: "group.salarycounter")?.set(colorComponents, forKey: "backgroundColor_\(widgetName)")
            //print("Saved color for \(widgetName): \(colorComponents)") // Debugging
        }
    }
    
    // Load the saved color for a specific widget type
    func loadSelectedColor(for widgetName: String) -> Color? {
        if let colorComponents = UserDefaults(suiteName: "group.salarycounter")?.object(forKey: "backgroundColor_\(widgetName)") as? [CGFloat],
           colorComponents.count >= 3 { // Ensure we have RGB components
            return Color(UIColor(red: colorComponents[0], green: colorComponents[1], blue: colorComponents[2], alpha: colorComponents.count == 4 ? colorComponents[3] : 1))
        }
        return nil
    }
    
    
    // Compare if two colors are the same
    func areColorsEqual(_ color1: Color, _ color2: Color) -> Bool {
        guard let components1 = UIColor(color1).cgColor.components,
              let components2 = UIColor(color2).cgColor.components else {
            return false
        }
        
        return components1 == components2
    }
    
    func resetBgToDefault(){
        if let defalutColor = WidgetBackground.defaultColorsForWidgetFace(widgetName).first {
            selectedColor = defalutColor
            saveSelectedColor(color: defalutColor, for: widgetName)
        }
        
    }
    
}

#Preview {
    CustomWidgetView(widgetName: .constant("Progress Bar"), selectedColor: .constant(.green))
}
