import Foundation

class PlistPatcher {
    static func patchDaemonPrefs() -> Bool {
        let paths = [
            "/var/jb/var/mobile/Library/Preferences/com.zjx.ldysdaemon.plist",
            "/var/mobile/Library/Preferences/com.zjx.ldysdaemon.plist",
            "/var/rootfs/var/mobile/Library/Preferences/com.zjx.ldysdaemon.plist"
        ]

        for path in paths {
            if FileManager.default.fileExists(atPath: path) {
                if let dict = NSMutableDictionary(contentsOfFile: path) {
                    dict["userType"] = "VIP"
                    dict["expireTime"] = "2099-12-31 23:59:59"
                    dict["expireTimeString"] = "2099-12-31"
                    dict["loginToken"] = "fake_token_123456"
                    dict["username"] = "VIP_USER"
                    dict["activationCode"] = "MAPPED"
                    dict.write(toFile: path, atomically: true)
                    return true
                }
            }
        }
        return false
    }
}