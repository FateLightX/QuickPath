//
//  PathExtensions.swift
//  QuickPathCore
//
//  Created by Jianing Wang on 11/22/24.
//  Copyright © 2024 Jianing Wang. All rights reserved.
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
        if FileManager.default.fileExists(atPath: self.path, isDirectory: &isDirectory) {
            if !isDirectory.boolValue {
                self = self.deletingLastPathComponent()
            }
        }
    }
    
}
