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

            let value = urls
                .map { $0.path.shellEscaped() }
                .joined(separator: "\n")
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
        let alert = NSAlert(error: error)
        alert.messageText = "操作失败"
        alert.runModal()
    }
}
