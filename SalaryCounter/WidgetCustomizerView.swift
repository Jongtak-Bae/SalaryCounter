import SwiftUI

struct WidgetCustomizerView: View {
    @ObservedObject var viewModel: WidgetCustomizerViewModel
    let allStyles: [WidgetStyle]

    @Binding var currentCenterID: String

    var body: some View {
        VStack(spacing: 0) {
            CarouselView(
                styles: allStyles,
                selectedStyleID: $currentCenterID,
                viewModel: viewModel
            )

            .frame(height: 200)

            Divider().padding(.vertical, 8)

            if let centeredStyle = allStyles.first(where: { $0.id == currentCenterID }) {
                CustomizationPanel(
                    style: centeredStyle,
                    customizations: viewModel.binding(for: centeredStyle.id)
                  
                )
                
            }
        }
        .onAppear {
            if currentCenterID.isEmpty {
                currentCenterID = viewModel.selectedStyleID
            }
            viewModel.loadCustomizations(for: viewModel.selectedStyleID)
        }
        .onDisappear {
            viewModel.saveCustomizations(for: viewModel.selectedStyleID)
            print("selectedStyle is \(viewModel.selectedStyleID)")
        }
    }
}





//MARK: - A horizontally scrollable carousel view that snaps cards to center.
struct CarouselView: View {
    let styles: [WidgetStyle]
    @Binding var selectedStyleID: String
    @ObservedObject var viewModel: WidgetCustomizerViewModel

    private let cardWidth: CGFloat = 180
    private let spacing: CGFloat = 20

    var body: some View {
        GeometryReader { outerProxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: spacing) {
                    ForEach(styles) { style in
//                        let customizations = viewModel.customizationsPerStyle[style.id] ?? WidgetCustomizations() // set customization to each preview based on it's styleID
                        CarouselItemContainer(
                            style: style,
                            selectedStyleID: $selectedStyleID,
                            viewModel: viewModel,
                            screenMidX: outerProxy.frame(in: .global).midX,
                            cardWidth: cardWidth
                        )
                        .frame(width: cardWidth, height: cardWidth)
                    }
                }
                .padding(.horizontal, (outerProxy.size.width - cardWidth) / 2)
            }
//            .onAppear {
//                if selectedStyleID.isEmpty, let first = styles.first {
//                    selectedStyleID = first.id
//                }
//            }
            .scrollTargetBehavior(.viewAligned)
            .scrollTargetLayout()
            .contentMargins(10, for: .scrollContent)
        }
        .frame(height: cardWidth + 20)
    }
}


// MARK: - CarouselItemContainer. This view handles centering logic and selection:

struct CarouselItemContainer: View {
    let style: WidgetStyle
    @Binding var selectedStyleID: String
    @ObservedObject var viewModel: WidgetCustomizerViewModel
    let screenMidX: CGFloat
    let cardWidth: CGFloat

    var body: some View {
        GeometryReader { geo in
            let midX = geo.frame(in: .global).midX
            let distance = abs(midX - screenMidX)

            CarouselItemView(
                style: style,
                viewModel: viewModel,
                isSelected: selectedStyleID == style.id
            
            )
            .onAppear {
                if selectedStyleID.isEmpty && distance < 10 {
                    selectedStyleID = style.id
                }
            }
            .onChange(of: distance) {
                if distance < 20 {
                    selectedStyleID = style.id
                }
            }
        }
    }
}



struct CarouselItemView: View {
    let style: WidgetStyle
    @ObservedObject var viewModel: WidgetCustomizerViewModel
    let isSelected: Bool
    



    var body: some View {
        WidgetPreviewView(style: style, viewModel: viewModel)
            .frame(width: 180, height: 180)
            .cornerRadius(12)
            .shadow(radius: 4)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
    }
}

struct CustomizationPanel: View {
    let style: WidgetStyle
    @Binding var customizations: WidgetCustomizations

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if style.supportsBackground {
                    ColorSwatchPicker(selected: $customizations.backgroundColor)
                        .onTapGesture {
                            print("current customzation is \(customizations)")
                        }

                }

                if style.supportsFont {
                    Picker("Font", selection: $customizations.font) {
                        ForEach(FontOption.allCases, id: \.self) { font in
                            Text(font.rawValue.capitalized).tag(font)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                if style.supportsProgressShape {
                    Picker("Progress Shape", selection: $customizations.progressShape) {
                        ForEach(ProgressShape.allCases, id: \.self) { shape in
                            Text(shape.rawValue.capitalized).tag(shape)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
            }
            .padding()
        }
    }
}


struct ColorSwatchPicker: View {
    @Binding var selected: ColorOption

    let options = ColorOption.allCases

    var body: some View {
        VStack(alignment: .leading) {
            Text("Background Color").font(.headline)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 12) {
                ForEach(options, id: \.self) { option in
                    Circle()
                        .fill(option.color)
                        .frame(width: 40, height: 40)
                        .overlay(
                            Circle()
                                .stroke(selected == option ? Color.primary : .clear, lineWidth: 2)
                        )
                        .onTapGesture {
                            selected = option
                        }
                }
            }
        }
    }


}

// MARK: - Preview
#Preview {
    let allStyles = WidgetStyle.sampleStyles
    let viewModel = WidgetCustomizerViewModel(allStyles: allStyles, defaultStyleID: "style1")

    return WidgetCustomizerView(
        viewModel: viewModel,
        allStyles: allStyles,
        currentCenterID: .constant("style1")
    )
}
