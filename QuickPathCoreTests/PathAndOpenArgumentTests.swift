import XCTest
@testable import QuickPathCore

final class PathAndOpenArgumentTests: XCTestCase {
    func testShellEscapedPreservesSpacesAndQuotes() {
        XCTAssertEqual("hello".shellEscaped(), "'hello'")
        XCTAssertEqual("a b".shellEscaped(), "'a b'")
        XCTAssertEqual("it's".shellEscaped(), "'it'\\''s'")
        XCTAssertEqual("".shellEscaped(), "''")
    }

    func testClipboardPathsJoinsEscapedLines() {
        let value = PathLogic.clipboardPaths(from: ["/tmp/a b", "/tmp/x"])
        XCTAssertEqual(value, "'/tmp/a b'\n'/tmp/x'")
    }

    func testWorkingDirectoryForFileAndFolder() {
        let directory = PathLogic.workingDirectory(for: "/Users/demo/Project") { path in
            (path == "/Users/demo/Project", true)
        }
        XCTAssertEqual(directory, "/Users/demo/Project")

        let parent = PathLogic.workingDirectory(for: "/Users/demo/Project/file.swift") { path in
            (path == "/Users/demo/Project/file.swift", false)
        }
        XCTAssertEqual(parent, "/Users/demo/Project")

        let missing = PathLogic.workingDirectory(for: "/missing") { _ in
            (false, false)
        }
        XCTAssertEqual(missing, "")
    }

    func testOpenArgumentsForSupportedAndCustomApps() {
        let alacritty = App(name: "Alacritty", type: .terminal)
        XCTAssertEqual(
            OpenArgumentBuilder.arguments(for: alacritty, nvimPathResolver: { nil }),
            ["-na", "Alacritty", "--args", "--working-directory"]
        )

        let custom = App(name: "MyTerm", type: .terminal)
        XCTAssertEqual(
            OpenArgumentBuilder.arguments(for: custom, nvimPathResolver: { nil }),
            ["-a", "MyTerm"]
        )

        var customWithPath = App(name: "MyTerm", type: .terminal)
        customWithPath.path = "/Applications/MyTerm.app"
        XCTAssertEqual(
            OpenArgumentBuilder.arguments(for: customWithPath, nvimPathResolver: { nil }),
            ["-a", "/Applications/MyTerm.app"]
        )
    }

    func testNeovimArgumentsUseResolvedBinaryAndPathToken() {
        let neovim = App(name: "Neovim", type: .editor)
        let args = OpenArgumentBuilder.arguments(for: neovim, nvimPathResolver: { "/usr/local/bin/nvim" })
        XCTAssertEqual(args, ["-na", "kitty", "--args", "/usr/local/bin/nvim", "PATH"])

        let expanded = OpenArgumentBuilder.appendPaths(
            ["/tmp/a", "/tmp/b"],
            to: args,
            replacingPathTokenForNeovim: true
        )
        XCTAssertEqual(expanded, ["-na", "kitty", "--args", "/usr/local/bin/nvim", "/tmp/a", "/tmp/b"])
    }

    func testCommandLineToolLocatorHonorsSearchOrder() {
        let path = CommandLineToolLocator.path(
            for: "nvim",
            fileExists: { $0 == "/usr/local/bin/nvim" },
            environmentPath: "/custom/bin:/usr/local/bin",
            homeDirectory: "/Users/demo"
        )
        XCTAssertEqual(path, "/usr/local/bin/nvim")
    }
}
