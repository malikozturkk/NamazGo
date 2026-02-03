import Foundation
import UserNotifications

class NotificationService {
    static let shared = NotificationService()
    
    private init() {}
    
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else {
                print("Notification permission denied")
            }
        }
    }
    
    func schedulePrayerReminders() {
        let prayerTimes: [(hour: Int, minute: Int, prayer: String)] = [
            (5, 30, "Sabah"),
            (12, 30, "Öğle"),
            (15, 30, "İkindi"),
            (18, 30, "Akşam"),
            (20, 30, "Yatsı")
        ]
        
        for (index, time) in prayerTimes.enumerated() {
            let content = UNMutableNotificationContent()
            content.title = "🔥 \(time.prayer) Namazı Vakti"
            content.body = "Streakat'ini korumak için hâlâ vaktin var!"
            content.sound = .default
            content.badge = 1
            
            var dateComponents = DateComponents()
            dateComponents.hour = time.hour
            dateComponents.minute = time.minute
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(
                identifier: "prayer_\(index)",
                content: content,
                trigger: trigger
            )
            
            UNUserNotificationCenter.current().add(request)
        }
    }
    
    func scheduleStreakReminder() {
        let content = UNMutableNotificationContent()
        content.title = "🔥 Streakat Uyarısı"
        content.body = "Streakat'ini korumak için hâlâ vaktin var!"
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = 23
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: "streak_reminder",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
