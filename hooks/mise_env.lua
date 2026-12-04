-- mise-xcode, https://github.com/omergoktas/mise-xcode
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Sets DEVELOPER_DIR to the Developer folder of the installed Xcode that the
-- directive's version selects, such as _.xcode = { version = "26.3" }, or
-- else the project's .xcode-version.
function PLUGIN:MiseEnv(ctx)
    return require("xcode").environment(ctx.options or {}, ctx.config_root)
end
