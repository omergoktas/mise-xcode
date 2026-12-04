-- mise-xcode, https://github.com/omergoktas/mise-xcode
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Finding the installed Xcodes, choosing the one a version asks for, and
-- recording the choice in the tool's install folder, which the hooks share.

local cmd = require("cmd")
local file = require("file")
local json = require("json")
local log = require("log")

local M = {}

-- The file in the install folder that records the chosen Xcode.
local RECORD = "xcode.json"

-- Quotes a value for sh, so a path with spaces or quotes reaches a command
-- as one argument.
function M.quote(value)
    return "'" .. (value:gsub("'", "'\\''")) .. "'"
end

-- The numbers of a version, such as { 26, 3 } for "26.3".
local function numbers(version)
    local result = {}
    for number in version:gmatch("%d+") do
        table.insert(result, tonumber(number))
    end
    return result
end

-- Compares two versions by their numbers, a missing number counting as 0, so
-- "26.3" equals "26.3.0". Returns -1, 0 or 1.
function M.compare(a, b)
    local x, y = numbers(a), numbers(b)
    for i = 1, math.max(#x, #y) do
        local p, q = x[i] or 0, y[i] or 0
        if p ~= q then
            return p < q and -1 or 1
        end
    end
    return 0
end

-- Whether the numbers of a request begin the numbers of a version, so that
-- "26" covers "26.3" and "26.3.1", and "26.3" covers "26.3.1".
local function covers(request, version)
    local x, y = numbers(request), numbers(version)
    if #x == 0 or #x > #y then
        return false
    end
    for i = 1, #x do
        if x[i] ~= y[i] then
            return false
        end
    end
    return true
end

-- Whether a request names a build, such as 17C529 or the beta 17E5170d,
-- rather than a version.
function M.is_build(request)
    return request:match("^%d+%u%d+%l?$") ~= nil
end

-- A string value of an XML property list, read with a pattern; the keys
-- asked for hold no pattern characters.
local function plist_string(text, key)
    return text:match("<key>" .. key .. "</key>%s*<string>([^<]*)</string>")
end

-- Reads one key of a property list of any format with Apple's plutil.
local function plutil(plist, key)
    local ok, out = pcall(cmd.exec, "/usr/bin/plutil -extract " .. key .. " raw -o - " .. M.quote(plist))
    if ok then
        return (out:gsub("%s+$", ""))
    end
    return nil
end

-- Describes the Xcode at an .app path, or returns nil when the path holds no
-- Xcode: its version and build from Contents/version.plist, and its Developer
-- folder. Xcode writes version.plist as XML, which is read here without
-- starting a program; a binary one goes through plutil.
function M.read(app)
    local plist = file.join_path(app, "Contents", "version.plist")
    local developer = file.join_path(app, "Contents", "Developer")
    if not file.exists(plist) or not file.exists(file.join_path(developer, "usr", "bin", "xcodebuild")) then
        return nil
    end
    local version, build, project
    local ok, text = pcall(file.read, plist)
    if ok and text:sub(1, 5) == "<?xml" then
        version = plist_string(text, "CFBundleShortVersionString")
        build = plist_string(text, "ProductBuildVersion")
        project = plist_string(text, "ProjectName")
    else
        version = plutil(plist, "CFBundleShortVersionString")
        build = plutil(plist, "ProductBuildVersion")
        project = plutil(plist, "ProjectName")
    end
    if project ~= "IDEApplication" or not version or not build then
        return nil
    end
    return {
        app = app,
        developer = developer,
        version = version,
        build = build,
        -- Apple ends the build of every beta and release candidate with a
        -- lowercase letter, such as 17E5170d, and never a release's
        beta = build:match("%l$") ~= nil,
    }
end

-- The folders to look in: the search_paths option, a list or one folder, or
-- else /Applications and ~/Applications.
local function search_paths(options)
    local value = options and options.search_paths
    if type(value) == "string" and value ~= "" then
        return { value }
    elseif type(value) == "table" and #value > 0 then
        return value
    end
    local paths = { "/Applications" }
    local home = os.getenv("HOME")
    if home and home ~= "" then
        table.insert(paths, file.join_path(home, "Applications"))
    end
    return paths
end

-- The .app that xcode-select chose, or nil. xcode-select prints
-- DEVELOPER_DIR when it is set, so it runs with an empty one, which Apple's
-- tools read as none.
local function selected_app()
    local ok, out = pcall(cmd.exec, "/usr/bin/xcode-select -p", { env = { DEVELOPER_DIR = "" } })
    if ok then
        return out:gsub("%s+$", ""):match("^(.+%.app)/Contents/Developer$")
    end
    return nil
end

-- Every Xcode found, the one xcode-select chose first, then each search
-- folder's Xcode*.app in name order. Spotlight is never asked, since it may
-- be off and lags behind a new install.
function M.find(options)
    local found, seen = {}, {}
    local function add(app)
        if app and not seen[app] then
            seen[app] = true
            local xcode = M.read(app)
            if xcode then
                table.insert(found, xcode)
            end
        end
    end
    add(selected_app())
    for _, folder in ipairs(search_paths(options)) do
        if file.exists(folder) then
            for _, app in ipairs(file.glob(file.join_path(folder, "Xcode*.app"))) do
                add(app)
            end
        end
    end
    return found
end

-- The Xcode a request selects, and every Xcode found. A build, such as
-- 17C529, selects that build alone, a beta's too. A version selects a
-- release: one of that very version first, such as 26.3 for "26.3", or else
-- the newest that the request covers, such as 26.3.1 for "26.3" or 26.4 for
-- "26". Betas count only with the option beta = true. Between two Xcodes of
-- the same version, the one found first wins.
function M.select(request, options)
    local found = M.find(options)
    local allow_beta = options and options.beta == "true"
    if M.is_build(request) then
        for _, xcode in ipairs(found) do
            if xcode.build == request then
                return xcode, found
            end
        end
        return nil, found
    end
    local exact, newest
    for _, xcode in ipairs(found) do
        if not xcode.beta or allow_beta then
            if M.compare(xcode.version, request) == 0 then
                exact = exact or xcode
            elseif covers(request, xcode.version) then
                if not newest or M.compare(xcode.version, newest.version) > 0 then
                    newest = xcode
                end
            end
        end
    end
    return exact or newest, found
end

-- A line for each Xcode found, for a message.
local function listing(found)
    if #found == 0 then
        return "  none"
    end
    local lines = {}
    for _, xcode in ipairs(found) do
        table.insert(lines, "  " .. xcode.version .. " (" .. xcode.build .. ") at " .. xcode.app)
    end
    return table.concat(lines, "\n")
end

-- Writes text into a file, replacing it.
local function write(path, text)
    local handle, err = io.open(path, "w")
    if not handle then
        error("cannot write " .. path .. ": " .. tostring(err))
    end
    handle:write(text)
    handle:close()
end

-- Selects the Xcode for a version and records it in the install folder: the
-- record, which EnvKeys reads, and bin/xcode-developer-dir, a small program
-- that prints the Developer folder and gives a lazy tool a name to wait on.
-- Stops with the list of the Xcodes found when none matches.
function M.install(root, version, options)
    if RUNTIME.osType ~= "darwin" then
        error("Xcode runs only on macOS; limit the tool to it with os = [\"macos\"] in mise.toml", 0)
    end
    local xcode, found = M.select(version, options)
    if not xcode then
        error(
            "no Xcode "
                .. version
                .. " is installed. Install it from https://developer.apple.com/download/all/, "
                .. "or name the folder that holds it with the search_paths option. Found:\n"
                .. listing(found),
            0
        )
    end
    write(
        file.join_path(root, RECORD),
        json.encode({ app = xcode.app, developer = xcode.developer, version = xcode.version, build = xcode.build })
    )
    local bin = file.join_path(root, "bin")
    file.mkdir(bin)
    local program = file.join_path(bin, "xcode-developer-dir")
    write(program, "#!/bin/sh\nprintf '%s\\n' " .. M.quote(xcode.developer) .. "\n")
    cmd.exec("chmod 755 " .. M.quote(program))
    log.info("selected Xcode " .. xcode.version .. " (" .. xcode.build .. ") at " .. xcode.app)
    -- Apple's tools stop until the license is accepted and the first launch
    -- has run, and both need the user's password, so the plugin only tells.
    local xcodebuild = M.quote(file.join_path(xcode.developer, "usr", "bin", "xcodebuild"))
    local environment = { env = { DEVELOPER_DIR = xcode.developer } }
    if not pcall(cmd.exec, xcodebuild .. " -license check", environment) then
        log.warn("Xcode's license is not accepted yet; accept it with: sudo " .. xcodebuild .. " -license accept")
    end
    if not pcall(cmd.exec, xcodebuild .. " -checkFirstLaunchStatus", environment) then
        log.warn("Xcode's first launch has not run yet; run it with: sudo " .. xcodebuild .. " -runFirstLaunch")
    end
end

-- The record of an install, or nil for a version linked with `mise link`.
function M.record(root)
    local path = file.join_path(root, RECORD)
    if file.exists(path) then
        return json.decode(file.read(path))
    end
    return nil
end

-- The real path of a folder, with every link resolved, or nil.
local function real_path(folder)
    local ok, out = pcall(cmd.exec, "cd " .. M.quote(folder) .. " && /bin/pwd -P")
    if ok then
        return (out:gsub("%s+$", ""))
    end
    return nil
end

-- The Developer folder an installed version sets DEVELOPER_DIR to. A
-- version linked with `mise link xcode@<version> <folder>` may name the
-- .app or its Developer folder; its real path is taken, since through mise's
-- link xcrun would name paths inside mise's folder. When the folder holds
-- neither, the result is a path that does not exist, so Apple's tools stop
-- with an error rather than use another Xcode.
function M.developer_dir(root)
    local record = M.record(root)
    if record then
        return record.developer
    end
    local developer = file.join_path(root, "Contents", "Developer")
    if not file.exists(developer) then
        developer = file.exists(file.join_path(root, "usr", "bin", "xcodebuild")) and root or nil
    end
    return developer and real_path(developer) or file.join_path(root, "no-xcode-here")
end

-- Whether the recorded Xcode is still where it was, with the same build.
-- A moved, deleted or updated Xcode is not, and mise then runs PostInstall
-- again, which selects anew.
function M.satisfied(root)
    local record = M.record(root)
    if not record then
        return { satisfied = true }
    end
    local xcode = M.read(record.app)
    if not xcode then
        return { satisfied = false, reason = "no Xcode is left at " .. record.app }
    elseif xcode.build ~= record.build then
        return { satisfied = false, reason = record.app .. " now holds build " .. xcode.build }
    end
    return { satisfied = true }
end

return M
