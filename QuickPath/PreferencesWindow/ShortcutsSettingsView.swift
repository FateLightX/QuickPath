import SwiftUI

struct ShortcutsSettingsView: View {
    @Bindable var settings: SettingsStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("全局快捷键")
                .font(.headline)

            VStack(spacing: 0) {
                shortcutRow(
                    "在默认终端中打开",
                    systemImage: "terminal",
                    key: QuickPathConstants.Key.terminalShortcut
                )

                Divider()

                shortcutRow(
                    "在默认编辑器中打开",
                    systemImage: "curlybraces",
                    key: QuickPathConstants.Key.editorShortcut
                )

                Divider()

                shortcutRow(
                    "复制路径",
                    systemImage: "document.on.document",
                    key: QuickPathConstants.Key.copyPathShortcut
                )
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(groupBackground)

            Toggle(isOn: $settings.shortcutsOnlyInFinder) {
                Label {
                    Text("仅在 Finder 位于前台时启用")
                } icon: {
                    Image(systemName: "finder")
                        .frame(width: 18)
                }
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
            .background(groupBackground)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .controlSize(.small)
        .toggleStyle(.switch)
    }

    private var groupBackground: some View {
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .fill(Color.secondary.opacity(0.08))
    }

    private func shortcutRow(_ title: String, systemImage: String, key: String) -> some View {
        HStack(alignment: .center, spacing: 16) {
            Label {
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            } icon: {
                Image(systemName: systemImage)
                    .frame(width: 18)
            }

            Spacer(minLength: 24)

            ShortcutRecorderView(keyPath: key)
                .frame(width: 140, height: 28)
        }
        .frame(minHeight: 36, alignment: .center)
    }
}
