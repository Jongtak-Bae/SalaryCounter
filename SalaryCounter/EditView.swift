
import SwiftUI
import WidgetKit

struct EditView: View {
    // MARK: - Properties
    @Environment(\.presentationMode) var presentationMode
    
    @Binding var wage: Double
    @Binding var workHoursPerDay: Double
    @Binding var workDaysPerWeek: Double
    @Binding var startTime: Date
    @Binding var endTime: Date
    @Binding var hourlyWage: Double
    @Binding var selectedWorkdays: Set<DayOfWeek>
    @Binding var isTodayOff: Bool
    @State private var wageText: String = ""
    @State private var workHoursPerDayText: String = ""
    @State private var originalWageText: String = ""
    @State private var originalWorkHoursPerDayText: String = ""
    @State private var selectedSalaryType: SalaryType = .monthly
    
    @FocusState private var focusedField: Field?
    private let adaptiveColumn = [
        GridItem(.adaptive(minimum: 60))
    ]
    private var localCurrencySymbol: String? {
        getLocalCurrencySymbol()
    }
    
    enum Field: Hashable {
        case wage, workHoursPerDay
    }
    
    enum SalaryType: String, CaseIterable, Identifiable {
        case weekly = "Weekly"
        case biWeekly = "Bi-weekly"
        case monthly = "Monthly"
        case yearly = "Yearly"
        
        var id: String { self.rawValue }
    }
    
    
    
    // MARK: - Body
    var body: some View {
#if os(iOS)
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Spacer()
                    
                    salaryInputSection
                    workdaySelectionSection
                    //workHoursInputSection
                    timePickerSection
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
#endif
    }
    
