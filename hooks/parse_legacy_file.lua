-- mise-xcode, https://github.com/omergoktas/mise-xcode
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Reads .xcode-version: its first line that is not empty, such as 26.3 or
-- 17C529.
function PLUGIN:ParseLegacyFile(ctx)
    local file = require("file")
    for line in file.read(ctx.filepath):gmatch("[^\r\n]+") do
        local request = line:match("^%s*(.-)%s*$")
        if request ~= "" then
            return { version = request }
        end
    end
    return {}
end
