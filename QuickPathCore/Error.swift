import Foundation

public enum OITError: LocalizedError {
    case cannotAccessFinder
    case cannotAccessApp(String)
    case noFinderSelection

    public var errorDescription: String? {
        switch self {
        case .cannotAccessFinder:
            "无法访问 Finder。请在系统设置 → 隐私与安全性 → 自动化 中允许 QuickPath 控制 Finder。"
        case .cannotAccessApp(let name):
            "无法打开 \(name)。请确认应用已安装，并在系统设置中允许相关权限。"
        case .noFinderSelection:
            "没有可用的 Finder 窗口或选中项。"
        }
    }

    public var recoverySuggestion: String? {
        switch self {
        case .cannotAccessFinder:
            "打开系统设置，找到“自动化”，允许 QuickPath 控制 Finder。"
        case .cannotAccessApp:
            "检查应用是否存在，或在设置中改选其他终端/编辑器。"
        case .noFinderSelection:
            "先打开一个 Finder 窗口，或选中文件/文件夹后再试。"
        }
    }
}
