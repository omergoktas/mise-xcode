# mise-xcode

A [mise](https://mise.jdx.dev) environment plugin that selects an Xcode already installed on a Mac by its version and sets `DEVELOPER_DIR` to it, so the commands it applies to build with that Xcode, whatever `xcode-select` chose. It installs nothing: Xcode comes from Apple, and the plugin only finds it.

## Use

```toml
[plugins]
xcode = "https://github.com/omergoktas/mise-xcode/archive/<full commit SHA>.zip"

[env]
_.xcode = { version = "26.3" }
```

Or for one task alone, in the task's own `env`:

```toml
[tasks.build-ios]
env._.xcode = { version = "26.3" }
run = "xcodebuild -version"
```

Pin the plugin by a full commit SHA, as above, so every machine runs the same plugin code. The archive URL needs no git on the machine, which a `#<commit>` git URL does. mise keeps an installed plugin when its URL changes, so after moving the pin, run `mise plugins install --force xcode <new URL>` on each machine. On Linux and Windows the plugin hands on nothing, so a task that runs on every system can name it.

Without a `version` option, as `_.xcode = {}`, the plugin reads the version from `.xcode-version` in the folder of the config file that names it, the file xcodes, fastlane and Xcode Cloud read: its first line that is not empty.

## Which Xcode a Version Selects

- **A release by its version.** `26.3` selects an Xcode whose version is 26.3 (26.3.0 counts the same). With none, it selects the newest that the version covers: `26.3` takes 26.3.1, and `26` takes the newest 26.x.
- **A beta by its build.** Apple ends the build of every beta and release candidate with a lowercase letter, such as `17E5170d`, and these count only when the request names that build, or with the option `beta = true`.
- **A build of any kind.** `17C529` selects that build.

Between two Xcodes of the same version, the one `xcode-select` chose wins, then the first by name.

## Where It Looks

The Xcode that `xcode-select -p` names, then every `Xcode*.app` in `/Applications` and `~/Applications`. The option `search_paths`, one folder or a list, replaces the two folders:

```toml
_.xcode = { version = "26.3", search_paths = ["/Volumes/Tools"] }
```

It reads each Xcode's version and build from `Contents/version.plist`. It never asks Spotlight, which may be off and lags behind a new install. mise may cache the result while the selected Xcode's `version.plist`, and `.xcode-version` when it is used, stay as they are.

## What Happens When

- **No Xcode matches:** the command stops and lists every Xcode it found. It never falls back to another Xcode.
- **The license is not accepted, or the first launch has not run:** Apple's tools stop with their own message, which names the command to run.

## Requirements

macOS, and mise 2026.12.2 or newer, the version it was tested with.

## License

MIT
