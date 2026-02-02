//
//  SalaryCounterWidgetView.swift
//  SalaryCounter
//
//  Created by Jeong on 2024-08-25.
//

import SwiftUI
import WidgetKit

// MARK: - Static Cents View (Shows actual earned cents)
struct AnimatedCentsView: View {
    let dollarAmount: Int
    let baseCents: Int
    let startTime: Date
    let endTime: Date
    let isOff: Bool
    let font: Font
    let fontWeight: Font.Weight
    let foregroundColor: Color
    let currencySymbol: String

    var body: some View {
        // Commented off animation - now always shows actual earned cents (baseCents)
        // let now = Date()
        // let isWorkTime = !isOff && now >= startTime && now <= endTime

        HStack(spacing: 0) {
            Text(currencySymbol)
                .font(font)
                .fontWeight(fontWeight)
                .foregroundColor(foregroundColor)

            Text("\(dollarAmount).")
                .font(font)
                .fontWeight(fontWeight)
                .foregroundColor(foregroundColor)

            // Always show actual earned cents instead of timer animation
            Text(String(format: "%02d", baseCents))
                .font(font)
                .fontWeight(fontWeight)
                .foregroundColor(foregroundColor)
                .monospacedDigit()

            // Commented off timer-based animation:
            // if isWorkTime {
            //     TimerSecondsExtractor(
            //         font: font,
            //         fontWeight: fontWeight,
            //         foregroundColor: foregroundColor
            //     )
            // } else {
            //     Text(String(format: "%02d", baseCents))
            //         .font(font)
            //         .fontWeight(fontWeight)
            //         .foregroundColor(foregroundColor)
            //         .monospacedDigit()
            // }
        }
    }
}

// MARK: - Timer Seconds Extractor (No longer used - commented off)
// struct TimerSecondsExtractor: View {
//     let font: Font
//     let fontWeight: Font.Weight
//     let foregroundColor: Color
//
//     var body: some View {
//         // TimelineView is required for .contentTransition animations to work
//         TimelineView(.periodic(from: Date(), by: 1.0)) { context in
//             let seconds = Calendar.current.component(.second, from: context.date)
//             // Map 60 seconds to 100 cent values (00-99)
//             let centsValue = Int((Double(seconds) * 100.0) / 60.0)
//
//             Text(String(format: "%02d", centsValue))
//                 .font(font)
//                 .fontWeight(fontWeight)
//                 .foregroundColor(foregroundColor)
//                 .monospacedDigit()
//                 .contentTransition(.numericText(value: Double(centsValue)))
//                 .animation(.smooth, value: centsValue)
//         }
//     }
// }

// MARK: - Salary Counter Widget View
struct SalaryCounterWidgetView: View,Identifiable {

    var entry: SalaryCounterWidgetEntry
    var id = UUID()

    // MARK: - Scaled Metrics for Responsive Sizing
    @ScaledMetric(relativeTo: .body) var dotSize: CGFloat = 12
    @ScaledMetric(relativeTo: .body) var gameIconSize: CGFloat = 31
    @ScaledMetric(relativeTo: .body) var gameButton1Size: CGFloat = 17
    @ScaledMetric(relativeTo: .body) var gameButton2Size: CGFloat = 18
    @ScaledMetric(relativeTo: .body) var progressBarWidth: CGFloat = 75
    @ScaledMetric(relativeTo: .body) var progressBarWidthSmall: CGFloat = 60
    @ScaledMetric(relativeTo: .caption) var decorativeBarWidth: CGFloat = 15
    @ScaledMetric(relativeTo: .caption) var decorativeBarHeight: CGFloat = 3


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
            case "Digi Pet":
                digiPetView()

