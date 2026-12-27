-- hyprdynamicmonitors can only write hyprlang, so read its monitors.conf here

local M = {}

local INT_KEYS   = { transform = true, vrr = true, bitdepth = true }
local FLOAT_KEYS = { sdrbrightness = true, sdrsaturation = true }
local STR_KEYS   = { mirror = true, cm = true, icc = true }

local function strip_comment(line)
    local out, i = {}, 1
    while i <= #line do
        local c = line:sub(i, i)
        if c == "\\" and line:sub(i + 1, i + 1) == "#" then
            out[#out + 1] = "#"
            i = i + 2
        elseif c == "#" then
            break
        else
            out[#out + 1] = c
            i = i + 1
        end
    end
    return table.concat(out)
end

local function split_fields(s)
    local fields = {}
    for field in (s .. ","):gmatch("([^,]*),") do
        fields[#fields + 1] = field:match("^%s*(.-)%s*$")
    end
    return fields
end

local function parse_spec(value)
    local f = split_fields(value)
    if #f == 0 or f[1] == "" then return nil end

    local spec = { output = f[1] }

    local second = (f[2] or ""):lower()
    if second == "disable" or second == "disabled" then
        spec.disabled = true
        return spec
    end

    if f[2] and f[2] ~= "" then spec.mode = f[2] end
    if f[3] and f[3] ~= "" then spec.position = f[3] end
    if f[4] and f[4] ~= "" then
        spec.scale = tonumber(f[4]) or f[4]
    end

    local i = 5
    while i < #f do
        local key, raw = (f[i] or ""):lower(), f[i + 1]
        if INT_KEYS[key] then
            spec[key] = math.tointeger and math.tointeger(tonumber(raw) or 0) or tonumber(raw)
        elseif FLOAT_KEYS[key] then
            spec[key] = tonumber(raw)
        elseif STR_KEYS[key] then
            spec[key] = raw
        end
        i = i + 2
    end

    return spec
end

function M.apply(path)
    local applied, skipped = 0, 0

    local fh = io.open(path, "r")
    if not fh then return 0, 0 end

    for line in fh:lines() do
        local body = strip_comment(line):match("^%s*(.-)%s*$")
        local value = body:match("^monitor%s*=%s*(.+)$")
        if value then
            local ok, spec = pcall(parse_spec, value)
            if ok and spec and pcall(hl.monitor, spec) then
                applied = applied + 1
            else
                skipped = skipped + 1
            end
        end
    end
    fh:close()

    if skipped > 0 then
        print(("monitors.lua: %d line(s) in %s could not be applied"):format(skipped, path))
    end

    return applied, skipped
end

return M
