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
            
            Text("Welcome to Salary Counter")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.bottom, 40)
            
                .multilineTextAlignment(.center)
                //.foregroundColor(Color("White"))
       
            
            VStack(alignment: .leading,spacing: 20){
                HStack(alignment: .center){
                    Image(systemName: "dollarsign.circle.fill")
                        .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                        .foregroundColor(/*@START_MENU_TOKEN@*/.blue/*@END_MENU_TOKEN@*/)
                        .symbolRenderingMode(.hierarchical)
                    
                    VStack(alignment: .leading){
                        Text("Real-Time Earnings Count")
                            .font(.headline)
                        Text("Watch your earnings increase in real time as you work.")
                            .foregroundColor(Color("Secondary"))
                    }
                }
                
                HStack(alignment: .center){
                    Image(systemName: "plus.square.fill.on.square.fill")
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(.green)
                        .font(.title)
                    
                    VStack(alignment: .leading){
                        Text("Widget")
                            .font(.headline)
                        Text("Add the MotivCount widget to your Home Screen, or Standby Mode for instant motivation.")
                            .foregroundColor(Color("Secondary"))
                    }
                }
                
                HStack(alignment: .center){
                    Image(systemName: "rectangle.3.group.fill")
                        .foregroundColor(.orange)
                        .font(/*@START_MENU_TOKEN@*/.title/*@END_MENU_TOKEN@*/)
                        .offset(x: -4)
                    
                    VStack(alignment: .leading){
                        Text("Customizable Templates")
                            .font(.headline)
                        Text("Various widget faces to choose")
                            .foregroundColor(Color("Secondary"))
                    }
                    .offset(x: -9)
                }
                
                HStack(alignment: .center){
                    Image(systemName: "lock")
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(.green)
                        .font(.title)
                    
                    VStack(alignment: .leading){
                        Text("Privacy First")
                            .font(.headline)
                        Text("Your data stays private. MotivCount doesn’t track or store any personal information.")
                            .foregroundColor(Color("Secondary"))
                    }
                }
               
                
    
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

#Preview {
    
    Group{
        WelcomeView(showWelcome:.constant(true) ).preferredColorScheme(.dark)
  
    }
   
}
