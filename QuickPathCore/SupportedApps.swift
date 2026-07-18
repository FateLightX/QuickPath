import Foundation

public enum SupportedApps: String, CaseIterable, Sendable {
    case terminal = "Terminal"
    case iTerm = "iTerm"
    case ghostty = "Ghostty"
    case alacritty = "Alacritty"
    case kitty = "kitty"
    case wezterm = "WezTerm"
    case tabby = "Tabby"
    case warp = "Warp"
    case rio = "Rio"
    case wave = "Wave"
    case hyper = "Hyper"
    case cmux = "cmux"
    case kaku = "Kaku"
    case githubDesktop = "GitHub Desktop"
    case gitKraken = "GitKraken"
    case fork = "Fork"

    case textEdit = "TextEdit"
    case xcode = "Xcode"
    case vscode = "Visual Studio Code"
    case vscodeInsiders = "Visual Studio Code - Insiders"
    case vscodium = "VSCodium"
    case cursor = "Cursor"
    case windsurf = "Windsurf"
    case zed = "Zed"
    case sublime = "Sublime Text"
    case bbedit = "BBEdit"
    case textMate = "TextMate"
    case cotEditor = "CotEditor"
    case macVim = "MacVim"
    case neovim = "Neovim"
    case emacs = "Emacs"
    case typora = "Typora"
    case nova = "Nova"
    case cLion = "CLion"
    case fleet = "Fleet"
    case goLand = "GoLand"
    case intelliJIDEA = "IntelliJ IDEA"
    case phpStorm = "PhpStorm"
    case pyCharm = "PyCharm"
    case rubyMine = "RubyMine"
    case webStorm = "WebStorm"
    case androidStudio = "Android Studio"

    public var name: String { rawValue }

    public var type: AppType {
        switch self {
        case .terminal, .iTerm, .ghostty, .alacritty, .kitty, .wezterm, .tabby,
             .warp, .rio, .wave, .hyper, .cmux, .kaku, .githubDesktop,
             .gitKraken, .fork:
            .terminal
        default:
            .editor
        }
    }

    public var bundleId: String {
        switch self {
        case .terminal: "com.apple.Terminal"
        case .iTerm: "com.googlecode.iterm2"
        case .ghostty: "com.mitchellh.ghostty"
        case .alacritty: "io.alacritty"
        case .kitty: "net.kovidgoyal.kitty"
        case .wezterm: "com.github.wez.wezterm"
        case .tabby: "org.tabby"
        case .warp: "dev.warp"
        case .rio: "com.raphaelamorim.rio"
        case .wave: "dev.commandline.waveterm"
        case .hyper: "co.zeit.hyper"
        case .cmux: "com.cmuxterm.app"
        case .kaku: "fun.tw93.kaku"
        case .githubDesktop: "com.github.GitHubClient"
        case .gitKraken: "com.axosoft.gitkraken"
        case .fork: "com.DanPristupov.Fork"
        case .textEdit: "com.apple.TextEdit"
        case .xcode: "com.apple.dt.Xcode"
        case .vscode: "com.microsoft.VSCode"
        case .vscodeInsiders: "com.microsoft.VSCodeInsiders"
        case .vscodium: "com.visualstudio.code.oss"
        case .cursor: "com.todesktop.230313mzl4w4u92"
        case .windsurf: "com.exafunction.windsurf"
        case .zed: "dev.zed.Zed"
        case .sublime: "com.sublimetext.4"
        case .bbedit: "com.barebones.bbedit"
        case .textMate: "com.macromates.TextMate"
        case .cotEditor: "com.coteditor.CotEditor"
        case .macVim: "org.vim.MacVim"
        case .neovim: ""
        case .emacs: "org.gnu.Emacs"
        case .typora: "abnerworks.Typora"
        case .nova: "com.panic.Nova"
        case .cLion: "com.jetbrains.CLion"
        case .fleet: "com.jetbrains.fleet"
        case .goLand: "com.jetbrains.goland"
        case .intelliJIDEA: "com.jetbrains.intellij"
        case .phpStorm: "com.jetbrains.PhpStorm"
        case .pyCharm: "com.jetbrains.pycharm"
        case .rubyMine: "com.jetbrains.rubymine"
        case .webStorm: "com.jetbrains.WebStorm"
        case .androidStudio: "com.google.android.studio"
        }
    }

    public var app: App {
        var app = App(name: name, type: type)
        app.bundleId = bundleId
        return app
    }

    public static var terminals: [SupportedApps] { allCases.filter { $0.type == .terminal } }
    public static var editors: [SupportedApps] { allCases.filter { $0.type == .editor } }

    public static func from(name: String) -> SupportedApps? {
        allCases.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }
    }

    public static func isSupported(_ app: App) -> Bool {
        from(name: app.name) != nil
    }

    public static func `is`(_ app: App, is supported: SupportedApps) -> Bool {
        app.name.caseInsensitiveCompare(supported.name) == .orderedSame
    }
}
