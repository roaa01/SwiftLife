//
//  TodayTaskView.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 28/08/2025.
//

//
//  TodayTaskView.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 30/08/2025.
//

import SwiftUI
import Foundation

struct TodayTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    
    // You can pass this from the parent view or fetch from your data source
    var tasks = sampleTasks
    
    var todaysTasks: [DummyTask] {
        tasks.filter { Calendar.current.isDateInToday($0.taskDate) }
    }
    
    var filteredTasks: [DummyTask] {
        if searchText.isEmpty {
            return todaysTasks
        } else {
            return todaysTasks.filter { task in
                task.taskTitle.localizedCaseInsensitiveContains(searchText) ||
                task.taskDescription.localizedCaseInsensitiveContains(searchText) ||
                task.taskPriority.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                headerView
                searchBarView
                
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredTasks) { task in
                            NavigationLink(value: task) {
                                NavigationLink {
                                                        TaskEditView(task: task)
                                                    } label: {
                                                        TaskRow(task: task)
                                                    }
                                                    .buttonStyle(PlainButtonStyle())
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding()
                }
            }
            .background(Color.black.ignoresSafeArea())
            .navigationBarHidden(true)
            .navigationDestination(for: DummyTask.self) { task in
                TaskEditView(// passing the task
                )
            }
        }
    }
    
    private var headerView: some View {
        HStack {
            Button(action: {
                dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading) {
                Text("Today's Tasks")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("\(todaysTasks.count) tasks")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding()
    }
    
    private var searchBarView: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search today's tasks...", text: $searchText)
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
        .padding(.horizontal)
        .padding(.bottom, 10)
    }
}

#Preview {
    TodayTaskView()
}
