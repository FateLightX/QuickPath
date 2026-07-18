import Carbon
import Foundation

public final class ScriptManager {
    public static let shared = ScriptManager()

    private init() {}

    public func getGeneralScript() -> String {
        """
        on openApp(argv)
            set theCommand to ""
            repeat with theArgument in argv
                set theCommand to theCommand & quoted form of (theArgument as text) & " "
            end repeat
            do shell script theCommand
        end openApp
        """
    }

    public func getGeneralScriptName() -> String {
        Constants.generalScript
    }

    public func getScriptURL(with name: String) -> URL? {
        try? FileManager.default
            .url(for: .applicationScriptsDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            .appendingPathComponent(name)
            .appendingPathExtension("scpt")
    }

    func getScriptEvent(functionName: String, arguments: [String]) -> NSAppleEventDescriptor {
        let argumentList = NSAppleEventDescriptor.list()
        for (index, argument) in arguments.enumerated() {
            argumentList.insert(NSAppleEventDescriptor(string: argument), at: index + 1)
        }

        let parameters = NSAppleEventDescriptor.list()
        parameters.insert(argumentList, at: 1)

        let event = NSAppleEventDescriptor(
            eventClass: AEEventClass(kASAppleScriptSuite),
            eventID: AEEventID(kASSubroutineEvent),
            targetDescriptor: nil,
            returnID: AEReturnID(kAutoGenerateReturnID),
            transactionID: AETransactionID(kAnyTransactionID)
        )
        event.setDescriptor(NSAppleEventDescriptor(string: functionName), forKeyword: AEKeyword(keyASSubroutineName))
        event.setDescriptor(parameters, forKeyword: AEKeyword(keyDirectObject))
        return event
    }
}
