import Foundation

public let Defaults = UserDefaults(suiteName: Constants.Id.group) ?? .standard

public class DefaultsKeys {
    fileprivate init() {}
}

public final class DefaultsKey<Value>: DefaultsKeys {
    public let key: String

    fileprivate init(_ key: String) {
        self.key = key
    }
}

public extension DefaultsKeys {
    static let firstSetup = DefaultsKey<Bool>("FirstSetup")
    static let launchAtLogin = DefaultsKey<Bool>("LaunchAtLogin")
    static let quickToggle = DefaultsKey<Bool>("QuickToggle")
    static let quickToggleType = DefaultsKey<String>("QuickToggleType")
    static let hideStatusItem = DefaultsKey<Bool>("HideStatusItem")
    static let hideContextMenuItems = DefaultsKey<Bool>("HideContextMenuItems")
    static let contextMenuUseSubmenu = DefaultsKey<Bool>("ContextMenuUseSubmenu")
    static let defaultTerminal = DefaultsKey<String>("DefaultTerminal")
    static let defaultEditor = DefaultsKey<String>("DefaultEditor")
    static let onlyActivateShortcutsInFinder = DefaultsKey<Bool>("OnlyActivateShortcutsInFinder")
    static let customTerminals = DefaultsKey<[String]>("CustomTerminals")
    static let customEditors = DefaultsKey<[String]>("CustomEditors")
    static let terminalShortcut = DefaultsKey<String>(Constants.ShortcutKey.terminal)
    static let editorShortcut = DefaultsKey<String>(Constants.ShortcutKey.editor)
    static let copyPathShortcut = DefaultsKey<String>(Constants.ShortcutKey.copyPath)
}

public extension UserDefaults {
    subscript(key: DefaultsKey<String>) -> String? {
        get { string(forKey: key.key) }
        set { set(newValue, forKey: key.key) }
    }

    subscript(key: DefaultsKey<Bool>) -> Bool {
        get { bool(forKey: key.key) }
        set { set(newValue, forKey: key.key) }
    }

    subscript(key: DefaultsKey<[String]>) -> [String] {
        get { stringArray(forKey: key.key) ?? [] }
        set { set(newValue, forKey: key.key) }
    }
}
