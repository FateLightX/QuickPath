import Foundation

enum QuickPathConstants {
    enum Identifier {
        static let app = "wang.jianing.app.QuickPath"
        static let finderExtension = "wang.jianing.app.QuickPath.QuickPathFinderExtension"
    }

    enum Key {
        static let terminalShortcut = "DefaultTerminalShortcut"
        static let editorShortcut = "DefaultEditorShortcut"
        static let copyPathShortcut = "CopyPathShortcut"
    }

    static let settingsChanged = Notification.Name("QuickPathSettingsChanged")
}
