import Foundation
import QuickPathCore

enum ScriptInstaller {
    static func installIfNeeded() throws {
        guard var scriptsRoot = try? FileManager.default.url(
            for: .applicationScriptsDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        ) else {
            throw QuickPathError.cannotAccessApplicationScripts
        }

        scriptsRoot.deleteLastPathComponent()
        let extensionFolder = scriptsRoot.appendingPathComponent(QuickPathConstants.Identifier.finderExtension)
        try FileManager.default.createDirectory(
            at: extensionFolder,
            withIntermediateDirectories: true
        )

        let scriptURL = extensionFolder
            .appendingPathComponent(ScriptManager.shared.getGeneralScriptName())
            .appendingPathExtension("scpt")
        let script = ScriptManager.shared.getGeneralScript()

        if let existing = try? String(contentsOf: scriptURL, encoding: .utf8), existing == script {
            return
        }
        try script.write(to: scriptURL, atomically: true, encoding: .utf8)
    }
}
