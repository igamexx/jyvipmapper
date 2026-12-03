import Foundation
import Darwin

class DarwinNotifier {
    static func postVIPState() {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let name = "com.zjx.springboard.message" as CFString
        CFNotificationCenterPostNotification(center, CFNotificationName(name), nil, nil, true)
    }

    static func postReloadDaemon() {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let names = [
            "com.zjx.ldysdaemon.xpc.server",
            "com.zjx.ldysdaemon.reloadBackboard"
        ]
        for n in names {
            CFNotificationCenterPostNotification(center, CFNotificationName(n as CFString), nil, nil, true)
        }
    }
}