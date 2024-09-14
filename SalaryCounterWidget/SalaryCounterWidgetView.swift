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
    
    private var currentEarnedInt: String {
        let currentEarned = entry.currentEarned // Replace with your actual value
        let formattedString = String(format: "%.2f", currentEarned)
        
        // Separate the whole part and the decimal part
        let components = formattedString.split(separator: ".")
        let wholePartString = String(components[0]) // This is the part before the decimal
        return wholePartString
    }
    
    private var currentEarnedDecimal: String {
        let currentEarned = entry.currentEarned // Replace with your actual value
        let formattedString = String(format: "%.2f", currentEarned)
        
        // Separate the whole part and the decimal part
        let components = formattedString.split(separator: ".")
        let decimalPartString = String(components[1]) //  // This is the part after the decimal (2 digits)
        return decimalPartString
    }
    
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
                            .foregroundColor(.white.opacity(0.8))
                        
                        Text(localCurrencySymbol ?? "$")
                            .font(.largeTitle)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                        + Text((String(format: "%.2f", entry.currentEarned)))
                            .font(.largeTitle)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                        
                    } else {
                        Spacer()
                        Text("You have earned")
                            .font(.subheadline)
                            .padding(.top,20)
                            .foregroundColor(.white.opacity(0.8))
                        //.background(.blue)
                        Text(localCurrencySymbol ?? "$")
                            .font(.largeTitle)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                        + Text((String(format: "%.2f", entry.currentEarned)))
                            .font(.largeTitle)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                        //.background(.yellow)
                        ZStack {
                            CircularProgressView(progress: entry.progress/2, startColor: Color(hex: 0xFCF438), endColor: Color(hex: 0xFCF438))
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
                            .font(.title)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                        
                        + Text((String(format: "%.2f", entry.currentEarned)))
                            .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                    } else {
                        
                        VStack(alignment: .leading){
                            Text("You have earned")
                                .font(.footnote)
                                .foregroundColor(.white.opacity(0.6))
                            
                            
                            Text(localCurrencySymbol ?? "$")
                                .font(.title)
                                .fontWeight(.medium)
                                .foregroundColor(.white)
                            + Text((String(format: "%.2f", entry.currentEarned)))
                                .font(.title)
                                .fontWeight(.medium)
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
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.9))
                        + Text((String(format: "%.2f", entry.currentEarned)))
                            .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.8))
                    } else {
                        let columns = [
                            GridItem(.adaptive(minimum: 6))//min size to fit the emojis
                        ]
                        
                        VStack(alignment: .center){
                            Text("You have earned")
                                .font(.footnote)
                                .foregroundColor(.white.opacity(0.6))
                            
                            
                            Text(localCurrencySymbol ?? "$")
                                .font(.title)
                                .fontWeight(.medium)
                                .foregroundColor(.white.opacity(0.9))
                            + Text((String(format: "%.2f", entry.currentEarned)))
                                .font(.title)
                                .fontWeight(.medium)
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
                
                
            case "Progress Bar":
                VStack {
                    VStack(alignment: .leading){
                        if  entry.showCongratulations {
                            Text("Today Earned")
                                .font(.custom("DIN Alternate Bold", size: 13))
                                .foregroundColor(.white.opacity(0.6))
                                .padding(.top, 16)
                        }else {
                            Text("Earned")
                                .font(.custom("DIN Alternate Bold", size: 13))
                                .foregroundColor(.white.opacity(0.6))
                                .padding(.top, 16)
                        }
                        
                        
                        
                        Text(localCurrencySymbol ?? "$")
                            .font(.custom("DIN Alternate Bold", size: 36))
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.9))
                        + Text((String(format: "%.2f", entry.currentEarned)))
                        //.font(.title)
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.9))
                            .font(.custom("DIN Alternate Bold", size: 36))
                        Spacer()
                        
                        HStack{
                            Text(convertHourToString(time: entry.startTime))
                                .foregroundColor(.white.opacity(0.5))
                                .font(.caption2)
                            Spacer()
                            Text(convertHourToString(time: entry.endTime))
                                .foregroundColor(.white.opacity(0.5))
                                .font(.caption2)
                        }
                        //.padding(.bottom, -4)
                        
                        if  entry.showCongratulations {
                            ZStack(alignment: .center){
                                ProgressBar(progress: entry.progress)
                                    .padding(.bottom, 16)
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.title)
                                    .padding(.bottom, 16)
                                
                                
                            }
                            
                        } else {
                            ProgressBar(progress: entry.progress)
                                .padding(.bottom, 16)
                        }
                        
                        
                        
                        
                    }.padding(.horizontal)
                    
                    
                    
                }
                .containerBackground(Color.black, for: .widget)
                
            case "Gold Coin":
                GeometryReader { geometry in
                   
                    ZStack(alignment: .topLeading){
                        
                        VStack{
                           Spacer()
                            if entry.progress == 0 {
                                Text("Your earning starts soon")
                                    .foregroundColor(Color(hex: 0xAF05A4))
                                    .padding(.bottom)
                                   
                            }
                            else if entry.progress < 0.3 {
                                Image("widget-face-gold-coin-0")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width)
                            }else if entry.progress < 0.6 {
                                Image("widget-face-gold-coin-1")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width)
                            } else {
                                Image("widget-face-gold-coin-2")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width)
                            }
                            
                           
                        }
                       
                        if entry.showCongratulations {
                            VStack(alignment: .leading){
                                Text("Today you earned")
                                    .font(.headline)
                                  
                                    .foregroundColor(.white)
                                Text((String(format: "$%.2f", entry.currentEarned)))
                                    .font(.headline)
                                    .fontWeight(.bold)
                                  
                                    .foregroundColor(.white)
                            }
                            .padding()
                           
                        } else {
                            VStack (alignment: .leading){
                                //Spacer()
                                Text(localCurrencySymbol ?? "$")
                                    .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                                    .fontWeight(.medium)
                                    .foregroundColor(.white.opacity(0.9))
                                + Text(currentEarnedInt)
                                    .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                                    .fontWeight(.medium)
                                    .foregroundColor(.white.opacity(0.8))
                                + Text(currentEarnedDecimal)
                                    .font(.footnote)
                                    .fontWeight(.medium)
                                    .foregroundColor(.white.opacity(0.5))
                                
                                ProgressBar2(width: 75, progress: entry.progress)
                                HStack{
                                    Text(convertHourToString(time: entry.startTime))
                                        .foregroundColor(.white.opacity(0.5))
                                        .font(.caption2)
                                    Spacer()
                                    Text(convertHourToString(time: entry.endTime))
                                        .foregroundColor(.white.opacity(0.5))
                                        .font(.caption2)
                                }
                                .frame(width: 75)
                              
                            }
                            .padding()
                        }
                       
                    }
                   
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    
                
                    .background(
                        RadialGradient(gradient: Gradient(colors: [Color(hex: 0xC300B6),Color(hex: 0xE44AD9),Color(hex: 0xffffff)]), center:  UnitPoint(x: 0.7, y: 0.1) , startRadius: 5, endRadius: 150)
                            .blur(radius: 10)
                            .ignoresSafeArea()
                    )//gradient background
                    
                    .containerBackground(
                        AnyShapeStyle(
                            Color.clear
                            
                        )
                        
                        
                        , for: .widget)
                    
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
    
    private func convertHourToString(time: Date)-> String{
        let time = time
        let formatter = DateFormatter()
        formatter.dateFormat = "h a" // 'h' for hour in 12-hour format, 'a' for AM/PM
        let hourString = formatter.string(from: time)
        
        return hourString
    }
    
    
    
    
    
    
    private func getLocalCurrencySymbol() -> String? {
        let locale = Locale.current
        let localCurrencySymbol = locale.currencySymbol
        
        return localCurrencySymbol
        
    }
    
}




struct SalaryCounterWidgetView_Previews: PreviewProvider {
    
    static var previews: some View {
        Group {
            
            
            
            SalaryCounterWidgetView(
                entry: SalaryCounterWidgetEntry(
                    date: Date(),
                    startTime: Date(),
                    endTime: Date(),
                    currentEarned: 85.00,
                    progress: 0.5,
                    showCongratulations: true,
                    widgetTypes: WidgetType(id: "", name: "Gold Coin")
                ),
                name: "Gold Coin"
            )
            .previewContext(WidgetPreviewContext(family: .systemSmall))
        }
    }
}

