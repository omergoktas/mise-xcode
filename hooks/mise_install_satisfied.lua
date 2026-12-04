-- mise-xcode, https://github.com/omergoktas/mise-xcode
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Reports an install whose Xcode was moved, deleted or updated, so that mise
-- runs PostInstall again, which selects anew.
function PLUGIN:MiseInstallSatisfied(ctx)
    return require("xcode").satisfied(ctx.path)
end
