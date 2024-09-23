import SwiftUI

struct ProgressBar: View {
    var progress: CGFloat // Value between 0 and 1

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Background bar
                Rectangle()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .opacity(0.3)
                    .foregroundColor(Color.gray.opacity(0.5))
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.white.opacity(0.2), lineWidth: 1) // Border for the background
                                        
                                   )
                  
                // Foreground bar (progress)
                Rectangle()
                    .frame(width: geo.size.width * progress, height: geo.size.height)
                    .foregroundColor(Color(hex: 0xC0F529))
                    .animation(.linear, value: progress) // Optional animation
            }
            .clipShape(RoundedRectangle(cornerRadius: 10)) // Clip the entire ZStack to rounded corners
            
        }
        
    }
}



struct ProgressBar_Previews: PreviewProvider {
    static var previews: some View {
        ProgressBar(progress: 0.5)
            .preferredColorScheme(.dark)
    }
}
