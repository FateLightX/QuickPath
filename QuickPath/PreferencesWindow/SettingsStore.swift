import AppKit
import Foundation
import FinderSync
import Observation
import QuickPathCore

@MainActor
@Observable
final class SettingsStore {
    static let shared = SettingsStore()

    var launchAtLogin = false { didSet { persistLoginItem() } }
    var quickToggle = false { didSet { persist { $0.isQuickToggle = quickToggle } } }
    var quickToggleType: QuickToggleType = .openWithDefaultTerminal {
        didSet { persist { $0.quickToggleType = quickToggleType } }
    }
    var hideStatusItem = false { didSet { persist { $0.isHideStatusItem = hideStatusItem } } }
    var hideContextMenuItems = false {
        didSet { persist { $0.isHideContextMenuItems = hideContextMenuItems } }
    }
    var contextMenuUseSubmenu = false {
        didSet { persist { $0.isContextMenuUseSubmenu = contextMenuUseSubmenu } }
    }
    var shortcutsOnlyInFinder = false {
        didSet { persist { $0.shouldOnlyActivateShortcutsInFinder = shortcutsOnlyInFinder } }
    }
    var selectedTerminal = "Terminal" { didSet { persistDefaultApp(type: .terminal) } }
    var selectedEditor = "TextEdit" { didSet { persistDefaultApp(type: .editor) } }

    private(set) var availableTerminals: [App] = []
    private(set) var availableEditors: [App] = []
    private(set) var isLoadingApps = false
    private(set) var finderExtensionEnabled = false
    var loginItemError: String?

    private var isLoading = true

    private init() {
        loadPersistedValues()
        refreshFinderExtensionStatus()
        refreshInstalledApps()
    }

    func refreshFinderExtensionStatus() {
        finderExtensionEnabled = FIFinderSyncController.isExtensionEnabled
    }

    func showFinderExtensionManagement() {
        FIFinderSyncController.showExtensionManagementInterface()
    }

    func refreshInstalledApps() {
        guard !isLoadingApps else { return }
        isLoadingApps = true
        FinderManager.shared.refreshInstalledApps { [weak self] names in
            Task { @MainActor in
                guard let self else { return }
                self.availableTerminals = self.installedApps(
                    of: .terminal,
                    names: names,
                    current: self.selectedTerminal,
                    customNames: DefaultsManager.shared.customTerminalNames
                )
                self.availableEditors = self.installedApps(
                    of: .editor,
                    names: names,
                    current: self.selectedEditor,
                    customNames: DefaultsManager.shared.customEditorNames
                )
                self.isLoadingApps = false
            }
        }
    }

    func addCustomApp(from url: URL, type: AppType) {
        let name = AppManager.applicationName(at: url)
        DefaultsManager.shared.addCustomApp(name: name, type: type)
        isLoading = true
        if type == .terminal {
            selectedTerminal = name
        } else {
            selectedEditor = name
        }
        isLoading = false
        refreshInstalledApps()
        notifyChange()
    }

    private func loadPersistedValues() {
        isLoading = true
        let defaults = DefaultsManager.shared
        launchAtLogin = LoginItemService.isEnabled
        quickToggle = defaults.isQuickToggle
        quickToggleType = defaults.quickToggleType ?? .openWithDefaultTerminal
        hideStatusItem = defaults.isHideStatusItem
        hideContextMenuItems = defaults.isHideContextMenuItems
        contextMenuUseSubmenu = defaults.isContextMenuUseSubmenu
        shortcutsOnlyInFinder = defaults.shouldOnlyActivateShortcutsInFinder
        selectedTerminal = defaults.defaultTerminal?.name ?? SupportedApps.terminal.name
        selectedEditor = defaults.defaultEditor?.name ?? SupportedApps.textEdit.name
        isLoading = false
    }

    private func installedApps(
        of type: AppType,
        names: Set<String>,
        current: String,
        customNames: [String]
    ) -> [App] {
        var apps = SupportedApps.allCases
            .filter { $0.type == type && names.contains($0.name) }
            .map(\.app)

        for custom in customNames {
            if !apps.contains(where: { $0.name.caseInsensitiveCompare(custom) == .orderedSame }) {
                apps.append(App(name: custom, type: type))
            }
        }

        if !apps.contains(where: { $0.name == current }) {
            if let currentApp = SupportedApps.from(name: current)?.app, currentApp.type == type {
                apps.append(currentApp)
            } else if !current.isEmpty {
                apps.append(App(name: current, type: type))
            }
        }

        return apps.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    private func persist(_ update: (DefaultsManager) -> Void) {
        guard !isLoading else { return }
        update(.shared)
        notifyChange()
    }

    private func persistLoginItem() {
        guard !isLoading else { return }
        do {
            try LoginItemService.setEnabled(launchAtLogin)
            DefaultsManager.shared.isLaunchAtLogin = launchAtLogin
        } catch {
            loginItemError = error.localizedDescription
            isLoading = true
            launchAtLogin = LoginItemService.isEnabled
            isLoading = false
        }
        notifyChange()
    }

    private func persistDefaultApp(type: AppType) {
        guard !isLoading else { return }
        let name = type == .terminal ? selectedTerminal : selectedEditor
        let app: App
        if let supported = SupportedApps.from(name: name)?.app, supported.type == type {
            app = supported
        } else {
            app = App(name: name, type: type)
        }
        if type == .terminal {
            DefaultsManager.shared.defaultTerminal = app
        } else {
            DefaultsManager.shared.defaultEditor = app
        }
        notifyChange()
    }

    private func notifyChange() {
        NotificationCenter.default.post(name: QuickPathConstants.settingsChanged, object: nil)
    }
}
