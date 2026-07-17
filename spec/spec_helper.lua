-- Shared setup for the busted test suite.
--
-- loader.lua targets a Roblox/Luau runtime, so its pure helpers rely on a
-- couple of globals that plain Lua does not provide. We polyfill the ones the
-- unit-tested functions actually use (`table.create`) so the real production
-- code can be exercised without duplicating it. `bit32` and `table.unpack`
-- already exist in Lua 5.3, which is what the suite runs on.

if type(table.create) ~= "function" then
    function table.create(count, value)
        local t = {}
        if value ~= nil then
            for i = 1, count do
                t[i] = value
            end
        end
        return t
    end
end

local M = {}

-- Loads the pure `Utils` table exported by loader.lua. Because no `game`
-- global exists under the test runner, loader.lua returns early with just the
-- side-effect-free helpers.
function M.loadUtils()
    package.loaded["loader"] = nil
    local utils = require("loader")
    assert(type(utils) == "table", "loader.lua did not return the Utils table")
    return utils
end

return M
