//
//  PathExtensions.swift
//  QuickPathCore
//

import Foundation

// MARK: - Escape

public extension String {
    /// Produces one POSIX shell word while preserving every path character.
    func shellEscaped() -> String {
        let escaped = replacingOccurrences(of: "'", with: "'\\''")
        return "'\(escaped)'"
    }
}

// MARK: - URL

public extension URL {
    /// Get the directory part of the URL by removing the last part if it's a file.
    mutating func getDirectory() {
        var isDirectory: ObjCBool = false
        if FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory) {
            if !isDirectory.boolValue {
                self = deletingLastPathComponent()
            }
        }
    }
}

// MARK: - Path helpers

public enum PathLogic {
    /// If the path points to a file, return its parent directory.
    /// If it points to a directory, return the path itself.
    /// If the path does not exist, return an empty string.
    public static func workingDirectory(
        for path: String,
        fileExists: (String) -> (exists: Bool, isDirectory: Bool) = { candidate in
            var isDirectory: ObjCBool = false
            let exists = FileManager.default.fileExists(atPath: candidate, isDirectory: &isDirectory)
            return (exists, isDirectory.boolValue)
        }
    ) -> String {
        let result = fileExists(path)
        guard result.exists else { return "" }
        if result.isDirectory {
            return path
        }
        return URL(fileURLWithPath: path).deletingLastPathComponent().path
    }

    /// Join shell-escaped absolute paths with newlines for clipboard use.
    public static func clipboardPaths(from paths: [String]) -> String {
        paths.map { $0.shellEscaped() }.joined(separator: "\n")
    }
}