    #if os(iOS)
    // MARK: - View Components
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
                        Button("Done") {
                            hideKeyboard()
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
                Text(type.rawValue).tag(type)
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
                    ChipView(day: day, selectedWorkdays: $selectedWorkdays, workDaysPerWeek: $workDaysPerWeek)
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 20)
        
    }
    
    private var workHoursInputSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Hours worked each day")
                .font(.headline)
            CustomTextField(
                text: $workHoursPerDayText,
                placeholder: "Hours worked each day",
                keyboardType: .numberPad
            )
            .focused($focusedField, equals: .workHoursPerDay)
            .onChange(of: workHoursPerDayText) { oldValue, newValue in
                updateWorkHoursPerDay(newValue)
            }
            .onChange(of: focusedField) { oldField, newField in
                updateWorkHoursTextOnFocusChange(oldField: focusedField, newField: newField)
            }
            // Add a toolbar with a Done button above the keyboard
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        hideKeyboard()
                    }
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
    #endif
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
        workHoursPerDayText = String(format: "%.0f", workHoursPerDay)
        originalWageText = wageText
        originalWorkHoursPerDayText = workHoursPerDayText
    }
    
    private func updateWage(_ value: String) {
        if let value = Double(wageText) {
            wage = value
        }
    }
    
    private func updateWorkHoursPerDay(_ value: String) {
        if let value = Double(workHoursPerDayText) {
            workHoursPerDay = value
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
    
    private func updateWorkHoursTextOnFocusChange(oldField: Field?, newField: Field?) {
        if newField == .workHoursPerDay {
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
    
    
    
    
    private func saveSettings() {
        hideKeyboard()
        calculateWorkHours(startTime: startTime, endTime: endTime)
        hourlyWage = calculateHourlyWage()
        updateUserDefaults()
        isTodayOff = !isTodayAWorkday(selectedWorkdays: selectedWorkdays)
        WidgetCenter.shared.reloadAllTimelines()
        presentationMode.wrappedValue.dismiss()
    }
    
    
    // Function to check if today is a workday
    private func isTodayAWorkday(selectedWorkdays: Set<DayOfWeek>) -> Bool {
        let today = getTodayDayOfWeek()
        return selectedWorkdays.contains(today)
    }
    
    // Function to get today's day of the week as DayOfWeek enum
    private func getTodayDayOfWeek() -> DayOfWeek {
        let calendar = Calendar.current
        let weekdayIndex = calendar.component(.weekday, from: Date())
        
        // Convert weekday index to DayOfWeek enum (Sunday is 1 in Calendar)
        switch weekdayIndex {
        case 1: return .sunday
        case 2: return .monday
        case 3: return .tuesday
        case 4: return .wednesday
        case 5: return .thursday
        case 6: return .friday
        case 7: return .saturday
        default: return .monday // Default case
        }
    }
    
    private func loadSavedSettings() {
        let sharedDefaults = UserDefaults(suiteName: "group.salarycounter")
        
        // Load saved salary type
        if let savedSalaryType = sharedDefaults?.string(forKey: "salaryType"),
           let salaryType = SalaryType(rawValue: savedSalaryType) {
            selectedSalaryType = salaryType
        }
        
        // Load saved workdays
        if let savedWorkdays = sharedDefaults?.array(forKey: "selectedWorkdays") as? [String] {
            selectedWorkdays = Set(savedWorkdays.compactMap { DayOfWeek(rawValue: $0) })
            workDaysPerWeek = Double(selectedWorkdays.count)
        }
    }
    
    private func updateUserDefaults() {
        let sharedDefaults = UserDefaults(suiteName: "group.salarycounter")
        sharedDefaults?.set(hourlyWage, forKey: "hourlyWage")
        sharedDefaults?.set(startTime, forKey: "startTime")
        sharedDefaults?.set(endTime, forKey: "endTime")
        sharedDefaults?.set(selectedSalaryType.rawValue, forKey: "salaryType")
        // Convert Set<DayOfWeek> to Array<String>
        let selectedDaysArray = Array(selectedWorkdays.map { $0.rawValue })
        sharedDefaults?.set(selectedDaysArray, forKey: "selectedWorkdays")
        sharedDefaults?.synchronize()
        // Post a notification to indicate UserDefaults was updated
        NotificationCenter.default.post(name: UserDefaults.didChangeNotification, object: nil)
        print("user default update")
    }
    
    private func hideKeyboard() {
        focusedField = nil
    }
    
    private func getLocalCurrencySymbol() -> String? {
        let locale = Locale.current
        return locale.currencySymbol
    }
    
    private func calculateHourlyWage() -> Double {
        let workDaysPerMonth = workDaysPerWeek * 4
        
        switch selectedSalaryType {
        case .weekly:
            hourlyWage = (wage * 4) / (workHoursPerDay * workDaysPerMonth)
        case .biWeekly:
            hourlyWage = (wage * 2) / (workHoursPerDay * workDaysPerMonth)
        case .monthly:
            hourlyWage = wage / (workHoursPerDay * workDaysPerMonth)
        case .yearly:
            hourlyWage = (wage / 12) / (workHoursPerDay * workDaysPerMonth)
        }
        
        return hourlyWage
    }
    // Function to calculate the work hours
    private func calculateWorkHours(startTime: Date, endTime: Date) {
        if startTime < endTime {
            let calendar = Calendar.current
            
            // Calculate the difference in time between startTime and endTime
            let components = calendar.dateComponents([.hour, .minute], from: startTime, to: endTime)
            
            // Get the hours and minutes
            let hours = components.hour ?? 0
            let minutes = components.minute ?? 0
            
            // Convert the time to hours as Double
            workHoursPerDay = Double(hours) + Double(minutes) / 60.0
        }else {
            workHoursPerDay = 0.0
        }
        
    }
    
    
}
// MARK: - ChipView
struct ChipView: View {
    let day: DayOfWeek
    @Binding var selectedWorkdays: Set<DayOfWeek>
    @Binding var workDaysPerWeek: Double
    
    var body: some View {
        // Determine if the day is selected
        let isSelected = selectedWorkdays.contains(day)
        
        Text(day.rawValue)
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
        workDaysPerWeek = Double(selectedWorkdays.count)
       
    }
}

#if os(iOS)
// MARK: - Custom Text Field
struct CustomTextField: View {
    @Binding var text: String
    var placeholder: String
    var icon: String? // Optional: Use an icon or symbol
    var borderColor: Color = Color.gray.opacity(0.5)
    var cornerRadius: CGFloat = 12.0
    var keyboardType: UIKeyboardType = .default
    var textSize: CGFloat = 18.0 // New: Text size for input
    var height: CGFloat = 32.0 // New: Height of the TextField
    
    var body: some View {
        HStack {
            // Optional icon in front of the text field
            if let icon = icon {
                Image(systemName: icon)
                    .foregroundColor(.gray)
            }
            
            // TextField with customizable text size and height
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .font(.system(size: textSize)) // Set text size
                .padding(.vertical, (height - textSize) / 2) // Adjust vertical padding to match height
                .padding(.horizontal)
                .cornerRadius(cornerRadius)
                .frame(height: height) // Set custom height
        }
        .padding(8)
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(borderColor, lineWidth: 1)
        )
    }
}
#endif

// MARK: - Preview
//struct SettingsView_Previews: PreviewProvider {
//    static var previews: some View {
//        EditView(
//            wage: .constant(4000),
//            workHoursPerDay: .constant(8),
//            workDaysPerWeek: .constant(5),
//            startTime: .constant(Date()),
//            endTime: .constant(Date()),
//            hourlyWage: .constant(25),
//        )
//        .preferredColorScheme(.dark)
//    }
//}

