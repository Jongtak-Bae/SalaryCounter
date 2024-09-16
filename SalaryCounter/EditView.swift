import SwiftUI
import WidgetKit

struct EditView: View {
    // MARK: - Properies
    @Environment(\.presentationMode) var presentationMode
    
    @Binding var monthlyWage: Double //get from user input and pass to home view
    @Binding var workHoursPerDay: Double//get from user input and pass to home view
    @Binding var workDaysPerWeek: Double //get from user input and pass to home view
   
    @Binding var startTime: Date//get from user input and pass to home view
    @Binding var endTime: Date//get from user input and pass to home view
    
    @Binding var hourlyWage: Double // this should be calcaulated by user input
    
    @State private var monthlyWageText: String = ""
    @State private var workHoursPerDayText: String = ""
    @State private var originalMonthlyWageText: String = ""
    @State private var originalWorkHoursPerDayText: String = ""
    @FocusState private var focusedField: Field?
    
    private var localCurrencySymbol: String? {
        getLocalCurrencySymbol()
    }
    
    enum Field: Hashable {
        case monthlyWage, workHoursPerDay
    }
   
   // MARK: - Body
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Spacer().frame(height: 20)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Enter your monthly salary")
                            .font(.headline)
                        
                        HStack(){
                            Text(localCurrencySymbol ?? "$")
                            TextField("Enter monthly salary", text: $monthlyWageText)
                                .keyboardType(.numberPad)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .focused($focusedField, equals: .monthlyWage)
                                .onChange(of: monthlyWageText) {
                                    if let value = Double(monthlyWageText) {
                                        monthlyWage = value
                                    }
                                }
                            //clear text in field when get focus, retrive orginal text when lost focus
                                .onChange(of: focusedField) { oldField, newField in
                                    if newField == .monthlyWage {
                                        // Clear the TextField when it gains focus
                                        if monthlyWageText == originalMonthlyWageText {
                                            monthlyWageText = ""
                                        }
                                    } else if oldField == .monthlyWage {
                                        // Retrieve the original value when it loses focus
                                        if monthlyWageText.isEmpty {
                                            monthlyWageText = originalMonthlyWageText
                                        } else if let value = Double(monthlyWageText) {
                                            monthlyWage = value
                                        } else {
                                            monthlyWageText = originalMonthlyWageText
                                        }
                                    }
                                }
                            
                            
                        }
                        
                        
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Hours worked each day")
                            .font(.headline)
                        
                        TextField("Hours worked each day", text: $workHoursPerDayText)
                            .keyboardType(.numberPad)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .focused($focusedField, equals: .workHoursPerDay)
                            .onChange(of: workHoursPerDayText) {
                                if let value = Double(workHoursPerDayText) {
                                    workHoursPerDay = value
                                }
                            }
                            .onChange(of: focusedField) {
                                if focusedField == .workHoursPerDay {
                                    if workHoursPerDayText == originalWorkHoursPerDayText {
                                        workHoursPerDayText = ""
                                    }
                                } else {
                                    if workHoursPerDayText.isEmpty {
                                        workHoursPerDayText = originalWorkHoursPerDayText
                                    } else if let value = Double(workHoursPerDayText) {
                                        workHoursPerDay = value
                                    } else {
                                        workHoursPerDayText = originalWorkHoursPerDayText
                                    }
                                }
                            }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Number of workdays each week")
                            .font(.headline)
                        Slider(value: $workDaysPerWeek, in: 1...7, step: 1)
                            .accentColor(Color("Primary"))
                        Text("\(Int(workDaysPerWeek)) days")
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                    
                    VStack {
                        DatePicker("Your work start Time", selection: $startTime, displayedComponents: .hourAndMinute)
                            .padding(.horizontal)
                        DatePicker("Your work end Time", selection: $endTime, displayedComponents: .hourAndMinute)
                            .padding(.horizontal)
                    }
                }
                .padding(.top)
                
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(Color("Primary"))
                },
                trailing: Button(action: {
                    saveSettings()
                }) {
                    Text("Save")
                        .font(.headline)
                        .foregroundColor(Color("Primary"))
                }
            )
        }
        .onAppear {
            
            monthlyWageText = String(format: "%.0f", monthlyWage)
            workHoursPerDayText = String(format: "%.0f", workHoursPerDay)
            originalMonthlyWageText = monthlyWageText
            originalWorkHoursPerDayText = workHoursPerDayText
            
            
        }
    }
   // MARK: - Functions
    private func calculateHourlyWage()-> Double{
        let workDaysPerMonth = workDaysPerWeek * 4
        hourlyWage = monthlyWage / (workHoursPerDay * workDaysPerMonth)
        
        return hourlyWage
        
        
    }
    private func saveSettings() {
        hideKeyboard()
        hourlyWage = calculateHourlyWage()
        updateUserDefaults()
        presentationMode.wrappedValue.dismiss()
    }
    
    private func updateUserDefaults() {
        let sharedDefaults = UserDefaults(suiteName: "group.salarycounter")
        sharedDefaults?.set(hourlyWage, forKey: "hourlyWage")
        sharedDefaults?.set(startTime, forKey: "startTime")
        sharedDefaults?.set(endTime, forKey: "endTime")
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    private func hideKeyboard() {
        focusedField = nil
    }
    
    private func getLocalCurrencySymbol() -> String? {
        let locale = Locale.current
        let localCurrencySymbol = locale.currencySymbol
        return localCurrencySymbol
        
    }
    
  
    
}
struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        EditView(
            monthlyWage: .constant(4000),
            workHoursPerDay: .constant(8),
            workDaysPerWeek: .constant(5),
            startTime: .constant(Date()),
            endTime: .constant(Date()),
            hourlyWage: .constant(25)
          

        )
        .preferredColorScheme(.dark)
    }
}
