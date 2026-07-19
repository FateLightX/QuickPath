import Foundation

/// Builds `/usr/bin/open` argument lists for known and custom apps.
public enum OpenArgumentBuilder {
    public static func arguments(
        for app: App,
        nvimPathResolver: () -> String? = { CommandLineToolLocator.path(for: "nvim") }
    ) -> [String] {
        let command: String
        switch SupportedApps.from(name: app.name) {
        case .alacritty:
            command = Constants.Commands.alacritty
        case .kitty:
            command = Constants.Commands.kitty
        case .wezterm:
            command = Constants.Commands.wezterm
        case .tabby:
            command = Constants.Commands.tabby
        case .neovim:
            let nvim = nvimPathResolver() ?? "/opt/homebrew/bin/nvim"
            command = Constants.Commands.neovim.replacingOccurrences(of: "NVIM", with: nvim)
        case .gitKraken:
            command = Constants.Commands.gitKraken
        default:
            if let path = app.path, !path.isEmpty {
                return ["-a", path]
            }
            return ["-a", app.name]
        }

        var arguments = command.split(separator: " ").map(String.init)
        if arguments.first == "open" {
            arguments.removeFirst()
        }
        return arguments
    }

    /// Inserts target paths into a prepared open argument list.
    public static func appendPaths(
        _ paths: [String],
        to arguments: [String],
        replacingPathTokenForNeovim isNeovim: Bool
    ) -> [String] {
        if isNeovim {
            return arguments.flatMap { $0 == "PATH" ? paths : [$0] }
        }
        return arguments + paths
    }
}

public enum CommandLineToolLocator {
    public static func path(
        for tool: String,
        fileExists: (String) -> Bool = { FileManager.default.isExecutableFile(atPath: $0) },
        environmentPath: String? = ProcessInfo.processInfo.environment["PATH"],
        homeDirectory: String = NSHomeDirectory()
    ) -> String? {
        var searchPaths = [
            "/opt/homebrew/bin",
            "/usr/local/bin",
            "/usr/bin",
            "/bin",
            "/opt/local/bin",
            "/run/current-system/sw/bin",
            homeDirectory + "/.local/bin",
        ]
        if let environmentPath {
            searchPaths.append(contentsOf: environmentPath.split(separator: ":").map(String.init))
        }

        var seen = Set<String>()
        for dir in searchPaths where seen.insert(dir).inserted {
            let fullPath = (dir as NSString).appendingPathComponent(tool)
            if fileExists(fullPath) {
                return fullPath
            }
        }
        return nil
    }

    public static func isInstalled(_ tool: String) -> Bool {
        path(for: tool) != nil
    }
}
