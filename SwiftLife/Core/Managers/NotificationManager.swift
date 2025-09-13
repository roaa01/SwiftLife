//
//  NotificationManager.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 29/08/2025.
//
import Foundation
import UserNotifications
import UIKit

final class NotificationManager: NSObject {
    static let shared = NotificationManager()
    private override init() { super.init() }

    func configure() {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        requestAuthorization()
    }

    private func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, err in
            if let err = err { print("Notification auth error:", err) }
            print("Notifications granted:", granted)
        }
    }

    func schedule(taskID: UUID, title: String, dueDate: Date) {
        guard dueDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Task Reminder"
        content.body = title
        content.sound = .default
        content.userInfo = ["taskID": taskID.uuidString]

        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: dueDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(identifier: taskID.uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { err in
            if let err = err { print("Failed to schedule:", err) }
            else { print("Scheduled notification for \(taskID.uuidString) at \(dueDate)") }
        }
    }

    func cancel(taskID: UUID) {
        let id = taskID.uuidString
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [id])
    }
}

extension NotificationManager: UNUserNotificationCenterDelegate {
    // show banner when app is foreground
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler:
                                @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }

    // handle tap if you want (open specific task)
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        // handle navigation by reading response.notification.request.content.userInfo
        completionHandler()
    }
}

