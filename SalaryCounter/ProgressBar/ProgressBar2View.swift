import SwiftUI

struct ProgressBar2: View {
    var width: CGFloat
    var progress: CGFloat // Value between 0 and 1
   
    
    
    var body: some View {
        ZStack(alignment: .leading) {
            // Background bar
            Rectangle()
                .frame(width: width, height: 2)
               
                .foregroundColor(Color.white.opacity(0.2))
                .cornerRadius(10)
               
              
            
            // Foreground bar (progress)
            Rectangle()
                .frame(width: progress * width, height: 4)
                .cornerRadius(10)
                .foregroundColor(Color.white)
                .animation(.linear, value: progress) // Optional animation
            
            // Circle at the end of the progress bar
                        Circle()
                            .stroke(.white, lineWidth: 5)
                            .fill(Color(hex: 0xFFA487))
                            .frame(width: 5, height: 5)
                            
                            .foregroundColor(Color.white)
                            .offset(x: progress * width - 5) // Adjusting position to be at the end of the bar
                            .animation(.linear, value: progress) // Animates with the progress
        }
        
    }
}


struct ProgressBar2_Previews: PreviewProvider {
    static var previews: some View {
        ProgressBar2(width: 75, progress: 0.5)
            .preferredColorScheme(.dark)
    }
}

