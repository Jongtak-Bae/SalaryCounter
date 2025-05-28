import SwiftUI
import WidgetKit

struct EditView: View {
    // MARK: - Properties
    @Binding var wage: Double
    @Binding var selectedSalaryType: SalaryType
    @Binding var selectedWorkdays: Set<DayOfWeek>
    @Binding var startTime: Date
    @Binding var endTime: Date
    
    @ObservedObject var earningModel: EarningModel
    
//    @Binding var workHoursPerDay: Double
//    @Binding var workDaysPerWeek: Double
//    @Binding var hourlyWage: Double
//    @Binding var isTodayOff: Bool
    
    
    // Local variables
    @Environment(\.presentationMode) var presentationMode
    @State private var wageText: String = ""
    @State private var workHoursPerDayText: String = ""
    @State private var originalWageText: String = ""
    @State private var originalWorkHoursPerDayText: String = ""
    @FocusState private var focusedField: Field?
    @State private var liveActivity: Bool = false
    
    enum Field: Hashable {
        case wage, workHoursPerDay
    }
    
    private let adaptiveColumn = [
        GridItem(.adaptive(minimum: 60))
    ]
    private var localCurrencySymbol: String? {
        getLocalCurrencySymbol()
    }

    // MARK: - Body
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Spacer()
                    salaryInputSection
                    workdaySelectionSection
                    //workHoursInputSection
                    timePickerSection
//                    Divider()
//                    Toggle("Live Activity", isOn: $earningModel.liveActivityEnabled)
//                        .padding()
//                        .onChange(of: earningModel.liveActivityEnabled){
//                            print("liveActivityEnabled \(earningModel.liveActivityEnabled)")
//                        }
                     
                  
                }
                .padding(.top)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: dismissButton,
                trailing: saveButton
            )
            .onTapGesture {
                hideKeyboard()
            }
            
        }
        .onAppear {
            loadSavedSettings()
            initializeTextFields()
        }
    }
    
    // MARK: - Views
    private var salaryInputSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Enter your salary")
                .font(.headline)
            
            HStack {
                Text(localCurrencySymbol ?? "$")
                    .font(.title)
                CustomTextField(
                    text: $wageText,
                    placeholder: "Enter your Salary",
                    keyboardType: .decimalPad
                )
                
                .focused($focusedField, equals: .wage)
                .onChange(of: wageText) { oldWageText, newWageText in
                    updateWage(newWageText) }
                .onChange(of: focusedField) { oldField, newField in
                    updateWageTextOnFocusChange(oldField: oldField, newField: newField) }
                // Add a toolbar with a Done button above the keyboard
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button {
                            hideKeyboard()
                        } label: {
                            Text("Done")
                                .foregroundStyle(Color("Primary"))
                        }
                    }
                }
                
                salaryTypePicker
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 20)
    }
    
    private var salaryTypePicker: some View {
        Picker("Salary Type", selection: $selectedSalaryType) {
            ForEach(SalaryType.allCases) { type in
                Text(type.localizedName).tag(type)
            }
        }
        .pickerStyle(.menu)
        .frame(height: 46)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.5), lineWidth: 1)
        )
        .tint(Color("Primary"))
    }
    
    private var workdaySelectionSection: some View {
        
        VStack(alignment: .leading, spacing: 10) {
            Text("Select your workdays")
                .font(.headline)
            
            LazyVGrid(columns: adaptiveColumn, spacing: 16) {
                ForEach(DayOfWeek.allCases) { day in
                    ChipView(day: day, selectedWorkdays: $selectedWorkdays)
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 20)
        
    }
    

    private var timePickerSection: some View {
        VStack {
            DatePicker("Your work start time", selection: $startTime, displayedComponents: .hourAndMinute)
                .padding(.horizontal)
            DatePicker("Your work end time", selection: $endTime, displayedComponents: .hourAndMinute)
                .padding(.horizontal)
        }
    }
    
    // MARK: - Buttons
    private var dismissButton: some View {
        Button(action: {
            presentationMode.wrappedValue.dismiss()
        }) {
            Image(systemName: "xmark")
                .foregroundColor(Color("Primary"))
        }
    }
    
    private var saveButton: some View {
        Button(action: saveSettings) {
            Text("Save")
                .font(.headline)
                .foregroundColor(Color("Primary"))
        }
    }
    
    // MARK: - Functions
    private func initializeTextFields() {
        wageText = String(format: "%.2f", wage)
        //workHoursPerDayText = String(format: "%.0f", workHoursPerDay)
        originalWageText = wageText
        //originalWorkHoursPerDayText = workHoursPerDayText
    }
    
    private func updateWage(_ value: String) {
        if let value = Double(wageText) {
            wage = value
        }
    }
    

    
    private func updateWageTextOnFocusChange(oldField: Field?, newField: Field?) {
        if newField == .wage {
            if wageText == originalWageText {
                wageText = ""
            }
        } else if oldField == .wage {
            if wageText.isEmpty {
                wageText = originalWageText
            } else if let value = Double(wageText) {
                wage = value
            } else {
                wageText = originalWageText
            }
        }
    }
    

   
    private func saveSettings() {
        earningModel.setInputs(
                       wage: wage,
                       selectedSalaryType: selectedSalaryType,
                       selectedWorkdays: selectedWorkdays,
                       startTime: startTime,
                       endTime: endTime
                   )
      
        hideKeyboard()
       
        updateUserDefaults()
        WidgetCenter.shared.reloadAllTimelines()
        presentationMode.wrappedValue.dismiss()
    }
    
    
    private func loadSavedSettings() {
        let sharedDefaults = UserDefaults(suiteName: "group.salarycounter")
        
        // Load saved salary type
        if let savedSalaryType = sharedDefaults?.string(forKey: "salaryType"),
           let salaryType = SalaryType(rawValue: savedSalaryType) {
            selectedSalaryType = salaryType
        }
        
        if let savedwage = sharedDefaults?.object(forKey: "wage") as? Double {
            wage = savedwage
        }
        
        if let savedStartTime = sharedDefaults?.object(forKey: "startTime") as? Date {
            startTime = savedStartTime
        }
        if let savedEndTime = sharedDefaults?.object(forKey: "endTime") as? Date {
            endTime = savedEndTime
        }
        
        // Load saved workdays
        if let savedWorkdays = sharedDefaults?.array(forKey: "selectedWorkdays") as? [String] {
            selectedWorkdays = Set(savedWorkdays.compactMap { DayOfWeek(rawValue: $0) })
           // workDaysPerWeek = Double(selectedWorkdays.count)
        }
    }
    
    private func updateUserDefaults() {
        let sharedDefaults = UserDefaults(suiteName: "group.salarycounter")
        sharedDefaults?.set(wage, forKey: "wage")
        sharedDefaults?.set(startTime, forKey: "startTime")
        sharedDefaults?.set(endTime, forKey: "endTime")
        sharedDefaults?.set(selectedSalaryType.rawValue, forKey: "salaryType")
        // Convert Set<DayOfWeek> to Array<String>
        let selectedDaysArray = Array(selectedWorkdays.map { $0.rawValue })
        sharedDefaults?.set(selectedDaysArray, forKey: "selectedWorkdays")
        
    }
    
    private func hideKeyboard() {
        focusedField = nil
    }
    
    private func getLocalCurrencySymbol() -> String? {
        let locale = Locale.current
        return locale.currencySymbol
    }
    
    private func autoStartLiveActivity() {
        
    }
    
    

 
}

// MARK: - ChipView
struct ChipView: View {
    let day: DayOfWeek
    @Binding var selectedWorkdays: Set<DayOfWeek>
    //@Binding var workDaysPerWeek: Double
    
    var body: some View {
        // Determine if the day is selected
        let isSelected = selectedWorkdays.contains(day)
        
        Text(day.localizedName)
            .padding(10)
            .frame(width: 60)
            .background(isSelected ? Color("Primary") : Color.gray.opacity(0.2))
            .foregroundColor(isSelected ? Color("White") : Color("Primary"))
            .cornerRadius(10)
            .onTapGesture {
                toggleWorkdaySelection(day)
            }
    }
    
    // Function to toggle day selection
    private func toggleWorkdaySelection(_ day: DayOfWeek) {
        if selectedWorkdays.contains(day) {
            selectedWorkdays.remove(day)
        } else {
            selectedWorkdays.insert(day)
        }
        //workDaysPerWeek = Double(selectedWorkdays.count)
       
    }
}


// MARK: - Preview

