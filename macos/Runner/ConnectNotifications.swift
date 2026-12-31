import Cocoa
import FlutterMacOS
import UserNotifications

/// Looper Connect's chat messages and invitations in Notification Center.
/// Dart decides when to show them (connect_chat_notification.dart and
/// connect_invite_notification.dart); the answers go back on `connect_link`,
/// as on Android.
final class ConnectNotifications: NSObject, UNUserNotificationCenterDelegate {
  private static let chat = "looper.chat"
  private static let invite = "looper.invite"

  private let center = UNUserNotificationCenter.current()
  private let link: FlutterMethodChannel
  private let network: FlutterMethodChannel
  private var categories: [String: UNNotificationCategory] = [:]

  init(messenger: FlutterBinaryMessenger) {
    link = FlutterMethodChannel(
      name: "com.looper.player/connect_link", binaryMessenger: messenger)
    network = FlutterMethodChannel(
      name: "com.looper.player/connect_network", binaryMessenger: messenger)
    super.init()
    center.delegate = self
    network.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    func text(_ key: String) -> String { args[key] as? String ?? "" }

    switch call.method {
    case "showChatMessage":
      let content = UNMutableNotificationContent()
      content.title = text("from")
      content.subtitle = text("channel")
      content.body = text("text")
      content.threadIdentifier = Self.chat
      content.categoryIdentifier = Self.chat
      if args["sound"] as? Bool ?? true { content.sound = .default }
      show(
        content, id: UUID().uuidString,
        actions: [
          UNTextInputNotificationAction(
            identifier: "reply", title: text("reply"), options: []),
          UNNotificationAction(identifier: "read", title: text("read"), options: []),
        ])
      result(nil)
    case "hideChatMessages":
      withdraw(Self.chat)
      result(nil)
    case "showInvite":
      let content = UNMutableNotificationContent()
      content.title = text("from")
      content.body = text("text")
      content.sound = .default
      content.categoryIdentifier = Self.invite
      content.userInfo = ["id": text("id")]
      show(
        content, id: Self.invite,
        actions: [
          UNNotificationAction(identifier: "accept", title: text("accept"), options: []),
          UNNotificationAction(identifier: "decline", title: text("decline"), options: []),
        ])
      result(nil)
    case "hideInvite":
      center.removePendingNotificationRequests(withIdentifiers: [Self.invite])
      center.removeDeliveredNotifications(withIdentifiers: [Self.invite])
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// Asks for permission the first time there is something to show.
  private func show(
    _ content: UNMutableNotificationContent, id: String, actions: [UNNotificationAction]
  ) {
    // The button titles come translated from Dart.
    categories[content.categoryIdentifier] = UNNotificationCategory(
      identifier: content.categoryIdentifier, actions: actions, intentIdentifiers: [])
    center.setNotificationCategories(Set(categories.values))
    center.requestAuthorization(options: [.alert, .sound]) { [center] granted, error in
      if let error = error { NSLog("Looper notifications: %@", error.localizedDescription) }
      guard granted else { return }
      center.add(UNNotificationRequest(identifier: id, content: content, trigger: nil))
    }
  }

  private func withdraw(_ category: String) {
    center.getDeliveredNotifications { [center] delivered in
      let ids = delivered
        .filter { $0.request.content.categoryIdentifier == category }
        .map { $0.request.identifier }
      center.removeDeliveredNotifications(withIdentifiers: ids)
    }
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter, willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    completionHandler([.banner, .list, .sound])
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let content = response.notification.request.content
    let action = response.actionIdentifier
    let reply = (response as? UNTextInputNotificationResponse)?.userText
    DispatchQueue.main.async { [self] in
      defer { completionHandler() }
      if action == UNNotificationDefaultActionIdentifier {
        NSApp.activate(ignoringOtherApps: true)
        if content.categoryIdentifier == Self.chat {
          link.invokeMethod("onLink", arguments: "looper://connect/chat")
        }
      } else if action == "reply", let reply = reply {
        link.invokeMethod("onChatReply", arguments: reply)
      } else if action == "read" {
        withdraw(Self.chat)
        link.invokeMethod("onChatRead", arguments: nil)
      } else if action == "accept" || action == "decline" {
        link.invokeMethod(
          "onInviteAnswer",
          arguments: ["id": content.userInfo["id"] ?? "", "accept": action == "accept"])
      }
    }
  }
}
