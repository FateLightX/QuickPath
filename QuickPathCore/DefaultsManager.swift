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

    public var defaultTerminal: App? {
        get { app(named: Defaults[.defaultTerminal], type: .terminal) ?? SupportedApps.terminal.app }
        set { Defaults[.defaultTerminal] = newValue?.name }
    }

    public var defaultEditor: App? {
        get { app(named: Defaults[.defaultEditor], type: .editor) ?? SupportedApps.textEdit.app }
        set { Defaults[.defaultEditor] = newValue?.name }
    }

    public func getOpenArguments(_ app: App) -> [String] {
        let command: String
        switch SupportedApps.from(name: app.name) {
        case .alacritty: command = Constants.Commands.alacritty
        case .kitty: command = Constants.Commands.kitty
        case .wezterm: command = Constants.Commands.wezterm
        case .tabby: command = Constants.Commands.tabby
        case .neovim: command = Constants.Commands.neovim
        case .gitKraken: command = Constants.Commands.gitKraken
        default: return ["-a", app.name]
        }

        var arguments = command.split(separator: " ").map(String.init)
        if arguments.first == "open" {
            arguments.removeFirst()
        }
        return arguments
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
        defaultTerminal = SupportedApps.terminal.app
        defaultEditor = SupportedApps.textEdit.app
    }

    public func removeAllUserDefaults() {
        Defaults.removePersistentDomain(forName: Constants.Id.group)
    }

    private func app(named name: String?, type: AppType) -> App? {
        guard let name,
              let supported = SupportedApps.from(name: name),
              supported.type == type else {
            return nil
        }
        return supported.app
    }
}
