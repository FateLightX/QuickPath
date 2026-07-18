import Foundation

enum OITError: LocalizedError {
    case cannotAccessFinder
    case cannotAccessApp(String)

    var errorDescription: String? {
        switch self {
        case .cannotAccessFinder:
            "无法访问 Finder，请在系统设置中允许 QuickPath 自动化操作。"
        case .cannotAccessApp(let name):
            "无法打开 \(name)。"
        }
    }
}