            default:
                progressRingView()
            }
        }


    }

    // MARK: - Helper Functions
    /// Retrieves theme colors for the current widget
    private func getThemeColors() -> WidgetThemeColors {
        let widgetName = entry.widgetFace.id

        // If forceDefaultTheme is true, always use the first theme
        if entry.forceDefaultTheme {
            return WidgetTheme.theme1.colors(for: widgetName)
        }

        // Check if user has selected a theme
        if let themeRawValue = UserDefaults(suiteName: "group.salarycounter")?.string(forKey: "widgetTheme_\(widgetName)"),
           let theme = WidgetTheme(rawValue: themeRawValue) {
            return theme.colors(for: widgetName)
        }

        // No theme selected - return default theme colors
        let defaultTheme = WidgetTheme.defaultTheme(for: widgetName)
        return defaultTheme.colors(for: widgetName)
    }

  

    // MARK: - Progress Ring View
    @ViewBuilder
    private func progressRingView() -> some View {
        let themeColors = getThemeColors()

        VStack(spacing: 4) {
            if !entry.isOff {
                if entry.showCongratulations {
                    progressRingCongratulationsView(themeColors: themeColors)
                } else {
                    progressRingInProgressView(themeColors: themeColors)
                }
            } else {
                progressRingOffDayView(themeColors: themeColors)
            }
        }
    }

    @ViewBuilder
    private func progressRingInProgressView(themeColors: WidgetThemeColors) -> some View {
        Spacer()
        Text(NSLocalizedString("You have earned", comment: ""))
            .font(.subheadline)
            .foregroundColor(themeColors.textSecondary)

        earnedTextView(font: .system(size: 36), textColor: themeColors.textPrimary)

        progressRing(ringColor: themeColors.ringColor, trackColor: themeColors.trackColor)
    }

    @ViewBuilder
    private func progressRingCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        congratulationsView(textColor: themeColors.textPrimary)
    }

    @ViewBuilder
    private func progressRingOffDayView(themeColors: WidgetThemeColors) -> some View {
        ZStack {
            Text(NSLocalizedString("Off Day", comment: ""))
                .foregroundColor(themeColors.textSecondary)
                .font(.title2)
                .fontWeight(.semibold)
                .offset(y: -10)
            Circle()
                .stroke(themeColors.textSecondary.opacity(0.3), lineWidth: 5)
            Image(systemName: "face.smiling.inverse")
                .foregroundColor(themeColors.textSecondary)
                .offset(y: 24)
        }
        .padding()
    }

    // MARK: - Money Money View
    @ViewBuilder
    private func moneyMoneyView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geo in
            VStack {
                if !entry.isOff {
                    if entry.showCongratulations {
                        moneyMoneyCongratulationsView(themeColors: themeColors)
                    } else {
                        moneyMoneyInProgressView(themeColors: themeColors)
                    }
                } else {
                    moneyMoneyOffDayView(themeColors: themeColors)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    @ViewBuilder
    private func moneyMoneyInProgressView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("You have earned", comment: ""))
                .foregroundColor(themeColors.textSecondary)
                .font(.caption)

            earnedTextView(font: .title, textColor: themeColors.textPrimary)
                .padding(.bottom, 8)

            moneyMoneyEmojiGrid()
        }
    }

    @ViewBuilder
    private func moneyMoneyCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        congratulationsView(textColor: themeColors.textPrimary)
    }

    @ViewBuilder
    private func moneyMoneyOffDayView(themeColors: WidgetThemeColors) -> some View {
        offdayView(textColor: themeColors.textSecondary)
    }

    @ViewBuilder
    private func moneyMoneyEmojiGrid() -> some View {
        Grid(horizontalSpacing: 4, verticalSpacing: 0) {
            ForEach(0..<2) { row in
                GridRow {
                    ForEach(0..<4) { col in
                        let index = row * 4 + col
                        Text("💵")
                            .font(.title2)
                            .opacity(index < Int((entry.progress * 8).rounded()) ? 1.0 : 0.2)
                    }
                }
            }
        }
    }

    // MARK: - Progress Dot View
    @ViewBuilder
    private func progressDotView() -> some View {
        let themeColors = getThemeColors()

        VStack {
            if !entry.isOff {
                if entry.showCongratulations {
                    progressDotCongratulationsView(themeColors: themeColors)
                } else {
                    progressDotInProgressView(themeColors: themeColors)
                }
            } else {
                progressDotOffDayView(themeColors: themeColors)
            }
        }
    }

    @ViewBuilder
    private func progressDotInProgressView(themeColors: WidgetThemeColors) -> some View {
        let dotColor = themeColors.dotColor ?? .white

        Spacer()
        Text(NSLocalizedString("You have earned", comment: ""))
            .font(.subheadline)
            .foregroundColor(themeColors.textSecondary)

        earnedTextView(font: .largeTitle, textColor: themeColors.textPrimary)

        Grid(horizontalSpacing: 6, verticalSpacing: 12) {
            ForEach(0..<2, id: \.self) { row in
                GridRow {
                    ForEach(0..<6, id: \.self) { col in
                        let index = row * 6 + col
                        Circle()
                            .foregroundColor(index < Int(entry.progress * 12.rounded()) ? dotColor : dotColor.opacity(0.2))
                            .frame(width: dotSize, height: dotSize)
                    }
                }
            }
        }
        .padding(.bottom, 20)
    }

    @ViewBuilder
    private func progressDotCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        congratulationsView(textColor: themeColors.textPrimary)
    }

    @ViewBuilder
    private func progressDotOffDayView(themeColors: WidgetThemeColors) -> some View {
        let dotColor = themeColors.dotColor ?? .white

        VStack(spacing: 12) {
            Spacer()
            Text(NSLocalizedString("Off Day", comment: ""))
                .foregroundColor(themeColors.textSecondary)
                .fontWeight(.semibold)
            SimleDot(dotColor: dotColor.opacity(0.2))
        }
        .padding(.bottom)
    }


        


    // MARK: - Progress Bar View
    @ViewBuilder
    private func progressBarView() -> some View {
        let themeColors = getThemeColors()

        VStack(alignment: .leading) {
            if !entry.isOff {
                if entry.showCongratulations {
                    progressBarCongratulationsView(themeColors: themeColors)
                } else {
                    progressBarInProgressView(themeColors: themeColors)
                }
            } else {
                progressBarOffDayView(themeColors: themeColors)
            }
        }
        .padding(10)
    }

    @ViewBuilder
    private func progressBarInProgressView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Earned")
                .font(.system(size: 13, weight: .regular, design: .default).width(.condensed))
                .foregroundColor(themeColors.textSecondary)

            Spacer().frame(height: 4)

            Text("$\(String(format: "%.2f", entry.currentEarned))")
                .font(.system(size: 36, weight: .semibold, design: .default).width(.condensed))
                .foregroundColor(themeColors.textPrimary)

            

            HStack {
                Text(convertHourToString(time: entry.startTime))
                    .font(.system(size: 10, weight: .regular, design: .default))
                    .foregroundColor(themeColors.textSecondary)
                Spacer()
                Text(convertHourToString(time: entry.endTime))
                    .font(.system(size: 10, weight: .regular, design: .default))
                    .foregroundColor(themeColors.textSecondary)
            }

        

            ProgressBar(
                progress: entry.progress,
                progressColor: themeColors.progressColor ?? Color(hex: 0xC0F529),
                progressGradient: themeColors.progressGradient
            )
            .frame(height: 44)
        }
    }
