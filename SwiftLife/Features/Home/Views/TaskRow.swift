//
//  TaskRow.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 28/08/2025.
//

//
//  TaskRow.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 28/08/2025.
//

import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
struct TaskRow: View {
    
    @State var isDone: Bool = false
    var task: DummyTask
    
    // Function to get priority color
    private func getPriorityColor() -> Color {
        switch task.taskPriority.lowercased() {
        case "high":
            return Color(hex: "FACBBA") // Peach/orange tone
        case "medium":
            return Color(hex: "D7F0FF") // Light blue tone
        case "low":
            return Color(hex: "FAD9FF") // Light pink tone
        default:
            return .purple
        }
    }
    var body: some View {
        HStack(spacing: 0) {
            // Colored left border
            Rectangle()
                .fill(getPriorityColor())
                .frame(width: 4)
            
            HStack {
                // 📌 Title + Description
                VStack(alignment: .leading, spacing: 6) {
                    Text(task.taskTitle)
                        .font(.system(size: 16, weight: .medium))
                        .strikethrough(isDone) // line through if done
                        .foregroundColor(.white)
                        .lineLimit(1)
                        
                    // 📅 Due date
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .foregroundColor(.white.opacity(0.7))
                            .font(.system(size: 12))
                        
                        Text(formatDate(task.taskDate))
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                
                Spacer()
                
                // ✅ Circle toggle button
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isDone.toggle()
                    }
                }) {
                    ZStack {
                        Circle()
                            .stroke(isDone ? .purple : Color.white.opacity(0.3), lineWidth: 2)
                            .frame(width: 24, height: 24)
                        
                        if isDone {
                            Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                                                   .font(.title2)
                                                   .foregroundColor(.purple)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
        .background(
            Color.black.opacity(0.3)
        )
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM" 
        return formatter.string(from: date)
    }
}

#Preview {
    VStack(spacing: 12) {
        TaskRow(
            task: DummyTask(
                taskTitle: "Mobile App Research",
                taskDescription: "Research competitors",
                taskDate: Date(),
                taskPriority: "High"
            )
        )
        
        TaskRow(
            task: DummyTask(
                taskTitle: "Prepare Wireframe for Main Flow",
                taskDescription: "Create wireframes",
                taskDate: Date(),
                taskPriority: "Medium"
            )
        )
        
        TaskRow(
            task: DummyTask(
                taskTitle: "Prepare Screens",
                taskDescription: "Design screens",
                taskDate: Date(),
                taskPriority: "Low"
            )
        )
    }
    .padding()
    .background(Color.black)
}
