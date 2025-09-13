//
//  TaskEditView.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 28/08/2025.
//

import SwiftUI

struct TaskEditView: View {
    @Environment(\.dismiss) private var dismiss
        @Environment(\.managedObjectContext) private var context
        
        // Task data - can be existing task or new task
        let originalTask: DummyTask?
        
        // Editing states
        @State private var taskTitle: String = ""
        @State private var taskDescription: String = ""
        @State private var selectedDate: Date = Date()
        @State private var selectedPriority: TaskPriority = .medium
        @State private var notificationEnabled: Bool = true
        @State private var startTime: Date = Date()
        @State private var endTime: Date = Date()
        
        // UI states
        @State private var showingDeleteAlert = false
        @State private var isEditing: Bool = true
        
        // Calendar navigation
        @State private var currentMonth: Date = Date()
        
        enum TaskPriority: String, CaseIterable {
            case high = "High"
            case medium = "Medium"
            case low = "Low"
            
            var color: Color {
                switch self {
                case .high: return Color("Coloro")
                case .medium:  return Color("Colorb")
                case .low: return Color("Colorp")
                }
            }
        }
        
        var isNewTask: Bool {
            originalTask == nil
        }
        
        init(task: DummyTask? = nil) {
            self.originalTask = task
        }
        
        var body: some View {
            NavigationStack {
                ZStack {
                    Color.black.ignoresSafeArea()
                    
                    ScrollView {
                        VStack(spacing: 20) {
                            // Header with task title
                            headerSection
                            
                            // Calendar section
                            calendarSection
                            
                            // Schedule section
                            scheduleSection
                            
                            // Task details section
                            taskDetailsSection
                            
                            // Time selection section
                            timeSelectionSection
                            
                            // Priority selection section
                            prioritySelectionSection
                            
                            // Notification toggle section
                            notificationSection
                            
                            // Action buttons
                            actionButtonsSection
                            
                            Spacer(minLength: 50)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                    }
                }
                .navigationBarHidden(true)
                .onAppear {
                    loadTaskData()
                }
            }
            .alert("Delete Task", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    deleteTask()
                }
            } message: {
                Text("Are you sure you want to delete this task?")
            }
        }
        
        // MARK: - Header Section
        private var headerSection: some View {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "arrow.left")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Text(isNewTask ? "New Task" : taskTitle)
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Spacer()
                
