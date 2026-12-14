import Foundation
import UserNotifications

/// 本地通知封装：5% 步进播报 / 充满提醒
/// 全部走「静默通知」：只进通知中心，不亮屏、不响铃、不震动
final class NotificationManager {
    static let shared = NotificationManager()
    private let center = UNUserNotificationCenter.current()

    func requestAuthorization() {
        // 不申请声音权限，避免通知发声
        center.requestAuthorization(options: [.alert, .badge]) { granted, error in
            if let error = error { print("通知授权失败: \(error)") }
        }
    }

    func send(title: String, body: String, id: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        // ✅ 静默：不要声音（声音会唤醒屏幕）
        content.sound = nil
        // iOS 15+ 可标注为 passive（不亮屏），兼容处理
        if #available(iOS 15.0, *) {
            content.interruptionLevel = .passive
        }
        // 立即投递
        let req = UNNotificationRequest(identifier: id, content: content, trigger: nil)
        center.add(req)
    }

    /// 定时通知（兜底用：提前排好，到点由系统弹出，不需要 App 运行）
    func schedule(title: String, body: String, id: String, after seconds: TimeInterval) {
        guard seconds > 5 else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = nil
        if #available(iOS 15.0, *) {
            content.interruptionLevel = .passive
        }
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    func cancel(ids: [String]) {
        center.removePendingNotificationRequests(withIdentifiers: ids)
        center.removeDeliveredNotifications(withIdentifiers: ids)
    }

    func cancelAllChargeSchedule(prefix: String) {
        center.getPendingNotificationRequests { reqs in
            let ids = reqs.map(\.identifier).filter { $0.hasPrefix(prefix) }
            self.center.removePendingNotificationRequests(withIdentifiers: ids)
        }
    }

    func checkAuth(_ completion: @escaping (Bool) -> Void) {
        center.getNotificationSettings { s in
            DispatchQueue.main.async { completion(s.authorizationStatus == .authorized) }
        }
    }
}
