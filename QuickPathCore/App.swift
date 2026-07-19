//
//  App.swift
//  QuickPathCore
//

import Foundation
import ScriptingBridge

public enum AppType: String, Codable {
    case terminal
    case editor
}

public struct App: Codable {
    public var name: String
    public var path: String?
    public var bundleId: String?
    public var type: AppType

    public init(name: String, type: AppType) {
        self.name = name
        self.type = type
    }
}

extension App: Equatable {
    public static func == (lhs: App, rhs: App) -> Bool {
        lhs.name == rhs.name && lhs.bundleId == rhs.bundleId
    }
}

// MARK: - Openable

public protocol Openable {
    func openOutsideSandbox() throws
    func openInSandbox(_ urls: [URL]) throws
}

extension App: Openable {

    public func openOutsideSandbox() throws {
        func runOpen(_ arguments: [String]) throws {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/open")
            process.arguments = arguments
            logw("open " + arguments.joined(separator: " "))
            do {
                try process.run()
            } catch {
                throw OITError.cannotAccessApp(self.name)
            }
        }

        switch type {
        case .terminal:
            var path = try FinderManager.shared.getPathToFrontFinderWindowOrSelectedFile()
            if path.isEmpty {
                guard let desktopPath = FinderManager.shared.getDesktopPath() else { return }
                path = desktopPath
            }

            if SupportedApps.is(self, is: .terminal) {
                let url = URL(fileURLWithPath: path)
                guard let terminal = SBApplication(bundleIdentifier: SupportedApps.terminal.bundleId) as TerminalApplication?,
                      let open = terminal.open else {
                    throw OITError.cannotAccessApp(name)
                }
                open([url])
                terminal.activate()
            } else {
                var arguments = DefaultsManager.shared.getOpenArguments(self)
                arguments.append(path)
                try runOpen(arguments)
            }

        case .editor:
            var paths = try FinderManager.shared.getFullPathsToFrontFinderWindowOrSelectedFile()
            if paths.isEmpty {
                guard let desktopPath = FinderManager.shared.getDesktopPath() else { return }
                paths.append(desktopPath)
            }

            let baseArguments = DefaultsManager.shared.getOpenArguments(self)
            let arguments = OpenArgumentBuilder.appendPaths(
                paths,
                to: baseArguments,
                replacingPathTokenForNeovim: SupportedApps.is(self, is: .neovim)
            )
            try runOpen(arguments)
        }
    }

    public func openInSandbox(_ urls: [URL]) throws {
        var arguments = ["/usr/bin/open"]
        arguments.append(contentsOf: DefaultsManager.shared.getOpenArguments(self))

        switch type {
        case .terminal:
            guard var url = urls.first else { return }
            url.getDirectory()
            arguments.append(url.path)
        case .editor:
            let paths = urls.map(\.path)
            arguments = OpenArgumentBuilder.appendPaths(
                paths,
                to: arguments,
                replacingPathTokenForNeovim: SupportedApps.is(self, is: .neovim)
            )
        }

        guard let scriptURL = ScriptManager.shared.getScriptURL(with: Constants.generalScript) else { return }
        guard FileManager.default.fileExists(atPath: scriptURL.path) else {
            logw("找不到扩展脚本：\(scriptURL.path)")
            return
        }
        guard let script = try? NSUserAppleScriptTask(url: scriptURL) else {
            logw("无法加载扩展脚本：\(scriptURL.path)")
            return
        }
        let event = ScriptManager.shared.getScriptEvent(functionName: "openApp", arguments: arguments)
        script.execute(withAppleEvent: event) { _, error in
            if let error {
                logw("无法执行 AppleScript：\(error)")
            }
        }
    }
}
