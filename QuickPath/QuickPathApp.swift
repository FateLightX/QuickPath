import AppKit
import SwiftUI
import QuickPathCore

@main
struct QuickPathApp: SwiftUI.App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Settings {
            SettingsRootView(settings: .shared)
        }
        .defaultSize(width: SettingsRootView.contentWidth, height: 405)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController?
    private var shortcutController: GlobalShortcutController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        Log.logger.directory = "~/Library/Logs/QuickPath"
        Log.logger.name = "QuickPath"
        DefaultsManager.shared.firstSetup()

        do {
            try ScriptInstaller.installIfNeeded()
        } catch {
            logw("安装 Finder 扩展脚本失败：\(error.localizedDescription)")
        }

        let settings = SettingsStore.shared
        statusBarController = StatusBarController(settings: settings, actions: .shared)
        shortcutController = GlobalShortcutController(settings: settings, actions: .shared)
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            statusBarController?.openSettings()
        }
        return true
    }

    func applicationWillTerminate(_ notification: Notification) {
        shortcutController?.stop()
    }
}
