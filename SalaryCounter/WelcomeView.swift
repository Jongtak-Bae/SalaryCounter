//
//  WelcomeView.swift
//  SalaryCounter
//
//  Created by peizhe9 on 2024-08-19.
//

import SwiftUI

struct WelcomeView: View {
    
    @Binding var showWelcome: Bool
    
    var body: some View {
        
        VStack{
         
            Image("appiconimage")
                .resizable()
                .frame(width: 48, height: 48)
                .cornerRadius(14)
            Text(NSLocalizedString("Welcome to Salary Counter", comment: ""))
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.bottom, 40)
                .multilineTextAlignment(.center)
          
            VStack(alignment: .leading,spacing: 20){
                HighLightingView(
                    icon: "dollarsign.circle.fill",
                    iconColor: .blue,
                    title: "Real-Time Earnings Count",
                    description: "Watch your earnings increase in real time as you work."
                    )
                
                HighLightingView(
                    icon: "plus.square.fill.on.square.fill",
                    iconColor: .green,
                    title: "Widget",
                    description: "Add the MotivCount widget to your Home Screen, or Standby Mode for instant motivation."
                    )
    
                HighLightingView(
                    icon:  "rectangle.fill.on.rectangle.angled.fill",
                    iconColor: .orange,
                    title: "Customizable Templates",
                    description: "Various widget faces to choose."
                    )
    
                HighLightingView(
                    icon:  "lock",
                    iconColor: .green,
                    title: "Privacy First",
                    description: "Your data stays private. MotivCount doesn’t track or store any personal information."
                    )
            }
            .padding(36)
            
            Spacer()
            
            Button{
               showWelcome = false
               
            } label: {
                Text("Get Started")
                    .frame(maxWidth: .infinity)
            }
            .controlSize(.large)
            .foregroundColor(Color("White"))
            .buttonStyle(.borderedProminent)
            .tint(Color("Primary"))
            .padding(.bottom)
            
            
        }
        .padding()
       
        
    }
    
    
}

//MARK: - HighLightingView
struct HighLightingView: View {
    var icon: String
    var iconColor: Color
    var title: String
    var description: String


    var body: some View {
        HStack(alignment: .center, spacing: 16){
            Image(systemName: icon)
                .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                .foregroundColor(iconColor)
                .symbolRenderingMode(.hierarchical)
                .frame(width: 24, height: 24)

            VStack(alignment: .leading){
                Text(NSLocalizedString(title, comment: ""))
                    .font(.headline)
                Text(NSLocalizedString(description, comment: ""))
                    .foregroundColor(Color("Secondary"))
            }
        }
    }
}
// MARK: - Preview
#Preview {
    Group{
        WelcomeView(showWelcome:.constant(true) ).preferredColorScheme(.light)
  
    }
   
}
