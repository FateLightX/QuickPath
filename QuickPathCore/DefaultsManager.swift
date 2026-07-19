import Foundation

public final class DefaultsManager {
    public static let shared = DefaultsManager()

    private init() {}

    public var isFirstSetup: Bool {
        get { Defaults[.firstSetup] }
        set { Defaults[.firstSetup] = newValue }
    }

    public var isLaunchAtLogin: Bool {
        get { Defaults[.launchAtLogin] }
        set { Defaults[.launchAtLogin] = newValue }
    }

    public var isQuickToggle: Bool {
        get { Defaults[.quickToggle] }
        set { Defaults[.quickToggle] = newValue }
    }

    public var quickToggleType: QuickToggleType? {
        get { Defaults[.quickToggleType].flatMap(QuickToggleType.init(rawValue:)) }
        set { Defaults[.quickToggleType] = newValue?.rawValue }
    }

    public var isHideStatusItem: Bool {
        get { Defaults[.hideStatusItem] }
        set { Defaults[.hideStatusItem] = newValue }
    }

    public var isHideContextMenuItems: Bool {
        get { Defaults[.hideContextMenuItems] }
        set { Defaults[.hideContextMenuItems] = newValue }
    }

    public var isContextMenuUseSubmenu: Bool {
        get { Defaults[.contextMenuUseSubmenu] }
        set { Defaults[.contextMenuUseSubmenu] = newValue }
    }

    public var shouldOnlyActivateShortcutsInFinder: Bool {
        get { Defaults[.onlyActivateShortcutsInFinder] }
        set { Defaults[.onlyActivateShortcutsInFinder] = newValue }
    }

    public var customTerminalNames: [String] {
        get { Defaults[.customTerminals] }
        set { Defaults[.customTerminals] = deduplicated(newValue) }
    }

    public var customEditorNames: [String] {
        get { Defaults[.customEditors] }
        set { Defaults[.customEditors] = deduplicated(newValue) }
    }

    public var defaultTerminal: App? {
        get { app(named: Defaults[.defaultTerminal], type: .terminal) ?? SupportedApps.terminal.app }
        set { Defaults[.defaultTerminal] = newValue?.name }
    }

    public var defaultEditor: App? {
        get { app(named: Defaults[.defaultEditor], type: .editor) ?? SupportedApps.textEdit.app }
        set { Defaults[.defaultEditor] = newValue?.name }
    }

    public func getOpenArguments(_ app: App) -> [String] {
        OpenArgumentBuilder.arguments(for: app)
    }

    public func firstSetup() {
        guard !isFirstSetup else { return }
        isFirstSetup = true
        isLaunchAtLogin = false
        isQuickToggle = false
        quickToggleType = .openWithDefaultTerminal
        isHideStatusItem = false
        isHideContextMenuItems = false
        isContextMenuUseSubmenu = false
        shouldOnlyActivateShortcutsInFinder = false
        customTerminalNames = []
        customEditorNames = []
        defaultTerminal = SupportedApps.terminal.app
        defaultEditor = SupportedApps.textEdit.app
    }

    public func removeAllUserDefaults() {
        Defaults.removePersistentDomain(forName: Constants.Id.group)
    }

    public func addCustomApp(name: String, type: AppType) {
        switch type {
        case .terminal:
            var names = customTerminalNames
            if !names.contains(where: { $0.caseInsensitiveCompare(name) == .orderedSame }) {
                names.append(name)
                customTerminalNames = names
            }
            defaultTerminal = App(name: name, type: .terminal)
        case .editor:
            var names = customEditorNames
            if !names.contains(where: { $0.caseInsensitiveCompare(name) == .orderedSame }) {
                names.append(name)
                customEditorNames = names
            }
            defaultEditor = App(name: name, type: .editor)
        }
    }

    private func app(named name: String?, type: AppType) -> App? {
        guard let name, !name.isEmpty else { return nil }
        if let supported = SupportedApps.from(name: name), supported.type == type {
            return supported.app
        }
        return App(name: name, type: type)
    }

    private func deduplicated(_ names: [String]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for name in names {
            let key = name.lowercased()
            guard seen.insert(key).inserted else { continue }
            result.append(name)
        }
        return result
    }
}
