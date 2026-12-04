-- mise-xcode, https://github.com/omergoktas/mise-xcode
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Downloads nothing: PostInstall finds the Xcode. mise also calls this hook
-- for other platforms while it locks, so it looks at nothing.
function PLUGIN:PreInstall(ctx)
    return { version = ctx.version }
end
