# QuickPath

QuickPath is a macOS 26+ menu bar utility for opening the current Finder path in your default terminal or editor, or copying a shell-escaped path.

## Features

- Finder context menu and toolbar actions
- Default terminal and default editor
- Copy shell-escaped path
- Menu bar quick actions
- Global shortcuts, optionally limited to Finder foreground
- Login item support
- Native SwiftUI settings with Liquid Glass appearance

## Requirements

- macOS 26 or later
- Xcode (for building from source)

## Build

```bash
./script/build_and_run.sh --verify
```

The built app is written to `dist/QuickPath.app`.

Other useful modes:

```bash
./script/build_and_run.sh          # build and launch
./script/build_and_run.sh --debug  # build and open under lldb
./script/build_and_run.sh --logs   # build, launch, and stream logs
```

## Acknowledgments

QuickPath is inspired by and based on [OpenInTerminal](https://github.com/Ji4n1ng/OpenInTerminal) by [Jianing Wang](https://github.com/Ji4n1ng). Thank you to OpenInTerminal and its contributors for the original design, Finder integration approach, and open-source foundation that made this project possible.

This project also uses [ShortcutRecorder](https://github.com/Kentzo/ShortcutRecorder) for shortcut capture UI.

## License

MIT. See [LICENSE](LICENSE).
