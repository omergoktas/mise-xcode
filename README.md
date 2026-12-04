# mise-xcode

A [mise](https://mise.jdx.dev) tool plugin that selects an Xcode already installed on a Mac by its version and sets `DEVELOPER_DIR` to it, so every command mise starts builds with that Xcode, whatever `xcode-select` chose. It downloads nothing: Xcode comes from Apple, and the plugin only finds it.

## Use

```toml
[plugins]
xcode = "https://github.com/omergoktas/mise-xcode#<full commit SHA>"

[tools]
xcode = { version = "26.3", os = ["macos"] }
```

`mise install` then records the Xcode that the version selects, and every mise command sets `DEVELOPER_DIR` to its `Contents/Developer` folder. Pin the plugin by a full commit SHA, as above, so every machine runs the same plugin code; `mise.lock` records the version alone.

To install the Xcode only on demand, make it a lazy tool, waiting on the small program the plugin installs:

```toml
xcode = { version = "26.3", os = ["macos"], lazy = true, lazy_bins = ["xcode-developer-dir"] }
```

## Which Xcode a Version Selects

- **A release by its version.** `26.3` selects an Xcode whose version is 26.3 (26.3.0 counts the same). With none, it selects the newest that the version covers: `26.3` takes 26.3.1, and `26` takes the newest 26.x.
- **A beta by its build.** Apple ends the build of every beta and release candidate with a lowercase letter, such as `17E5170d`, and these count only when the request names that build, or with the option `beta = true`.
- **A build of any kind.** `17C529` selects that build.

Between two Xcodes of the same version, the one `xcode-select` chose wins, then the first by name.

## Where It Looks

The Xcode that `xcode-select -p` names, then every `Xcode*.app` in `/Applications` and `~/Applications`. The option `search_paths`, one folder or a list, replaces the two folders:

```toml
xcode = { version = "26.3", search_paths = ["/Volumes/Tools"] }
```

It reads each Xcode's version and build from `Contents/version.plist`. It never asks Spotlight, which may be off and lags behind a new install. `mise ls-remote xcode` lists the Xcodes in the default folders. A request that is not a full version, such as `26`, resolves against that list, so name an Xcode outside the default folders by its full version.

An Xcode in any other place joins with `mise link`, which takes the `.app` or its `Contents/Developer` folder:

```sh
mise link xcode@26.3 /Volumes/Tools/Xcode-26.3.app
```

## What Happens When

- **No Xcode matches:** the install stops and lists every Xcode it found. It never falls back to another Xcode.
- **The license is not accepted, or the first launch has not run:** the install warns with the command to run. Both need your password, so the plugin never runs them.
- **The Xcode moves, goes away or is updated in place:** the next `mise install`, or a command that installs tools on its own, selects anew.
- **The selected Xcode is gone by the time a command runs:** `DEVELOPER_DIR` names a folder that does not exist, so Apple's tools stop with an error rather than use another Xcode.
- **On Linux or Windows:** the install stops; limit the tool with `os = ["macos"]`.

## Version Files

The plugin reads `.xcode-version`, the first line that is not empty, once the tool is listed in mise's `idiomatic_version_file_enable_tools` setting.

## Requirements

macOS, and mise 2026.12.2 or newer, the version it was tested with.

## Testing

Link the working copy in a mise of its own, so it cannot replace a plugin you use:

```sh
export MISE_DATA_DIR=$(mktemp -d) MISE_CACHE_DIR=$(mktemp -d) MISE_CONFIG_DIR=$(mktemp -d)
mise plugins link xcode .
mise ls-remote xcode
mise install xcode@26.3 && mise exec xcode@26.3 -- xcodebuild -version
```

## License

MIT
