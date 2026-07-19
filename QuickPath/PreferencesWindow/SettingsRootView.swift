import AppKit
import SwiftUI

struct SettingsRootView: View {
    static let contentWidth: CGFloat = 400

    let settings: SettingsStore
    var onPreferredContentSizeChange: (CGSize) -> Void = { _ in }

    @State private var selectedTab = SettingsTab.general

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("通用", systemImage: "gearshape", value: SettingsTab.general) {
                GeneralSettingsView(settings: settings)
            }

            Tab("快捷键", systemImage: "keyboard", value: SettingsTab.shortcuts) {
                ShortcutsSettingsView(settings: settings)
            }
        }
        .controlSize(.regular)
        .frame(width: Self.contentWidth, height: preferredContentHeight)
        .background {
            SettingsWindowTitle(title: "QuickPath 设置")
                .frame(width: 0, height: 0)
        }
        .animation(.smooth(duration: 0.2), value: selectedTab)
        .animation(.smooth(duration: 0.2), value: settings.quickToggle)
        .animation(.smooth(duration: 0.2), value: settings.hideStatusItem)
        .onAppear {
            reportPreferredSize()
        }
        .onChange(of: selectedTab) {
            reportPreferredSize()
        }
        .onChange(of: settings.quickToggle) {
            reportPreferredSize()
        }
        .onChange(of: settings.hideStatusItem) {
            reportPreferredSize()
        }
    }

    private var preferredContentHeight: CGFloat {
        switch selectedTab {
        case .general:
            var height: CGFloat = 405
            if settings.quickToggle { height += 36 }
            if settings.hideStatusItem { height += 28 }
            return height
        case .shortcuts:
            return 230
        }
    }

    private func reportPreferredSize() {
        onPreferredContentSizeChange(
            CGSize(width: Self.contentWidth, height: preferredContentHeight)
        )
    }

    private enum SettingsTab: Hashable {
        case general
        case shortcuts
    }
}

private struct SettingsWindowTitle: NSViewRepresentable {
    let title: String

    func makeNSView(context: Context) -> NSView {
        NSView(frame: .zero)
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async {
            guard let window = nsView.window, window.title != title else { return }
            window.title = title
        }
    }
}
