import SwiftUI

struct SmoothBulgedRectangle: Shape {
    var bulgeAmount: CGFloat // Controls the bulge amount
    var cornerRadius: CGFloat // Corner radius

    func path(in rect: CGRect) -> Path {
        var path = Path()

        // Ensure the bulge does not exceed half the height
        let adjustedBulge = min(bulgeAmount, (rect.height / 2) - cornerRadius)

        // Start at the top left corner
        path.move(to: CGPoint(x: rect.minX + cornerRadius, y: rect.minY + adjustedBulge))

        // Top edge with smooth bulge
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.minY - adjustedBulge), // Bulge peak
            control: CGPoint(x: rect.minX, y: rect.minY) // Control point for smoothness
        )

        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - cornerRadius, y: rect.minY + adjustedBulge),
            control: CGPoint(x: rect.maxX, y: rect.minY) // Control point for smoothness
        )

        // Top right corner
        path.addArc(center: CGPoint(x: rect.maxX - cornerRadius, y: rect.minY + cornerRadius),
                    radius: cornerRadius,
                    startAngle: .degrees(0),
                    endAngle: .degrees(90),
                    clockwise: false)

        // Right edge
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - cornerRadius - adjustedBulge))

        // Bottom right corner
        path.addArc(center: CGPoint(x: rect.maxX - cornerRadius, y: rect.maxY - cornerRadius),
                    radius: cornerRadius,
                    startAngle: .degrees(90),
                    endAngle: .degrees(180),
                    clockwise: false)

        // Bottom edge with smooth bulge
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY + adjustedBulge), // Bulge peak
            control: CGPoint(x: rect.maxX, y: rect.maxY) // Control point for smoothness
        )

        path.addQuadCurve(
            to: CGPoint(x: rect.minX + cornerRadius, y: rect.maxY - adjustedBulge),
            control: CGPoint(x: rect.minX, y: rect.maxY) // Control point for smoothness
        )

        // Bottom left corner
        path.addArc(center: CGPoint(x: rect.minX + cornerRadius, y: rect.maxY - cornerRadius),
                    radius: cornerRadius,
                    startAngle: .degrees(180),
                    endAngle: .degrees(270),
                    clockwise: false)

        // Left edge
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + cornerRadius + adjustedBulge))

        // Top left corner
        path.addArc(center: CGPoint(x: rect.minX + cornerRadius, y: rect.minY + cornerRadius),
                    radius: cornerRadius,
                    startAngle: .degrees(270),
                    endAngle: .degrees(360),
                    clockwise: false)

        path.closeSubpath() // Close the path

        return path
    }
}
