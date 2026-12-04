-- mise-xcode, https://github.com/omergoktas/mise-xcode
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Sets DEVELOPER_DIR to the recorded Xcode's Developer folder. mise adds the
-- install folder's bin, which holds xcode-developer-dir, to PATH itself.
function PLUGIN:EnvKeys(ctx)
    return { { key = "DEVELOPER_DIR", value = require("xcode").developer_dir(ctx.path) } }
end
