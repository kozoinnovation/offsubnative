import Foundation
import UserNotifications
import OSLog

@MainActor
final class NotificationManager: ObservableObject {
    @Published private(set) var permissionGranted = false
    private let logger = Logger(subsystem: "com.offsub.native", category: "NotificationManager")

    func requestPermission() async -> Bool {
        do {
            let center = UNUserNotificationCenter.current()
            let isGranted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            permissionGranted = isGranted
            return isGranted
        } catch {
            logger.error("通知権限リクエスト失敗: \(error.localizedDescription, privacy: .public)")
            permissionGranted = false
            return false
        }
    }

    func configure(with subscriptions: [Subscription]) async {
        let center = UNUserNotificationCenter.current()
        let settings = await notificationSettings()
        permissionGranted = settings.authorizationStatus == .authorized

        guard permissionGranted else {
            return
        }

        await cancelAllScheduledNotifications()
        await scheduleNextPayments(for: subscriptions)
    }

    func sendTestNotification() async {
        guard permissionGranted else { return }
        let content = UNMutableNotificationContent()
        content.title = "OFFSUB"
        content.body = "この通知が届けば設定は正常です。"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
        let request = UNNotificationRequest(identifier: "offsub-test", content: content, trigger: trigger)
        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            logger.error("テスト通知の送信に失敗: \(error.localizedDescription, privacy: .public)")
        }
    }

    private func cancelAllScheduledNotifications() async {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    private func notificationSettings() async -> UNNotificationSettings {
        await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().getNotificationSettings { settings in
                continuation.resume(returning: settings)
            }
        }
    }

    private func scheduleNextPayments(for subscriptions: [Subscription]) async {
        let center = UNUserNotificationCenter.current()
        let calendar = Calendar.current
        let now = Date()

        for subscription in subscriptions {
            guard let triggerDate = nextTriggerDate(for: subscription.paymentDay, from: now, calendar: calendar) else {
                continue
            }

            let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)

            let content = UNMutableNotificationContent()
            content.title = "まもなく支払い日"
            content.body = "\(subscription.service)（\(subscription.plan)）の支払い日が近づいています。"
            content.sound = .default

            let identifier = notificationIdentifier(
                for: subscription.id,
                components: components
            )

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

            do {
                try await center.add(request)
            } catch {
                logger.error("通知スケジュール失敗: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    private func nextTriggerDate(for paymentDay: Int, from reference: Date, calendar: Calendar) -> Date? {
        var components = calendar.dateComponents([.year, .month], from: reference)
        components.day = min(paymentDay, daysInMonth(for: reference))
        components.hour = 9
        components.minute = 0
        guard let candidate = calendar.date(from: components) else { return nil }
        if candidate > reference {
            return candidate
        }
        guard let nextMonth = calendar.date(byAdding: .month, value: 1, to: reference) else { return nil }
        var nextComponents = calendar.dateComponents([.year, .month], from: nextMonth)
        nextComponents.day = min(paymentDay, daysInMonth(for: nextMonth))
        nextComponents.hour = 9
        nextComponents.minute = 0
        return calendar.date(from: nextComponents)
    }

    private func daysInMonth(for date: Date) -> Int {
        let calendar = Calendar.current
        let range = calendar.range(of: .day, in: .month, for: date)
        return range?.count ?? 30
    }

    private func notificationIdentifier(for id: UUID, components: DateComponents) -> String {
        let year = components.year ?? 0
        let month = components.month ?? 0
        let day = components.day ?? 0
        return "offsub-payment-\(id.uuidString)-\(year)-\(month)-\(day)"
    }
}

