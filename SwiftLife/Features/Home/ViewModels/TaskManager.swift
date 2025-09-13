//
//  TaskManager.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 29/08/2025.
//

import Foundation
import CoreData

import Foundation
import CoreData

final class TaskManager:ObservableObject {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
    }

    @discardableResult
    func add(title: String, dueDate: Date?) throws -> Task {
        let t = Task(context: context)
        t.taskId = UUID()
        t.taskTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        t.isDone = false
        t.createdAt = Date()
        t.taskDate = dueDate

        try context.save()

        if let due = dueDate, due > Date() {
            NotificationManager.shared.schedule(taskID: t.taskId!, title: t.taskTitle ?? "Task", dueDate: due)
        }
        return t
    }

    func update(task: Task, title: String, dueDate: Date?) throws {
        // cancel old notification
        if let id = task.taskId { NotificationManager.shared.cancel(taskID: id) }

        task.taskTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        task.taskDate = dueDate

        try context.save()

        if let id = task.taskId, let due = dueDate, due > Date() {
            NotificationManager.shared.schedule(taskID: id, title: task.taskTitle ?? "Task", dueDate: due)
        }
    }

    func toggleDone(_ task: Task) throws {
        task.isDone.toggle()
        try context.save()

        if let id = task.taskId {
            if task.isDone {
                NotificationManager.shared.cancel(taskID: id)
            } else if let due = task.taskDate, due > Date() {
                NotificationManager.shared.schedule(taskID: id, title: task.taskTitle ?? "Task", dueDate: due)
            }
        }
    }

    func delete(_ task: Task) throws {
        if let id = task.taskId { NotificationManager.shared.cancel(taskID: id) }
        context.delete(task)
        try context.save()
    }
}
