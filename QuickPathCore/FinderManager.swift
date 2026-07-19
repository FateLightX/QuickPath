//
//  FinderManager.swift
//  QuickPathCore
//

import Cocoa
import ScriptingBridge

public class FinderManager {

    public static var shared = FinderManager()

    private let installedAppsQueue = DispatchQueue(label: "wang.jianing.app.QuickPath.installed-apps",
                                                    qos: .utility)
    private let installedAppsScanQueue = DispatchQueue(label: "wang.jianing.app.QuickPath.installed-apps-scan",
                                                        qos: .utility)
    private var installedAppsCache: Set<String>?
    private var installedAppsCallbacks = [(Set<String>) -> Void]()
    private var isRefreshingInstalledApps = false

    private func finderApplication() throws -> FinderApplication {
        guard let finder = SBApplication(bundleIdentifier: Constants.Id.finder) as FinderApplication? else {
            throw OITError.cannotAccessFinder
        }
        return finder
    }

    private func finderItem(from object: Any?) -> FinderItem? {
        guard let object else { return nil }
        if let item = object as? FinderItem {
            return item
        }
        return nil
    }

    private func url(from item: FinderItem) -> URL? {
        guard let targetUrl = item.URL, let url = URL(string: targetUrl) else {
            return nil
        }
        return url
    }

    /// Get full url to front Finder window or selected file
    public func getFullUrlToFrontFinderWindowOrSelectedFile() throws -> URL? {
        let finder = try finderApplication()

        guard let selection = finder.selection,
              let selectionItems = selection.get() else {
            throw OITError.cannotAccessFinder
        }

        let target: FinderItem
        if let items = selectionItems as? [Any],
           let first = items.first,
           let firstItem = finderItem(from: first) {
            target = firstItem
        } else if let items = selectionItems as? NSArray,
                  items.count > 0,
                  let firstItem = finderItem(from: items.firstObject) {
            target = firstItem
        } else {
            guard let windows = finder.FinderWindows?(),
                  let firstWindowObject = windows.firstObject,
                  let window = firstWindowObject as? FinderFinderWindow,
                  let windowTarget = window.target?.get(),
                  let windowItem = finderItem(from: windowTarget) else {
                logw("没有打开的 Finder 窗口或选中项")
                return nil
            }
            target = windowItem
        }

        guard let url = url(from: target) else {
            logw("无法解析 Finder 目标路径")
            return nil
        }
        return url
    }

    /// Get full path to front Finder window or selected file
    public func getFullPathToFrontFinderWindowOrSelectedFile() throws -> String {
        guard let url = try getFullUrlToFrontFinderWindowOrSelectedFile() else {
            return ""
        }
        return url.path
    }

    /// Get full urls to front Finder windows or selected files
    public func getFullUrlsToFrontFinderWindowOrSelectedFile() throws -> [URL] {
        let finder = try finderApplication()

        guard let selection = finder.selection,
              let selectionItems = selection.get() else {
            throw OITError.cannotAccessFinder
        }

        let targets: [FinderItem]
        if let items = selectionItems as? [FinderItem], !items.isEmpty {
            targets = items
        } else if let items = selectionItems as? NSArray, items.count > 0 {
            let mapped = items.compactMap { finderItem(from: $0) }
            if mapped.isEmpty {
                throw OITError.cannotAccessFinder
            }
            targets = mapped
        } else {
            guard let windows = finder.FinderWindows?(),
                  let firstWindowObject = windows.firstObject,
                  let window = firstWindowObject as? FinderFinderWindow,
                  let windowTarget = window.target?.get(),
                  let windowItem = finderItem(from: windowTarget) else {
                logw("没有打开的 Finder 窗口或选中项")
                return []
            }
            targets = [windowItem]
        }

        return targets.compactMap { url(from: $0) }
    }

    /// Get full paths to front Finder windows or selected files
    public func getFullPathsToFrontFinderWindowOrSelectedFile() throws -> [String] {
        try getFullUrlsToFrontFinderWindowOrSelectedFile().map(\.path)
    }

    /// Get path to front Finder window or selected file.
    /// If the selected one is file, return it's parent path.
    public func getPathToFrontFinderWindowOrSelectedFile() throws -> String {
        guard let fullUrl = try getFullUrlToFrontFinderWindowOrSelectedFile() else {
            return ""
        }
        return PathLogic.workingDirectory(for: fullUrl.path)
    }

    public func getDesktopPath() -> String? {
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Desktop").path
    }

