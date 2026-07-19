import AppKit
import Darwin
import FinderSync
import QuickPathCore

final class FinderSync: FIFinderSync {
    override init() {
        super.init()
        FIFinderSyncController.default().directoryURLs = Self.monitoredDirectories()
    }

    private static func monitoredDirectories() -> Set<URL> {
        var directories: Set<URL> = []

        let home = userHomeDirectory
        let usersDirectory = home.deletingLastPathComponent()
        directories.insert(usersDirectory)
        directories.insert(home)

        let dataVolumeUsers = URL(
            fileURLWithPath: "/System/Volumes/Data\(usersDirectory.path)",
            isDirectory: true
        )
        if FileManager.default.fileExists(atPath: dataVolumeUsers.path) {
            directories.insert(dataVolumeUsers)
        }

        let volumes = URL(fileURLWithPath: "/Volumes", isDirectory: true)
        if FileManager.default.fileExists(atPath: volumes.path) {
            directories.insert(volumes)
        }

        // Common developer and system roots that are frequently used outside $HOME.
        for path in ["/Applications", "/opt", "/usr/local", "/private/tmp", "/tmp"] {
            let url = URL(fileURLWithPath: path, isDirectory: true)
            if FileManager.default.fileExists(atPath: url.path) {
                directories.insert(url)
            }
        }

        return directories
    }

    private static var userHomeDirectory: URL {
        if let user = getpwuid(getuid()), let path = user.pointee.pw_dir {
            return URL(
                fileURLWithFileSystemRepresentation: path,
                isDirectory: true,
                relativeTo: nil
            ).standardizedFileURL
        }
        return URL(fileURLWithPath: "/Users", isDirectory: true)
            .appendingPathComponent(NSUserName(), isDirectory: true)
    }

    override var toolbarItemName: String { "QuickPath" }
    override var toolbarItemToolTip: String { "使用终端或编辑器打开当前位置" }

    override var toolbarItemImage: NSImage {
        NSImage(
            systemSymbolName: "point.topleft.down.to.point.bottomright.curvepath",
            accessibilityDescription: "QuickPath"
        ) ?? NSImage(systemSymbolName: "arrow.turn.up.right", accessibilityDescription: "QuickPath")!
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu {
        Defaults.synchronize()

        switch menuKind {
        case .contextualMenuForContainer, .contextualMenuForItems, .contextualMenuForSidebar:
            let urls = selectedURLs()
            guard !urls.isEmpty else { return NSMenu() }
            guard !DefaultsManager.shared.isHideContextMenuItems else { return NSMenu() }
            return buildMenu(useSubmenu: DefaultsManager.shared.isContextMenuUseSubmenu)
        case .toolbarItemMenu:
            let urls = selectedURLs()
            guard !urls.isEmpty else { return NSMenu() }
            return buildMenu(useSubmenu: false)
        default:
            return NSMenu()
        }
    }

    private func buildMenu(useSubmenu: Bool) -> NSMenu {
        let root = NSMenu()
        let actions = useSubmenu ? NSMenu() : root

        if let terminal = DefaultsManager.shared.defaultTerminal {
            let item = NSMenuItem(
                title: "在 \(terminal.name) 中打开",
                action: #selector(openDefaultTerminal),
                keyEquivalent: ""
            )
            item.image = NSImage(systemSymbolName: "terminal", accessibilityDescription: nil)
            actions.addItem(item)
        }

        if let editor = DefaultsManager.shared.defaultEditor {
            let item = NSMenuItem(
                title: "在 \(editor.name) 中打开",
                action: #selector(openDefaultEditor),
                keyEquivalent: ""
            )
            item.image = NSImage(systemSymbolName: "curlybraces", accessibilityDescription: nil)
            actions.addItem(item)
        }

        let copy = NSMenuItem(title: "复制路径", action: #selector(copyPath), keyEquivalent: "")
        copy.image = NSImage(systemSymbolName: "document.on.document", accessibilityDescription: nil)
        actions.addItem(copy)

        if useSubmenu {
            let item = NSMenuItem(title: "QuickPath", action: nil, keyEquivalent: "")
            item.submenu = actions
            root.addItem(item)
        }
        return root
    }

    private func selectedURLs() -> [URL] {
        if let urls = FIFinderSyncController.default().selectedItemURLs(), !urls.isEmpty {
            return urls
        }
        if let url = FIFinderSyncController.default().targetedURL() {
            return [url]
        }
        return []
    }

    private func open(_ app: App) {
        do {
            try app.openInSandbox(selectedURLs())
        } catch {
            logw("无法使用 \(app.name) 打开路径：\(error.localizedDescription)")
        }
    }

    @objc private func openDefaultTerminal() {
        guard let app = DefaultsManager.shared.defaultTerminal else { return }
        open(app)
    }

    @objc private func openDefaultEditor() {
        guard let app = DefaultsManager.shared.defaultEditor else { return }
        open(app)
    }

    @objc private func copyPath() {
        let value = PathLogic.clipboardPaths(from: selectedURLs().map(\.path))
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(value, forType: .string)
    }
}
