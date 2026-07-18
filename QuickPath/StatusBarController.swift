import AppKit
import SwiftUI
import QuickPathCore
import ShortcutRecorder

@MainActor
final class StatusBarController: NSObject, NSMenuDelegate {
    private let settings: SettingsStore
    private let actions: AppActions
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private lazy var menu = NSMenu()
    private var settingsObserver: NSObjectProtocol?
    private var settingsWindowController: SettingsWindowController?

    init(settings: SettingsStore, actions: AppActions) {
        self.settings = settings
        self.actions = actions
        super.init()

        menu.delegate = self
        configureIcon()
        applySettings()
        settingsObserver = NotificationCenter.default.addObserver(
            forName: QuickPathConstants.settingsChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.applySettings()
            }
        }
    }

    deinit {
        if let settingsObserver {
            NotificationCenter.default.removeObserver(settingsObserver)
        }
        NSStatusBar.system.removeStatusItem(statusItem)
    }

    func openSettings() {
        if settingsWindowController == nil {
            settingsWindowController = SettingsWindowController(settings: settings)
        }
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        settingsWindowController?.showWindow(nil)
        settingsWindowController?.window?.makeKeyAndOrderFront(nil)
    }

    func menuWillOpen(_ menu: NSMenu) {
        rebuildMenu()
    }

    private func configureIcon() {
        let image = NSImage(named: "StatusBarIcon")
        image?.isTemplate = true
        statusItem.button?.image = image
        statusItem.button?.imagePosition = .imageOnly
        statusItem.button?.setAccessibilityLabel("QuickPath")
        statusItem.button?.toolTip = "QuickPath"
    }

    private func applySettings() {
        statusItem.isVisible = !settings.hideStatusItem
        rebuildMenu()

        if settings.quickToggle {
            statusItem.menu = nil
            statusItem.button?.target = self
            statusItem.button?.action = #selector(statusItemClicked(_:))
            statusItem.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        } else {
            statusItem.button?.target = nil
            statusItem.button?.action = nil
            statusItem.menu = menu
        }
    }

    private func rebuildMenu() {
        menu.removeAllItems()

        let terminalName = DefaultsManager.shared.defaultTerminal?.name ?? "默认终端"
        let terminal = NSMenuItem(title: "在 \(terminalName) 中打开", action: #selector(openTerminal), keyEquivalent: "")
        terminal.target = self
        terminal.image = NSImage(systemSymbolName: "terminal", accessibilityDescription: nil)
        assignShortcut(to: terminal, key: QuickPathConstants.Key.terminalShortcut)
        menu.addItem(terminal)

        let editorName = DefaultsManager.shared.defaultEditor?.name ?? "默认编辑器"
        let editor = NSMenuItem(title: "在 \(editorName) 中打开", action: #selector(openEditor), keyEquivalent: "")
        editor.target = self
        editor.image = NSImage(systemSymbolName: "curlybraces", accessibilityDescription: nil)
        assignShortcut(to: editor, key: QuickPathConstants.Key.editorShortcut)
        menu.addItem(editor)

        let copy = NSMenuItem(title: "复制路径", action: #selector(copyPath), keyEquivalent: "")
        copy.target = self
        copy.image = NSImage(systemSymbolName: "document.on.document", accessibilityDescription: nil)
        assignShortcut(to: copy, key: QuickPathConstants.Key.copyPathShortcut)
        menu.addItem(copy)

        menu.addItem(.separator())

        let settingsItem = NSMenuItem(title: "设置...", action: #selector(showSettings), keyEquivalent: ",")
        settingsItem.target = self
        settingsItem.image = NSImage(systemSymbolName: "gearshape", accessibilityDescription: nil)
        menu.addItem(settingsItem)

        let quit = NSMenuItem(title: "退出 QuickPath", action: #selector(quitApp), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
    }

    private func assignShortcut(to item: NSMenuItem, key: String) {
        guard let value = Defaults.value(forKey: key) as? [AnyHashable: Any],
              let shortcut = Shortcut(dictionary: value) else {
            return
        }
        item.keyEquivalentModifierMask = shortcut.modifierFlags
        item.keyEquivalent = shortcut.charactersIgnoringModifiers ?? ""
    }

    @objc private func statusItemClicked(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else { return }
        if event.type == .rightMouseUp || event.modifierFlags.contains(.control) {
            statusItem.menu = menu
            statusItem.button?.performClick(nil)
            statusItem.menu = nil
            return
        }

        switch settings.quickToggleType {
        case .openWithDefaultTerminal:
            actions.openDefaultTerminal()
        case .openWithDefaultEditor:
            actions.openDefaultEditor()
        case .copyPathToClipboard:
            actions.copyPath()
        }
    }

    @objc private func openTerminal() { actions.openDefaultTerminal() }
    @objc private func openEditor() { actions.openDefaultEditor() }
    @objc private func copyPath() { actions.copyPath() }
    @objc private func showSettings() { openSettings() }
    @objc private func quitApp() { NSApp.terminate(nil) }
}

@MainActor
private final class SettingsWindowController: NSWindowController, NSWindowDelegate {
    init(settings: SettingsStore) {
        let window = QuickPathSettingsWindow(
            contentRect: NSRect(
                x: 0,
                y: 0,
                width: SettingsRootView.contentWidth,
                height: 405
            ),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        let rootView = SettingsRootView(settings: settings) { [weak window] contentSize in
            guard let window else { return }
            let currentFrame = window.frame
            let currentContentSize = window.contentLayoutRect.size
            guard abs(currentContentSize.height - contentSize.height) > 1 else { return }

            let targetContentRect = NSRect(origin: .zero, size: contentSize)
            var targetFrame = window.frameRect(forContentRect: targetContentRect)
            targetFrame.origin.x = currentFrame.midX - targetFrame.width / 2
            targetFrame.origin.y = currentFrame.maxY - targetFrame.height
            window.setFrame(targetFrame, display: true, animate: true)
        }
        let hostingController = NSHostingController(rootView: rootView)
        window.title = "QuickPath 设置"
        window.contentViewController = hostingController
        window.isReleasedWhenClosed = false
        window.minSize = NSSize(width: SettingsRootView.contentWidth, height: 360)
        window.center()

        super.init(window: window)
        window.delegate = self
    }

    required init?(coder: NSCoder) {
        fatalError("不支持通过 NSCoder 创建设置窗口")
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}

private final class QuickPathSettingsWindow: NSWindow {
    override var title: String {
        get { super.title }
        set { super.title = "QuickPath 设置" }
    }
}
