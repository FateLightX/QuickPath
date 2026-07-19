import Foundation
import QuickPathCore

enum QuickPathConstants {
    enum Identifier {
        static let app = "wang.jianing.app.QuickPath"
        static let finderExtension = "wang.jianing.app.QuickPath.QuickPathFinderExtension"
    }

    enum Key {
        static let terminalShortcut = Constants.ShortcutKey.terminal
        static let editorShortcut = Constants.ShortcutKey.editor
        static let copyPathShortcut = Constants.ShortcutKey.copyPath
    }

    static let settingsChanged = Notification.Name("QuickPathSettingsChanged")
}
