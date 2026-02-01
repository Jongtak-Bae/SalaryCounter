import SwiftUI

// Trapezoid shape for progress bar with sloping end
struct TrapezoidShape: Shape {
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()

        guard progress > 0 else { return path }

        let height = rect.height
        let slopeWidth = height * 0.3 // Slope width is 30% of height

        // Calculate the middle point position based on progress
        let middleX = rect.width * progress

        // Calculate top and bottom X positions
        // The middle point is at middleX, so we offset by half the slope
        let topX = middleX + (slopeWidth / 2)
        let bottomX = middleX - (slopeWidth / 2)

        // Build the trapezoid path
        path.move(to: CGPoint(x: 0, y: 0)) // Top-left
        path.addLine(to: CGPoint(x: max(0, topX), y: 0)) // Top-right (sloped edge top)
        path.addLine(to: CGPoint(x: max(0, bottomX), y: height)) // Bottom-right (sloped edge bottom)
        path.addLine(to: CGPoint(x: 0, y: height)) // Bottom-left
        path.closeSubpath()

        return path
    }
}

struct ProgressBar: View {
    var progress: CGFloat // Value between 0 and 1
    var progressColor: Color
    var progressGradient: [Color]? = nil // Optional gradient colors

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Background bar (unchanged)
                Rectangle()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .opacity(0.3)
                    .foregroundColor(Color.gray.opacity(0.5))
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )

                // Foreground bar (trapezoid with sloping end)
                TrapezoidShape(progress: progress)
                    .foregroundStyle(
                        progressGradient != nil && progressGradient!.count >= 2
                            ? AnyShapeStyle(LinearGradient(
                                colors: progressGradient!,
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            : AnyShapeStyle(progressColor)
                    )
                    .animation(.linear, value: progress)
            }
            .clipShape(RoundedRectangle(cornerRadius: 10)) // Clip the entire ZStack to rounded corners
        }
    }
}

struct ProgressBar_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            ProgressBar(progress: 0.3, progressColor: .yellow)
                .frame(height: 44)
            ProgressBar(progress: 0.5, progressColor: .green)
                .frame(height: 44)
            ProgressBar(progress: 0.8, progressColor: .blue)
                .frame(height: 44)
        }
        .padding()
        .preferredColorScheme(.dark)
    }
}
