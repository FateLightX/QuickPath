import AppKit
import SwiftUI
import QuickPathCore
import ShortcutRecorder

struct ShortcutRecorderView: NSViewRepresentable {
    let keyPath: String

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> RecorderControl {
        let control = QuickPathShortcutRecorderControl()
        control.delegate = context.coordinator
        control.bind(.value, to: Defaults, withKeyPath: keyPath)
        return control
    }

    func updateNSView(_ nsView: RecorderControl, context: Context) {}

    static func dismantleNSView(_ nsView: RecorderControl, coordinator: Coordinator) {
        nsView.unbind(.value)
    }

    final class Coordinator: NSObject, RecorderControlDelegate {
        func recorderControlDidEndRecording(_ control: RecorderControl) {
            NotificationCenter.default.post(name: QuickPathConstants.settingsChanged, object: nil)
        }
    }
}

private final class QuickPathShortcutRecorderControl: RecorderControl {
    override func drawBackground(_ dirtyRect: NSRect) {
        let bounds = bounds.insetBy(dx: 0.5, dy: 0.5)
        guard !bounds.isEmpty else { return }

        let cornerRadius = min(7, bounds.height / 2)
        let path = NSBezierPath(roundedRect: bounds, xRadius: cornerRadius, yRadius: cornerRadius)

        NSGraphicsContext.saveGraphicsState()
        path.addClip()

        let fillColor: NSColor
        if !isEnabled {
            fillColor = .controlBackgroundColor.withAlphaComponent(0.55)
        } else if isRecording {
            fillColor = .controlAccentColor.withAlphaComponent(0.12)
        } else if isMainButtonHighlighted {
            fillColor = .selectedContentBackgroundColor.withAlphaComponent(0.10)
        } else {
            fillColor = .controlBackgroundColor
        }
        fillColor.setFill()
        path.fill()

        NSGraphicsContext.restoreGraphicsState()

        let borderColor: NSColor = isRecording
            ? .controlAccentColor.withAlphaComponent(0.72)
            : .separatorColor.withAlphaComponent(isEnabled ? 0.52 : 0.28)
        borderColor.setStroke()
        path.lineWidth = isRecording ? 1.0 : 0.5
        path.stroke()
    }
}

@MainActor
final class GlobalShortcutController {
    private let settings: SettingsStore
    private var terminalAction: ShortcutAction?
    private var editorAction: ShortcutAction?
    private var copyAction: ShortcutAction?
    private var workspaceObserver: NSObjectProtocol?
    private var settingsObserver: NSObjectProtocol?

    init(settings: SettingsStore, actions: AppActions) {
        self.settings = settings
        terminalAction = ShortcutAction(keyPath: QuickPathConstants.Key.terminalShortcut, of: Defaults) { _ in
            Task { @MainActor in actions.openDefaultTerminal() }
            return true
        }
        editorAction = ShortcutAction(keyPath: QuickPathConstants.Key.editorShortcut, of: Defaults) { _ in
            Task { @MainActor in actions.openDefaultEditor() }
            return true
        }
        copyAction = ShortcutAction(keyPath: QuickPathConstants.Key.copyPathShortcut, of: Defaults) { _ in
            Task { @MainActor in actions.copyPath() }
            return true
        }

        workspaceObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refreshRegistration()
            }
        }
        settingsObserver = NotificationCenter.default.addObserver(
            forName: QuickPathConstants.settingsChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refreshRegistration()
            }
        }
        refreshRegistration()
    }

    func stop() {
        unregisterAll()
        if let workspaceObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(workspaceObserver)
        }
        if let settingsObserver {
            NotificationCenter.default.removeObserver(settingsObserver)
        }
    }

    private func refreshRegistration() {
        unregisterAll()
        let finderIsActive = NSWorkspace.shared.frontmostApplication?.bundleIdentifier == "com.apple.finder"
        guard !settings.shortcutsOnlyInFinder || finderIsActive else { return }
        register(terminalAction)
        register(editorAction)
        register(copyAction)
    }

    private func register(_ action: ShortcutAction?) {
        guard let action, action.shortcut != nil else { return }
        GlobalShortcutMonitor.shared.addAction(action, forKeyEvent: .down)
    }

    private func unregisterAll() {
        [terminalAction, editorAction, copyAction].forEach { action in
            guard let action else { return }
            GlobalShortcutMonitor.shared.removeAction(action, forKeyEvent: .down)
        }
    }
}
