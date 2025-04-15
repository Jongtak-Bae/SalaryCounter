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
  
  
    // MARK: - Body
    var body: some View {
        VStack {
            switch entry.widgetFace.id {
            case "Progress Ring":
                progressRingView()
            case "Money Money":
                moneyMoneyView()
            case "Progress Dot":
                progressDotView()
            case "Progress Bar":
                progressBarView()
            case "Gold Coin":
                goldCoinView()
            case "Dollars":
                dollarsView()
            case "Vintage":
                vintageView()
            case "Game Life":
                gameLifeView()
            case "CLI":
                cliView()
        
            default:
                defaultView()
            }
        }
        
       
    }

    // MARK: - Progress Ring View
    @ViewBuilder
    private func progressRingView() -> some View {
        VStack(spacing: 4) {
            if !entry.isOff {
                if entry.showCongratulations {
                    congratulationsView()
                } else {
                    Spacer()
                    Text("You have earned")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                       
                    earnedTextView(font: .system(size: 36))
                    progressRing()
                }
            }else {
                ZStack{
                    
                    Text("Day off")
                        .foregroundColor(.white.opacity(0.6))
                        .font(.title2)
                        .fontWeight(.semibold)
                        .offset(y: -10)
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 5)
                    Image(systemName: "face.smiling.inverse")
                        .foregroundColor(.white.opacity(0.6))
                        .offset(y: 24)
                        
                }
               
                .padding()
                
            }
           
        }
        
       
    }

    // MARK: - Money Money View
    @ViewBuilder
    private func moneyMoneyView() -> some View {
        GeometryReader {geo in
        VStack {
            if !entry.isOff {
                if entry.showCongratulations {
                    congratulationsView()
                } else {
                    
                        VStack(alignment: .leading) {
                            Text("You have earned")
                                .foregroundColor(.white.opacity(0.5))
                                .font(.caption)
                            
                            earnedTextView(font: .title)
                                .padding(.bottom, 8)
                            
                            Grid(horizontalSpacing: 4, verticalSpacing: 0) {
                                ForEach(0..<2){ row in
                                    GridRow{
                                        ForEach(0..<4){ col in
                                            let index = row * 4 + col
                                            if index < Int((entry.progress * 8).rounded()) {
                                                Text("💵")
                                                    .font(.title2)
                                            }
                                            
                                        }
                                    }
                                    
                                }
                            }
                        }
                    }
            }else {
                VStack(spacing: 16) {
                    Text("No work day")
                        .foregroundColor(.white.opacity(0.6))
                        .fontWeight(.semibold)
                    Text("😴")
                        .font(.largeTitle)
                }
            }
           
            }
            .frame(width: geo.size.width, height: geo.size.height)
        
        }
    }

    // MARK: - Progress Dot View
    @ViewBuilder
    private func progressDotView() -> some View {
        VStack {
            if !entry.isOff {
                if entry.showCongratulations {
                    congratulationsView()
                } else {
                    Spacer()
                    Text("You have earned")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.5))

                    earnedTextView(font: .largeTitle)

                    Grid(horizontalSpacing: 4, verticalSpacing: 0) {
                        ForEach(0..<2, id: \.self) { row in
                            GridRow {
                                ForEach(0..<9, id: \.self) { col in
                                    let index = row * 9 + col
                                    Circle()
                                        .foregroundColor(index < Int(entry.progress * 18.rounded()) ? .white : .white.opacity(0.5))
                                        .frame(width: 10, height: 20)
                                }
                            }
                        }
                    }
                    .padding(.bottom, 16)
                }
            } else {
                VStack(spacing: 12){
                    Spacer()
                    Text("Day Off")
                        .foregroundColor(.white.opacity(0.6))
                        .fontWeight(.semibold)
                    SimleDot()
                }
                .padding(.bottom)
               
            }
        }
    }


        


    // MARK: - Progress Bar View
    @ViewBuilder
    private func progressBarView() -> some View {
        VStack(alignment: .leading) {
            if !entry.isOff {
                if entry.showCongratulations {
                    Text("Today Earned")
                        .font(.custom("DIN Alternate Bold", size: 13))
                        .foregroundColor(.white.opacity(0.6))
                        
                } else {
                    Text("Earned")
                        .font(.custom("DIN Alternate Bold", size: 13))
                        .foregroundColor(.white.opacity(0.6))
                }

                earnedTextView(font: .custom("DIN Alternate Bold", size: 36))
                Spacer()
                HStack {
                    Text(convertHourToString(time: entry.startTime))
                        .foregroundColor(.white.opacity(0.5))
                        .font(.caption2)
                    Spacer()
                    Text(convertHourToString(time: entry.endTime))
                        .foregroundColor(.white.opacity(0.5))
                        .font(.caption2)
                }
                
                if entry.showCongratulations {
                    ZStack(alignment: .center) {
                        ProgressBar(progress: entry.progress)
                        Image(systemName: "checkmark.seal.fill")
                            .font(.title)
                            .foregroundColor(.black)
                    }
                } else {
                    ProgressBar(progress: entry.progress)
                }
            } else {
               
                Text("Today is")
                    .font(.custom("DIN Alternate Bold", size: 13))
                    .foregroundColor(.white.opacity(0.6))
                Text("DAY OFF")
                    .font(.custom("DIN Alternate Bold", size: 36))
                    .foregroundColor(.white)
                ZStack(alignment: .center) {
                    ProgressBar(progress: 1)
                    Image("icon-sleep")
                       
                }
                        
                
            }
           
        }
        .padding(10)
    }

    // MARK: - Gold Coin View
    @ViewBuilder
    private func goldCoinView() -> some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                VStack {
                    Spacer()
                    goldCoinImageView(geometry: geometry)
                }
                
                if !entry.isOff {
                    if entry.showCongratulations {
                        VStack(alignment: .leading){
                            Text("Today you earned")
                            Text(String(format: "$%.2f", entry.currentEarned))
                                .fontWeight(.bold)
                                .font(.title2)
                                
                        }
                        .padding()
                        .foregroundColor(.white)
                        
                    } else {
                        VStack(alignment: .leading) {
                            earnedTextView(font: .title)
                            ProgressBar2(width: 75, progress: entry.progress)
                            HStack {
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
                } else {
                    Text("Enjoy your day off :)")
                        .foregroundColor(.white)
                        .fontWeight(.medium)
                        .padding()
                        .padding(.top)
                }
                }
               
            .background(
                RadialGradient(gradient: Gradient(colors: [Color(hex: 0xC300B6), Color(hex: 0xE44AD9), Color(hex: 0xffffff)]), center: UnitPoint(x: 0.7, y: 0.1), startRadius: 5, endRadius: 150)
                    .blur(radius: 10)
                    .ignoresSafeArea()
            )
            .containerBackground(AnyShapeStyle(Color.clear), for: .widget)
        }
    }
    
    //MARK: -  Dollars View
    @ViewBuilder
    private func dollarsView() -> some View {
        if !entry.isOff {
            if entry.showCongratulations {
                
                Image("widget-face-dollars-congrats")
                Text("Total earned")
                    .foregroundStyle(.white.opacity(0.5))
                Text(String(format: "$%.2f", entry.currentEarned))
                    .fontWeight(.medium)
                    .foregroundStyle(.white)
                    .font(.title)
                Spacer()
            } else{
                VStack(spacing: 4) {
                   
                    Text(String(format: "$%.2f", entry.currentEarned))
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .font(.title)
                        .padding(.top)
                    HStack {
                        Text(convertHourToString(time: entry.startTime))
                            .foregroundColor(.white.opacity(0.5))
                            .font(.caption2)
                        ProgressBar2(width: 60, progress: entry.progress)
                        Text(convertHourToString(time: entry.endTime))
                            .foregroundColor(.white.opacity(0.5))
                            .font(.caption2)
                    }
                    Spacer()
                    if entry.progress < 0.5  {
                        Image("widget-face-dollars-0")
                    }else{
                        Image("widget-face-dollars-1")
                    }
                    
                        
                    
                }
            }
           
        } else {
            Image("widget-face-dollars-dayoff")
            Text("No work day")
                .foregroundStyle(.white)
        }
        
        
    }
    
    // MARK: - Vintage View
    @ViewBuilder
    private func vintageView() -> some View {
        GeometryReader { geometry in
            ZStack{
                ZStack {
                    Rectangle()
                        .fill(
                            LinearGradient(colors: [ Color(hex: 0x918D78),Color(hex:0xCFC8AC)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .overlay(
                               RoundedRectangle(cornerRadius: 6)
                                .stroke(.white.opacity(0.3), lineWidth: 1)
                           )
                        
                        .frame(width: 138, height: 123)
                        .cornerRadius(6)
                  Image("widget-face-vintage-screen")
                    ZStack{
                        Rectangle()
                            .fill(Color.black.opacity(0.7))
                            .frame(width: 42, height: 4)
                            .cornerRadius(1)
                        Rectangle()
                            .fill(Color.black.opacity(0.2))
                            .frame(width: 46, height: 6)
                            .cornerRadius(1)
                    }
                    .offset(x: 35, y: 74)
                    if !entry.isOff {
                        if !entry.showCongratulations {
                            VStack(alignment: .leading){
                                Text("You have \nearned")
                                    .font(.custom("Home Video Bold", size: 11))
                                    .foregroundStyle(Color.black.opacity(0.6))
                                    .padding(.bottom, 4)
                                Text(localCurrencySymbol ?? "$")
                                    .font(.custom("Home Video", size: 26))
                                    .foregroundStyle(.black.opacity(0.6))
                                + Text(String(format: "%.2f", entry.currentEarned))
                                    .font(.custom("Home Video", size: 26))
                                    .foregroundStyle(.black.opacity(0.6))
                                
                                Rectangle()
                                    .fill(Color.black.opacity(0.6))
                                    .frame(width: 15, height: 3)
                                    .padding(.top)
                                    
                                   
                                
                               
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .padding(.top)
                            .padding(.leading, 12)
                        }else {
                            VStack(alignment: .leading){
                                Text("Total earned")
                                    .font(.custom("Home Video Bold", size: 11))
                                    .foregroundStyle(Color.black.opacity(0.6))
                                    .padding(.bottom, 4)
                                Text(localCurrencySymbol ?? "$")
                                    .font(.custom("Home Video", size: 26))
                                    .foregroundStyle(.black.opacity(0.6))
                                + Text(String(format: "%.2f", entry.currentEarned))
                                    .font(.custom("Home Video", size: 26))
                                    .foregroundStyle(.black.opacity(0.6))
                                
                               Text(":)")
                                    .font(.custom("Home Video", size: 26))
                                    .foregroundStyle(.black.opacity(0.6))
                                    .padding(.top)
                                
                                    
                                   
                                
                               
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .padding(.top)
                            .padding(.leading, 12)
                            
                        }
                     
                 
                    }else {
                        Text("Day off")
                            .font(.custom("Home Video", size: 26))
                            .foregroundStyle(.black.opacity(0.6))
                    }
                        
                }
                .frame(width: 138, height: 123)
                .offset(x: 0, y: -8)
                
                    
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(
                ZStack{
                    LinearGradient(colors: [Color(hex: 0xD8D1B5), Color(hex: 0xB2AE8E)], startPoint: .top, endPoint: .bottom)
                    LinearGradient(colors: [Color.white.opacity(0.2), Color.black.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image("texture-noise")
                        .resizable()
                        .cornerRadius(12)
                        .opacity(0.15)
                    
                    
                }
                
                
                
            )
            
        }
    }
    
    // MARK: - Game Life View
    @ViewBuilder
    private func gameLifeView() -> some View {
        GeometryReader { geometry in
            VStack(spacing: 0){
                ZStack{
                    //purple bg
                    Rectangle()
                        .fill(
                            LinearGradient(colors: [ Color(hex: 0x8B839D),Color(hex:0x686277)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .overlay(
                               RoundedRectangle(cornerRadius: 15)
                                .stroke(LinearGradient(colors: [ Color.black.opacity(0.01),Color.black.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                           )
                        
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .cornerRadius(15)
                        .padding(6)
                    //LCD screen
                    RoundedRectangle(cornerRadius: 10)
                      
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        
                        .foregroundStyle(
                            .radialGradient(colors: [ Color(hex: 0x949757),Color(hex:0x757931)], center: .center, startRadius: 50, endRadius: 100)
                            .shadow(.inner(color: .black.opacity(0.25), radius: 0, x: 2, y: 2))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(.black.opacity(0.2))
                        )
                        .padding(12)
                    //Text
                    if !entry.isOff {
                        if !entry.showCongratulations {
                            VStack(alignment: .leading){
                                Text("You have \nearned")
                                    .font(.custom("Home Video Bold", size: 11))
                                    .foregroundStyle(Color.black.opacity(0.6))
                                    .padding(.bottom,4)
                                Text(localCurrencySymbol ?? "$")
                                    .font(.custom("Home Video", size: 26))
                                    .foregroundStyle(.black.opacity(0.6))
                                + Text(String(format: "%.2f", entry.currentEarned))
                                    .font(.custom("Home Video", size: 26))
                                    .foregroundStyle(.black.opacity(0.6))
                                
                               
                            }
                            .frame(maxWidth: .infinity, alignment: .topLeading)
                            .padding(.leading, 24)
                           
                        }else {
                            VStack(alignment: .leading){
                                Text("Total earned")
                                    .font(.custom("Home Video Bold", size: 11))
                                    .foregroundStyle(Color.black.opacity(0.6))
                                    .padding(.bottom,4)
                                Text(localCurrencySymbol ?? "$")
                                    .font(.custom("Home Video", size: 26))
                                    .foregroundStyle(.black.opacity(0.6))
                                + Text(String(format: "%.2f", entry.currentEarned))
                                    .font(.custom("Home Video", size: 26))
                                    .foregroundStyle(.black.opacity(0.6))
                                
                                Text(#"\o/"#)
                                    .font(.custom("Home Video", size: 20))
                                    .foregroundStyle(.black.opacity(0.6))
                                    .padding(.top,4)
                          
                            }
                            .frame(maxWidth: .infinity, alignment: .topLeading)
                            .padding(.leading, 24)
                          
                            
                        }
                     
                 
                    }else {
                        Text("Day off")
                            .font(.custom("Home Video", size: 26))
                            .foregroundStyle(.black.opacity(0.6))
                    }
                        
                }
                //.background(.red)
                ZStack(alignment: .center){
                    HStack(spacing: 10){
                        Image("widget-face-game-plus")
                        .resizable()
                        .frame(width: 31, height: 31)
                        Image("widget-face-game-button1")
                        .resizable()
                        .frame(width: 17, height: 15)
                        .offset(y:10)
                        Image("widget-face-game-button1")
                        .resizable()
                        .frame(width: 17, height: 15)
                        .offset(y:10)
                        Image("widget-face-game-button2")
                        .resizable()
                        .frame(width: 18, height: 18)
                        .offset(y:6)
                        Image("widget-face-game-button2")
                        .resizable()
                        .frame(width: 18, height: 18)
                        .offset(y:-8)
                        
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.bottom)
                    //.background(.blue)
                    
                  
                    
                    ZStack(alignment: .bottomTrailing){
                        Color.red.opacity(0)
                        Image("widget-face-game-dec")
                            
                    }
                    .frame(height: 50)
                    //.background(.green)
                    
                }
               
                //.background(.yellow)
              
                   
                    
                   
              
                
                
            }
           
                .frame(width: geometry.size.width, height: geometry.size.height)
                    .background(
                        ZStack{
                            LinearGradient(colors: [Color(hex: 0xD7D7D7), Color(hex: 0xBCBCBC)], startPoint: .top, endPoint: .bottom)
                            LinearGradient(colors: [Color.white.opacity(0.2), Color.black.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing)
                         
                            
                            
                        }
                        
                        
                        
                    )
            
        }
        
    }
    //MARK: - CLI View
    @ViewBuilder
    private func cliView() -> some View {
        VStack(alignment: .leading){
            
            if !entry.isOff {
                if !entry.showCongratulations {
                    VStack(alignment: .leading){
                        Text("Earned")
                            .font(.custom("Home Video", size: 24))
                            .foregroundStyle(Color(hex: 0xFFCB67))
                            .padding(.bottom,4)
                        Text(localCurrencySymbol ?? "$")
                            .font(.custom("Home Video", size: 24))
                            .foregroundStyle(Color(hex: 0x40B24A))
                        + Text(String(format: "%.2f", entry.currentEarned))
                            .font(.custom("Home Video", size: 26))
                            .foregroundStyle(Color(hex: 0x40B24A))
                        Text(">_")
                            .font(.custom("Home Video", size: 24))
                            .foregroundStyle(.white)
                            .padding(.top,4)
                        
                       
                    }
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .padding(.leading, 24)
                   
                }else {
                    VStack(alignment: .leading){
                        Text("Total\nearned")
                            .font(.custom("Home Video", size: 24))
                            .foregroundStyle(Color(hex: 0xFFCB67))
                            .padding(.bottom,4)
                        Text(localCurrencySymbol ?? "$")
                            .font(.custom("Home Video", size: 24))
                            .foregroundStyle(Color(hex: 0x40B24A))
                        + Text(String(format: "%.2f", entry.currentEarned))
                            .font(.custom("Home Video", size: 26))
                            .foregroundStyle(Color(hex: 0x40B24A))
                        
                        Text(">_")
                            .font(.custom("Home Video", size: 24))
                            .foregroundStyle(.white)
                            .padding(.top,4)
                  
                    }
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .padding(.leading, 24)
                  
                    
                }
             
         
            }else {
                VStack(alignment: .leading){
                    Text("No Work")
                        .font(.custom("Home Video", size: 24))
                        .foregroundStyle(.white.opacity(0.6))
                        .padding(.bottom)
                   
                    Text(":)")
                        .font(.custom("Home Video", size: 24))
                        .foregroundStyle(.white.opacity(0.6))
                }
               
            }
        }
    }

    // MARK: - Default View
    @ViewBuilder
    private func defaultView() -> some View {
        ZStack(alignment: .center) {
            Image(systemName: "square.and.pencil")
                .font(.title)
                .offset(y: -20)
            Text("Tap and hold to edit")
                .multilineTextAlignment(.center)
                .offset(y: 20)
                .padding()
        }
        .unredacted()// without this, the view will be redacted(wireframe like)
    }

    // MARK: - Subviews

    @ViewBuilder
    private func congratulationsView() -> some View {
        VStack(){
            Text("🎉")
            Text("Congrats! Today you earned")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.5))
                .multilineTextAlignment(.center)
            earnedTextView()
        }
    }

    @ViewBuilder
    private func earnedTextView(font: Font = .largeTitle) -> some View {
        Text(localCurrencySymbol ?? "$")
            .font(font)
            .fontWeight(.medium)
            .foregroundColor(.white)
        + Text(String(format: "%.2f", entry.currentEarned))
            .font(font)
            .fontWeight(.medium)
            .foregroundColor(.white)
    }

    @ViewBuilder
    private func progressRing() -> some View {
        ZStack {
            CircularProgressView(progress: entry.progress / 2, startColor: Color(hex: 0xFCF438), endColor: Color(hex: 0xFCF438))
                .frame(maxWidth: 140)
                //.offset(y: 16)
            Text(Image(systemName: "sun.max.fill"))
                .font(.footnote)
                .foregroundColor(.white.opacity(0.4))
                .offset(y: -16)
        }
    }

    @ViewBuilder
    private func goldCoinImageView(geometry: GeometryProxy) -> some View {
        if !entry.isOff {
            if entry.progress == 0 {
                
            } else if entry.progress < 0.3 {
                Image("widget-face-gold-coin-0")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width)
            } else if entry.progress < 0.6 {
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
        } else {
            Image("widget-face-gold-coin-dayoff")
                .resizable()
                .scaledToFit()
                .frame(width: geometry.size.width)
        }
        
    }

    
    // MARK: - Functions
    private func convertHourToString(time: Date)-> String{
        let time = time
        let formatter = DateFormatter()
        formatter.dateFormat = "h a" // 'h' for hour in 12-hour format, 'a' for AM/PM
        let hourString = formatter.string(from: time)
        
        return hourString
    }
   
 
    
    private var currentEarnedInt: String {
        let currentEarned = entry.currentEarned
        let formattedString = String(format: "%.2f", currentEarned)
        
        // Separate the whole part and the decimal part
        let components = formattedString.split(separator: ".")
        let wholePartString = String(components[0]) // This is the part before the decimal
        return wholePartString
    }
    
    private var currentEarnedDecimal: String {
        let currentEarned = entry.currentEarned
        let formattedString = String(format: "%.2f", currentEarned)
        
        // Separate the whole part and the decimal part
        let components = formattedString.split(separator: ".")
        let decimalPartString = String(components[1]) // This is the part after the decimal (2 digits)
        return decimalPartString
    }
    
    private var localCurrencySymbol: String? {
        getLocalCurrencySymbol()
    }
    
   
    
}


// MARK: - Preview
// ios 17 new widget preivew
#Preview("Widget", as: .systemSmall) {
    SalaryCounterWidget()
} timeline: {
    SalaryCounterWidgetEntry(date: Date(), isPremium: false, isOff: false, startTime: Date(), endTime: Date(), currentEarned: 522.78, progress: 0.5, showCongratulations: false, widgetFace: WidgetFace(id: "CLI"))
   
}