                // Profile or menu button placeholder
                Circle()
                    .fill(Color.purple)
                    .frame(width: 35, height: 35)
                    .overlay {
                        Image(systemName: "person.fill")
                            .foregroundColor(.white)
                            .font(.caption)
                    }
            }
            .padding(.horizontal, 5)
        }
        
        // MARK: - Calendar Section (Week Style)
        private var calendarSection: some View {
            VStack(spacing: 12) {
                // Selected Date Text
                Text(fullDateFormatter.string(from: selectedDate))
                    .font(.title3)
                    .foregroundColor(.purple)
                
                // Week Row
                HStack(spacing: 16) {
                    ForEach(weekDates, id: \.self) { date in
                        VStack {
                            Text(dayFormatter.string(from: date)) // "Mon"
                                .foregroundColor(.white)
                                .font(.footnote)
                            
                            Text(numberFormatter.string(from: date)) // "08"
                                .foregroundColor(.white)
                                .font(.footnote)
                        }
                        .padding(8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(selectedDate == date ? Color.purple : Color.clear, lineWidth: 2)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(selectedDate == date ? Color.purple.opacity(0.2) : Color.clear)
                                )
                        )
                        .onTapGesture {
                            withAnimation {
                                selectedDate = date
                            }
                        }
                    }
                }
            }
            .padding(.vertical, 10)
        }


        // MARK: - Compact Calendar Day View
        struct CalendarDayViewCompact: View {
            let date: Date
            @Binding var selectedDate: Date
            let currentMonth: Date
            
            private var dayNumber: String {
                let formatter = DateFormatter()
                formatter.dateFormat = "d"
                return formatter.string(from: date)
            }
            
            private var isSelected: Bool {
                Calendar.current.isDate(date, inSameDayAs: selectedDate)
            }
            
            private var isToday: Bool {
                Calendar.current.isDateInToday(date)
            }
            
            private var isInCurrentMonth: Bool {
                Calendar.current.isDate(date, equalTo: currentMonth, toGranularity: .month)
            }
            
            var body: some View {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedDate = date
                    }
                }) {
                    ZStack {
                        // Background
                        if isSelected {
                            Circle()
                                .fill(Color.purple)
                                .frame(width: 28, height: 28)
                        } else if isToday {
                            Circle()
                                .stroke(Color.purple, lineWidth: 1)
                                .frame(width: 28, height: 28)
                        }
                        
                        // Day number
                        Text(dayNumber)
                            .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                            .foregroundColor(getTextColor())
                            .frame(width: 28, height: 28)
                    }
                }
                .opacity(isInCurrentMonth ? 1.0 : 0.3) // Fade out days from other months
            }
            
            private func getTextColor() -> Color {
                if isSelected {
                    return .white
                } else if isToday {
                    return .purple
                } else {
                    return .white
                }
            }
        }

        // MARK: - Helper Properties
        private var monthYearString: String {
            let formatter = DateFormatter()
            formatter.dateFormat = "dd MMMM" // Matches "08 March" format from image
            return formatter.string(from: currentMonth)
        }

        private var currentMonthDays: [Date] {
            guard let monthInterval = Calendar.current.dateInterval(of: .month, for: currentMonth) else {
                return []
            }
            
            var days: [Date] = []
            var currentDate = monthInterval.start
            
            while currentDate < monthInterval.end {
                days.append(currentDate)
                guard let nextDate = Calendar.current.date(byAdding: .day, value: 1, to: currentDate) else {
                    break
                }
                currentDate = nextDate
            }
            
            return days
        }
        // MARK: - Week Helpers
        private var weekDates: [Date] {
            let calendar = Calendar.current
            guard let weekInterval = calendar.dateInterval(of: .weekOfMonth, for: selectedDate) else {
                return []
            }
            return (0..<7).compactMap {
                calendar.date(byAdding: .day, value: $0, to: weekInterval.start)
            }
        }

        private var fullDateFormatter: DateFormatter {
            let df = DateFormatter()
            df.dateFormat = "dd MMMM" // "08 March"
            return df
        }

        private var dayFormatter: DateFormatter {
            let df = DateFormatter()
            df.dateFormat = "EEE" // "Mon"
            return df
        }

        private var numberFormatter: DateFormatter {
            let df = DateFormatter()
            df.dateFormat = "dd" // "08"
            return df
        }

        // MARK: - Updated changeMonth function
        private func changeMonth(_ direction: Int) {
            withAnimation(.easeInOut(duration: 0.3)) {
                if let newMonth = Calendar.current.date(byAdding: .month, value: direction, to: currentMonth) {
                    currentMonth = newMonth
                    // Auto-select first day of the month when changing months
                    if let firstDay = currentMonthDays.first {
                        selectedDate = firstDay
                    }
                }
            }
        }
        
        // MARK: - Schedule Section
        private var scheduleSection: some View {
            VStack(alignment: .leading, spacing: 15) {
                Text("Schedule")
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                
                if isEditing {
                    VStack(spacing: 12) {
                        TextField("Task Title", text: $taskTitle)
                            .textFieldStyle(CustomTextFieldStyle())
                        
                        TextField("Task Description", text: $taskDescription, axis: .vertical)
                            .textFieldStyle(CustomTextFieldStyle())
                            .lineLimit(3...6)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(taskTitle.isEmpty ? "Tap to add title" : taskTitle)
                            .font(.headline)
                            .foregroundColor(.white)
                            .onTapGesture {
                                isEditing = true
                            }
                        
                        Text(taskDescription.isEmpty ? "Tap to add description" : taskDescription)
                            .font(.body)
                            .foregroundColor(.gray)
                            .onTapGesture {
                                isEditing = true
                            }
                    }
                }
            }
        }
        
        // MARK: - Task Details Section (when editing)
        private var taskDetailsSection: some View {
            Group {
                if isEditing {
                    VStack(alignment: .leading, spacing: 15) {
                        Button("Done Editing") {
                            isEditing = false
                            hideKeyboard()
                        }
                        .foregroundColor(.purple)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
            }
        }
        
        // MARK: - Time Selection Section
        private var timeSelectionSection: some View {
            HStack(spacing: 20) {
                // Start Time
                timeCard(title: "Start Time", date: $startTime)
                
                // End Time
                timeCard(title: "End Time", date: $endTime)
            }
        }

        @ViewBuilder
        private func timeCard(title: String, date: Binding<Date>) -> some View {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                
                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(.purple)
                        .font(.title3)
                    
                    DatePicker("", selection: date, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .datePickerStyle(.compact)
                        .colorScheme(.dark)
                }
               // .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
            }
        }

        // MARK: - Priority Selection Section
        private var prioritySelectionSection: some View {
            VStack(alignment: .leading, spacing: 10) {
                Text("Priority")
                    .font(.headline)
                    .foregroundColor(.white)
                
                HStack(spacing: 15) {
                    ForEach(TaskPriority.allCases, id: \.self) { priority in
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedPriority = priority
                            }
                        }) {
                            Text(priority.rawValue)
                                .font(.system(size: 16, weight: .medium))
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .frame(maxWidth: .infinity)
                                .background(
                                    selectedPriority == priority ? priority.color : Color.clear
                                )
                                .foregroundColor(selectedPriority == priority ? .black : .white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(priority.color, lineWidth: 2)
                                )
                                .cornerRadius(8)
                        }
                    }
                }
            }
        }

        
        // MARK: - Notification Section
        private var notificationSection: some View {
            VStack(alignment: .leading, spacing: 15) {
                HStack {
                    Text("Get alert for this task")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Toggle("", isOn: $notificationEnabled)
                        .toggleStyle(SwitchToggleStyle(tint: .purple))
                }
            }
        }
        
        // MARK: - Action Buttons Section
        private var actionButtonsSection: some View {
            HStack(spacing: 15) {
                // Edit/Save Button
                Button(action: {
                    if isEditing {
                        saveTask()
                    } else {
                        isEditing = true
                    }
                }) {
                    Text(isEditing ? "Save Task" : "Edit Task")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.purple)
                        .cornerRadius(12)
                }
                
                // Delete Button (only show for existing tasks)
                if !isNewTask {
                    Button(action: {
                        showingDeleteAlert = true
                    }) {
                        Text("Delete Task")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.gray.opacity(0.3))
                            .cornerRadius(12)
                    }
                }
            }
        }
        
        // MARK: - Helper Properties
    //    private var monthYearString: String {
    //        let formatter = DateFormatter()
    //        formatter.dateFormat = "dd MMMM"
    //        return formatter.string(from: currentMonth)
    //    }
    //
        private var calendarDays: [Date] {
            guard let monthInterval = Calendar.current.dateInterval(of: .month, for: currentMonth) else {
                return []
            }
            
            let monthStart = monthInterval.start
            
            // Find the start of the week for the first day of the month
            var startOfWeek = monthStart
            let weekday = Calendar.current.component(.weekday, from: monthStart)
            let daysToSubtract = (weekday == 1) ? 6 : weekday - 2 // Monday = 0
            
            if daysToSubtract > 0 {
                startOfWeek = Calendar.current.date(byAdding: .day, value: -daysToSubtract, to: monthStart) ?? monthStart
            }
            
            // Generate 42 days (6 rows × 7 days)
            var days: [Date] = []
            for i in 0..<42 {
                if let day = Calendar.current.date(byAdding: .day, value: i, to: startOfWeek) {
                    days.append(day)
                }
            }
            
            return days
        }
        
        // MARK: - Helper Functions
        private func loadTaskData() {
            guard let task = originalTask else { return }
            
            taskTitle = task.taskTitle
            taskDescription = task.taskDescription
            selectedDate = task.taskDate
            selectedPriority = TaskPriority(rawValue: task.taskPriority) ?? .medium
            
            // Set default times
            let calendar = Calendar.current
            startTime = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: selectedDate) ?? Date()
            endTime = calendar.date(bySettingHour: 22, minute: 0, second: 0, of: selectedDate) ?? Date()
        }
        
        private func saveTask() {
            guard !taskTitle.isEmpty else { return }
            
            // Combine selected date with start time
            let calendar = Calendar.current
            let startComponents = calendar.dateComponents([.hour, .minute], from: startTime)
            let finalDueDate = calendar.date(bySettingHour: startComponents.hour ?? 18,
                                            minute: startComponents.minute ?? 0,
                                            second: 0,
                                            of: selectedDate) ?? selectedDate
            
            if isNewTask {
                // Create new task logic here
                print("Creating new task: \(taskTitle)")
            } else {
                // Update existing task logic here
                print("Updating task: \(taskTitle)")
            }
            
            // Schedule notification if enabled
            if notificationEnabled {
                NotificationManager.shared.schedule(
                    taskID: originalTask?.id ?? UUID(),
                    title: taskTitle,
                    dueDate: finalDueDate
                )
            }
            
            isEditing = false
            dismiss()
        }
        
        private func deleteTask() {
            guard let task = originalTask else { return }
            
            // Cancel any pending notifications
            NotificationManager.shared.cancel(taskID: task.id)
            
            // Delete task logic here
            print("Deleting task: \(task.taskTitle)")
            
            dismiss()
        }
        
    //    private func changeMonth(_ direction: Int) {
    //        withAnimation(.easeInOut(duration: 0.3)) {
    //            if let newMonth = Calendar.current.date(byAdding: .month, value: direction, to: currentMonth) {
    //                currentMonth = newMonth
    //            }
    //        }
    //    }
    //
        private func hideKeyboard() {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
        // MARK: - Calendar Day View
    struct CalendarDayView: View {
        let date: Date
        @Binding var selectedDate: Date
        let currentMonth: Date
        
        private var dayNumber: String {
            let formatter = DateFormatter()
            formatter.dateFormat = "d"
            return formatter.string(from: date)
        }
        
        private var isSelected: Bool {
            Calendar.current.isDate(date, inSameDayAs: selectedDate)
        }
        
        private var isInCurrentMonth: Bool {
            Calendar.current.isDate(date, equalTo: currentMonth, toGranularity: .month)
        }
        
        private var isToday: Bool {
            Calendar.current.isDateInToday(date)
        }
        
        var body: some View {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedDate = date
                }
            }) {
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.purple)
                            .frame(width: 35, height: 35)
                    }
                    
                    Text(dayNumber)
                        .font(.system(size: 16, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(getTextColor())
                }
            }
            .frame(width: 35, height: 35)
        }
        
        private func getTextColor() -> Color {
            if isSelected {
                return .white
            } else if isToday {
                return .purple
            } else if isInCurrentMonth {
                return .white
            } else {
                return .gray
            }
        }
    }

    // MARK: - Custom Text Field Style
    struct CustomTextFieldStyle: TextFieldStyle {
        func _body(configuration: TextField<Self._Label>) -> some View {
            configuration
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.2))
                .cornerRadius(12)
                .foregroundColor(.white)
        }
    }


#Preview {
    TaskEditView()
}
