//
//  CoreDataManager.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 29/08/2025.
//

import SwiftUI
import CoreData

struct TaskView: View {
    @Environment(\.managedObjectContext) private var context
    @State private var showCreate = false
    @State private var editingTask: Task?
    
    @FetchRequest(
        sortDescriptors: [
            NSSortDescriptor(keyPath: \Task.isDone, ascending: true),
            NSSortDescriptor(keyPath: \Task.createdAt, ascending: false)
        ],
        animation: .default
    )
    private var tasks: FetchedResults<Task>
    
    private var manager: TaskManager { TaskManager(context: context) }
    
    var body: some View {
        NavigationStack {
            mainContent
        }
        .background(Color.black.ignoresSafeArea())
    }
    
    private var mainContent: some View {
        VStack {
            if tasks.isEmpty {
                emptyStateView
            } else {
                tasksListView
            }
        }
        .navigationTitle("Tasks")
        .toolbar { toolbarContent }
        .sheet(isPresented: $showCreate) {
            TaskEditView()
                .environment(\.managedObjectContext, context)
        }
    }
    
    private var emptyStateView: some View {
        Group {
            Spacer()
            Text("No tasks yet")
                .foregroundColor(.gray)
            Spacer()
        }
    }
    
    private var tasksListView: some View {
        List {
            ForEach(tasks) { task in
                taskRowView(for: task)
            }
            .onDelete(perform: deleteTasks)
        }
        .listStyle(.plain)
        .background(Color.black)
    }
    
    private func taskRowView(for task: Task) -> some View {
        HStack {
            toggleButton(for: task)
            taskDetails(for: task)
            Spacer()
            editButton(for: task)
        }
        .listRowBackground(Color.black)
    }
    
    private func toggleButton(for task: Task) -> some View {
        Button(action: { try? manager.toggleDone(task) }) {
            Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                .foregroundColor(task.isDone ? .green : .white)
        }
        .buttonStyle(.plain)
    }
    
    private func taskDetails(for task: Task) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(task.taskTitle ?? "Untitled")
                .foregroundColor(.white)
                .font(.headline)
                .strikethrough(task.isDone, color: .white)
            if let due = task.taskDate {
                Text(due, style: .date)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
    }
    
    private func editButton(for task: Task) -> some View {
        Button(action: { editingTask = task; showCreate = true }) {
            Image(systemName: "pencil")
                .foregroundColor(.white)
        }
        .buttonStyle(.borderless)
    }
    
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button {
                editingTask = nil
                showCreate = true
            } label: {
                Image(systemName: "plus")
                    .foregroundColor(.white)
            }
        }
    }
    
    private func deleteTasks(at offsets: IndexSet) {
        for idx in offsets {
            let t = tasks[idx]
            try? manager.delete(t)
        }
    }
}
