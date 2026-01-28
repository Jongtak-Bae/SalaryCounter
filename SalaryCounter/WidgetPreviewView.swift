import SwiftUI
import WidgetKit

struct WidgetPreviewView: View {
    let style: WidgetStyle
    @ObservedObject var viewModel: WidgetCustomizerViewModel
    
    private var customizations: WidgetCustomizations {
        // Ensure you're getting the correct customizations for the selected styleID from the view model
        viewModel.customizationsPerStyle[style.id] ?? WidgetCustomizations()
    }
    
    private var font: Font {
        switch customizations.font {
        case .system:
            return .body
        case .rounded:
            return .system(.body, design: .rounded)
        case .monospaced:
            return .system(.body, design: .monospaced)
        }
    }
    
    private var backgroundColor: Color {
        switch customizations.backgroundColor {
        case .blue: return .blue
        case .green: return .green
        case .red: return .red
        case .yellow: return .yellow
        case .custom1:
            return .black
        case .custom2:
            return    .gray
        }
    }
    
    var body: some View {
        VStack {
            Text("Preview")
        }
        .frame(width: 180, height: 180)
        .background(customizations.backgroundColor.color)
        .font(font) // Apply font customization
        .padding()
    }
    
    
    // Displays the selected progress shape
    @ViewBuilder
    private var progressView: some View {
        switch customizations.progressShape {
        case .circle:
            Circle()
                .strokeBorder(lineWidth: 8)
                .foregroundColor(.green)
                .frame(width: 60, height: 60)
        case .bar:
            Rectangle()
                .fill(Color.green)
                .frame(width: 80, height: 12)
                .cornerRadius(4)
        case .ring:
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 8)
                Circle()
                    .trim(from: 0, to: 0.7)
                    .stroke(Color.green, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            .frame(width: 60, height: 60)
        }
    }
    
   
    
//    
//    @ViewBuilder
//    private func progressRingView() -> some View {
//        VStack(spacing: 4) {
//            if !entry.isOff {
//                if entry.showCongratulations {
//                    congratulationsView()
//                } else {
//                    Spacer()
//                    Text("You have earned")
//                        .font(.subheadline)
//                        .foregroundColor(.white.opacity(0.8))
//                    
//                    earnedTextView(font: .system(size: 36))
//                    progressRing()
//                }
//            }else {
//                ZStack{
//                    
//                    Text("Day off")
//                        .foregroundColor(.white.opacity(0.6))
//                        .font(.title2)
//                        .fontWeight(.semibold)
//                        .offset(y: -10)
//                    Circle()
//                        .stroke(Color.white.opacity(0.2), lineWidth: 5)
//                    Image(systemName: "face.smiling.inverse")
//                        .foregroundColor(.white.opacity(0.6))
//                        .offset(y: 24)
//                    
//                }
//                
//                .padding()
//                
//            }
//            
//        }
//    }
//    
//    @ViewBuilder
//    private func congratulationsView() -> some View {
//        VStack(){
//            Text("🎉")
//            Text("Congrats! Today you earned")
//                .font(.subheadline)
//                .foregroundColor(.white.opacity(0.5))
//                .multilineTextAlignment(.center)
//            earnedTextView()
//        }
//    }
//    
//    @ViewBuilder
//    private func earnedTextView(font: Font = .largeTitle) -> some View {
//        Text(localCurrencySymbol ?? "$")
//            .font(font)
//            .fontWeight(.medium)
//            .foregroundColor(.white)
//        + Text(String(format: "%.2f", entry.currentEarned))
//            .font(font)
//            .fontWeight(.medium)
//            .foregroundColor(.white)
//    }
//    
//    @ViewBuilder
//    private func progressRing() -> some View {
//        ZStack {
//            CircularProgressView(progress: entry.progress / 2, startColor: Color(hex: 0xFCF438), endColor: Color(hex: 0xFCF438))
//                .frame(maxWidth: 140)
//                //.offset(y: 16)
//            Text(Image(systemName: "sun.max.fill"))
//                .font(.footnote)
//                .foregroundColor(.white.opacity(0.4))
//                .offset(y: -16)
//        }
//    }
//    
//    private var localCurrencySymbol: String? {
//        getLocalCurrencySymbol()
//    }

}

// MARK: - Preview
#Preview {
    let sampleStyle = WidgetStyle(
        _id: "style1",
        name: "Classic",
        supportsBackground: true,
        supportsFont: true,
        supportsProgressShape: true
    )
    let allStyles = WidgetStyle.sampleStyles
    let viewModel = WidgetCustomizerViewModel(allStyles: allStyles, defaultStyleID: "style1")

    return WidgetPreviewView(style: sampleStyle, viewModel: viewModel)
        .previewLayout(.sizeThatFits)
        .padding()
}
