-- frontend/main.lua
--
-- Adapter entry point: opens the DAP channel to the editor (TCP when a port
-- is passed on the command line, stdio otherwise), hands it to the proxy,
-- and pumps messages until the process exits. A top-level xpcall keeps a
-- crash from vanishing silently -- it lands in the client log under the
-- XDG state home (`$XDG_STATE_HOME/moonwalk/client.log`, falling back to
-- `~/.local/state/moonwalk/client.log`), never in the install tree.

local port = ...
local sys = require('bee.sys')
local socket = require('common.socket')
local proxy = require('frontend.proxy')
local vscode
WORKDIR = sys.exe_path():parent_path():parent_path()

local function run()
    if port then
        vscode = socket('listen:127.0.0.1:' .. port)
    else
        vscode = require('frontend.stdio')
        --vscode.debug(true)
    end
    proxy.init(vscode)

    while true do
        proxy.update()
        -- The stdio transport reports EOF when the DAP client goes away
        -- without sending `disconnect`. Without this the adapter spins
        -- forever on a dead client, holding the debuggee (if any).
        if vscode.eof and vscode.eof() then
            proxy.shutdown()
            break
        end
    end
end

local log = require('common.log')
log.root = (WORKDIR / 'script'):string()

---Resolve the client log path under the XDG state home: `$XDG_STATE_HOME`
---when it is set and absolute, else `~/.local/state`. The state directory
---is created when missing so the install/work tree stays read-only-clean.
---@return string path Client log file path.
local function client_log_path()
    local state_home = os.getenv('XDG_STATE_HOME')
    if not state_home or state_home == '' or state_home:sub(1, 1) ~= '/' then
        local home = os.getenv('HOME')
        if not home or home == '' then
            return (WORKDIR / 'client.log'):string()
        end
        state_home = home .. '/.local/state'
    end
    local dir = state_home .. '/moonwalk'
    local fs = require('bee.filesystem')
    fs.create_directories(fs.path(dir))
    return dir .. '/client.log'
end

log.file = client_log_path()

local ok, errmsg = xpcall(run, debug.traceback)
if not ok then
    log.error(errmsg)
end
