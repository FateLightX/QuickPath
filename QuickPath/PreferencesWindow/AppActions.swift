import AppKit
import QuickPathCore

@MainActor
final class AppActions {
    static let shared = AppActions()

    private init() {}

    func openDefaultTerminal() {
        guard let app = DefaultsManager.shared.defaultTerminal else { return }
        run { try app.openOutsideSandbox() }
    }

    func openDefaultEditor() {
        guard let app = DefaultsManager.shared.defaultEditor else { return }
        run { try app.openOutsideSandbox() }
    }

    func copyPath() {
        do {
            var urls = try FinderManager.shared.getFullUrlsToFrontFinderWindowOrSelectedFile()
            if urls.isEmpty {
                urls = [FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Desktop")]
            }

            let value = PathLogic.clipboardPaths(from: urls.map(\.path))
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(value, forType: .string)
        } catch {
            present(error)
        }
    }

    private func run(_ operation: () throws -> Void) {
        do {
            try operation()
        } catch {
            present(error)
        }
    }

    private func present(_ error: Error) {
        logw(error.localizedDescription)
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = "操作失败"
        alert.informativeText = error.localizedDescription
        if let oit = error as? OITError, let suggestion = oit.recoverySuggestion {
            alert.informativeText += "\n\n" + suggestion
        }

        if let oit = error as? OITError, case .cannotAccessFinder = oit {
            alert.addButton(withTitle: "打开系统设置")
            alert.addButton(withTitle: "好")
            let response = alert.runModal()
            if response == .alertFirstButtonReturn {
                openAutomationSettings()
            }
            return
        }

        alert.addButton(withTitle: "好")
        alert.runModal()
    }

    private func openAutomationSettings() {
        let candidates = [
            "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Automation",
            "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation",
        ]
        for candidate in candidates {
            if let url = URL(string: candidate), NSWorkspace.shared.open(url) {
                return
            }
        }
    }
}
