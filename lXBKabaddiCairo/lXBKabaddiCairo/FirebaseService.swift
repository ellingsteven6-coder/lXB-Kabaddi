import Foundation
import UIKit
import UserNotifications

import FirebaseAnalytics
import FirebaseCore
import FirebaseMessaging

enum LXBFirebase {
    private static var configured = false
    static var isReady: Bool { configured }

    static func configure() {
        guard !configured else { return }
        guard Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil else {
            print("Firebase skipped: add GoogleService-Info.plist to the app target.")
            return
        }

        FirebaseApp.configure()
        configured = true
        Analytics.logEvent("lxb_app_configured", parameters: ["source": "firebase"])
    }

    static func requestPushAuthorization() {
        guard configured else { return }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error {
                print("Push authorization failed: \(error.localizedDescription)")
                return
            }

            Analytics.logEvent("lxb_push_permission_result", parameters: ["granted": granted])
            guard granted else { return }
            DispatchQueue.main.async {
                UIApplication.shared.registerForRemoteNotifications()
            }
        }
    }

    static func logScreen(_ name: String) {
        guard configured else { return }
        Analytics.logEvent(AnalyticsEventScreenView, parameters: [
            AnalyticsParameterScreenName: name,
            AnalyticsParameterScreenClass: "SwiftUI"
        ])
    }

    static func logEvent(_ name: String, parameters: [String: Any]? = nil) {
        guard configured else { return }
        Analytics.logEvent(name, parameters: parameters)
    }

    static func updateFCMToken(_ token: String?) {
        guard configured, let token else { return }
        UserDefaults.standard.set(token, forKey: "lxbFCMToken")
        Analytics.logEvent("lxb_fcm_token_refreshed", parameters: ["has_token": true])
    }
}

final class LXBAppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate, MessagingDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        LXBFirebase.configure()
        UNUserNotificationCenter.current().delegate = self

        if LXBFirebase.isReady {
            Messaging.messaging().delegate = self
            LXBFirebase.requestPushAuthorization()
        }

        return true
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        guard LXBFirebase.isReady else { return }
        Messaging.messaging().apnsToken = deviceToken
    }

    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("APNs registration failed: \(error.localizedDescription)")
    }

    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        LXBFirebase.updateFCMToken(fcmToken)
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound, .badge])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        LXBFirebase.logEvent("lxb_push_opened", parameters: [
            "action": response.actionIdentifier,
            "category": response.notification.request.content.categoryIdentifier
        ])
        completionHandler()
    }
}
