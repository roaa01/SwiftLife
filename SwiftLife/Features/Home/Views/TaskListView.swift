//
//  TaskListView.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 28/08/2025.
//

import SwiftUI
import Foundation

struct DummyTask: Identifiable, Hashable {
    var id = UUID()
    var taskTitle: String
    var taskDescription: String
    var taskDate: Date
    var taskPriority: String
}

let sampleTasks: [DummyTask] = [
    DummyTask(taskTitle: "Finish SwiftUI project",
              taskDescription: "Implement Core Data and navigation",
              taskDate: Date(),
              taskPriority: "High"),

    
    DummyTask(taskTitle: "Buy groceries",
              taskDescription: "Milk, Eggs, Bread",
              taskDate: Date(),
              taskPriority: "Medium"),
    
    DummyTask(taskTitle: "Read a book",
              taskDescription: "30 minutes of reading",
              taskDate: Date(),
              taskPriority: "Low"),
    
    DummyTask(
        taskTitle: "Exercise",
        taskDescription: "30 minutes workout",
        taskDate: Date(),
        taskPriority: "Medium"
    ),
    
    DummyTask(
        taskTitle: "Call mom",
        taskDescription: "Weekly check-in call",
        taskDate: Date(),
        taskPriority: "High"
    ),
    
    DummyTask(
        taskTitle: "Tomorrow task 1",
        taskDescription: "30 minutes of reading",
        taskDate: Calendar.current.date(byAdding: .day, value: 1, to: Date())!,
        taskPriority: "Low"
    ),
    DummyTask(
        taskTitle: "Tomorrow task 2",
        taskDescription: "30 minutes of reading",
        taskDate: Calendar.current.date(byAdding: .day, value: 1, to: Date())!,
        taskPriority: "Medium"
    ),
    DummyTask(
        taskTitle: "Tomorrow task 3",
        taskDescription: "30 minutes of reading",
        taskDate: Calendar.current.date(byAdding: .day, value: 1, to: Date())!,
        taskPriority: "High"
    )
]

//
//  TaskListView.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 28/08/2025.
//

import SwiftUI
import Foundation

struct TaskListView: View {
    @State private var tasks = sampleTasks
    @State private var searchText = ""
    @State private var completedTaskIds: Set<UUID> = [] // Track completed tasks by ID
    
    var filteredTasks: [DummyTask] {
        if searchText.isEmpty {
            return tasks
        } else {
            return tasks.filter { task in
                task.taskTitle.localizedCaseInsensitiveContains(searchText) ||
                task.taskDescription.localizedCaseInsensitiveContains(searchText) ||
                task.taskPriority.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var todaysTasks: [DummyTask] {
        filteredTasks.filter { Calendar.current.isDateInToday($0.taskDate) }
    }
    
    var tomorrowsTasks: [DummyTask] {
        filteredTasks.filter { Calendar.current.isDateInTomorrow($0.taskDate) }
    }
    
    // Dynamic progress calculation
    var dailyProgress: (completed: Int, total: Int, percentage: Double) {
        let todaysTasksCount = todaysTasks.count
        let completedTasksCount = todaysTasks.filter { completedTaskIds.contains($0.id) }.count
        let percentage = todaysTasksCount > 0 ? Double(completedTasksCount) / Double(todaysTasksCount) * 100 : 0
        return (completed: completedTasksCount, total: todaysTasksCount, percentage: percentage)
    }
    
    private func toggleTaskCompletion(_ task: DummyTask) {
        if completedTaskIds.contains(task.id) {
            completedTaskIds.remove(task.id)
        } else {
            completedTaskIds.insert(task.id)
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerView
                    searchBarView
                    dailyProgressSection
                    todaysTasksSection
                    tomorrowsTasksSection
                    
                    // Add some extra space at the bottom to ensure scrollability
                    Color.clear
                        .frame(height: 50)
                }
                .padding(.horizontal)
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("")
            .navigationBarHidden(true)
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("You have got \(todaysTasks.count) tasks")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                Text("today to complete ✏️")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            // Profile image placeholder
            Circle()
                .fill(Color.purple)
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: "person.fill")
                        .foregroundColor(.white)
                )
        }
    }
    
    private var searchBarView: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search tasks...", text: $searchText)
                .foregroundColor(.white)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(12)
        .background(Color.gray.opacity(0.2))
        .cornerRadius(10)
    }
    
    private var dailyProgressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Progress")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                Text("See All")
                    .foregroundColor(.purple)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Daily Task")
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                
                Text("\(dailyProgress.completed)/\(dailyProgress.total) Task Completed")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                Text(getMotivationalMessage())
                    .font(.caption)
                    .foregroundColor(.gray)
                
                HStack {
                    ProgressView(value: dailyProgress.percentage, total: 100)
                        .progressViewStyle(LinearProgressViewStyle(tint: .purple))
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                    
                    Text("\(Int(dailyProgress.percentage))%")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    private func getMotivationalMessage() -> String {
        let percentage = dailyProgress.percentage
        switch percentage {
        case 0:
            return "Let's get started! You've got this! 💪"
        case 1..<25:
            return "Great start! Keep the momentum going! 🚀"
        case 25..<50:
            return "You're making progress! Keep it up! 🌟"
        case 50..<75:
            return "Halfway there! You're doing amazing! 🎯"
        case 75..<100:
            return "You are almost done, go ahead! 🔥"
        case 100:
            return "Congratulations! All tasks completed! 🎉"
        default:
            return "Keep going! 💪"
        }
    }
    
    private var todaysTasksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Task")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                NavigationLink { TodayTaskView() } label: { Text("See All") .foregroundColor(.purple) }
            }
            
            ForEach(Array(todaysTasks.prefix(3))) { task in
                NavigationLink {
                    TaskEditView(task: task) // ✅ go to TaskEditView
                } label: {
                    TaskRow(task: task)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    private var tomorrowsTasksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Tomorrow Task")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                NavigationLink { TommorrowTaskView() } label: { Text("See All") .foregroundColor(.purple) }
            }
            
            ForEach(Array(tomorrowsTasks.prefix(3))) { task in
                NavigationLink {
                    TaskEditView(task: task) // ✅ go to TaskEditView
                } label: {
                    TaskRow(task: task)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}


#Preview {
    TaskListView()
}