    /// Get the most recently scanned installed applications, if available.
    public func getCachedInstalledApps() -> Set<String>? {
        installedAppsQueue.sync {
            installedAppsCache
        }
    }

    /// Refresh installed applications off the main thread.
    /// Concurrent callers share the same scan. Completions run on the main thread.
    public func refreshInstalledApps(completion: @escaping (Set<String>) -> Void) {
        installedAppsQueue.async {
            self.installedAppsCallbacks.append(completion)
            guard !self.isRefreshingInstalledApps else { return }

            self.isRefreshingInstalledApps = true
            self.installedAppsScanQueue.async {
                let applications = self.scanInstalledApps()
                self.installedAppsQueue.async {
                    self.installedAppsCache = applications
                    self.isRefreshingInstalledApps = false

                    let callbacks = self.installedAppsCallbacks
                    self.installedAppsCallbacks.removeAll()
                    DispatchQueue.main.async {
                        callbacks.forEach { $0(applications) }
                    }
                }
            }
        }
    }

    /// Get all installed applications' names synchronously.
    public func getAllInstalledApps() -> Set<String> {
        let applications = scanInstalledApps()
        installedAppsQueue.sync {
            installedAppsCache = applications
        }
        return applications
    }

    private func scanInstalledApps() -> Set<String> {
        var applications: Set<String> = Set()
        applications.insert("Terminal")
        applications.insert("TextEdit")
        if CommandLineToolLocator.isInstalled("nvim") {
            applications.insert("Neovim")
        }

        do {
            var searchDirs: Set<URL> = Set()
            let fileManager = FileManager.default

            if let applicationURL = URL(string: "/Applications") {
                searchDirs.insert(applicationURL)
            }

            let userApplicationDirURL = fileManager.urls(for: .applicationDirectory, in: .userDomainMask)
            if let first = userApplicationDirURL.first {
                searchDirs.insert(first)
            }

            let libraryDirURL = fileManager.urls(for: .libraryDirectory, in: .userDomainMask)
            if let libDirURL = libraryDirURL.first {
                let toolboxURL = libDirURL
                    .appendingPathComponent("Application Support")
                    .appendingPathComponent("JetBrains")
                    .appendingPathComponent("Toolbox")
                if fileManager.fileExists(atPath: toolboxURL.path) {
                    searchDirs.insert(toolboxURL)
                }
            }

            var levelCount = 0
            while !searchDirs.isEmpty {
                levelCount += 1
                if levelCount > 20 {
                    break
                }

                var tmpSearchDirs = searchDirs
                for currentDir in searchDirs {
                    let fileURLs = try fileManager.contentsOfDirectory(at: currentDir, includingPropertiesForKeys: nil)
                    for fileURL in fileURLs {
                        let baseName = fileURL.lastPathComponent
                        if baseName.hasPrefix(".") {
                            continue
                        }

                        if baseName.hasSuffix(".app") {
                            var appName = fileURL.deletingPathExtension().lastPathComponent
                            if appName == "iTerm2" {
                                appName = "iTerm"
                            } else if appName == "IntelliJ IDEA CE" {
                                appName = "IntelliJ IDEA"
                            } else if appName == "PyCharm CE" {
                                appName = "PyCharm"
                            }
                            applications.insert(appName)
                            continue
                        }

                        var isDir: ObjCBool = false
                        guard fileManager.fileExists(atPath: fileURL.path, isDirectory: &isDir),
                              isDir.boolValue else {
                            continue
                        }

                        var isAlias: AnyObject?
                        try? (fileURL as NSURL).getResourceValue(&isAlias, forKey: URLResourceKey.isAliasFileKey)
                        if fileURL.lastPathComponent == "Nix Apps" {
                            let raw = fileURL.absoluteString
                                .removingPercentEncoding?
                                .replacingOccurrences(of: "file://", with: "") ?? fileURL.path
                            if let destination = try? fileManager.destinationOfSymbolicLink(atPath: raw) {
                                tmpSearchDirs.insert(URL(fileURLWithPath: destination, isDirectory: true))
                            }
                        } else if let isAlias = isAlias as? Bool, !isAlias {
                            tmpSearchDirs.insert(fileURL)
                        }
                    }
                    tmpSearchDirs.remove(currentDir)
                }
                searchDirs = tmpSearchDirs
            }
        } catch {
            logw(error.localizedDescription)
        }

        return applications
    }

    public func isCommandLineToolInstalled(_ tool: String) -> Bool {
        CommandLineToolLocator.isInstalled(tool)
    }
}
