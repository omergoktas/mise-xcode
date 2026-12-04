-- mise-xcode, https://github.com/omergoktas/mise-xcode
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Sets DEVELOPER_DIR to the Developer folder of the installed Xcode that the
-- directive's version selects, such as _.xcode = { version = "26.3" }.
function PLUGIN:MiseEnv(ctx)
    return require("xcode").environment(ctx.options or {})
end
