-- mise-xcode, https://github.com/omergoktas/mise-xcode
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Lists the Xcodes installed on this Mac, newest first: a release by its
-- version, a beta by its build, which is how a request names one. Elsewhere
-- the list is empty, since Xcode exists only on macOS.
function PLUGIN:Available(ctx)
    if RUNTIME.osType ~= "darwin" then
        return {}
    end
    local xcode = require("xcode")
    local found = xcode.find({})
    table.sort(found, function(a, b)
        return xcode.compare(a.version, b.version) > 0
    end)
    local result, seen = {}, {}
    for _, x in ipairs(found) do
        local version = x.beta and x.build or x.version
        if not seen[version] then
            seen[version] = true
            table.insert(result, { version = version })
        end
    end
    return result
end
