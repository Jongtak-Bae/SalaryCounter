import SwiftUI

struct CircularProgressView: View {
    var progress: CGFloat
    var startColor: Color
    var endColor: Color
    var trackColor: Color

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Circle()
                    .trim(from: 0, to: 0.5)
                    
                    .stroke(trackColor, lineWidth: 5)
              
                    
                    .frame(width: geometry.size.width, height: geometry.size.width)
                    .rotationEffect(Angle(degrees: 180))
                    
                 
                    
                   
                //.background(.red)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        AngularGradient(gradient: Gradient(colors: [startColor, endColor]), center: .center),
                        style: StrokeStyle(lineWidth: 5, lineCap: .round)
                    )
                
                    .frame(width: geometry.size.width, height: geometry.size.width)
                    .rotationEffect(Angle(degrees: 180))
                    
                    //.background(.green.opacity(0.3))
                    
                   
            }
          
        
            
            
        }
        .padding(5)
        .aspectRatio(2, contentMode: .fit)
        .clipped()
    }
}

struct CircularProgressView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            CircularProgressView(progress: 0.1, startColor: .yellow, endColor: .yellow, trackColor: .white.opacity(0.2))
                .previewLayout(.sizeThatFits)
                .padding()
                .previewDisplayName("10% Progress")
            
            CircularProgressView(progress: 0.3, startColor: .yellow, endColor: .yellow, trackColor: .white.opacity(0.2))
                .previewLayout(.sizeThatFits)
                .padding()
                .previewDisplayName("30% Progress")
            
            CircularProgressView(progress: 0.75, startColor: .yellow, endColor: .yellow, trackColor: .white.opacity(0.2))
                .previewLayout(.sizeThatFits)
                .padding()
                .previewDisplayName("75% Progress")
            
            CircularProgressView(progress: 1.0, startColor: .yellow, endColor: .yellow, trackColor: .white.opacity(0.2))
                .previewLayout(.sizeThatFits)
                .padding()
                .previewDisplayName("100% Progress")
        }
        .background(.blue)
    }
}