//progressBar Congratulations View
    @ViewBuilder
    private func progressBarCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Today Earned")
                .font(.system(size: 14, weight: .medium, design: .default).width(.condensed))
                .foregroundColor(themeColors.textSecondary)


            Text("$\(String(format: "%.2f", entry.currentEarned))")
                .font(.system(size: 38, weight: .semibold, design: .default).width(.condensed))
                .foregroundColor(themeColors.textPrimary)
            Text("\(convertHourToString(time: entry.startTime)) —— \(convertHourToString(time: entry.endTime))")
                .font(.system(size: 11, weight: .regular, design: .default).width(.condensed))
                .foregroundColor(themeColors.textSecondary)
          

            HStack {
               

                Spacer()

                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(
                        themeColors.progressGradient != nil && themeColors.progressGradient!.count >= 2
                            ? AnyShapeStyle(LinearGradient(
                                colors: themeColors.progressGradient!,
                                startPoint: .bottomTrailing,
                                endPoint: .topLeading
                            ))
                            : AnyShapeStyle(themeColors.progressColor ?? Color(hex: 0xC0F529))
                    )
            }
        }
    }
    //progressBar OffDay View
    @ViewBuilder
    private func progressBarOffDayView(themeColors: WidgetThemeColors) -> some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                Text("NO WORK TODAY")
                    .font(.system(size: 24, weight: .bold, design: .default).width(.condensed))
                    .foregroundColor(themeColors.textPrimary)

              

               Image(systemName: "figure.dance")
                    .font(.system(size: 24))
                    .offset(x:30, y:15)
                    .foregroundColor(themeColors.textPrimary)
            }
            .padding()

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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
                        goldCoinCongratulationsView()
                    } else {
                        goldCoinInProgressView()
                    }
                } else {
                    goldCoinOffDayView()
                }
            }
        }
    }

    @ViewBuilder
    private func goldCoinInProgressView() -> some View {
        VStack(alignment: .leading) {
            earnedTextView(font: .title, textColor: .white)
            ProgressBar2(width: progressBarWidth, progress: entry.progress)
            HStack {
                Text(convertHourToString(time: entry.startTime))
                    .foregroundColor(.white.opacity(0.5))
                    .font(.caption2)
                Spacer()
                Text(convertHourToString(time: entry.endTime))
                    .foregroundColor(.white.opacity(0.5))
                    .font(.caption2)
            }
            .frame(width: progressBarWidth)
        }
        .padding()
    }

    @ViewBuilder
    private func goldCoinCongratulationsView() -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("Today you earned", comment: ""))
            AnimatedCentsView(
                dollarAmount: Int(entry.currentEarned),
                baseCents: Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100),
                startTime: entry.startTime,
                endTime: entry.endTime,
                isOff: entry.isOff,
                font: .title2,
                fontWeight: .bold,
                foregroundColor: .white,
                currencySymbol: "$"
            )
        }
        .padding()
        .foregroundColor(.white)
    }

    @ViewBuilder
    private func goldCoinOffDayView() -> some View {
        Text(NSLocalizedString("Enjoy your day off :)", comment: ""))
            .foregroundColor(.white)
            .fontWeight(.medium)
            .padding()
            .padding(.top)
    }
    
    //MARK: -  Dollars View
    @ViewBuilder
    private func dollarsView() -> some View {
        let themeColors = getThemeColors()

        if !entry.isOff {
            if entry.showCongratulations {
                dollarsCongratulationsView(themeColors: themeColors)
            } else {
                dollarsInProgressView(themeColors: themeColors)
            }
        } else {
            dollarsOffDayView()
        }
    }

    @ViewBuilder
    private func dollarsInProgressView(themeColors: WidgetThemeColors) -> some View {
        VStack(spacing: 4) {
            AnimatedCentsView(
                dollarAmount: Int(entry.currentEarned),
                baseCents: Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100),
                startTime: entry.startTime,
                endTime: entry.endTime,
                isOff: entry.isOff,
                font: .title,
                fontWeight: .bold,
                foregroundColor: themeColors.textPrimary,
                currencySymbol: "$"
            )
            .padding(.top)

            HStack {
                Text(convertHourToString(time: entry.startTime))
                    .foregroundColor(themeColors.textSecondary)
                    .font(.caption2)
                ProgressBar2(width: progressBarWidthSmall, progress: entry.progress)
                Text(convertHourToString(time: entry.endTime))
                    .foregroundColor(themeColors.textSecondary)
                    .font(.caption2)
            }

            Spacer()

            if entry.progress < 0.5 {
                Image("widget-face-dollars-0")
            } else {
                Image("widget-face-dollars-1")
            }
        }
    }

    @ViewBuilder
    private func dollarsCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        Image("widget-face-dollars-congrats")
        Text("Total earned")
            .foregroundStyle(themeColors.textSecondary)
        AnimatedCentsView(
            dollarAmount: Int(entry.currentEarned),
            baseCents: Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100),
            startTime: entry.startTime,
            endTime: entry.endTime,
            isOff: entry.isOff,
            font: .title,
            fontWeight: .medium,
            foregroundColor: themeColors.textPrimary,
            currencySymbol: "$"
        )
        Spacer()
    }

    @ViewBuilder
    private func dollarsOffDayView() -> some View {
        Image("widget-face-dollars-dayoff")
        Text("No work day")
            .foregroundStyle(.white)
    }
    
    // MARK: - Vintage View
    @ViewBuilder
    private func vintageView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            ZStack {
                vintageScreenFrame(geometry: geometry, themeColors: themeColors) {
                    if !entry.isOff {
                        if entry.showCongratulations {
                            vintageCongratulationsView(themeColors: themeColors)
                        } else {
                            vintageInProgressView(themeColors: themeColors)
                        }
                    } else {
                        vintageOffDayView(themeColors: themeColors)
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(
                ZStack {
                    themeColors.backgroundView()
                    LinearGradient(colors: [Color.white.opacity(0.2), Color.black.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image("texture-noise")
                        .resizable()
                        .cornerRadius(12)
                        .opacity(0.15)
                }
            )
        }
    }

    @ViewBuilder
    private func vintageInProgressView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("You have \nearned", comment: ""))
                .font(.custom("Home Video Bold", size: 11, relativeTo: .caption))
                .foregroundStyle(themeColors.textPrimary)
                .padding(.bottom, 4)
            AnimatedCentsView(
                dollarAmount: Int(entry.currentEarned),
                baseCents: Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100),
                startTime: entry.startTime,
                endTime: entry.endTime,
                isOff: entry.isOff,
                font: .custom("Home Video", size: 26, relativeTo: .title),
                fontWeight: .regular,
                foregroundColor: themeColors.textPrimary,
                currencySymbol: localCurrencySymbol ?? "$"
            )

            Rectangle()
                .fill(themeColors.textPrimary)
                .frame(width: decorativeBarWidth, height: decorativeBarHeight)
                .padding(.top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.top)
        .padding(.leading, 12)
    }

    @ViewBuilder
    private func vintageCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("Total earned", comment: ""))
                .font(.custom("Home Video Bold", size: 11, relativeTo: .caption))
                .foregroundStyle(themeColors.textPrimary)
                .padding(.bottom, 4)
            Text(localCurrencySymbol ?? "$")
                .font(.custom("Home Video", size: 26, relativeTo: .title))
                .foregroundStyle(themeColors.textPrimary)
            + Text(String(format: "%.2f", entry.currentEarned))
                .font(.custom("Home Video", size: 26, relativeTo: .title))
                .foregroundStyle(themeColors.textPrimary)

            Text(":)")
                .font(.custom("Home Video", size: 26, relativeTo: .title))
                .foregroundStyle(themeColors.textPrimary)
                .padding(.top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.top)
        .padding(.leading, 12)
    }

    @ViewBuilder
    private func vintageOffDayView(themeColors: WidgetThemeColors) -> some View {
        Text(NSLocalizedString("Day off", comment: ""))
            .font(.custom("Home Video", size: 26))
            .foregroundStyle(themeColors.textPrimary)
    }

    @ViewBuilder
    private func vintageScreenFrame<Content: View>(geometry: GeometryProxy, themeColors: WidgetThemeColors, @ViewBuilder content: () -> Content) -> some View {
        let frameWidth = geometry.size.width * 0.85
        let frameHeight = geometry.size.height * 0.75

        ZStack {
            Rectangle()
                .fill(
                    LinearGradient(colors: [Color(hex: 0x918D78), Color(hex: 0xCFC8AC)], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(.white.opacity(0.3), lineWidth: 1)
                )
                .frame(width: frameWidth, height: frameHeight)
                .cornerRadius(6)

            Image("widget-face-vintage-screen")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: frameWidth, height: frameHeight)

            ZStack {
                Rectangle()
                    .fill(Color.black.opacity(0.7))
                    .frame(width: frameWidth * 0.3, height: 4)
                    .cornerRadius(1)
                Rectangle()
                    .fill(Color.black.opacity(0.2))
                    .frame(width: frameWidth * 0.33, height: 6)
                    .cornerRadius(1)
            }
            .offset(x: frameWidth * 0.25, y: frameHeight * 0.6)

            content()
        }
        .frame(width: frameWidth, height: frameHeight)
        .offset(x: 0, y: -frameHeight * 0.065)
    }
    
    // MARK: - Game Life View
    @ViewBuilder
    private func gameLifeView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            VStack(spacing: 0) {
                gameLifeScreenFrame(themeColors: themeColors) {
                    if !entry.isOff {
                        if entry.showCongratulations {
                            gameLifeCongratulationsView(themeColors: themeColors)
                        } else {
                            gameLifeInProgressView(themeColors: themeColors)
                        }
                    } else {
                        gameLifeOffDayView(themeColors: themeColors)
                    }
                }

                gameLifeButtons(themeColors: themeColors)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            //console bg
            .background(
                LinearGradient(colors: themeColors.backgroundGradient!, startPoint: .topLeading, endPoint: .bottomTrailing)
                 
                
            )
        }
    }

    @ViewBuilder
    private func gameLifeInProgressView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("You have \nearned", comment: ""))
                .font(.custom("Home Video Bold", size: 11, relativeTo: .caption))
                .foregroundStyle(Color.black.opacity(0.6))
                .padding(.bottom, 4)
            AnimatedCentsView(
                dollarAmount: Int(entry.currentEarned),
                baseCents: Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100),
                startTime: entry.startTime,
                endTime: entry.endTime,
                isOff: entry.isOff,
                font: .custom("Home Video", size: 26, relativeTo: .title),
                fontWeight: .regular,
                foregroundColor: Color.black.opacity(0.6),
                currencySymbol: localCurrencySymbol ?? "$"
            )
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(.leading, 24)
    }

    @ViewBuilder
    private func gameLifeCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("Total earned", comment: ""))
                .font(.custom("Home Video Bold", size: 11, relativeTo: .caption))
                .foregroundStyle(Color.black.opacity(0.6))
                .padding(.bottom, 4)
            Text(localCurrencySymbol ?? "$")
                .font(.custom("Home Video", size: 26, relativeTo: .title))
                .foregroundStyle(.black.opacity(0.6))
            + Text(String(format: "%.2f", entry.currentEarned))
                .font(.custom("Home Video", size: 26, relativeTo: .title))
                .foregroundStyle(.black.opacity(0.6))

            Text(#"\o/"#)
                .font(.custom("Home Video", size: 20, relativeTo: .body))
                .foregroundStyle(.black.opacity(0.6))
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(.leading, 24)
    }

    @ViewBuilder
    private func gameLifeOffDayView(themeColors: WidgetThemeColors) -> some View {
        Text(NSLocalizedString("Day off", comment: ""))
            .font(.custom("Home Video", size: 26))
            .foregroundStyle(.black.opacity(0.6))
    }

    @ViewBuilder
    private func gameLifeScreenFrame<Content: View>(themeColors: WidgetThemeColors, @ViewBuilder content: () -> Content) -> some View {
      

        ZStack {
            // Screen border    
            Rectangle()
                .fill(
                    LinearGradient( colors:
                                        themeColors.accentGradient! ,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(LinearGradient(colors: [Color.black.opacity(0.01), Color.black.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .cornerRadius(20)
                .padding(7)

            // LCD screen (always the same regardless of theme)
            RoundedRectangle(cornerRadius: 14)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .foregroundStyle(
                    EllipticalGradient(
                        stops: [
                            Gradient.Stop(color: Color(red: 0.58, green: 0.59, blue: 0.34), location: 0.00),
                            Gradient.Stop(color: Color(red: 0.46, green: 0.47, blue: 0.19), location: 1.00)
                        ],
                        center: UnitPoint(x: 0.5, y: 0.51)
                    )
                    .shadow(.inner(color: .black.opacity(0.25), radius: 0, x: 2, y: 2))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(.black.opacity(0.2))
                )
                .padding(14)

            // Content
            content()
        }
    }

    @ViewBuilder
    private func gameLifeButtons(themeColors: WidgetThemeColors) -> some View {
        ZStack(alignment: .center) {
            HStack(spacing: 10) {
                Image(themeColors.getImageName("widget-face-game-plus"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: gameIconSize, height: gameIconSize)
                Image(themeColors.getImageName("widget-face-game-button1"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: gameButton1Size, height: gameButton1Size * 0.88)
                    .offset(y: 10)
                Image(themeColors.getImageName("widget-face-game-button1"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: gameButton1Size, height: gameButton1Size * 0.88)
                    .offset(y: 10)
                Image(themeColors.getImageName("widget-face-game-button2"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: gameButton2Size, height: gameButton2Size)
                    .offset(y: 6)
                Image(themeColors.getImageName("widget-face-game-button2"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: gameButton2Size, height: gameButton2Size)
                    .offset(y: -8)
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom)

            ZStack(alignment: .bottomTrailing) {
                Color.red.opacity(0)
                Image(themeColors.getImageName("widget-face-game-dec"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: gameIconSize, height: gameIconSize)
            }
            .frame(height: 50)
        }
    }
    //MARK: - CLI View
    @ViewBuilder
    private func cliView() -> some View {
        let themeColors = getThemeColors()

        VStack(alignment: .leading) {
            if !entry.isOff {
                if entry.showCongratulations {
                    cliCongratulationsView(themeColors: themeColors)
                } else {
                    cliInProgressView(themeColors: themeColors)
                }
            } else {
                cliOffDayView(themeColors: themeColors)
            }
        }
    }

    @ViewBuilder
    private func cliInProgressView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text("Earned")
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .foregroundStyle(themeColors.textSecondary)
                .padding(.bottom, 4)
            AnimatedCentsView(
                dollarAmount: Int(entry.currentEarned),
                baseCents: Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100),
                startTime: entry.startTime,
                endTime: entry.endTime,
                isOff: entry.isOff,
                font: .custom("Home Video", size: 24, relativeTo: .title2),
                fontWeight: .bold,
                foregroundColor: themeColors.textPrimary,
                currencySymbol: localCurrencySymbol ?? "$"
            )
            Text(">_")
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .foregroundStyle(themeColors.textSecondary)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(.leading, 24)
    }

    @ViewBuilder
    private func cliCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text(NSLocalizedString("Total\nearned", comment: ""))
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .foregroundStyle(themeColors.textSecondary)
                .padding(.bottom, 4)
            Text(localCurrencySymbol ?? "$")
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .foregroundStyle(themeColors.textPrimary)
            + Text(String(format: "%.2f", entry.currentEarned))
                .font(.custom("Home Video", size: 26,))
                .fontWeight(.bold)
                .foregroundStyle(themeColors.textPrimary)

            Text(">_")
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .foregroundStyle(themeColors.textSecondary)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(.leading, 24)
    }

    @ViewBuilder
    private func cliOffDayView(themeColors: WidgetThemeColors) -> some View {
        VStack(alignment: .leading) {
            Text("No Work")
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .foregroundStyle(themeColors.textSecondary)
                .padding(.bottom)

            Text(":)")
                .font(.custom("Home Video", size: 24, relativeTo: .title2))
                .fontWeight(.bold)
                .foregroundStyle(themeColors.textPrimary)
        }
    }

//    // MARK: - Default View
//    @ViewBuilder
//    private func defaultView() -> some View {
//        ZStack(alignment: .center) {
//            Image(systemName: "square.and.pencil")
//                .font(.title)
//                .offset(y: -20)
//            Text("Tap and hold to edit")
//                .multilineTextAlignment(.center)
//                .offset(y: 20)
//                .padding()
//        }
//        .unredacted()// without this, the view will be redacted(wireframe like)
//    }

    // MARK: - Subviews (Shared Components)

    @ViewBuilder
    private func congratulationsView(message: String = NSLocalizedString("Today earned", comment: ""), textColor: Color) -> some View {
        VStack(){
            Text("🎊")
                .font(.system(size: 34))
                .fontWeight(.medium)
            Text(message)
                .font(.subheadline)
                .foregroundColor(textColor.opacity(0.6))
                .multilineTextAlignment(.center)
            earnedTextView(textColor: textColor)
        }
    }

    @ViewBuilder
    private func offdayView(textColor: Color, message: String = NSLocalizedString("Off Day", comment: ""), emoji: String = "😴") -> some View {
        VStack(spacing: 16) {
            Text(emoji)
                .font(.system(size:24))
                .opacity(0.6)
            Text(message)
                .font(.title2)
                .foregroundColor(textColor)
                .fontWeight(.semibold)

        }
    }

    @ViewBuilder
    private func timeRangeView(startTime: Date, endTime: Date, textColor: Color) -> some View {
        HStack {
            Text(convertHourToString(time: startTime))
                .foregroundColor(textColor)
                .font(.caption2)
            Spacer()
            Text(convertHourToString(time: endTime))
                .foregroundColor(textColor)
                .font(.caption2)
        }
    }

    @ViewBuilder
    private func earnedTextView(font: Font = .largeTitle, textColor: Color) -> some View {
        let dollarAmount = Int(entry.currentEarned)
        let baseCents = Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)

        AnimatedCentsView(
            dollarAmount: dollarAmount,
            baseCents: baseCents,
            startTime: entry.startTime,
            endTime: entry.endTime,
            isOff: entry.isOff,
            font: font,
            fontWeight: .medium,
            foregroundColor: textColor,
            currencySymbol: localCurrencySymbol ?? "$"
        )
    }

    @ViewBuilder
    private func progressRing(ringColor: Color? = nil, trackColor: Color? = nil) -> some View {
        let defaultRingColor = Color(hex: 0xFCF438)
        let actualRingColor = ringColor ?? defaultRingColor

        ZStack {
            CircularProgressView(progress: entry.progress / 2, startColor: actualRingColor, endColor: actualRingColor, trackColor: trackColor ?? Color.white.opacity(0.2))
                .frame(maxWidth: 140)
                //.offset(y: 16)
            Text(Image(systemName: "sun.max.fill"))
                .font(.footnote)
                .foregroundColor(trackColor)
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

    // MARK: - Digi Pet View
    @ViewBuilder
    private func digiPetView() -> some View {
        let themeColors = getThemeColors()

        GeometryReader { geometry in
            ZStack {
                // Background gradient
                themeColors.backgroundView()

                // Outer circle with gradient and outline
                Circle()
                    .fill(
                        LinearGradient(
                            colors: themeColors.accentGradient!,
                            startPoint: .topTrailing,
                            endPoint: .bottomLeading
                        )
                    )
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [Color.black.opacity(0.12), Color.black.opacity(0.5)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 0.5
                            )
                    )
                    .frame(width: geometry.size.width * 0.95, height: geometry.size.width * 0.95)
                
               

             
                    // Center display area
                    ZStack {
                        // Dark circle background
                        Circle()
                            .fill(Color(hex: 0x201D1D))
                            .frame(width: geometry.size.width * 0.72, height: geometry.size.width * 0.72)
                        
                        // Pattern overlay (alien characters)
                        Image("widget-face-digipet-pattern")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: geometry.size.width * 0.95, height: geometry.size.height * 0.95)
                        //LCD screen
                        RoundedRectangle(cornerRadius: 4)
                            .frame(width: geometry.size.width * 0.5, height: geometry.size .height * 0.5)
                            .foregroundStyle(Color(hex: 0xCFCFCF)
                                .shadow(.inner(color: .black.opacity(0.25), radius: 0, x: 4, y: 4)))
                            .overlay(
                                // Diagonal mask covering half the screen
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(
                                        LinearGradient(
                                            stops: [
                                                .init(color: Color.black.opacity(0.1), location: 0.0),
                                                .init(color: Color.black.opacity(0.1), location: 0.5),
                                                .init(color: Color.clear, location: 0.51),
                                                .init(color: Color.clear, location: 1.0)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )


                        //Content
                        VStack(spacing: 4) {
                            if !entry.isOff {
                                if entry.showCongratulations {
                                    digiPetCongratulationsView(themeColors: themeColors)
                                        .frame(width: geometry.size.width * 0.5, height: geometry.size .height * 0.5)
                                } else {
                                    digiPetInProgressView(themeColors: themeColors)
                                        .frame(width: geometry.size.width * 0.5, height: geometry.size .height * 0.5)
                                }
                            } else {
                                digiPetOffDayView(themeColors: themeColors)
                                    .frame(width: geometry.size.width * 0.5, height: geometry.size .height * 0.5)
                            }
                        }
                        

                    }

              

                   
                
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    @ViewBuilder
    private func digiPetInProgressView(themeColors: WidgetThemeColors) -> some View {
        GeometryReader { lcdGeometry in
            ZStack {
                // Currency symbol - top left
                Text(localCurrencySymbol ?? "$")
                    .font(.custom("Ark Pixel 10px M zh_cn", size: 16, relativeTo: .body))
                    .foregroundColor(Color.black.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.leading, lcdGeometry.size.width * 0.08)
                    .padding(.top, lcdGeometry.size.height * 0.08)

                // Pet hand - top right
                Image("widget-face-digipet-pet")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: lcdGeometry.size.width * 0.2, height: lcdGeometry.size.width * 0.2)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(.trailing, lcdGeometry.size.width * 0.08)
                    .padding(.top, lcdGeometry.size.height * 0.08)

                // Amount - center
                Text("\(Int(entry.currentEarned))")
                    .font(.custom("Ark Pixel 10px M zh_cn", size: 34, relativeTo: .largeTitle))
                    .foregroundColor(Color.black.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

                // Cents - bottom right
                Text(String(format: ".%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                    .font(.custom("Ark Pixel 10px M zh_cn", size: 20, relativeTo: .title3))
                    .foregroundColor(Color.black.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .padding(.trailing, lcdGeometry.size.width * 0.05)
                    .padding(.bottom, lcdGeometry.size.height * 0.05)
            }
        }
    }

    @ViewBuilder
    private func digiPetCongratulationsView(themeColors: WidgetThemeColors) -> some View {
        GeometryReader { lcdGeometry in
            ZStack {
                // Currency symbol - top left
                Text(localCurrencySymbol ?? "$")
                    .font(.custom("Ark Pixel 10px M zh_cn", size: 16, relativeTo: .body))
                    .foregroundColor(Color.black.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.leading, lcdGeometry.size.width * 0.08)
                    .padding(.top, lcdGeometry.size.height * 0.08)

                // Heart icon - bottom left
                Image("widgt-face-digipet-pet-heart")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: lcdGeometry.size.width * 0.5, height: lcdGeometry.size.width * 0.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                    .padding(.leading, lcdGeometry.size.width * 0.08)
                    .padding(.bottom, lcdGeometry.size.height * 0.08)

                // Total amount - top center
                Text(String(format: "%.0f", entry.currentEarned))
                    .font(.custom("Ark Pixel 10px M zh_cn", size: 34, relativeTo: .largeTitle))
                    .foregroundColor(Color.black.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                // Cents - top right
                Text(String(format: ".%02d", Int((entry.currentEarned.truncatingRemainder(dividingBy: 1.0)) * 100)))
                    .font(.custom("Ark Pixel 10px M zh_cn", size: 20, relativeTo: .title3))
                    .foregroundColor(Color.black.opacity(0.6))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(.trailing, lcdGeometry.size.width * 0.08)
                    .padding(.top, lcdGeometry.size.height * 0.4)
            }
        }
    }

    @ViewBuilder
    private func digiPetOffDayView(themeColors: WidgetThemeColors) -> some View {
      
        Text("OFF\nDAY")
            .font(.custom("Ark Pixel 10px M zh_cn", size: 24, relativeTo: .largeTitle))
            .foregroundColor(Color.black.opacity(0.6))
//            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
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
    SalaryCounterWidgetEntry(date: Date(), isPremium: false, isOff: true, startTime: Date(), endTime: Date(), currentEarned: 522.78, progress: 0.5, showCongratulations: true, widgetFace: WidgetFace(id: "Digi Pet"), forceDefaultTheme: false)
   
}
