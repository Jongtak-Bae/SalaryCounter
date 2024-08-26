//
//  SalaryCounterWidgetView.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-08-25.
//

import SwiftUI
import WidgetKit

struct SalaryCounterWidgetView: View,Identifiable {
    
    var entry: SalaryCounterWidgetEntry
    var id = UUID()
    var name: String
    

    
    private var localCurrencySymbol: String? {
       
        getLocalCurrencySymbol()
        
    }
    
    var body: some View {
        
        VStack() {
            
            switch name {
            case "Progress Ring":
                VStack(spacing: 4){
                    if entry.showCongratulations {
                        Text("🎉")
                        Text("Congrats! Today you earned")
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Text(localCurrencySymbol ?? "$")
                            .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                            .fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
                            .foregroundColor(.white)
                        + Text((String(format: "%.2f", entry.currentEarned)))
                            .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                            .fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
                            .foregroundColor(.white)
                        
                    } else {
                        Text("You have earned")
                            .font(.subheadline)
                            .padding(.top,20)
                            .foregroundColor(.white.opacity(0.8))
                        //.background(.blue)
                        Text(localCurrencySymbol ?? "$")
                            .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                            .fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
                            .foregroundColor(.white)
                        + Text((String(format: "%.2f", entry.currentEarned)))
                            .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                            .fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
                            .foregroundColor(.white)
                        //.background(.yellow)
                        ZStack {
                            CircularProgressView(progress: entry.progress/2, startColor: .yellow, endColor: .yellow)
                                .frame(width: 124, height: 80)
                                .offset(y:10)
                                .unredacted()
                            //.background(.red)
                            Text(Image(systemName: "sun.max.fill"))
                                .font(.footnote)
                                .foregroundColor(.white.opacity(0.4))
                                .unredacted()
                            
                        }
                        
                        
                    }
                }
              
            case "Money Money":
                VStack {
                    let columns = [
                        GridItem(.adaptive(minimum: 20))//min size to fit the emojis
                    ]
                    if entry.showCongratulations {
                        Text("🎉")
                        Text("Congrats! Today you earned")
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        Text(localCurrencySymbol ?? "$")
                            .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                            .fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
                            .foregroundColor(.white)
                        
                        + Text((String(format: "%.2f", entry.currentEarned)))
                            .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                            .fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
                            .foregroundColor(.white)
                    } else {
                        
                        VStack(alignment: .leading){
                            Text("You have earned")
                                .font(.footnote)
                                .foregroundColor(.white.opacity(0.6))
                            
                       
                            Text(localCurrencySymbol ?? "$")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            + Text((String(format: "%.2f", entry.currentEarned)))
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                          
                            LazyVGrid(columns: columns, spacing: 0) {
                                
                                ForEach(0..<Int((entry.progress*8).rounded()), id: \.self){ _ in
                                    Text("💵")}
                                .font(.title2)
                            }
                            
                        }.padding(.horizontal)
                        
                        
                    }
                }
               
                
            case "Progress Dot":
                VStack {
                   
                    if entry.showCongratulations {
                        Text("🎉")
                        Text("Congrats! Today you earned")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                        Text(localCurrencySymbol ?? "$")
                            .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                            .fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
                            .foregroundColor(.white.opacity(0.9))
                        + Text((String(format: "%.2f", entry.currentEarned)))
                            .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                            .fontWeight(/*@START_MENU_TOKEN@*/.bold/*@END_MENU_TOKEN@*/)
                            .foregroundColor(.white.opacity(0.8))
                    } else {
                        let columns = [
                            GridItem(.adaptive(minimum: 6))//min size to fit the emojis
                        ]
                        
                        VStack(alignment: .leading){
                            Text("You have earned")
                                .font(.footnote)
                                .foregroundColor(.white.opacity(0.6))
                            
                       
                            Text(localCurrencySymbol ?? "$")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white.opacity(0.9))
                            + Text((String(format: "%.2f", entry.currentEarned)))
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white.opacity(0.9))
                          
                            LazyVGrid(columns: columns, spacing: 0) {
                                
                                ForEach(0..<18 ){ i in
                                    if i < Int(entry.progress*18.rounded()){
                                        Circle()
                                            .foregroundColor(.white)
                                            .frame(width: 10, height: 20)
                                    }else {
                                        Circle()
                                            .foregroundColor(.white.opacity(0.5))
                                            .frame(width: 10, height: 20)
                                    }
                                   
                                    
                                }
                                
                            }
                            
                        }.padding(.horizontal)
                        
                        
                    }
                }
 
                
            default:
                ZStack(alignment: .center){
                    
                    Image(systemName: "square.and.pencil")
                        .font(.title)
                        .offset(y:-20)
//                        .foregroundColor(Color("Secondary"))
                    Text("Tap and hold to edit")
                        .multilineTextAlignment(.center)
                        .offset(y:20)
                        //.foregroundColor(.blue)
                        .padding()
                }
                .unredacted()// without this, the widget will be redacted in widget gallery
                
            }
            
        }
       
       
    }
    
    private func getLocalCurrencySymbol() -> String? {
        let locale = Locale.current
        let localCurrencySymbol = locale.currencySymbol
    
        return localCurrencySymbol
     
    }
    
}
