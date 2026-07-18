import Foundation

enum Constants {
    enum Id {
        static let group = "group.wang.jianing.app.QuickPath"
        static let finder = "com.apple.Finder"
    }

    static let generalScript = "generalScript"

    enum Commands {
        static let alacritty = "open -na Alacritty --args --working-directory"
        static let kitty = "open -na kitty --args --single-instance --instance-group 1 --directory"
        static let wezterm = "open -na wezterm --args start --cwd"
        static let tabby = "open -na Tabby --args --directory"
        static let neovim = "open -na kitty --args /opt/homebrew/bin/nvim PATH"
        static let gitKraken = "open -na GitKraken --args --path"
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
