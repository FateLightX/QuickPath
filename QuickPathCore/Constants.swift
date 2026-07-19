import Foundation

public enum Constants {
    public enum Id {
        public static let group = "group.wang.jianing.app.QuickPath"
        public static let finder = "com.apple.finder"
    }

    public static let generalScript = "generalScript"

    public enum Commands {
        public static let alacritty = "open -na Alacritty --args --working-directory"
        public static let kitty = "open -na kitty --args --single-instance --instance-group 1 --directory"
        public static let wezterm = "open -na wezterm --args start --cwd"
        public static let tabby = "open -na Tabby --args --directory"
        /// `NVIM` is replaced at runtime with the resolved nvim binary path; `PATH` is replaced with target paths.
        public static let neovim = "open -na kitty --args NVIM PATH"
        public static let gitKraken = "open -na GitKraken --args --path"
    }

    public enum ShortcutKey {
        public static let terminal = "DefaultTerminalShortcut"
        public static let editor = "DefaultEditorShortcut"
        public static let copyPath = "CopyPathShortcut"
    }
}

public enum QuickToggleType: String, CaseIterable, Sendable {
    case openWithDefaultTerminal
    case openWithDefaultEditor
    case copyPathToClipboard

    public var name: String {
        switch self {
        case .openWithDefaultTerminal: "在默认终端中打开"
        case .openWithDefaultEditor: "在默认编辑器中打开"
        case .copyPathToClipboard: "复制路径"
        }
    }
}
