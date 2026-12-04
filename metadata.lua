-- mise-xcode, https://github.com/omergoktas/mise-xcode
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- A mise environment plugin that selects an Xcode already installed on this
-- Mac by its version and sets DEVELOPER_DIR to it. It installs nothing:
-- Xcode comes from Apple, and the plugin only finds it.
PLUGIN = {
    name = "xcode",
    version = "2.0.0",
    description = "Select an installed Xcode by its version and set DEVELOPER_DIR to it",
    homepage = "https://github.com/omergoktas/mise-xcode",
    license = "MIT",
}
