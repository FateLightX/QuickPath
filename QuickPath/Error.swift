import Foundation

enum QuickPathError: LocalizedError {
    case cannotAccessApplicationScripts

    var errorDescription: String? {
        switch self {
        case .cannotAccessApplicationScripts:
            return "无法访问应用脚本目录"
        }
    }
}
