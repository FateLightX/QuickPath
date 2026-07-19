import AppKit
import SwiftUI
import QuickPathCore
import UniformTypeIdentifiers

struct GeneralSettingsView: View {
    @Bindable var settings: SettingsStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            settingsSection("默认应用") {
                settingsGroup {
                    settingRow("终端", systemImage: "terminal") {
                        HStack(spacing: 8) {
                            Picker("终端", selection: $settings.selectedTerminal) {
                                ForEach(settings.availableTerminals, id: \.name) { app in
                                    Text(app.name).tag(app.name)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .controlSize(.regular)
                            .frame(width: 150, alignment: .trailing)

                            Button("选择…") {
                                pickCustomApp(type: .terminal)
                            }
                        }
                    }

                    Divider()

                    settingRow("编辑器", systemImage: "curlybraces") {
                        HStack(spacing: 8) {
                            Picker("编辑器", selection: $settings.selectedEditor) {
                                ForEach(settings.availableEditors, id: \.name) { app in
                                    Text(app.name).tag(app.name)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .controlSize(.regular)
                            .frame(width: 150, alignment: .trailing)

                            Button("选择…") {
                                pickCustomApp(type: .editor)
                            }
                        }
                    }

                    if settings.isLoadingApps {
                        Divider()
                        settingRow("正在查找应用", systemImage: "magnifyingglass") {
                            ProgressView()
                        }
                    }
                }
            }

            settingsSection("启动与菜单栏") {
                settingsGroup {
                    toggleRow("登录时启动", systemImage: "power", isOn: $settings.launchAtLogin)

                    Divider()

                    toggleRow(
                        "隐藏菜单栏图标",
                        systemImage: "menubar.rectangle",
                        isOn: $settings.hideStatusItem
                    )

                    if settings.hideStatusItem {
                        Text("隐藏后，可再次打开 QuickPath 或从启动台启动以打开设置。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 4)
                    }

                    Divider()

                    toggleRow(
                        "单击菜单栏图标时快速执行",
                        systemImage: "cursorarrow.click",
                        isOn: $settings.quickToggle
                    )

                    if settings.quickToggle {
                        Divider()
                        Picker(selection: $settings.quickToggleType) {
                            Text("在默认终端中打开").tag(QuickToggleType.openWithDefaultTerminal)
                            Text("在默认编辑器中打开").tag(QuickToggleType.openWithDefaultEditor)
                            Text("复制路径").tag(QuickToggleType.copyPathToClipboard)
                        } label: {
                            SettingsLabel("快速执行操作", systemImage: "bolt")
                        }
                        .pickerStyle(.menu)
                    }
                }
            }

            settingsSection("Finder") {
                settingsGroup {
                    settingRow("Finder 扩展", systemImage: "puzzlepiece.extension") {
                        HStack(spacing: 10) {
                            Label(
                                settings.finderExtensionEnabled ? "已启用" : "未启用",
                                systemImage: settings.finderExtensionEnabled
                                    ? "checkmark.circle.fill"
                                    : "exclamationmark.circle.fill"
                            )
                            .foregroundStyle(settings.finderExtensionEnabled ? Color.secondary : Color.red)

                            Button("管理", systemImage: "gearshape") {
                                settings.showFinderExtensionManagement()
                            }
                        }
                    }

                    Text("扩展启用后，可在主目录、外置磁盘等 Finder 位置使用右键菜单与工具栏。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 4)

                    Divider()

                    toggleRow(
                        "隐藏右键菜单项目",
                        systemImage: "eye.slash",
                        isOn: $settings.hideContextMenuItems
                    )
                    .disabled(!settings.finderExtensionEnabled)

                    Divider()

                    toggleRow(
                        "将右键菜单项目放入子菜单",
                        systemImage: "list.bullet.indent",
                        isOn: $settings.contextMenuUseSubmenu
                    )
                    .disabled(settings.hideContextMenuItems || !settings.finderExtensionEnabled)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .controlSize(.small)
        .toggleStyle(.switch)
        .onAppear {
            settings.refreshFinderExtensionStatus()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            settings.refreshFinderExtensionStatus()
        }
        .alert("无法更新登录项", isPresented: Binding(
            get: { settings.loginItemError != nil },
            set: { if !$0 { settings.loginItemError = nil } }
        )) {
            Button("好") { settings.loginItemError = nil }
        } message: {
            Text(settings.loginItemError ?? "")
        }
    }

    private func pickCustomApp(type: AppType) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.directoryURL = URL(fileURLWithPath: "/Applications", isDirectory: true)
        panel.allowedContentTypes = [.application]
        panel.prompt = "选择"
        panel.message = type == .terminal ? "选择要用作终端的应用" : "选择要用作编辑器的应用"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        settings.addCustomApp(from: url, type: type)
    }

    @ViewBuilder
    private func settingsSection<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
            content()
        }
    }

    @ViewBuilder
    private func settingsGroup<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .background(groupBackground)
    }

    private func settingRow<Content: View>(
        _ title: String,
        systemImage: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack(alignment: .center, spacing: 16) {
            SettingsLabel(title, systemImage: systemImage)
            Spacer(minLength: 12)
            content()
        }
        .frame(minHeight: 32, alignment: .center)
    }

    private func toggleRow(
        _ title: String,
        systemImage: String,
        isOn: Binding<Bool>
    ) -> some View {
        HStack(alignment: .center, spacing: 16) {
            SettingsLabel(title, systemImage: systemImage)
            Spacer(minLength: 24)
            Toggle("", isOn: isOn)
                .labelsHidden()
        }
        .frame(minHeight: 32, alignment: .center)
    }

    private var groupBackground: some View {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .fill(Color.secondary.opacity(0.08))
    }
}

private struct SettingsLabel: View {
    let title: String
    let systemImage: String

    init(_ title: String, systemImage: String) {
        self.title = title
        self.systemImage = systemImage
    }

    var body: some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: systemImage)
                .frame(width: 18)
        }
        .font(.body)
    }
}
