-- mise-xcode, https://github.com/omergoktas/mise-xcode
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Selects the installed Xcode the version asks for and records it in the
-- install folder; stops with the list of Xcodes found when none matches.
function PLUGIN:PostInstall(ctx)
    require("xcode").install(ctx.rootPath, ctx.runtimeVersion, ctx.options or {})
end
