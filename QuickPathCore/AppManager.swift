import AppKit

public enum AppManager {
    public static func applicationName(at url: URL) -> String {
        guard let bundle = Bundle(url: url) else {
            return url.deletingPathExtension().lastPathComponent
        }
        return bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? bundle.object(forInfoDictionaryKey: "CFBundleName") as? String
            ?? url.deletingPathExtension().lastPathComponent
    }

    public static func applicationIcon(at url: URL) -> NSImage {
        NSWorkspace.shared.icon(forFile: url.path)
    }
}
