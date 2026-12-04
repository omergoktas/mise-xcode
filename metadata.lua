-- mise-xcode, https://github.com/omergoktas/mise-xcode
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- A mise tool plugin that selects an Xcode already installed on this Mac by
-- its version and sets DEVELOPER_DIR to it. It downloads nothing: Xcode comes
-- from Apple, and the plugin only finds it.
PLUGIN = {
    name = "xcode",
    version = "1.0.0",
    description = "Select an installed Xcode by its version and set DEVELOPER_DIR to it",
    homepage = "https://github.com/omergoktas/mise-xcode",
    license = "MIT",
    legacyFilenames = { ".xcode-version" },
    -- PreInstall returns no URL: the install only records which Xcode the
    -- version selects, so `mise install --locked` needs no URL either.
    downloads = false,
}
