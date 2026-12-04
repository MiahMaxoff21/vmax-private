_G._417_gen = (_G._417_gen or 0) + 1
local _configGen = _G._417_gen
_G._417_conns = _G._417_conns or {}
local function VMaxTrack(conn)
    if conn ~= nil then
        local list = _G._417_conns
        if #list >= 256 then
            local kept = {}
            for _, c in ipairs(list) do
                if typeof(c) == "RBXScriptConnection" then
                    if c.Connected then kept[#kept + 1] = c end
                else
                    kept[#kept + 1] = c
                end
            end
            _G._417_conns = kept
            list = kept
        end
        list[#list + 1] = conn
    end
    return conn
end

local function VMaxStopIrisCycles(keepInternal)
    if type(getconnections) ~= "function" then
        return 0
    end
    local runService = game:GetService("RunService")
    local stopped = 0
    for _, signal in ipairs({ runService.Heartbeat, runService.RenderStepped, runService.Stepped }) do
        local ok, connections = pcall(getconnections, signal)
        if ok and type(connections) == "table" then
            for _, connection in ipairs(connections) do
                local callback = connection.Function
                if type(callback) == "function" then
                    local internal = nil
                    for i = 1, 32 do
                        local upOk, value = pcall(debug.getupvalue, callback, i)
                        if not upOk then break end
                        if type(value) == "table" and rawget(value, "_cycle") ~= nil
                            and rawget(value, "_widgets") ~= nil then
                            internal = value
                            break
                        end
                    end
                    if internal ~= nil and internal ~= keepInternal then
                        pcall(function() connection:Disconnect() end)
                        stopped += 1
                    end
                end
            end
        end
    end
    return stopped
end

if _G.primas then
    pcall(function()
        if _G._417_conns then
            for _, c in ipairs(_G._417_conns) do
                pcall(function() c:Disconnect() end)
            end
            _G._417_conns = {}
        end
    end)
    pcall(function()
        if type(getconnections) ~= "function" then return end
        local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
        if not remotes then return end
        for _, name in ipairs({ "ParrySuccessAll", "ParryAttempt", "ParrySuccess", "PlaySound", "PlayVisuals" }) do
            local remote = remotes:FindFirstChild(name)
            if remote and remote:IsA("RemoteEvent") then
                local ok, conns = pcall(getconnections, remote.OnClientEvent)
                if ok and type(conns) == "table" then
                    for _, conn in ipairs(conns) do
                        pcall(function()
                            if type(conn.Enable) == "function" then conn:Enable() end
                        end)
                    end
                end
            end
        end
    end)
    pcall(function()
        local cache = _G._417_noRenderCache
        if cache then
            for inst, props in pairs(cache) do
                pcall(function()
                    for prop, value in pairs(props) do
                        inst[prop] = value
                    end
                end)
            end
            _G._417_noRenderCache = nil
        end
    end)
    pcall(function()
        if _G._417_input_conn then _G._417_input_conn:Disconnect() end
    end)
    pcall(function()
        local spoof = _G._417_userSpoof
        if spoof and type(spoof.uninstall) == "function" then spoof.uninstall() end
    end)
    pcall(function()
        if RestoreDefaultAnimations then RestoreDefaultAnimations(0) end
    end)
    pcall(function()
        if _G._417_disableExplosion then _G._417_disableExplosion() end
    end)
    pcall(function()
        if _G._417_disableOthersAvatar then _G._417_disableOthersAvatar() end
    end)
    pcall(function()
        if _G._417_disableSwordChanger then _G._417_disableSwordChanger() end
    end)
    pcall(function()
        if _G._417_shutdown then _G._417_shutdown() end
    end)
    pcall(function()
        VMaxStopIrisCycles(nil)
    end)
    pcall(function()
        local tracks = _G._417_animTracks
        if tracks then
            for _, track in ipairs(tracks) do
                pcall(function()
                    if track.IsPlaying then track:Stop(0) end
                end)
            end
            _G._417_animTracks = {}
        end
    end)
    pcall(function()
        if _G._417_window then _G._417_window:Destroy() end
    end)
    pcall(function()
        local parents = {
            game:FindFirstChild("CoreGui"),
            game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui"),
        }
        local ok, hui = pcall(gethui)
        if ok and hui then parents[#parents + 1] = hui end
        for _, parent in ipairs(parents) do
            if parent then
                for _, child in ipairs(parent:GetChildren()) do
                    if child.Name == "Iris_Root" or child.Name == "VMax_Notifications" or child.Name == "Iris_Window"
                        or child.Name == "VMax_Error" or child.Name == "VMax_KeySystem"
                        or child.Name == "VMax_spam_btn" or child.Name == "VMax_ball_speed"
                        or child.Name == "VMax_peptide_hud" or child.Name == "VMax_mobile_toggle" then
                        child:Destroy()
                    end
                end
            end
        end
    end)
    pcall(function()
        for _, d in ipairs(workspace:GetDescendants()) do
            if d.Name == "VMax_AbilityESP" then
                d:Destroy()
            end
        end
    end)
    _G._417_window = nil
    _G._417_windowSetupInstance = nil
    _G._417_uiRoot = nil
    _G._417_irisInternal = nil
    _G._417_shutdown = nil
    _G._417_input_conn = nil
    _G.primas = nil
end
_G.primas = true

_G._417_cleanups = _G._417_cleanups or {}
local function RegisterCleanup(fn)
    if type(fn) == "function" then
        _G._417_cleanups[#_G._417_cleanups + 1] = fn
    end
end

local VMAX_STALE_UI_NAMES = {
    VMax_Notifications = true,
    VMax_spam_btn = true,
    VMax_ball_speed = true,
    VMax_peptide_hud = true,
}

local function VMaxUiParents()
    local list = {}
    local seen = {}
    local function add(parent)
        if parent and not seen[parent] then
            seen[parent] = true
            list[#list + 1] = parent
        end
    end
    add(game:FindFirstChild("CoreGui"))
    local player = game:GetService("Players").LocalPlayer
    if player then
        add(player:FindFirstChild("PlayerGui"))
    end
    local ok, hui = pcall(gethui)
    if ok then add(hui) end
    return list
end

local function VMaxSweepStaleUi(gen)
    local keepInternal = _G._417_irisInternal
    if keepInternal ~= nil then
        pcall(VMaxStopIrisCycles, keepInternal)
    end
    for _, parent in ipairs(VMaxUiParents()) do
        for _, child in ipairs(parent:GetChildren()) do
            if child.Name == "Iris_Root" then
                if child:GetAttribute("VMaxOwner") ~= gen then
                    pcall(function() child:Destroy() end)
                end
            elseif VMAX_STALE_UI_NAMES[child.Name] then
                if child:GetAttribute("VMaxGen") ~= gen then
                    pcall(function() child:Destroy() end)
                end
            end
        end
    end
end

local function VMaxWatchStrayUi(gen)
    local function watch(parent)
        VMaxTrack(parent.ChildAdded:Connect(function(child)
            if _G._417_gen ~= gen then return end
            if child.Name == "Iris_Root" then
                task.defer(function()
                    if _G._417_gen ~= gen then return end
                    if child.Parent and child:GetAttribute("VMaxOwner") ~= gen then
                        local keepInternal = _G._417_irisInternal
                        if keepInternal ~= nil then
                            pcall(VMaxStopIrisCycles, keepInternal)
                        end
                        pcall(function() child:Destroy() end)
                    end
                end)
            elseif VMAX_STALE_UI_NAMES[child.Name] then
                task.defer(function()
                    if _G._417_gen ~= gen then return end
                    if child.Parent and child:GetAttribute("VMaxGen") ~= gen then
                        pcall(function() child:Destroy() end)
                    end
                end)
            end
        end))
    end
    for _, parent in ipairs(VMaxUiParents()) do watch(parent) end
end

do
    local DeviceSpoof = {
        target = "Off",
        screen = "Off",
        module = nil,
        checker = nil,
        checkerOriginal = nil,
        updateFn = nil,
        updateIndex = nil,
        updateOriginal = nil,
        realCache = nil,
        scanAfter = 0,
        refreshQueued = false,
    }

    local previous = _G._417_deviceSpoof
    if type(previous) == "table" then
        if type(previous.uninstall) == "function" then
            pcall(previous.uninstall)
        elseif previous.installed then
            pcall(function()
                local meta = getrawmetatable(game)
                if meta and meta.__index == previous.hookIndex then
                    setreadonly(meta, false)
                    meta.__index = previous.originalIndex
                    if meta.__namecall == previous.hookNamecall then
                        meta.__namecall = previous.originalNamecall
                    end
                    setreadonly(meta, true)
                end
            end)
            previous.installed = false
        end
    end
    _G._417_deviceSpoof = DeviceSpoof

    local playerService = game:GetService("Players")
    local replicatedStorage = game:GetService("ReplicatedStorage")
    local userInputService = game:GetService("UserInputService")
    local teleportService = game:GetService("TeleportService")

    local DEVICE_FILE = "VMax_Device_" .. tostring(game.GameId) .. ".txt"
    local DEVICE_LABELS = { PC = "PC", Phone = "Mobile", Tablet = "Tablet", Console = "Console" }
    local DEVICE_VALUES = { Off = true, PC = true, Phone = true, Tablet = true, Console = true }
    local REPORT_SOURCES = { "PlayerProfileController", "AnalyticsController" }

    local HOOK_SOURCE = ([[
task.spawn(function()
    local file = %q
    if not (isfile and readfile and isfile(file)) then return end
    local want = readfile(file)
    want = type(want) == "string" and want:match("^%%s*(.-)%%s*$") or nil
    if not want or want == "" or want == "Off" then return end
    local modules = game:GetService("ReplicatedStorage"):WaitForChild("ClientGameModules", 60)
    modules = modules and modules:WaitForChild("DeviceListener", 60)
    if not modules then return end
    local listener = require(modules)
    local observe = rawget(listener, "Observe")
    if type(observe) ~= "function" then return end
    local calls = 0
    rawset(listener, "Observe", function(self, callback, ...)
        local source = debug.info(2, "s")
        source = type(source) == "string" and source or ""
        if source:find("PlayerProfileController", 1, true) or source:find("AnalyticsController", 1, true) then
            local was = rawget(self, "Device")
            rawset(self, "Device", want)
            local a, b = observe(self, callback, ...)
            rawset(self, "Device", was)
            calls = calls + 1
            if calls >= 2 then rawset(listener, "Observe", observe) end
            return a, b
        end
        return observe(self, callback, ...)
    end)
end)
]]):format(DEVICE_FILE)

    local function sourceOf(fn)
        if type(fn) ~= "function" then return "" end
        local ok, source = pcall(debug.info, fn, "s")
        if ok and type(source) == "string" then return source end
        return ""
    end

    local function normalizeDevice(value)
        value = tostring(value or "Off")
        if not DEVICE_VALUES[value] then return "Off" end
        return value
    end

    local function isUpdater(fn)
        if type(fn) ~= "function" then return false end
        local ok, lclosure = pcall(islclosure, fn)
        if not ok or not lclosure then return false end
        if not string.find(sourceOf(fn), "DeviceListener", 1, true) then return false end
        local ok2, ups = pcall(getupvalues, fn)
        if not ok2 or type(ups) ~= "table" then return false end
        local count, hasModule, hasFunction = 0, false, false
        for _, value in pairs(ups) do
            count = count + 1
            if value == DeviceSpoof.module then
                hasModule = true
            elseif type(value) == "function" then
                hasFunction = true
            end
        end
        return count == 2 and hasModule and hasFunction
    end

    local function findApi()
        if DeviceSpoof.updateFn then return true end
        local now = os.clock()
        if now < DeviceSpoof.scanAfter then return false end
        DeviceSpoof.scanAfter = now + 1
        if not DeviceSpoof.module then
            local folder = replicatedStorage:FindFirstChild("ClientGameModules")
            local moduleScript = folder and folder:FindFirstChild("DeviceListener")
            if not moduleScript then return false end
            local ok, module = pcall(require, moduleScript)
            if not ok or type(module) ~= "table" or rawget(module, "OnChange") == nil then return false end
            DeviceSpoof.module = module

            local localPlayer = playerService.LocalPlayer
            local playerScripts = localPlayer and localPlayer:FindFirstChild("PlayerScripts")
            local client = playerScripts and playerScripts:FindFirstChild("Client")
            local checkerScript = client and client:FindFirstChild("DeviceChecker")
            if checkerScript then
                local ok2, checker = pcall(require, checkerScript)
                if ok2 and type(checker) == "table" and type(rawget(checker, "GetDeviceType")) == "function" then
                    DeviceSpoof.checker = checker
                    DeviceSpoof.checkerOriginal = rawget(checker, "GetDeviceType")
                end
            end
        end

        if DeviceSpoof.updateFn then return true end
        if type(getconnections) ~= "function" then return false end

        local signals = { userInputService.LastInputTypeChanged }
        local camera = workspace.CurrentCamera
        if camera then
            signals[#signals + 1] = camera:GetPropertyChangedSignal("ViewportSize")
        end

        for _, signal in ipairs(signals) do
            local ok, connections = pcall(getconnections, signal)
            if ok and type(connections) == "table" then
                for _, connection in ipairs(connections) do
                    local fn = connection.Function
                    local foreign = false
                    pcall(function()
                        foreign = connection.ForeignState == true
                    end)
                    if fn and not foreign and isUpdater(fn) then
                        DeviceSpoof.updateFn = fn
                        break
                    end
                end
            end
            if DeviceSpoof.updateFn then break end
        end

        if not DeviceSpoof.updateFn then return false end

        local ok2, ups = pcall(getupvalues, DeviceSpoof.updateFn)
        if not ok2 or type(ups) ~= "table" then
            DeviceSpoof.updateFn = nil
            return false
        end
        for index, value in pairs(ups) do
            if type(value) == "function" then
                DeviceSpoof.updateIndex = index
                DeviceSpoof.updateOriginal = value
                break
            end
        end
        if not DeviceSpoof.updateIndex then
            DeviceSpoof.updateFn = nil
            return false
        end
        return true
    end

    local function reportHandlers()
        local list = {}
        local signal = rawget(DeviceSpoof.module, "OnChange")
        local node = type(signal) == "table" and rawget(signal, "_handlerListHead") or nil
        while node do
            local fn = rawget(node, "_fn")
            local source = sourceOf(fn)
            local report = false
            for _, name in ipairs(REPORT_SOURCES) do
                if string.find(source, name, 1, true) then
                    report = true
                    break
                end
            end
            list[#list + 1] = { node = node, fn = fn, report = report }
            node = rawget(node, "_next")
        end
        return list
    end

    local function applyScreen(screen)
        screen = normalizeDevice(screen)
        if not findApi() then return false end

        local spoofed = screen ~= "Off"
        local handlers = reportHandlers()

        for _, entry in ipairs(handlers) do
            rawset(entry.node, "_fn", entry.report and function() end or entry.fn)
        end

        rawset(DeviceSpoof.module, "Device", "\0")
        if spoofed then
            local value = DEVICE_LABELS[screen]
            setupvalue(DeviceSpoof.updateFn, DeviceSpoof.updateIndex, function()
                return value
            end)
        else
            setupvalue(DeviceSpoof.updateFn, DeviceSpoof.updateIndex, DeviceSpoof.updateOriginal)
        end
        pcall(DeviceSpoof.updateFn)

        for _, entry in ipairs(handlers) do
            rawset(entry.node, "_fn", entry.fn)
        end

        if DeviceSpoof.checker then
            pcall(function()
                if spoofed then
                    local wanted = DEVICE_LABELS[screen]
                    DeviceSpoof.checker.GetDeviceType = function()
                        return wanted
                    end
                else
                    DeviceSpoof.checker.GetDeviceType = DeviceSpoof.checkerOriginal
                end
            end)
        end

        DeviceSpoof.screen = screen
        DeviceSpoof.realCache = nil
        return true
    end

    local function refreshReal()
        if DeviceSpoof.realCache or DeviceSpoof.refreshQueued then return end
        DeviceSpoof.refreshQueued = true
        task.spawn(function()
            task.wait(0.2)
            DeviceSpoof.refreshQueued = false
            if DeviceSpoof.realCache then return end
            if findApi() then
                local ok, value = pcall(DeviceSpoof.updateOriginal)
                if ok and value ~= nil then
                    DeviceSpoof.realCache = tostring(value)
                end
            end
        end)
    end

    SetDeviceScreen = function(screen)
        screen = normalizeDevice(screen)
        task.spawn(function()
            applyScreen(screen)
        end)
        return true
    end

    GetRealDevice = function()
        if DeviceSpoof.realCache then return DeviceSpoof.realCache end
        refreshReal()
        return "?"
    end

    EnableDeviceSpoofer = function(target)
        target = normalizeDevice(target)
        DeviceSpoof.target = target
        if type(writefile) ~= "function" then return false end
        local queue = nil
        if type(queueonteleport) == "function" then
            queue = queueonteleport
        elseif type(queue_on_teleport) == "function" then
            queue = queue_on_teleport
        end
        if not queue then return false end
        task.spawn(function()
            pcall(writefile, DEVICE_FILE, target)
            pcall(queue, HOOK_SOURCE)
        end)
        return true
    end

    DisableDeviceSpoofer = function()
        return EnableDeviceSpoofer("Off")
    end

    RejoinDeviceSpoofer = function()
        task.spawn(function()
            pcall(function()
                teleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, playerService.LocalPlayer)
            end)
        end)
        return true
    end

    task.spawn(function()
        for _ = 1, 40 do
            if findApi() then
                local ok, value = pcall(DeviceSpoof.updateOriginal)
                if ok and value ~= nil then
                    DeviceSpoof.realCache = tostring(value)
                end
                return
            end
            task.wait(0.5)
        end
    end)

    DeviceSpoof.setScreen = SetDeviceScreen
    DeviceSpoof.getReal = GetRealDevice
    DeviceSpoof.arm = EnableDeviceSpoofer
    DeviceSpoof.rejoin = RejoinDeviceSpoofer

    DeviceSpoof.uninstall = function()
        if DeviceSpoof.checker and DeviceSpoof.checkerOriginal then
            pcall(function()
                DeviceSpoof.checker.GetDeviceType = DeviceSpoof.checkerOriginal
            end)
        end
        if DeviceSpoof.updateFn and DeviceSpoof.updateIndex and DeviceSpoof.updateOriginal then
            pcall(setupvalue, DeviceSpoof.updateFn, DeviceSpoof.updateIndex, DeviceSpoof.updateOriginal)
            pcall(DeviceSpoof.updateFn)
        end
        DeviceSpoof.screen = "Off"
    end
end

repeat task.wait() until game:IsLoaded()

cloneref = cloneref or function(x) return x end

local BallsFolder, AliveFolder, RuntimeFolder, ReplicatedStorage, UserInputService, RunService, Players, Debris, Stats, TweenService, Lighting, InsertService, LocalPlayer, PeptideRunning, config, SaveConfig, CfgPos, VANTA_BG, VANTA_CARD, PURE_WHITE, RED_GLOW, RED_SOFT, MUTED_WHITE, ApplyVantaShimmer, StepVisualAnimations, cachedTrainingBalls, isInLobby, is_player_alive_and_in_alive, hasBallAnywhere, VMaxDiag, irisOk, Iris, Notify, VMaxApplyIrisBackground, VMaxIsTouch
do
BallsFolder = workspace:WaitForChild("Balls")
AliveFolder = workspace:WaitForChild("Alive")
RuntimeFolder = workspace:WaitForChild("Runtime")
ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
UserInputService = cloneref(game:GetService("UserInputService"))
RunService = cloneref(game:GetService("RunService"))
Players = cloneref(game:GetService("Players"))
Debris = cloneref(game:GetService("Debris"))
Stats = cloneref(game:GetService("Stats"))
TweenService = cloneref(game:GetService("TweenService"))
local HttpService = cloneref(game:GetService("HttpService"))
Lighting = cloneref(game:GetService("Lighting"))
InsertService = cloneref(game:GetService("InsertService"))
LocalPlayer = Players.LocalPlayer

PeptideRunning = false

-- peptide animation spam payload (scoped so its locals do not use up the chunk's registers)
do
    local peptideRand, peptideUis = Random.new(), game:GetService("UserInputService")
    local peptideGen = _G._417_gen
    local peptideMsg = "M"
    local f, k, v = "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}\u{200D}\u{1F466}", "\u{1F468}\u{200D}\u{2764}\u{FE0F}\u{200D}\u{1F48B}\u{200D}\u{1F468}", "\u{2764}\u{FE0F}"
    local budget, filler = 255 - (14 + #peptideMsg + 6), ""
    for _, s in ipairs({f..k, f, k, v}) do while #filler + #s <= budget do filler ..= s end end
    if #filler < budget then filler ..= string.rep("X", budget - #filler) end

    local peptideAnim
    local function updatePeptideAnim() 
        peptideAnim = (LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):WaitForChild("Humanoid"):WaitForChild("Animator") 
    end
    updatePeptideAnim() 
    VMaxTrack(LocalPlayer.CharacterAdded:Connect(updatePeptideAnim))

    for i = 1, 2 do 
        task.spawn(function()
            while _G._417_gen == peptideGen do
                if PeptideRunning and peptideAnim then 
                    pcall(replicatesignal, peptideAnim.OnCombinedUpdate, "http=507770677"..peptideMsg..string.format("%06x", peptideRand:NextInteger(0, 0xFFFFFF))..filler, true, 0, 0.0001, 0, 0, Enum.AnimationPriority.Core, true, 255) 
                end
                task.wait(0.001)
            end
        end) 
    end
end

config = {
    accuracy = 71,
    random_accuracy_35_75 = true,
    random_accuracy_min = 35,
    random_accuracy_max = 75,
    curve_method = "camera",
    clash_dot = false,
    aim_targeting = "mouse",
    auto_parry = false,
    auto_parry_keybind = "T",
    manual_spam = false,
    animfix = true,
    spam_keybind = "E",
    spam_cps = 480,
    spam_ver = "true spam",
    show_spam = false,
    show_lagger = false,
    show_ap = false,
    show_ball_speed = true,
    sword_changer = false,
    sword_name = "",
    explosion_changer = false,
    explosion_name = "",
    avatar_spoofer = false,
    avatar_id = "",
    others_avatar_spoofer = false,
    others_avatar_id = "",
    username_spoofer = false,
    username_spoof = "",
    others_username_spoofer = false,
    others_username_spoof = "",
    hat_spoofer = false,
    hat_accessory_id = "",
    winstreak_spoofer = false,
    spoof_winstreak = "",
    device_spoofer = false,
    device_spoof = "Off",
    device_screen = "Off",
    ability_esp = false,
    cooldown_protection = false,
    peptide_spam = false,
    peptide_keybind = "G",
    thunder_nocd = false,
    immortality = false,
    immortal_mode = "triangle",
    optim = {
        headless = false,
        korblox = false,
        noRender = true,
        fpsBoost = true,
        antiLag = true,
    },
}

-- serialises UDim2/Vector2 layout state to plain JSON tables
CfgPos = {}
function CfgPos.encUDim2(pos)
    if typeof(pos) ~= "UDim2" then return nil end
    return { xs = pos.X.Scale, xo = pos.X.Offset, ys = pos.Y.Scale, yo = pos.Y.Offset }
end
function CfgPos.decUDim2(t, default)
    if type(t) ~= "table" then return default end
    local xs, xo = tonumber(t.xs), tonumber(t.xo)
    local ys, yo = tonumber(t.ys), tonumber(t.yo)
    if not (xs and xo and ys and yo) then return default end
    return UDim2.new(xs, xo, ys, yo)
end
function CfgPos.encVec2(v)
    if typeof(v) ~= "Vector2" then return nil end
    return { x = v.X, y = v.Y }
end
function CfgPos.decVec2(t, default)
    if type(t) ~= "table" then return default end
    local x, y = tonumber(t.x), tonumber(t.y)
    if not (x and y) then return default end
    return Vector2.new(x, y)
end
function CfgPos.cleanUDim2(t)
    return CfgPos.encUDim2(CfgPos.decUDim2(t))
end
function CfgPos.cleanVec2(t)
    return CfgPos.encVec2(CfgPos.decVec2(t))
end
function CfgPos.saver(key)
    return function(pos)
        local encoded = CfgPos.encUDim2(pos)
        if encoded then
            config[key] = encoded
            SaveConfig(false)
        end
    end
end

local CONFIG_FILE = "vmax_config.json"
local _loadingConfig = true
local _saveQueued = false

SaveConfig = function(immediate)
    if _loadingConfig then return end
    if _G._417_gen ~= _configGen then return end
    if not immediate then
        if _saveQueued then return end
        _saveQueued = true
        task.delay(0.45, function()
            if _G._417_gen ~= _configGen then return end
            _saveQueued = false
            SaveConfig(true)
        end)
        return
    end
    task.defer(function()
        if _G._417_gen ~= _configGen then return end
        pcall(function()
            local data = {
                auto_parry = config.auto_parry,
                auto_parry_keybind = config.auto_parry_keybind,
                manual_spam = config.manual_spam,
                accuracy = config.accuracy,
                random_accuracy_35_75 = config.random_accuracy_35_75,
                random_accuracy_min = config.random_accuracy_min,
                random_accuracy_max = config.random_accuracy_max,
                curve_method = config.curve_method,
                clash_dot = config.clash_dot,
                aim_targeting = config.aim_targeting,
                animfix = config.animfix,
                show_spam = config.show_spam,
                show_lagger = config.show_lagger,
                show_ap = config.show_ap,
                show_ball_speed = config.show_ball_speed,
                optim = config.optim,
                spam_keybind = config.spam_keybind,
                spam_cps = config.spam_cps,
                spam_ver = config.spam_ver,
                sword_changer = config.sword_changer,
                sword_name = config.sword_name,
                explosion_changer = config.explosion_changer,
                explosion_name = config.explosion_name,
                avatar_spoofer = config.avatar_spoofer,
                avatar_id = config.avatar_id,
                others_avatar_spoofer = config.others_avatar_spoofer,
                others_avatar_id = config.others_avatar_id,
                username_spoofer = config.username_spoofer,
                username_spoof = config.username_spoof,
                others_username_spoofer = config.others_username_spoofer,
                others_username_spoof = config.others_username_spoof,
                hat_spoofer = config.hat_spoofer,
                hat_accessory_id = config.hat_accessory_id,
                winstreak_spoofer = config.winstreak_spoofer,
                spoof_winstreak = config.spoof_winstreak,
                device_spoofer = config.device_spoofer,
                device_spoof = config.device_spoof,
                device_screen = config.device_screen,
                ability_esp = config.ability_esp,
                cooldown_protection = config.cooldown_protection,
                peptide_spam = config.peptide_spam,
                peptide_keybind = config.peptide_keybind,
                thunder_nocd = config.thunder_nocd,
                immortality = config.immortality,
                immortal_mode = config.immortal_mode,
                window_size = config.window_size,
                window_pos = config.window_pos,
                hud_spam_pos = config.hud_spam_pos,
                hud_speed_pos = config.hud_speed_pos,
                hud_peptide_pos = config.hud_peptide_pos,
                hud_lagger_pos = config.hud_lagger_pos,
                hud_ap_pos = config.hud_ap_pos,
                hud_mobile_pos = config.hud_mobile_pos,
            }
            if writefile then writefile(CONFIG_FILE, HttpService:JSONEncode(data)) end
        end)
    end)
end

pcall(function()
    if isfile and isfile(CONFIG_FILE) and readfile then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CONFIG_FILE)) end)
        if ok and type(data) == "table" then
            if data.auto_parry ~= nil then config.auto_parry = data.auto_parry end
            if data.auto_parry_keybind then config.auto_parry_keybind = tostring(data.auto_parry_keybind) end
            if data.manual_spam ~= nil then config.manual_spam = data.manual_spam end
            if data.accuracy ~= nil then
                local n = tonumber(data.accuracy)
                config.accuracy = n and math.clamp(n, 1, 100) or 65
            end
            if data.random_accuracy_35_75 ~= nil then config.random_accuracy_35_75 = data.random_accuracy_35_75 end
            if data.random_accuracy_min ~= nil then
                local n = tonumber(data.random_accuracy_min)
                if n then config.random_accuracy_min = math.clamp(math.floor(n), 1, 100) end
            end
            if data.random_accuracy_max ~= nil then
                local n = tonumber(data.random_accuracy_max)
                if n then config.random_accuracy_max = math.clamp(math.floor(n), 1, 100) end
            elseif data.random_accuracy_35_75 then
                local n = tonumber(data.accuracy)
                if n then config.random_accuracy_max = math.clamp(math.floor(n), 35, 75) end
            end
            if config.random_accuracy_min > config.random_accuracy_max then
                config.random_accuracy_min, config.random_accuracy_max = config.random_accuracy_max, config.random_accuracy_min
            end
            if data.curve_method then config.curve_method = data.curve_method end
            if data.clash_dot ~= nil then config.clash_dot = data.clash_dot end
            if data.aim_targeting then
                local mode = tostring(data.aim_targeting)
                if mode == "mouse" or mode == "camera" then config.aim_targeting = mode end
            end
            if data.animfix ~= nil then config.animfix = data.animfix end
            if data.show_spam ~= nil then config.show_spam = data.show_spam end
            if data.show_lagger ~= nil then config.show_lagger = data.show_lagger end
            if data.show_ap ~= nil then config.show_ap = data.show_ap end
            if data.show_ball_speed ~= nil then config.show_ball_speed = data.show_ball_speed end
            if type(data.optim) == "table" then
                if data.optim.headless ~= nil then config.optim.headless = data.optim.headless end
                if data.optim.korblox ~= nil then config.optim.korblox = data.optim.korblox end
                if data.optim.noRender ~= nil then config.optim.noRender = data.optim.noRender end
                if data.optim.fpsBoost ~= nil then config.optim.fpsBoost = data.optim.fpsBoost end
                if data.optim.antiLag ~= nil then config.optim.antiLag = data.optim.antiLag end
            end
            if data.spam_keybind then config.spam_keybind = tostring(data.spam_keybind) end
            if data.spam_cps ~= nil then
                local n = tonumber(data.spam_cps)
                if n then config.spam_cps = math.clamp(math.floor(n), 120, 2000) end
            end
            if data.spam_ver ~= nil then
                local ver = tostring(data.spam_ver)
                if ver == "true spam" or ver == "bursts" then config.spam_ver = ver end
            end
            if data.sword_changer ~= nil then config.sword_changer = data.sword_changer end
            if data.sword_name then config.sword_name = tostring(data.sword_name) end
            if data.explosion_changer ~= nil then config.explosion_changer = data.explosion_changer end
            if data.explosion_name then config.explosion_name = tostring(data.explosion_name) end
            if data.avatar_spoofer ~= nil then config.avatar_spoofer = data.avatar_spoofer end
            if data.avatar_id then config.avatar_id = tostring(data.avatar_id) end
            if data.others_avatar_spoofer ~= nil then config.others_avatar_spoofer = data.others_avatar_spoofer end
            if data.others_avatar_id then config.others_avatar_id = tostring(data.others_avatar_id) end
            if data.username_spoofer ~= nil then config.username_spoofer = data.username_spoofer end
            if data.username_spoof then config.username_spoof = tostring(data.username_spoof) end
            if data.others_username_spoofer ~= nil then config.others_username_spoofer = data.others_username_spoofer end
            if data.others_username_spoof then config.others_username_spoof = tostring(data.others_username_spoof) end
            if data.hat_spoofer ~= nil then config.hat_spoofer = data.hat_spoofer end
            if data.hat_accessory_id then config.hat_accessory_id = tostring(data.hat_accessory_id) end
            if data.winstreak_spoofer ~= nil then config.winstreak_spoofer = data.winstreak_spoofer end
            if data.spoof_winstreak then config.spoof_winstreak = tostring(data.spoof_winstreak) end
            if data.device_screen ~= nil then
                local screen = tostring(data.device_screen)
                if screen == "PC" or screen == "Phone" or screen == "Tablet" or screen == "Console" then
                    config.device_screen = screen
                end
                if data.device_spoof then
                    local device = tostring(data.device_spoof)
                    if device == "PC" or device == "Phone" or device == "Tablet" or device == "Console" then
                        config.device_spoof = device
                    end
                end
            elseif data.device_spoofer then
                local device = tostring(data.device_spoof or "")
                if device == "PC" or device == "Phone" or device == "Tablet" or device == "Console" then
                    config.device_spoof = device
                    config.device_screen = device
                end
            end
            config.device_spoofer = config.device_spoof ~= "Off"
            if data.ability_esp ~= nil then config.ability_esp = data.ability_esp end
            if data.cooldown_protection ~= nil then config.cooldown_protection = data.cooldown_protection end
            if data.peptide_spam ~= nil then config.peptide_spam = data.peptide_spam end
            if data.peptide_keybind then config.peptide_keybind = tostring(data.peptide_keybind) end
            if data.thunder_nocd ~= nil then config.thunder_nocd = data.thunder_nocd end
            if data.immortality ~= nil then config.immortality = data.immortality end
            if data.immortal_mode ~= nil then
                local mode = tostring(data.immortal_mode)
                if mode == "circle" or mode == "triangle" or mode == "true" then
                    config.immortal_mode = mode
                end
            end
            config.window_size = CfgPos.cleanVec2(data.window_size) or config.window_size
            config.window_pos = CfgPos.cleanVec2(data.window_pos) or config.window_pos
            for _, key in ipairs({
                "hud_spam_pos", "hud_speed_pos", "hud_peptide_pos",
                "hud_lagger_pos", "hud_ap_pos", "hud_mobile_pos",
            }) do
                config[key] = CfgPos.cleanUDim2(data[key]) or config[key]
            end
        end
    end
end)
_loadingConfig = false
-- rewrite once so older configs pick up every current key
SaveConfig(true)

do
    local Thunder = {
        module = nil,
        original = nil,
        token = 0,
        enabled = false,
    }
    _G._417_thunderNoCD = Thunder

    local function findThunderModule()
        local shared = ReplicatedStorage:FindFirstChild("Shared")
        local abilities = shared and shared:FindFirstChild("Abilities")
        local mod = abilities and abilities:FindFirstChild("Thunder Dash")
        if not mod then
            local direct = ReplicatedStorage:FindFirstChild("Abilities")
            mod = direct and direct:FindFirstChild("Thunder Dash")
        end
        if not mod then return nil end
        local ok, required = pcall(require, mod)
        if ok and type(required) == "table" then return required end
        return nil
    end

    local function restoreThunder()
        local module = Thunder.module
        local original = Thunder.original
        if module and original then
            pcall(function()
                module.cooldown = original.cooldown
                module.cooldownReductionPerUpgrade = original.cooldownReductionPerUpgrade
                module.canBeUsed = original.canBeUsed
                module.localOwnerActivation = original.localOwnerActivation
            end)
        end
        Thunder.module = nil
        Thunder.original = nil
    end

    local function applyThunder()
        local module = Thunder.module or findThunderModule()
        if not module then return false end
        Thunder.module = module
        if not Thunder.original then
            Thunder.original = {
                cooldown = rawget(module, "cooldown"),
                cooldownReductionPerUpgrade = rawget(module, "cooldownReductionPerUpgrade"),
                canBeUsed = rawget(module, "canBeUsed"),
                localOwnerActivation = rawget(module, "localOwnerActivation"),
            }
        end
        local originalActivation = Thunder.original.localOwnerActivation
        module.cooldown = 0
        module.cooldownReductionPerUpgrade = 0
        module.canBeUsed = function()
            return true
        end
        if originalActivation then
            module.localOwnerActivation = function(...)
                module.cooldown = 0
                return originalActivation(...)
            end
        end
        return true
    end

    _G._417_setThunderNoCD = function(enabled)
        Thunder.enabled = enabled and true or false
        Thunder.token = Thunder.token + 1
        if not Thunder.enabled then
            restoreThunder()
            return
        end
        local token = Thunder.token
        task.spawn(function()
            while token == Thunder.token and Thunder.enabled and not Thunder.module do
                if applyThunder() then break end
                task.wait(0.5)
            end
        end)
    end

    pcall(function()
        if _G._417_stopImmortality then _G._417_stopImmortality() end
    end)

    local Immortal = {
        enabled = false,
        conn = nil,
        anchor = nil,
        busy = false,
        anchorReady = false,
        cameraSubject = nil,
        mode = config.immortal_mode or "circle",
        parryUntil = 0,
        parryWindow = 0.2,
        lastParryCheck = 0,
        syncUntil = 0,
        nextSyncAt = 0,
        realCF = nil,
        realVel = nil,
        pulses = 0,
        lastOffset = nil,
    }
    _G._417_immortality = Immortal

    local CircleState = {
        Enabled = false,
        hrp = nil,
        desyncCF = nil,
        desyncVel = nil,
    }

    local function getAnchor()
        local anchor = Immortal.anchor
        if anchor and anchor.Parent then return anchor end
        anchor = workspace:FindFirstChild("VMax_CamAnchor")
        if not anchor then
            anchor = Instance.new("Part")
            anchor.Name = "VMax_CamAnchor"
            anchor.Size = Vector3.new(0.1, 0.1, 0.1)
            anchor.Transparency = 1
            anchor.CanCollide = false
            anchor.CanQuery = false
            anchor.CanTouch = false
            anchor.Anchored = true
            anchor.Massless = true
            anchor.Parent = workspace
        end
        Immortal.anchor = anchor
        return anchor
    end

    local function setSenderRate(value)
        if type(setfflag) == "function" then
            pcall(setfflag, "S2PhysicsSenderRate", value)
        end
    end

    local function restoreCamera()
        local cam = workspace.CurrentCamera
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if cam and Immortal.anchor and cam.CameraSubject == Immortal.anchor then
            local subject = Immortal.cameraSubject
            if subject == Immortal.anchor then subject = nil end
            cam.CameraSubject = hum or subject
        end
        Immortal.cameraSubject = nil
    end

    local function clearAnchor()
        restoreCamera()
        if Immortal.anchor then
            pcall(function() Immortal.anchor:Destroy() end)
            Immortal.anchor = nil
        end
        Immortal.anchorReady = false
    end

    local function clearStaleAnchor()
        local cam = workspace.CurrentCamera
        local oldAnchor = workspace:FindFirstChild("VMax_CamAnchor")
        if oldAnchor then
            if cam and cam.CameraSubject == oldAnchor then
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                cam.CameraSubject = hum
            end
            pcall(function() oldAnchor:Destroy() end)
        end
        if Immortal.anchor and (not Immortal.anchor.Parent or Immortal.anchor == oldAnchor) then
            Immortal.anchor = nil
        end
        Immortal.anchorReady = false
    end

    local function updateAnchor(targetCF, cam)
        local anchor = getAnchor()
        if Immortal.anchorReady then
            anchor.CFrame = anchor.CFrame:Lerp(targetCF, 0.3)
        else
            anchor.CFrame = targetCF
            Immortal.anchorReady = true
        end
        if cam.CameraSubject ~= anchor then
            if Immortal.cameraSubject == nil and cam.CameraSubject ~= anchor then
                Immortal.cameraSubject = cam.CameraSubject
            end
            cam.CameraSubject = anchor
        end
        return anchor
    end

    local function circleTick(hrp, cam)
        hrp.CFrame = hrp.CFrame + Vector3.new(0, 0.01, 0)
        CircleState.hrp = hrp
        CircleState.desyncCF = hrp.CFrame
        CircleState.desyncVel = hrp.AssemblyLinearVelocity
        updateAnchor(CircleState.desyncCF, cam)
        local realCF = CircleState.desyncCF
        local realVel = CircleState.desyncVel
        local rotAngle = tick() * math.pi * 2 * 145 / 5
        local offset = Vector3.new(math.cos(rotAngle) * 20, 0, math.sin(rotAngle) * 20)
        hrp.CFrame = realCF + offset
        hrp.AssemblyLinearVelocity = Vector3.zero
        Immortal.pulses += 1
        Immortal.lastOffset = offset
        task.spawn(function()
            RunService.RenderStepped:Wait()
            if hrp and hrp.Parent then
                hrp.CFrame = realCF
                hrp.AssemblyLinearVelocity = realVel
            end
        end)
    end

    local function triangleTick(hrp, cam)
        if Immortal.busy then return end
        updateAnchor(hrp.CFrame, cam)
        Immortal.busy = true
        hrp.CFrame = hrp.CFrame + Vector3.new(0, 0.01, 0)
        local look = hrp.CFrame.LookVector
        local right = hrp.CFrame.RightVector
        local spot = math.floor(tick() * 95) % 3
        local triangle, velocity
        if spot == 0 then
            triangle = (-right * 14) + (look * 7)
            velocity = -right * 350
        elseif spot == 1 then
            triangle = (right * 14) + (look * 7)
            velocity = right * 350
        else
            triangle = -look * 14
            velocity = -look * 350
        end
        local oldCF = hrp.CFrame
        local oldVel = hrp.AssemblyLinearVelocity
        hrp.CFrame = oldCF * CFrame.new(triangle)
        hrp.AssemblyLinearVelocity = velocity
        Immortal.pulses += 1
        Immortal.lastOffset = triangle
        task.spawn(function()
            RunService.RenderStepped:Wait()
            if hrp and hrp.Parent then
                hrp.CFrame = oldCF
                hrp.AssemblyLinearVelocity = oldVel
            end
            Immortal.busy = false
        end)
    end

    local function trueTick(hrp, cam)
        if Immortal.busy then return end
        updateAnchor(hrp.CFrame, cam)
        Immortal.busy = true
        hrp.CFrame = hrp.CFrame + Vector3.new(0, 0.01, 0)
        local now = os.clock()
        local round = now * math.pi * 2 * 145 / 5
        local height = (math.floor(now * 135) % 2 == 0) and -8 or 35
        local radius = 25
        local offset = Vector3.new(math.cos(round) * radius, height, math.sin(round) * radius)
        local oldCF = hrp.CFrame
        local oldVel = hrp.AssemblyLinearVelocity
        hrp.CFrame = oldCF + offset
        hrp.AssemblyLinearVelocity = Vector3.new(
            math.sin(round) * 250,
            (height == 35) and 280 or -280,
            math.cos(round) * 250
        )
        Immortal.pulses += 1
        Immortal.lastOffset = offset
        task.spawn(function()
            RunService.RenderStepped:Wait()
            if hrp and hrp.Parent then
                hrp.CFrame = oldCF
                hrp.AssemblyLinearVelocity = oldVel
            end
            Immortal.busy = false
        end)
    end

    local function realBallNear(origin, radius)
        local function scan(folder)
            if not folder or not folder.Parent then return false end
            for _, ball in ipairs(folder:GetChildren()) do
                if ball:GetAttribute("realBall") and (ball.Position - origin).Magnitude <= radius then
                    return true
                end
            end
            return false
        end
        if scan(BallsFolder) then return true end
        return scan(cachedTrainingBalls)
    end

    local function parryableNear(origin, radius)
        local function scan(folder)
            if not folder or not folder.Parent then return false end
            for _, ball in ipairs(folder:GetChildren()) do
                if ball:GetAttribute("realBall") and (ball.Position - origin).Magnitude <= radius then
                    if not ball:FindFirstChild("AeroDynamicSlashVFX") then
                        local curved = false
                        pcall(function()
                            if BallHelper and BallHelper.ball_curved then
                                curved = BallHelper.ball_curved(ball)
                            end
                        end)
                        if not curved then return true end
                    end
                end
            end
            return false
        end
        if scan(BallsFolder) then return true end
        return scan(cachedTrainingBalls)
    end

    local function openParryWindow()
        if not Immortal.enabled then return end
        local now = os.clock()
        if now - Immortal.lastParryCheck < 0.05 then return end
        Immortal.lastParryCheck = now
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local realCF = Immortal.realCF or hrp.CFrame
        if not parryableNear(realCF.Position, 35) then return end
        if now < Immortal.parryUntil then return end
        Immortal.parryUntil = now + Immortal.parryWindow
        Immortal.syncUntil = 0
        setSenderRate("15")
        hrp.CFrame = realCF
        if Immortal.realVel then hrp.AssemblyLinearVelocity = Immortal.realVel end
        local cam = workspace.CurrentCamera
        if cam then updateAnchor(realCF, cam) end
    end
    _G._417_parryWindow = openParryWindow

    local function immortalTick()
        if not Immortal.enabled then
            CircleState.Enabled = false
            return
        end
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local cam = workspace.CurrentCamera
        if not hrp or not hum or hum.Health <= 0 or not cam then
            CircleState.Enabled = false
            return
        end
        if not is_player_alive_and_in_alive() then
            CircleState.Enabled = false
            return
        end

        local now = os.clock()
        Immortal.realCF = hrp.CFrame
        Immortal.realVel = hrp.AssemblyLinearVelocity
        if now < Immortal.syncUntil and realBallNear(hrp.Position, 22) then
            Immortal.syncUntil = 0
        end
        if now < Immortal.parryUntil or now < Immortal.syncUntil then
            CircleState.Enabled = false
            setSenderRate("15")
            updateAnchor(hrp.CFrame, cam)
            return
        end

        if now >= Immortal.nextSyncAt then
            Immortal.nextSyncAt = now + 1.5
            if not realBallNear(hrp.Position, 30) then
                Immortal.syncUntil = now + 0.1
                CircleState.Enabled = false
                setSenderRate("15")
                updateAnchor(hrp.CFrame, cam)
                return
            end
        end

        setSenderRate("15")
        setSenderRate("1333335")
        local mode = Immortal.mode
        if mode == "circle" then
            CircleState.Enabled = true
            circleTick(hrp, cam)
        elseif mode == "triangle" then
            CircleState.Enabled = false
            triangleTick(hrp, cam)
        else
            CircleState.Enabled = false
            trueTick(hrp, cam)
        end
    end

    _G._417_startImmortality = function()
        if Immortal.enabled then return end
        Immortal.enabled = true
        Immortal.busy = false
        Immortal.anchorReady = false
        Immortal.parryUntil = 0
        Immortal.syncUntil = 0
        Immortal.nextSyncAt = 0
        Immortal.pulses = 0
        clearStaleAnchor()
        getAnchor()
        if not Immortal.conn then
            Immortal.conn = VMaxTrack(RunService.Heartbeat:Connect(immortalTick))
        end
    end

    _G._417_stopImmortality = function()
        if not Immortal.enabled and not Immortal.conn then return end
        Immortal.enabled = false
        Immortal.busy = false
        Immortal.parryUntil = 0
        Immortal.syncUntil = 0
        CircleState.Enabled = false
        CircleState.hrp = nil
        CircleState.desyncCF = nil
        if Immortal.conn then
            pcall(function() Immortal.conn:Disconnect() end)
            Immortal.conn = nil
        end
        clearAnchor()
        setSenderRate("15")
    end

    _G._417_setImmortalMode = function(mode)
        mode = tostring(mode or "")
        if mode ~= "circle" and mode ~= "triangle" and mode ~= "true" then
            mode = "circle"
        end
        Immortal.mode = mode
        Immortal.anchorReady = false
        Immortal.parryUntil = 0
        Immortal.syncUntil = 0
        Immortal.nextSyncAt = 0
        CircleState.Enabled = false
        CircleState.hrp = nil
        CircleState.desyncCF = nil
    end

    VMaxTrack(RunService.PreSimulation:Connect(function()
        if Immortal.enabled and spamActive then openParryWindow() end
    end))

    pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local parrySuccess = remotes and remotes:FindFirstChild("ParrySuccess")
        if parrySuccess then
            VMaxTrack(parrySuccess.OnClientEvent:Connect(function()
                if Immortal.enabled and os.clock() < Immortal.parryUntil then
                    Immortal.parryUntil = os.clock() + 0.05
                end
            end))
        end
    end)

    VMaxTrack(LocalPlayer.CharacterAdded:Connect(function()
        Immortal.busy = false
        Immortal.anchorReady = false
        Immortal.parryUntil = 0
        Immortal.syncUntil = 0
        Immortal.nextSyncAt = 0
        Immortal.realCF = nil
        Immortal.realVel = nil
        CircleState.Enabled = false
        CircleState.hrp = nil
        CircleState.desyncCF = nil
        clearAnchor()
    end))

    clearStaleAnchor()
    setSenderRate("15")

    if config.thunder_nocd then
        _G._417_setThunderNoCD(true)
    end
    if config.immortality then
        _G._417_startImmortality()
    end
end

VANTA_BG = Color3.fromRGB(8, 8, 8)
VANTA_CARD = Color3.fromRGB(26, 26, 26)
local VANTA_ELEM = Color3.fromRGB(38, 38, 38)
local VANTA_ACTIVE = Color3.fromRGB(62, 16, 18)
PURE_WHITE = Color3.fromRGB(255, 255, 255)
MUTED_WHITE = Color3.fromRGB(185, 185, 185)
RED_GLOW = Color3.fromRGB(255, 40, 40)
RED_SOFT = Color3.fromRGB(148, 22, 26)
local RED_BORDER = Color3.fromRGB(88, 88, 88)

local AnimatedGradients = {}
local vantaAnimAccum = 0
local VANTA_ANIM_STEP = 1 / 30

ApplyVantaShimmer = function(guiObject, rotationSpeed)
    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(5, 5, 6)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(18, 7, 10)),
        ColorSequenceKeypoint.new(0.50, RED_GLOW),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(18, 7, 10)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(5, 5, 6)),
    })
    grad.Parent = guiObject
    AnimatedGradients[#AnimatedGradients + 1] = { grad = grad, obj = guiObject, speed = rotationSpeed or 45 }
    return grad
end


StepVisualAnimations = function(dt)
    if #AnimatedGradients == 0 then return end
    vantaAnimAccum += math.min(dt, 0.1)
    if vantaAnimAccum < VANTA_ANIM_STEP then return end
    local step = vantaAnimAccum
    vantaAnimAccum = 0

    for i = #AnimatedGradients, 1, -1 do
        local item = AnimatedGradients[i]
        local g = item.grad
        if g and g.Parent then
            local obj = item.obj
            if obj == nil or (obj.Parent ~= nil and obj.Visible) then
                g.Rotation = (g.Rotation + item.speed * step) % 360
            end
        else
            table.remove(AnimatedGradients, i)
        end
    end
end

local DebugFlags = {}
pcall(function()
    local shared = ReplicatedStorage:FindFirstChild("Shared")
    local df = shared and shared:FindFirstChild("DebugFlags")
    if df then
        local ok, res = pcall(require, df)
        if ok and type(res) == "table" then DebugFlags = res end
    end
end)

cachedTrainingBalls = workspace:FindFirstChild("TrainingBalls")
VMaxTrack(workspace.ChildAdded:Connect(function(child)
    if child.Name == "TrainingBalls" then cachedTrainingBalls = child end
end))
VMaxTrack(workspace.ChildRemoved:Connect(function(child)
    if child == cachedTrainingBalls then cachedTrainingBalls = workspace:FindFirstChild("TrainingBalls") end
end))

local function GetTrainingBallsFolder()
    return cachedTrainingBalls
end

isInLobby = function()
    local C = LocalPlayer.Character
    if not C then return false end
    if LocalPlayer:GetAttribute("LobbyTraining") then return false end
    local il = false
    if C:GetAttribute("Stunned") then il = true end
    local aliveFolder = workspace:FindFirstChild("Alive")
    local lobbyParryAttr = LocalPlayer:GetAttribute("LobbyParry")
    if aliveFolder and C.Parent ~= aliveFolder and not (DebugFlags.LobbyParry or lobbyParryAttr) then
        il = true
    end
    local qi
    pcall(function()
        if LocalPlayer.Upgrades then qi = LocalPlayer.Upgrades["Qi-Charge"] end
    end)
    if C:GetAttribute("DoNotParry") or (C:GetAttribute("ChargingAdrenaline") and qi and qi.Value < 2) then
        il = true
    end
    if lobbyParryAttr and LocalPlayer:GetAttribute("InLobbyParryCooldown") then il = true end
    return il
end

is_player_alive_and_in_alive = function()
    local char = LocalPlayer.Character
    if not char then return false end
    if LocalPlayer:GetAttribute("LobbyTraining") then return true end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local aliveFolder = workspace:FindFirstChild("Alive")
    if not aliveFolder then return false end
    if not aliveFolder:FindFirstChild(LocalPlayer.Name) then return false end
    return true
end

hasBallAnywhere = function()
    local function scan(c)
        if not c then return false end
        for _, b in ipairs(c:GetChildren()) do
            if b:GetAttribute("realBall") then return true end
        end
        return false
    end
    if scan(BallsFolder) then return true end
    if scan(cachedTrainingBalls) then return true end
    return false
end


VMaxDiag = { shown = false, buildBroken = false }

function VMaxDiag.fatal(message)
    warn("[V-Max] " .. tostring(message))
    if VMaxDiag.shown then return end
    VMaxDiag.shown = true
    pcall(function()
        local gui = Instance.new("ScreenGui")
        gui.Name = "VMax_Error"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 5000
        local cg = game:FindFirstChild("CoreGui")
        if cg then gui.Parent = cg end
        if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

        local frame = Instance.new("Frame")
        frame.AnchorPoint = Vector2.new(0.5, 0.5)
        frame.Position = UDim2.fromScale(0.5, 0.5)
        frame.Size = UDim2.new(0, 460, 0, 0)
        frame.AutomaticSize = Enum.AutomaticSize.Y
        frame.BackgroundColor3 = VANTA_CARD
        frame.BorderSizePixel = 0
        frame.Parent = gui
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 0)
        local stroke = Instance.new("UIStroke")
        stroke.Color = RED_GLOW
        stroke.Thickness = 1
        stroke.Parent = frame
        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, 12)
        padding.PaddingRight = UDim.new(0, 12)
        padding.PaddingTop = UDim.new(0, 10)
        padding.PaddingBottom = UDim.new(0, 10)
        padding.Parent = frame
        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 4)
        layout.Parent = frame

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, 0, 0, 0)
        title.AutomaticSize = Enum.AutomaticSize.Y
        title.BackgroundTransparency = 1
        title.Font = Enum.Font.ArialBold
        title.TextSize = 14
        title.TextColor3 = PURE_WHITE
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.LayoutOrder = 1
        title.Text = "v-max xtreme red - load error"
        title.Parent = frame

        local body = Instance.new("TextLabel")
        body.Size = UDim2.new(1, 0, 0, 0)
        body.AutomaticSize = Enum.AutomaticSize.Y
        body.BackgroundTransparency = 1
        body.Font = Enum.Font.Arial
        body.TextSize = 12
        body.TextColor3 = MUTED_WHITE
        body.TextWrapped = true
        body.TextXAlignment = Enum.TextXAlignment.Left
        body.LayoutOrder = 2
        body.Text = tostring(message)
        body.Parent = frame
    end)
end

local function VMaxLoadIris()
    local IRIS_VERSION = "v2.5.1"
    local IRIS_MODULES = {
        "Types", "PubTypes", "WidgetTypes", "config", "Internal", "API", "init",
        "widgets/init", "widgets/Root", "widgets/Window", "widgets/Menu",
        "widgets/Format", "widgets/Text", "widgets/Button", "widgets/Checkbox",
        "widgets/RadioButton", "widgets/Image", "widgets/Tree", "widgets/Tab",
        "widgets/Input", "widgets/Combo", "widgets/Plot", "widgets/Table",
    }
    local bases = {
        "https://cdn.jsdelivr.net/gh/SirMallard/Iris@" .. IRIS_VERSION .. "/lib/",
        "https://raw.githubusercontent.com/SirMallard/Iris/" .. IRIS_VERSION .. "/lib/",
        "https://cdn.statically.io/gh/SirMallard/Iris/" .. IRIS_VERSION .. "/lib/",
        "https://raw.githack.com/SirMallard/Iris/" .. IRIS_VERSION .. "/lib/",
    }

    if type(loadstring) ~= "function" then
        error("this executor has no loadstring, which Iris needs", 0)
    end

    print("[V-Max] downloading Iris " .. IRIS_VERSION .. " (" .. #IRIS_MODULES .. " modules)")

    local sources = {}
    local remaining = #IRIS_MODULES
    for _, name in ipairs(IRIS_MODULES) do
        task.spawn(function()
            for _ = 1, 2 do
                for _, base in ipairs(bases) do
                    local ok, body = pcall(function()
                        return game:HttpGet(base .. name .. ".lua")
                    end)
                    if ok and type(body) == "string" and #body > 64 then
                        local looksLikeError = body:sub(1, 3) == "404"
                            or body:sub(1, 13) == "Couldn't find"
                            or body:find("<!DOCTYPE", 1, true) ~= nil
                        if not looksLikeError then
                            sources[name] = body
                            break
                        end
                    end
                end
                if sources[name] then
                    break
                end
                task.wait(0.25)
            end
            remaining -= 1
        end)
    end
    repeat task.wait() until remaining <= 0

    local missing = {}
    for _, name in ipairs(IRIS_MODULES) do
        if not sources[name] then
            missing[#missing + 1] = name
        end
    end
    if #missing > 0 then
        error("could not download Iris from any mirror (" .. table.concat(missing, ", ") .. ")", 0)
    end
    print("[V-Max] Iris downloaded, compiling")

    local function ResolvePath(fromPath, chain)
        local dir = fromPath:match("^(.*)/[^/]+$") or ""
        local parts = {}
        for part in dir:gmatch("[^/]+") do
            parts[#parts + 1] = part
        end
        for part in chain:gmatch("[^%.]+") do
            if part == "Parent" then
                table.remove(parts)
            else
                parts[#parts + 1] = part
            end
        end
        return table.concat(parts, "/")
    end

    local cache = {}

    local function VMaxReplaceAll(text, needle, replacement)
        local parts = {}
        local pos = 1
        while true do
            local i, j = text:find(needle, pos, true)
            if not i then
                parts[#parts + 1] = text:sub(pos)
                break
            end
            parts[#parts + 1] = text:sub(pos, i - 1)
            parts[#parts + 1] = replacement
            pos = j + 1
        end
        return table.concat(parts)
    end

    local function VMaxPatchTouch(source, varName)
        local pattern = varName .. ".UserInputType == Enum.UserInputType.MouseButton1"
        return VMaxReplaceAll(source, pattern,
            "(" .. pattern .. " or " .. varName .. ".UserInputType == Enum.UserInputType.Touch)")
    end

    local function VMaxPatchTouchMouse(source)
        local marker = "function widgets.getMouseLocation()"
        local startIdx = source:find(marker, 1, true)
        if not startIdx then
            return source
        end
        local endIdx = source:find("\n    end", startIdx, true)
        if not endIdx then
            return source
        end
        local replacement = table.concat({
            "function widgets.getMouseLocation()",
            "        if widgets.VMaxTouchPosition then",
            "            return widgets.VMaxTouchPosition - widgets.MouseOffset",
            "        end",
            "        return widgets.UserInputService:GetMouseLocation() - widgets.MouseOffset",
            "    end",
            "",
            "    widgets.VMaxTouchPosition = nil",
            "    widgets.VMaxTouchActive = false",
            "    widgets.UserInputService.InputBegan:Connect(function(input)",
            "        if input.UserInputType == Enum.UserInputType.Touch then",
            "            widgets.VMaxTouchActive = true",
            "            widgets.VMaxTouchPosition = Vector2.new(input.Position.X, input.Position.Y)",
            "        elseif (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseMovement) and not widgets.VMaxTouchActive then",
            "            widgets.VMaxTouchPosition = nil",
            "        end",
            "    end)",
            "    widgets.UserInputService.InputChanged:Connect(function(input)",
            "        if input.UserInputType == Enum.UserInputType.Touch then",
            "            widgets.VMaxTouchPosition = Vector2.new(input.Position.X, input.Position.Y)",
            "        elseif input.UserInputType == Enum.UserInputType.MouseMovement and not widgets.VMaxTouchActive then",
            "            widgets.VMaxTouchPosition = nil",
            "        end",
            "    end)",
            "    widgets.UserInputService.InputEnded:Connect(function(input)",
            "        if input.UserInputType == Enum.UserInputType.Touch then",
            "            widgets.VMaxTouchActive = false",
            "            widgets.VMaxTouchPosition = nil",
            "        elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not widgets.VMaxTouchActive then",
            "            widgets.VMaxTouchPosition = nil",
            "        end",
            "    end)",
        }, "\n")
        source = source:sub(1, startIdx - 1) .. replacement .. source:sub(endIdx + #"\n    end")

        local downStart = source:find("function widgets.applyButtonDown(", 1, true)
        if downStart then
            local downMarker = "local position = Vector2.new(x, y) - widgets.MouseOffset"
            local downIdx = source:find(downMarker, downStart, true)
            if downIdx then
                source = source:sub(1, downIdx - 1) .. downMarker .. "\n            widgets.VMaxTouchPosition = Vector2.new(x, y)" .. source:sub(downIdx + #downMarker)
            end
        end
        return source
    end

    local function VMaxPatchSliderTouch(source)
        local target = table.concat({
            "        widgets.registerEvent(\"InputChanged\", function()",
            "            if not Iris._started then",
            "                return",
            "            end",
            "            updateActiveSlider()",
            "        end)",
        }, "\n")
        local replacement = table.concat({
            "        widgets.registerEvent(\"InputChanged\", function(inputObject)",
            "            if inputObject and inputObject.UserInputType == Enum.UserInputType.Touch then",
            "                widgets.VMaxTouchPosition = Vector2.new(inputObject.Position.X, inputObject.Position.Y)",
            "            end",
            "            if not Iris._started then",
            "                return",
            "            end",
            "            updateActiveSlider()",
            "        end)",
        }, "\n")
        return VMaxReplaceAll(source, target, replacement)
    end

    local function VMaxPatchWindowBounds(source)
        local marker = "local function fitPositionToWindowBounds("
        local startIdx = source:find(marker, 1, true)
        if not startIdx then
            return source
        end
        local endIdx = source:find("\n    end", startIdx, true)
        if not endIdx then
            return source
        end
        local replacement = table.concat({
            "local function fitPositionToWindowBounds(thisWidget: Types.Window, intendedPosition: Vector2)",
            "        local thisWidgetInstance = thisWidget.Instance",
            "        local usableSize = widgets.getScreenSizeForWindow(thisWidget)",
            "        local safeAreaPadding = Vector2.new(Iris._config.WindowBorderSize + Iris._config.DisplaySafeAreaPadding.X, Iris._config.WindowBorderSize + Iris._config.DisplaySafeAreaPadding.Y)",
            "        local topPadding = safeAreaPadding.Y",
            "        if widgets.UserInputService.TouchEnabled and not widgets.UserInputService.MouseEnabled then",
            "            topPadding = math.max(topPadding, widgets.GuiService:GetGuiInset().Y + safeAreaPadding.Y)",
            "        end",
            "        local windowSize = thisWidgetInstance.WindowButton.AbsoluteSize",
            "        local keepX = math.min(96, windowSize.X)",
            "        local keepY = math.min(48, windowSize.Y)",
            "        local minX = safeAreaPadding.X - (windowSize.X - keepX)",
            "        local minY = topPadding - (windowSize.Y - keepY)",
            "        local maxX = usableSize.X - safeAreaPadding.X - keepX",
            "        local maxY = usableSize.Y - safeAreaPadding.Y - keepY",
            "        return Vector2.new(",
            "            math.clamp(intendedPosition.X, math.min(minX, maxX), math.max(minX, maxX)),",
            "            math.clamp(intendedPosition.Y, math.min(minY, maxY), math.max(minY, maxY))",
            "        )",
            "    end",
        }, "\n")
        return source:sub(1, startIdx - 1) .. replacement .. source:sub(endIdx + #"\n    end")
    end

    local function IrisRequire(path)
        if cache[path] ~= nil then
            return cache[path]
        end
        local modulePath = path
        if not sources[modulePath] then
            modulePath = path .. "/init"
        end
        local source = sources[modulePath]
        if not source and path == "demoWindow" then
            source = "return function() return function() end end"
        end
        if not source then
            error("V-Max: missing Iris module " .. tostring(path), 0)
        end

        if modulePath == "widgets/init" then
            local ok, patched = pcall(VMaxPatchTouch, source, "input")
            if ok and type(patched) == "string" then
                source = patched
            end
            local ok2, sharp = pcall(VMaxReplaceAll, source,
                "UICornerInstance.CornerRadius = UDim.new(PxRounding and 0 or 1, PxRounding or 0)",
                "UICornerInstance.CornerRadius = UDim.new(0, PxRounding or 0)")
            if ok2 and type(sharp) == "string" then
                source = sharp
            end
            local okMouse, mousePatched = pcall(VMaxPatchTouchMouse, source)
            if okMouse and type(mousePatched) == "string" then
                source = mousePatched
            end
        elseif modulePath == "widgets/Input" then
            local ok, patched = pcall(VMaxPatchTouch, source, "inputObject")
            if ok and type(patched) == "string" then
                source = patched
            end
            local okSlider, sliderPatched = pcall(VMaxPatchSliderTouch, source)
            if okSlider and type(sliderPatched) == "string" then
                source = sliderPatched
            end
        elseif modulePath == "widgets/Window" then
            local ok, patched = pcall(VMaxPatchWindowBounds, source)
            if ok and type(patched) == "string" then
                source = patched
            end
        elseif modulePath == "Internal" then
            local ok, patched = pcall(VMaxReplaceAll, source,
                "UICorner(SelectionImageObject, 2)",
                "UICorner(SelectionImageObject, 0)")
            if ok and type(patched) == "string" then
                source = patched
            end
        end

        source = source:gsub("require%s*%(%s*script([%w_%.]*)%s*%)", function(chain)
            return "__vmaxRequire(" .. string.format("%q", ResolvePath(modulePath, chain)) .. ")"
        end)

        local chunk, compileError = loadstring("return function(__vmaxRequire)\n" .. source .. "\nend", "Iris/" .. path)
        if not chunk then
            error("V-Max: Iris compile error (" .. path .. "): " .. tostring(compileError), 0)
        end
        local loader = chunk()
        if type(loader) ~= "function" then
            error("V-Max: Iris module did not compile to a function (" .. path .. ")", 0)
        end
        local result = loader(IrisRequire)
        cache[path] = result
        cache[modulePath] = result
        return result
    end

    local ok, IrisLib = pcall(IrisRequire, "init")
    if not ok then
        error("Iris failed to load: " .. tostring(IrisLib), 0)
    end
    print("[V-Max] Iris ready")
    return IrisLib
end

irisOk, Iris = pcall(VMaxLoadIris)
if not irisOk then
    VMaxDiag.fatal("Iris could not be loaded.\n\n" .. tostring(Iris))
    return
end

do
    local irisParent
    local coreGui = game:FindFirstChild("CoreGui")
    if coreGui then
        local canUse = pcall(function()
            local probe = Instance.new("ScreenGui")
            probe.Parent = coreGui
            local parented = probe.Parent == coreGui
            probe:Destroy()
            if not parented then
                error("no CoreGui access")
            end
        end)
        if canUse then
            irisParent = coreGui
        end
    end
    if not irisParent then
        irisParent = LocalPlayer:WaitForChild("PlayerGui")
    end
    local rootsBefore = {}
    for _, child in ipairs(irisParent:GetChildren()) do
        if child.Name == "Iris_Root" then
            rootsBefore[child] = true
        end
    end
    local initOk, initErr = pcall(Iris.Init, irisParent, nil, true)
    if not initOk then
        VMaxDiag.fatal("Iris.Init failed for parent " .. tostring(irisParent) .. ":\n" .. tostring(initErr))
        return
    end
    local uiRoot = nil
    for _, child in ipairs(irisParent:GetChildren()) do
        if child.Name == "Iris_Root" and not rootsBefore[child] then
            uiRoot = child
        end
    end
    if not uiRoot then
        for _, child in ipairs(irisParent:GetChildren()) do
            if child.Name == "Iris_Root" then
                uiRoot = child
            end
        end
    end
    local function tagOwnedRoot(root)
        if root then
            root:SetAttribute("VMaxOwner", _configGen)
            _G._417_uiRoot = root
        end
    end
    tagOwnedRoot(uiRoot)
    local irisInternal = Iris.Internal
    if irisInternal then
        _G._417_irisInternal = irisInternal
    end
    if irisInternal and type(irisInternal._generateRootInstance) == "function"
        and not irisInternal.__vmaxRootTagged then
        irisInternal.__vmaxRootTagged = true
        local originalGenerateRoot = irisInternal._generateRootInstance
        irisInternal._generateRootInstance = function(...)
            originalGenerateRoot(...)
            tagOwnedRoot(irisInternal._rootInstance)
        end
    end
    if irisInternal then
        pcall(VMaxStopIrisCycles, irisInternal)
    end
    VMaxSweepStaleUi(_configGen)
    VMaxWatchStrayUi(_configGen)
    for _, delay in ipairs({ 1, 4, 10 }) do
        task.delay(delay, function()
            if _G._417_gen == _configGen then
                VMaxSweepStaleUi(_configGen)
            end
        end)
    end
    print("[V-Max] Iris initialised in " .. tostring(irisParent))
end

_G._417_shutdown = function()
    pcall(function()
        local cleanups = _G._417_cleanups
        _G._417_cleanups = {}
        if type(cleanups) == "table" then
            for _, fn in ipairs(cleanups) do
                pcall(fn)
            end
        end
    end)
    pcall(function()
        Iris.Shutdown()
    end)
    pcall(function()
        if DisableUsernameSpoofer then DisableUsernameSpoofer() end
    end)
    pcall(function()
        if _G._417_stopImmortality then _G._417_stopImmortality() end
    end)
    pcall(function()
        if _G._417_setThunderNoCD then _G._417_setThunderNoCD(false) end
    end)
    pcall(function()
        for _, d in ipairs(workspace:GetDescendants()) do
            if d.Name == "VMax_AbilityESP" then
                d:Destroy()
            end
        end
    end)
end

local themeOk, themeErr = pcall(Iris.UpdateGlobalConfig, {
    TextColor = PURE_WHITE,
    TextTransparency = 0,
    TextDisabledColor = MUTED_WHITE,
    TextDisabledTransparency = 0.35,

    BorderColor = RED_BORDER,
    BorderTransparency = 0,
    BorderActiveColor = RED_GLOW,
    BorderActiveTransparency = 0.1,

    WindowBgColor = VANTA_BG,
    WindowBgTransparency = 1,
    PopupBgColor = VANTA_CARD,
    PopupBgTransparency = 0,

    ScrollbarGrabColor = Color3.fromRGB(90, 90, 90),
    ScrollbarGrabTransparency = 0,

    TitleBgColor = Color3.fromRGB(88, 12, 16),
    TitleBgTransparency = 0,
    TitleBgActiveColor = Color3.fromRGB(124, 18, 24),
    TitleBgActiveTransparency = 0,
    TitleBgCollapsedColor = Color3.fromRGB(64, 10, 12),
    TitleBgCollapsedTransparency = 0,

    MenubarBgColor = VANTA_CARD,
    MenubarBgTransparency = 0,

    FrameBgColor = VANTA_ELEM,
    FrameBgTransparency = 0.05,
    FrameBgHoveredColor = Color3.fromRGB(52, 52, 52),
    FrameBgHoveredTransparency = 0,
    FrameBgActiveColor = RED_SOFT,
    FrameBgActiveTransparency = 0.1,

    ButtonColor = Color3.fromRGB(44, 44, 44),
    ButtonTransparency = 0,
    ButtonHoveredColor = Color3.fromRGB(66, 66, 66),
    ButtonHoveredTransparency = 0,
    ButtonActiveColor = RED_SOFT,
    ButtonActiveTransparency = 0,

    SliderGrabColor = RED_GLOW,
    SliderGrabTransparency = 0,
    SliderGrabActiveColor = PURE_WHITE,
    SliderGrabActiveTransparency = 0,

    HeaderColor = Color3.fromRGB(34, 34, 34),
    HeaderTransparency = 0,
    HeaderHoveredColor = RED_SOFT,
    HeaderHoveredTransparency = 0.15,
    HeaderActiveColor = RED_SOFT,
    HeaderActiveTransparency = 0,

    TabColor = VANTA_CARD,
    TabTransparency = 0,
    TabHoveredColor = Color3.fromRGB(48, 48, 48),
    TabHoveredTransparency = 0,
    TabActiveColor = RED_SOFT,
    TabActiveTransparency = 0,

    CheckMarkColor = RED_GLOW,
    CheckMarkTransparency = 0,
    SeparatorColor = Color3.fromRGB(74, 74, 74),
    SeparatorTransparency = 0.15,
    ImageColor = PURE_WHITE,

    ResizeGripColor = Color3.fromRGB(90, 90, 90),
    ResizeGripTransparency = 0.35,
    ResizeGripHoveredColor = RED_GLOW,
    ResizeGripHoveredTransparency = 0.15,
    ResizeGripActiveColor = RED_GLOW,
    ResizeGripActiveTransparency = 0,

    TextFont = Font.fromEnum(Enum.Font.ArialBold or Enum.Font.SourceSansBold),
    TextSize = 14,
    FrameRounding = 0,
    GrabRounding = 0,
    PopupRounding = 0,
    WindowBorderSize = 2,
    ItemSpacing = Vector2.new(8, 6),
    ItemInnerSpacing = Vector2.new(6, 6),
    WindowPadding = Vector2.new(10, 10),
    FramePadding = Vector2.new(6, 4),
    ScrollbarSize = 6,
    UseScreenGUIs = true,
    IgnoreGuiInset = true,
    ScreenInsets = Enum.ScreenInsets.None,
})
if not themeOk then
    VMaxDiag.fatal("Iris theme error:\n" .. tostring(themeErr))
end

VMaxIsTouch = UserInputService.TouchEnabled and (not UserInputService.MouseEnabled or (workspace.CurrentCamera ~= nil and workspace.CurrentCamera.ViewportSize.X < 1024))

if VMaxIsTouch then
    pcall(Iris.UpdateGlobalConfig, {
        TextSize = 14,
        FramePadding = Vector2.new(7, 5),
        ItemSpacing = Vector2.new(8, 8),
        ItemInnerSpacing = Vector2.new(6, 7),
        WindowPadding = Vector2.new(10, 10),
        WindowResizePadding = Vector2.new(8, 8),
        ScrollbarSize = 10,
        GrabMinSize = 20,
        DisplaySafeAreaPadding = Vector2.new(6, 6),
    })
end

local VMaxToastGui
local VMaxToastOrder = 0

Notify = function(title, content, duration)
    pcall(function()
        if not VMaxToastGui or not VMaxToastGui.Parent then
            local gui = Instance.new("ScreenGui")
            gui.Name = "VMax_Notifications"
            gui:SetAttribute("VMaxGen", _configGen)
            gui.ResetOnSpawn = false
            gui.IgnoreGuiInset = true
            gui.DisplayOrder = 1000
            gui.ZIndexBehavior = Enum.ZIndexBehavior.Global

            local holder = Instance.new("Frame")
            holder.Name = "Holder"
            holder.AnchorPoint = Vector2.new(1, 1)
            holder.Position = UDim2.new(1, -14, 1, -14)
            holder.Size = UDim2.new(0, 300, 1, -28)
            holder.BackgroundTransparency = 1
            holder.Parent = gui

            local layout = Instance.new("UIListLayout")
            layout.FillDirection = Enum.FillDirection.Vertical
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
            layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
            layout.Padding = UDim.new(0, 6)
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            layout.Parent = holder

            local parent = game:FindFirstChild("CoreGui")
            if parent then
                local stale = parent:FindFirstChild("VMax_Notifications")
                if stale then
                    stale:Destroy()
                end
                gui.Parent = parent
                if gui.Parent ~= parent then
                    gui.Parent = nil
                end
            end
            if not gui.Parent then
                local playerGui = LocalPlayer:WaitForChild("PlayerGui")
                local stale = playerGui:FindFirstChild("VMax_Notifications")
                if stale then
                    stale:Destroy()
                end
                gui.Parent = playerGui
            end
            VMaxToastGui = gui
        end

        local holder = VMaxToastGui:FindFirstChild("Holder")
        if not holder then
            return
        end

        local existing = {}
        for _, child in ipairs(holder:GetChildren()) do
            if child:IsA("CanvasGroup") then
                existing[#existing + 1] = child
            end
        end
        if #existing >= 4 then
            for i = 1, #existing - 3 do
                existing[i]:Destroy()
            end
        end

        VMaxToastOrder += 1
        local card = Instance.new("CanvasGroup")
        card.Size = UDim2.new(1, 0, 0, 0)
        card.AutomaticSize = Enum.AutomaticSize.Y
        card.BackgroundColor3 = VANTA_CARD
        card.BackgroundTransparency = 0.03
        card.BorderSizePixel = 0
        card.GroupTransparency = 1
        card.LayoutOrder = VMaxToastOrder
        card.Parent = holder

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 0)
        corner.Parent = card

        local stroke = Instance.new("UIStroke")
        stroke.Color = RED_BORDER
        stroke.Thickness = 1
        stroke.Parent = card

        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, 10)
        padding.PaddingRight = UDim.new(0, 10)
        padding.PaddingTop = UDim.new(0, 7)
        padding.PaddingBottom = UDim.new(0, 7)
        padding.Parent = card

        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Vertical
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 2)
        layout.Parent = card

        local titleLabel = Instance.new("TextLabel")
        titleLabel.Size = UDim2.new(1, 0, 0, 0)
        titleLabel.AutomaticSize = Enum.AutomaticSize.Y
        titleLabel.BackgroundTransparency = 1
        titleLabel.Font = Enum.Font.ArialBold
        titleLabel.TextSize = 13
        titleLabel.TextColor3 = PURE_WHITE
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.Text = tostring(title or "v-max xtreme red")
        titleLabel.LayoutOrder = 1
        titleLabel.Parent = card

        local bodyLabel = Instance.new("TextLabel")
        bodyLabel.Size = UDim2.new(1, 0, 0, 0)
        bodyLabel.AutomaticSize = Enum.AutomaticSize.Y
        bodyLabel.BackgroundTransparency = 1
        bodyLabel.Font = Enum.Font.Arial
        bodyLabel.TextSize = 12
        bodyLabel.TextColor3 = MUTED_WHITE
        bodyLabel.TextXAlignment = Enum.TextXAlignment.Left
        bodyLabel.TextWrapped = true
        bodyLabel.Text = tostring(content or "")
        bodyLabel.LayoutOrder = 2
        bodyLabel.Parent = card

        TweenService:Create(card, TweenInfo.new(0.2), { GroupTransparency = 0 }):Play()
        task.delay(tonumber(duration) or 4, function()
            pcall(function()
                local fade = TweenService:Create(card, TweenInfo.new(0.25), { GroupTransparency = 1 })
                fade:Play()
                fade.Completed:Wait()
                card:Destroy()
            end)
        end)
    end)
end

VMaxApplyIrisBackground = nil
do
    local BG_IMAGE_NAME = "vmax_bg.jpg"

    local VMaxBase64Lookup = {}
    do
        local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        for i = 1, 64 do
            VMaxBase64Lookup[string.byte(alphabet, i)] = i - 1
        end
    end

    local function VMaxBase64Decode(data)
        local length = #data
        local out = table.create((length * 3) // 4)
        local buffer, bits = 0, 0
        for i = 1, length do
            local byte = string.byte(data, i)
            if byte == 61 then
                break
            end
            local value = VMaxBase64Lookup[byte]
            if value then
                buffer = buffer * 64 + value
                bits += 6
                if bits >= 8 then
                    bits -= 8
                    local power = 2 ^ bits
                    out[#out + 1] = string.char(math.floor(buffer / power) % 256)
                    buffer = buffer % power
                end
            end
        end
        return table.concat(out)
    end

    -- VMAX_BG_DATA_START
    local VMaxBgBase64 = table.concat({
        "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",
    })
    -- VMAX_BG_DATA_END

    local VMaxBgAsset = nil
    local VMaxBgApplied = false
    local VMaxFrameStyled = false
    local VMaxBgWaitStart = os.clock()

    local function VMaxLoadBackground()
        local ok, asset = pcall(function()
            if not (writefile and getcustomasset) then
                return nil
            end
            local needsWrite = true
            if isfile and isfile(BG_IMAGE_NAME) then
                local sizeOk, size = pcall(function()
                    return #readfile(BG_IMAGE_NAME)
                end)
                needsWrite = not (sizeOk and type(size) == "number" and size > 1024)
            end
            if needsWrite then
                writefile(BG_IMAGE_NAME, VMaxBase64Decode(VMaxBgBase64))
            end
            return getcustomasset(BG_IMAGE_NAME)
        end)
        if ok and type(asset) == "string" and asset ~= "" then
            return asset
        end
        return nil
    end

    task.spawn(function()
        local asset = VMaxLoadBackground()
        if asset then
            VMaxBgAsset = asset
        end
    end)

    VMaxApplyIrisBackground = function(windowWidget)
        if VMaxBgApplied and VMaxFrameStyled then
            return
        end
        local gui = windowWidget and windowWidget.Instance
        if not gui then
            return
        end
        local button = gui:FindFirstChild("WindowButton")
        if not button then
            return
        end

        local content = button:FindFirstChild("Content")
        local titleBar = content and content:FindFirstChild("TitleBar")
        local container = content and content:FindFirstChild("WindowContainer")

        if not VMaxFrameStyled then
            VMaxFrameStyled = true
            pcall(function()
                if content then
                    local accent = Instance.new("Frame")
                    accent.Name = "VMaxTitleAccent"
                    accent.Size = UDim2.new(1, 0, 0, 2)
                    accent.Position = UDim2.new(0, 0, 0, 0)
                    accent.BackgroundColor3 = RED_GLOW
                    accent.BorderSizePixel = 0
                    accent.ZIndex = 60
                    accent.Parent = content

                    local rule = Instance.new("Frame")
                    rule.Name = "VMaxTitleRule"
                    rule.AnchorPoint = Vector2.new(0, 1)
                    rule.Size = UDim2.new(1, 0, 0, 1)
                    rule.Position = UDim2.new(0, 0, 1, 0)
                    rule.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
                    rule.BorderSizePixel = 0
                    rule.ZIndex = 60
                    rule.Parent = content
                end
            end)
        end

        if VMaxBgApplied then
            return
        end

        if not VMaxBgAsset then
            -- no custom asset support / decode failed: restore a solid window background
            if os.clock() - VMaxBgWaitStart > 8 then
                if container then
                    container.BackgroundTransparency = 0.06
                end
                VMaxBgApplied = true
            end
            return
        end

        VMaxBgApplied = true
        _G._417_window = gui

        pcall(function()
            local windowCorner = Instance.new("UICorner")
            windowCorner.CornerRadius = UDim.new(0, 0)
            windowCorner.Parent = button

            if titleBar then
                local titleCorner = Instance.new("UICorner")
                titleCorner.CornerRadius = UDim.new(0, 0)
                titleCorner.Parent = titleBar
            end

            if container then
                container.BackgroundTransparency = 1
            end

            local img = Instance.new("ImageLabel")
            img.Name = "VMaxBgImage"
            img.Size = UDim2.fromScale(1, 1)
            img.BackgroundTransparency = 1
            img.BorderSizePixel = 0
            img.Image = VMaxBgAsset
            img.ImageTransparency = 0
            img.ScaleType = Enum.ScaleType.Stretch
            img.ZIndex = 0
            img.Active = false
            img.Parent = button

            local imgCorner = Instance.new("UICorner")
            imgCorner.CornerRadius = UDim.new(0, 0)
            imgCorner.Parent = img

            local tint = Instance.new("Frame")
            tint.Name = "VMaxBgTint"
            tint.Size = UDim2.fromScale(1, 1)
            tint.BackgroundColor3 = VANTA_BG
            tint.BackgroundTransparency = 0.45
            tint.BorderSizePixel = 0
            tint.ZIndex = 0
            tint.Parent = img

            local tintCorner = Instance.new("UICorner")
            tintCorner.CornerRadius = UDim.new(0, 0)
            tintCorner.Parent = tint
        end)
    end
end
end

local BuildVMaxUI
VMaxTrack(Iris:Connect(function()
    if VMaxDiag.buildBroken or not BuildVMaxUI then
        return
    end
    local ok, err = pcall(BuildVMaxUI)
    if not ok then
        VMaxDiag.buildBroken = true
        VMaxDiag.fatal("UI build error:\n" .. tostring(err))
    end
end))

local ParryLocked, ParryCooldownActive, ParryProcessing, EnableSwordChanger, DisableSwordChanger, EnableExplosionChanger, DisableExplosionChanger, HatSpoofer, ApplyHatAccessory, EnableHatSpoofer, DisableHatSpoofer, UpdateWinstreakDisplay, EnableWinstreakSpoofer, DisableWinstreakSpoofer, UpdateKorbloxHeadless, StartNoRender, StopNoRender, ApplyFPSBoost, AntiLagTick, MakeDraggable, MainFrame, SetButtonActive, StatusBtn, StatusLabel, spamActive, SpamAcc, ToggleSpam, TriggerSpamAnimation, ballStats, GetBallSpeed, SpeedFrame, SpeedLabel, TogglePeptideFromKeybind, Connections, BallHelper, CurrentTarget, Ball_Zoomies_Cache, Tracked_Ball, Real_Ball_Position, linear_predict, Snapshot, IsInClash, BallSpeedRows, BallSpeedPeaks, UpdateBallSpeedHUD
do
local SwordAPI = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SwordAPI")
local Achaotic_SwordAPI = SwordAPI
pcall(function()
    local old = (getthreadidentity and getthreadidentity()) or 2
    if setthreadidentity then pcall(setthreadidentity, 2) end
    Achaotic_SwordAPI = require(ReplicatedStorage.Shared.SwordAPI)
    if setthreadidentity then pcall(setthreadidentity, old) end
end)
local Achaotic_SwordInstances
pcall(function()
    local old = (getthreadidentity and getthreadidentity()) or 2
    if setthreadidentity then pcall(setthreadidentity, 2) end
    Achaotic_SwordInstances = require(ReplicatedStorage.Shared.ReplicatedInstances.Swords)
    if setthreadidentity then pcall(setthreadidentity, old) end
end)
local AnimationController
pcall(function()
    local old = (getthreadidentity and getthreadidentity()) or 2
    if setthreadidentity then pcall(setthreadidentity, 2) end
    AnimationController = require(ReplicatedStorage.Controllers.AnimationController)
    if setthreadidentity then pcall(setthreadidentity, old) end
end)
local ReplionDATA
pcall(function()
    local old = (getthreadidentity and getthreadidentity()) or 2
    if setthreadidentity then pcall(setthreadidentity, 2) end
    local Replion = require(ReplicatedStorage.Packages.Replion)
    ReplionDATA = Replion.Client:WaitReplion("Data")
    if setthreadidentity then pcall(setthreadidentity, old) end
end)

local AnimationFixService = { Cache = {} }
local function GetParryCD() return 0 end
local function StopAnimation(animationtrack)
    local StopFadeTime = animationtrack:GetAttribute("StopFadeTime")
    animationtrack:Stop(StopFadeTime)
end

local function RegisterAnimTrack(track)
    if not track then return end
    _G._417_animTracks = _G._417_animTracks or {}
    local tracks = _G._417_animTracks
    for _, existing in ipairs(tracks) do
        if existing == track then return end
    end
    tracks[#tracks + 1] = track
    while #tracks > 8 do
        table.remove(tracks, 1)
    end
end

local function PlayGrabAnimation(animationtrack)
    local timesParried = ReplionDATA and ReplionDATA:Get("timesParried") or 0
    local IsVaild = (timesParried and timesParried >= 0 and timesParried <= 4) and true or false
    local PlayFadeTime = IsVaild and 0.05 or animationtrack:GetAttribute("PlayFadeTime")
    local PlayWeight = IsVaild and 1 or animationtrack:GetAttribute("PlayWeight")
    local PlaySpeed = IsVaild and (timesParried / 5 + 1) or animationtrack:GetAttribute("PlaySpeed")
    animationtrack:Play(PlayFadeTime, PlayWeight, PlaySpeed)
end

local function GetParryAnimation(swordName)
    local character = LocalPlayer.Character
    if not character then return nil end
    local cacheKey = swordName or ""
    if AnimationFixService.Cache[cacheKey] then return AnimationFixService.Cache[cacheKey] end
    local animationType = "Default"
    local swordType = "Single"
    if swordName and swordName ~= "" and Achaotic_SwordInstances then
        local ok, swordData = pcall(function() return Achaotic_SwordInstances:GetSword(swordName) end)
        if ok and swordData and type(swordData) == "table" then
            animationType = swordData.AnimationType or animationType
            swordType = swordData.SwordType or swordType
        end
    end
    local animation
    if Achaotic_SwordAPI and type(Achaotic_SwordAPI.GetAnimations) == "function" then
        local ok, animations = pcall(function()
            return Achaotic_SwordAPI:GetAnimations(character, {"Parry", "GrabParry"}, animationType, swordType)
        end)
        if ok and type(animations) == "table" then
            for _, anim in pairs(animations) do
                if typeof(anim) == "Instance" then animation = anim break end
            end
        end
    end
    if not animation then
        local apiModule = ReplicatedStorage.Shared:FindFirstChild("SwordAPI")
        local collection = apiModule and apiModule:FindFirstChild("Collection")
        local defaultCollection = collection and collection:FindFirstChild("Default")
        if defaultCollection then
            animation = defaultCollection:FindFirstChild("GrabParry") or defaultCollection:FindFirstChild("Grab")
        end
    end
    AnimationFixService.Cache[cacheKey] = animation
    return animation
end

ParryLocked = false
ParryCooldownActive = false
ParryProcessing = false
local ParryM1Stop = false

do
    local cdGuard = _G._417_cdGuard
    if not cdGuard then
        cdGuard = {
            failedAt = 0,
            lastAttemptAt = 0,
            pendingToken = 0,
            handledBall = nil,
            handledAt = 0,
            lastFallbackAt = 0,
            parryingLast = nil,
            trackedChar = nil,
            parryConn = nil,
        }
        _G._417_cdGuard = cdGuard
    end
    cdGuard.failedAt = 0
    cdGuard.lastAttemptAt = 0
    cdGuard.pendingToken = cdGuard.pendingToken + 1
    cdGuard.handledBall = nil
    cdGuard.handledAt = 0
    cdGuard.lastFallbackAt = 0
    cdGuard.markAttempt = function()
        local cd = _G._417_cdGuard
        local attemptAt = os.clock()
        cd.lastAttemptAt = attemptAt
        cd.pendingToken = cd.pendingToken + 1
        task.delay(0.25, function()
            local current = _G._417_cdGuard
            local success = _G._417_parrySuccessAt
            if success and success >= attemptAt then return end
            current.failedAt = os.clock()
        end)
    end
end

local function PlayParry_Animation()
    if not config.animfix then return end
    if isInLobby() or not is_player_alive_and_in_alive() then return end
    local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return end
    local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:FindFirstChild("Animator")
    if not animator then return end
    local currentSword = nil
    if config.sword_changer and config.sword_name ~= "" then
        currentSword = config.sword_name
    else
        local character = LocalPlayer.Character
        if not character then return end
        currentSword = character:GetAttribute("CurrentlyEquippedSword")
    end
    local animation = GetParryAnimation(currentSword)
    if not animation then
        local apiModule = ReplicatedStorage.Shared:FindFirstChild("SwordAPI")
        local collection = apiModule and apiModule:FindFirstChild("Collection")
        local defaultCollection = collection and collection:FindFirstChild("Default")
        if defaultCollection then
            animation = defaultCollection:FindFirstChild("GrabParry") or defaultCollection:FindFirstChild("Grab")
        end
        if not animation then return end
    end
    if AnimationController then
        for _, track in pairs(AnimationController:GetPlayingAnimationTracks(animator)) do
            if track:GetAttribute("SuccessParry") then pcall(StopAnimation, track) end
        end
        local ok, GrabParry = pcall(function() return AnimationController:LoadAnimation(animator, animation, true) end)
        if ok and GrabParry then
            RegisterAnimTrack(GrabParry)
            PlayGrabAnimation(GrabParry)
        end
    else
        local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
        if ok and track then
            track.Priority = Enum.AnimationPriority.Action4
            RegisterAnimTrack(track)
            track:Play(0, 1, 1)
        end
    end
end

local function SpamParry_Animation()
    if not config.animfix then return end
    if isInLobby() or not is_player_alive_and_in_alive() then return end
    if ParryProcessing or ParryCooldownActive or ParryM1Stop then return end
    ParryProcessing = true
    ParryCooldownActive = true
    PlayParry_Animation()
    local ParryCD = GetParryCD()
    task.delay(ParryCD, function()
        ParryCooldownActive = false
        task.wait(math.max(0.1, 0.3 - ParryCD))
        if not ParryLocked then ParryProcessing = false end
    end)
end

local lastAnimTime = 0
local ANIM_INTERVAL = 0.03

TriggerSpamAnimation = function()
    if isInLobby() and not hasBallAnywhere() then return end
    if config.animfix then
        local now = os.clock()
        if now - lastAnimTime >= ANIM_INTERVAL then
            lastAnimTime = now
            SpamParry_Animation()
        end
    end
end

pcall(function()
    local m1StopRemote = ReplicatedStorage.Remotes:FindFirstChild("M1Stop")
    if m1StopRemote then
        VMaxTrack(m1StopRemote.Event:Connect(function(value) ParryM1Stop = value end))
    end
end)

pcall(function()
    VMaxTrack(ReplicatedStorage.Remotes.ParrySuccess.OnClientEvent:Connect(function()
        _G._417_parrySuccessAt = os.clock()
        _G._417_lastParrySuccessBall = _G._417_lastParryBall
        _G._417_lastParrySuccessAt = _G._417_parrySuccessAt
        local cd = _G._417_cdGuard
        if cd then
            cd.failedAt = 0
            cd.pendingToken = cd.pendingToken + 1
        end
        if not config.animfix then return end
        ParryProcessing = false
        ParryCooldownActive = false
        task.spawn(function()
            ParryLocked = true
            task.wait(0.3)
            ParryLocked = false
        end)
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        local animator = humanoid:FindFirstChildOfClass("Animator") or humanoid:FindFirstChild("Animator")
        if not animator then return end
        if AnimationController then
            for _, track in pairs(AnimationController:GetPlayingAnimationTracks(animator)) do
                if track:GetAttribute("GrabParry") then pcall(StopAnimation, track) end
            end
        end
    end))
end)

do
    local function HookParryCooldownTracker(character)
        local cd = _G._417_cdGuard
        if not cd or not character or cd.trackedChar == character then return end
        if cd.parryConn then
            pcall(function() cd.parryConn:Disconnect() end)
            cd.parryConn = nil
        end
        cd.trackedChar = character
        cd.failedAt = 0
        cd.handledBall = nil
        cd.parryingLast = character:GetAttribute("Parrying")
        cd.parryConn = character:GetAttributeChangedSignal("Parrying"):Connect(function()
            local value = character:GetAttribute("Parrying")
            if value == true and _G._417_parryWindow then _G._417_parryWindow() end
            local state = _G._417_cdGuard
            if not state then return end
            if state.parryingLast == true and value == false then
                local success = _G._417_parrySuccessAt
                if not success or os.clock() - success >= 0.75 then
                    state.failedAt = os.clock()
                end
            elseif value == true or value == nil then
                state.failedAt = 0
            end
            state.parryingLast = value
        end)
    end
    HookParryCooldownTracker(LocalPlayer.Character)
    VMaxTrack(LocalPlayer.CharacterAdded:Connect(HookParryCooldownTracker))
end

local Skin_State = {
    Initialized = false,
    Enabled = false,
    ApplyingSword = false,
    Renderer = nil,
    Controller = nil,
    SwordModel = "",
    SwordAnimations = "",
    SwordFX = "",
    SlashName = "SlashEffect",
    Installed = {},
    HookedFuncs = {},
    ConnEquipAttr = nil,
    ConnCharAdded = nil,
}

local function Skin_Refresh_Slash()
    local FXName = (Skin_State.SwordFX ~= "" and Skin_State.SwordFX) or Skin_State.SwordModel
    local Renderer = Skin_State.Renderer or Achaotic_SwordInstances
    if FXName ~= "" and Renderer and type(Renderer.GetSword) == "function" then
        local OK, Slash = pcall(function() return Renderer:GetSword(FXName) end)
        Skin_State.SlashName = (OK and Slash and Slash.SlashName) or "SlashEffect"
    else
        Skin_State.SlashName = "SlashEffect"
    end
end

local function Skin_Set_Sword()
    if not Skin_State.Enabled or Skin_State.ApplyingSword then return end
    if Skin_State.SwordModel == "" or not LocalPlayer.Character then return end
    local char = LocalPlayer.Character
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end

    Skin_State.ApplyingSword = true
    local Renderer = Skin_State.Renderer or Achaotic_SwordInstances

    pcall(function()
        if Renderer and type(rawget(Renderer, "EquipSwordTo")) == "function" then
            local Func = rawget(Renderer, "EquipSwordTo")
            if type(getupvalues) == "function" and type(setupvalue) == "function" then
                local Ups = getupvalues(Func)
                for i = 1, #Ups do
                    if type(Ups[i]) == "boolean" then
                        setupvalue(Func, i, false)
                        break
                    end
                end
            end
        end
    end)

    pcall(function()
        if Renderer and type(Renderer.EquipSwordTo) == "function" then
            Renderer:EquipSwordTo(char, Skin_State.SwordModel)
        end
    end)

    pcall(function()
        char:SetAttribute("CurrentlyEquippedSword", Skin_State.SwordModel)
    end)

    local Controller = Skin_State.Controller
    if Controller then
        pcall(function()
            if type(Controller.SetSword) == "function" then
                Controller:SetSword(Skin_State.SwordAnimations ~= "" and Skin_State.SwordAnimations or Skin_State.SwordModel)
            end
            local TargetSword = Skin_State.SwordFX ~= "" and Skin_State.SwordFX or Skin_State.SwordModel
            if Controller.currentSword ~= nil then Controller.currentSword = TargetSword end
            if Controller.SwordFX ~= nil then Controller.SwordFX = TargetSword end
        end)
    end

    pcall(function()
        local TargetSword = Skin_State.SwordFX ~= "" and Skin_State.SwordFX or Skin_State.SwordModel
        local rem = ReplicatedStorage.Remotes:FindFirstChild("FireSwordInfo")
        if rem and rem:IsA("RemoteEvent") and TargetSword ~= "" then
            rem:FireServer(TargetSword)
        end
    end)

    Skin_State.ApplyingSword = false
    _G._417_swordSpoofed = Skin_State.SwordModel

    local expected = Skin_State.SwordAnimations ~= "" and Skin_State.SwordAnimations or Skin_State.SwordModel
    task.delay(0.7, function()
        if not Skin_State.Enabled or Skin_State.ApplyingSword then return end
        local current = Skin_State.SwordAnimations ~= "" and Skin_State.SwordAnimations or Skin_State.SwordModel
        if current ~= expected then return end
        local Controller = Skin_State.Controller
        if Controller and type(Controller.SetSword) == "function" then
            pcall(function() Controller:SetSword(expected) end)
        end
    end)
end

local function Skin_Hook_Remotes()
    if type(getconnections) ~= "function" then return end
    for _, RemoteName in ipairs({ "ParrySuccessAll", "ParryAttempt", "ParrySuccess", "PlaySound", "PlayVisuals" }) do
        local Remote = ReplicatedStorage.Remotes:FindFirstChild(RemoteName)
        if Remote and Remote:IsA("RemoteEvent") then
            local Installed = Skin_State.Installed[RemoteName]
            if Installed then
                for i = #Installed, 1, -1 do
                    if not Installed[i].Orig.Connected then
                        pcall(function() Installed[i].Wrap:Disconnect() end)
                        Skin_State.HookedFuncs[Installed[i].OrigFn] = nil
                        Skin_State.HookedFuncs[Installed[i].WrapFn] = nil
                        table.remove(Installed, i)
                    end
                end
            end
            local OK, Conns = pcall(getconnections, Remote.OnClientEvent)
            if OK and type(Conns) == "table" then
                for _, Connection in ipairs(Conns) do
                    local Func = Connection.Function
                    if Func and not Skin_State.HookedFuncs[Func] then
                        Skin_State.HookedFuncs[Func] = true
                        pcall(function() Connection:Disable() end)
                        local TargetFunc = Func
                        local OurFunc = function(...)
                            local Args = { ... }
                            local IsLocal = false
                            for _, Arg in ipairs(Args) do
                                if tostring(Arg) == LocalPlayer.Name or (typeof(Arg) == "Instance" and (Arg == LocalPlayer.Character or Arg == LocalPlayer)) then
                                    IsLocal = true
                                    break
                                end
                            end
                            if IsLocal and Skin_State.Enabled and Skin_State.SwordModel ~= "" then
                                local FXSword = (Skin_State.SwordFX ~= "" and Skin_State.SwordFX) or Skin_State.SwordModel
                                Skin_Refresh_Slash()
                                local SwordFound, SlashFound = false, false
                                for i, Arg in ipairs(Args) do
                                    if type(Arg) == "string" then
                                        if FXSword ~= "" and not SlashFound and (Arg:match("Slash") or Arg == "Default" or Arg:match("Effect")) then
                                            Args[i] = Skin_State.SlashName
                                            SlashFound = true
                                        elseif FXSword ~= "" and not SwordFound then
                                            local IsSword = false
                                            pcall(function()
                                                if ReplicatedStorage.Shared.ReplicatedInstances.Swords:FindFirstChild(Arg) then IsSword = true end
                                            end)
                                            if IsSword or Arg == LocalPlayer:GetAttribute("CurrentlyEquippedSword") then
                                                Args[i] = FXSword
                                                SwordFound = true
                                            end
                                        end
                                    end
                                end
                                if FXSword ~= "" and not SlashFound and type(Args[1]) == "string" then
                                    Args[1] = Skin_State.SlashName
                                end
                                if FXSword ~= "" and not SwordFound and type(Args[3]) == "string" then
                                    Args[3] = FXSword
                                end
                            end
                            if setthreadidentity then pcall(setthreadidentity, 2) end
                            pcall(TargetFunc, unpack(Args))
                        end
                        Skin_State.HookedFuncs[OurFunc] = true
                        local Entry = { Orig = Connection, OrigFn = Func, WrapFn = OurFunc }
                        Entry.Wrap = VMaxTrack(Remote.OnClientEvent:Connect(OurFunc))
                        Skin_State.Installed[RemoteName] = Skin_State.Installed[RemoteName] or {}
                        table.insert(Skin_State.Installed[RemoteName], Entry)
                    end
                end
            end
        end
    end
end

local function BindSkinCharacterWatchers()
    if Skin_State.ConnEquipAttr then
        Skin_State.ConnEquipAttr:Disconnect()
        Skin_State.ConnEquipAttr = nil
    end
    local char = LocalPlayer.Character
    if char then
        Skin_State.ConnEquipAttr = VMaxTrack(char:GetAttributeChangedSignal("CurrentlyEquippedSword"):Connect(function()
            if not Skin_State.Enabled or Skin_State.ApplyingSword or Skin_State.SwordModel == "" then return end
            local cur = char:GetAttribute("CurrentlyEquippedSword")
            if cur ~= Skin_State.SwordModel then
                task.defer(function()
                    if Skin_State.Enabled and not Skin_State.ApplyingSword and LocalPlayer.Character == char then
                        Skin_Set_Sword()
                    end
                end)
            end
        end))
    end
end

local function Skin_Initialize()
    if Skin_State.Initialized then
        Skin_Hook_Remotes()
        BindSkinCharacterWatchers()
        return
    end
    Skin_State.Initialized = true
    pcall(function()
        local Renderer = Achaotic_SwordInstances or require(ReplicatedStorage:WaitForChild("Shared", 5):WaitForChild("ReplicatedInstances", 5):WaitForChild("Swords", 5))
        Skin_State.Renderer = Renderer
        Achaotic_SwordInstances = Achaotic_SwordInstances or Renderer
    end)

    task.spawn(function()
        local Attempts = 0
        while not Skin_State.Controller and Attempts < 25 do
            task.wait(0.25)
            Attempts += 1
            if type(getconnections) == "function" then
                local OK2, Conns = pcall(getconnections, ReplicatedStorage.Remotes.FireSwordInfo.OnClientEvent)
                if OK2 and Conns then
                    for _, Connection in ipairs(Conns) do
                        if Connection.Function and type(islclosure) == "function" and islclosure(Connection.Function) then
                            local OK3, Ups = pcall(getupvalues, Connection.Function)
                            if OK3 and #Ups == 1 and type(Ups[1]) == "table" then
                                Skin_State.Controller = Ups[1]
                                break
                            end
                        end
                    end
                end
            end
        end
    end)

    Skin_Hook_Remotes()
    BindSkinCharacterWatchers()

    if not Skin_State.ConnCharAdded then
        Skin_State.ConnCharAdded = VMaxTrack(LocalPlayer.CharacterAdded:Connect(function()
            task.wait(0.6)
            BindSkinCharacterWatchers()
            if Skin_State.Enabled and Skin_State.SwordModel ~= "" then
                Skin_Refresh_Slash()
                Skin_Set_Sword()
            end
        end))
    end
end

local function Skin_Uninstall()
    Skin_State.Enabled = false
    if Skin_State.ConnEquipAttr then
        pcall(function() Skin_State.ConnEquipAttr:Disconnect() end)
        Skin_State.ConnEquipAttr = nil
    end
    if Skin_State.ConnCharAdded then
        pcall(function() Skin_State.ConnCharAdded:Disconnect() end)
        Skin_State.ConnCharAdded = nil
    end
    for _, Entries in pairs(Skin_State.Installed) do
        for _, Entry in ipairs(Entries) do
            pcall(function()
                if Entry.Wrap then Entry.Wrap:Disconnect() end
            end)
            pcall(function()
                if Entry.Orig then Entry.Orig:Enable() end
            end)
            Skin_State.HookedFuncs[Entry.OrigFn] = nil
            Skin_State.HookedFuncs[Entry.WrapFn] = nil
        end
    end
    Skin_State.Installed = {}
    Skin_State.HookedFuncs = {}
    Skin_State.Initialized = false
    Skin_State.Controller = nil
    Skin_State.SwordModel = ""
    Skin_State.SwordAnimations = ""
    Skin_State.SwordFX = ""
end

local function Sync_Skin_Changer(enabled, swordName)
    if enabled ~= nil then
        Skin_State.Enabled = enabled and true or false
    end
    if swordName ~= nil then
        local Name = tostring(swordName or "")
        if Name ~= "" then
            Skin_State.SwordModel = Name
            Skin_State.SwordAnimations = Name
            Skin_State.SwordFX = Name
            Skin_Refresh_Slash()
        end
    end
    if Skin_State.Enabled then
        Skin_Initialize()
        if Skin_State.SwordModel ~= "" then
            task.defer(function()
                Skin_Refresh_Slash()
                Skin_Set_Sword()
            end)
        end
    end
end

local SwordChanger = {
    enabled = false,
    swordName = "",
    originalSword = nil,
}

-- The game tags the sword model it actually equipped with _equippedSword and
-- its name is what the player sees. SwordSkins.CurrentlySelected is only
-- inventory data and can disagree with the equipped sword, so it is never used
-- as the restore target.
local function GetEquippedSwordName()
    local char = LocalPlayer.Character
    if not char then return nil end
    local ok, models = pcall(function()
        return char:QueryDescendants(">Model[$_equippedSword]")
    end)
    if ok and type(models) == "table" then
        for _, model in ipairs(models) do
            if model and type(model.Name) == "string" and model.Name ~= "" then
                return model.Name
            end
        end
    end
    local attr = char:GetAttribute("CurrentlyEquippedSword")
    if type(attr) == "string" and attr ~= "" then
        return attr
    end
    local controller = Skin_State.Controller
    local current = controller and controller.CharacterSword
    if type(current) == "string" and current ~= "" then
        return current
    end
    return nil
end

local function GetOriginalSwordName()
    local spoofed = _G._417_swordSpoofed
    local equipped = GetEquippedSwordName()
    if type(equipped) == "string" and equipped ~= "" and equipped ~= spoofed then
        return equipped
    end
    local cached = _G._417_swordOriginal
    if type(cached) == "string" and cached ~= "" and cached ~= spoofed then
        return cached
    end
    return nil
end

EnableSwordChanger = function(name)
    if type(name) ~= "string" or name == "" then return end
    if SwordChanger.enabled and SwordChanger.swordName == name then return end
    if not SwordChanger.enabled then
        local original = GetOriginalSwordName()
        if not original then
            SwordChanger.swordName = name
            task.spawn(function()
                for _ = 1, 40 do
                    task.wait(0.25)
                    if SwordChanger.enabled or SwordChanger.swordName ~= name then return end
                    local retryOriginal = GetOriginalSwordName()
                    if retryOriginal then
                        SwordChanger.originalSword = retryOriginal
                        _G._417_swordOriginal = retryOriginal
                        SwordChanger.enabled = true
                        Sync_Skin_Changer(true, name)
                        return
                    end
                end
                if SwordChanger.swordName == name then SwordChanger.swordName = "" end
            end)
            return
        end
        SwordChanger.originalSword = original
        _G._417_swordOriginal = original
    end
    SwordChanger.enabled = true
    SwordChanger.swordName = name
    task.spawn(function()
        if SwordChanger.enabled and SwordChanger.swordName == name then
            Sync_Skin_Changer(true, name)
        end
    end)
end

DisableSwordChanger = function()
    local wasEnabled = SwordChanger.enabled
    local restore = SwordChanger.originalSword or _G._417_swordOriginal
    if type(restore) ~= "string" or restore == "" then restore = nil end
    local hadPending = restore ~= nil
    SwordChanger.enabled = false
    Sync_Skin_Changer(false, nil)
    if (wasEnabled or hadPending) and restore and restore ~= "" then
        local char = LocalPlayer.Character
        if char then
            Skin_State.ApplyingSword = true
            pcall(function()
                if Achaotic_SwordInstances and type(Achaotic_SwordInstances.EquipSwordTo) == "function" then
                    Achaotic_SwordInstances:EquipSwordTo(char, restore)
                end
                char:SetAttribute("CurrentlyEquippedSword", restore)
                local rem = ReplicatedStorage.Remotes:FindFirstChild("FireSwordInfo")
                if rem and rem:IsA("RemoteEvent") then
                    rem:FireServer(restore)
                end
                _G._417_swordOriginal = nil
                _G._417_swordSpoofed = nil
            end)
            Skin_State.ApplyingSword = false
        else
            _G._417_swordOriginal = restore
        end
    else
        _G._417_swordOriginal = nil
        _G._417_swordSpoofed = nil
    end
    SwordChanger.swordName = ""
    SwordChanger.originalSword = nil
    Skin_Uninstall()
end

_G._417_disableSwordChanger = DisableSwordChanger
_G._417_enableSwordChanger = EnableSwordChanger
RegisterCleanup(DisableSwordChanger)

local ExplosionChanger = {
    enabled = false,
    name = "",
    module = nil,
    original = nil,
    hook = nil,
    prefetchTried = {},
}

local function Explosion_GetModule()
    if ExplosionChanger.module then return ExplosionChanger.module end
    local ok, mod = pcall(function()
        local old = (getthreadidentity and getthreadidentity()) or 2
        if setthreadidentity then pcall(setthreadidentity, 2) end
        local m = require(ReplicatedStorage.Controllers.VFXController)
        if setthreadidentity then pcall(setthreadidentity, old) end
        return m
    end)
    if ok and type(mod) == "table" and type(mod.PlayExplosion) == "function" then
        ExplosionChanger.module = mod
        return mod
    end
    return nil
end

local function Explosion_IsLocal(a, k)
    local char = LocalPlayer.Character
    if a ~= nil then
        return a == LocalPlayer or a == char
    end
    return k ~= nil and k == char
end

local function Explosion_InstallHook()
    local mod = Explosion_GetModule()
    if not mod then return false end
    if ExplosionChanger.original then return true end
    ExplosionChanger.original = mod.PlayExplosion
    ExplosionChanger.hook = function(l, K, p, E, k, a, d, ...)
        local original = ExplosionChanger.original
        if not original then return end
        local chosen = ExplosionChanger.name
        if ExplosionChanger.enabled and chosen ~= "" and chosen ~= K and Explosion_IsLocal(a, k) then
            return original(l, chosen, p, E, k, a, d, ...)
        end
        return original(l, K, p, E, k, a, d, ...)
    end
    mod.PlayExplosion = ExplosionChanger.hook
    return true
end

local function Explosion_ResolveName(raw)
    if type(raw) ~= "string" or raw == "" then return nil end
    local list = {}
    local misc = ReplicatedStorage:FindFirstChild("Misc")
    local data = misc and misc:FindFirstChild("DataExplosions")
    if data then
        for _, child in ipairs(data:GetChildren()) do
            list[#list + 1] = child.Name
        end
    end
    if #list == 0 then return raw end
    local lower = raw:lower()
    for _, name in ipairs(list) do
        if name:lower() == lower then return name end
    end
    for _, name in ipairs(list) do
        if name:lower():find(lower, 1, true) then return name end
    end
    return nil
end

local function Explosion_Prefetch(name)
    if name == "" or ExplosionChanger.prefetchTried[name] then return end
    ExplosionChanger.prefetchTried[name] = true
    task.spawn(function()
        local ok = pcall(function()
            local old = (getthreadidentity and getthreadidentity()) or 2
            if setthreadidentity then pcall(setthreadidentity, 2) end
            local mod = require(ReplicatedStorage.Shared.ReplicatedInstances.Explosions)
            if setthreadidentity then pcall(setthreadidentity, old) end
            if type(mod) == "table" and type(mod.GetInstance) == "function" then
                mod:GetInstance(name)
            end
        end)
        if not ok then ExplosionChanger.prefetchTried[name] = nil end
    end)
end

EnableExplosionChanger = function(name)
    if type(name) ~= "string" or name == "" then return false end
    local resolved = Explosion_ResolveName(name)
    if not resolved then return false end
    name = resolved
    if ExplosionChanger.enabled and ExplosionChanger.name == name then return true end
    ExplosionChanger.enabled = true
    ExplosionChanger.name = name
    Explosion_Prefetch(name)
    task.spawn(function()
        for _ = 1, 20 do
            if not ExplosionChanger.enabled or ExplosionChanger.name ~= name then return end
            if Explosion_InstallHook() then return end
            task.wait(0.5)
        end
    end)
    return true
end

DisableExplosionChanger = function()
    ExplosionChanger.enabled = false
    ExplosionChanger.name = ""
    local mod = ExplosionChanger.module
    if mod and ExplosionChanger.hook and mod.PlayExplosion == ExplosionChanger.hook then
        mod.PlayExplosion = ExplosionChanger.original
    end
    ExplosionChanger.original = nil
    ExplosionChanger.hook = nil
end

_G._417_explosionChanger = ExplosionChanger
_G._417_enableExplosion = EnableExplosionChanger
_G._417_disableExplosion = DisableExplosionChanger
RegisterCleanup(DisableExplosionChanger)

HatSpoofer = {
    enabled = false,
    accessoryId = nil,
    connCharAdded = nil,
}

local function ParseAccessoryId(raw)
    local str = tostring(raw or ""):match("^%s*(.-)%s*$")
    if str == "" then return nil end
    local idStr = str:match("(%d+)")
    return idStr and tonumber(idStr) or nil
end

local function WeldHatToCharacter(accessory, character)
    if not accessory or not character then return end
    local handle = accessory:FindFirstChild("Handle")
    if not handle or not handle:IsA("BasePart") then return end

    handle.Anchored = false
    handle.CanCollide = false
    handle.Massless = true

    for _, child in ipairs(handle:GetChildren()) do
        if child:IsA("Weld") or child:IsA("WeldConstraint") or child:IsA("Motor6D") then
            child:Destroy()
        end
    end

    local attachment = handle:FindFirstChildOfClass("Attachment")
    if attachment then
        local targetAtt = character:FindFirstChild(attachment.Name, true)
        if targetAtt and targetAtt:IsA("Attachment") and targetAtt.Parent and targetAtt.Parent:IsA("BasePart") then
            local weld = Instance.new("Weld")
            weld.Name = "VMax_HatWeld"
            weld.Part0 = handle
            weld.Part1 = targetAtt.Parent
            weld.C0 = attachment.CFrame
            weld.C1 = targetAtt.CFrame
            weld.Parent = handle
            return
        end
    end

    local head = character:FindFirstChild("Head")
    if head and head:IsA("BasePart") then
        local weld = Instance.new("Weld")
        weld.Name = "VMax_HatWeld"
        weld.Part0 = handle
        weld.Part1 = head
        weld.C0 = CFrame.new(0, -0.55, 0)
        weld.Parent = handle
    end
end

local function ClearSpoofedHats(character)
    if not character then return end
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Accoutrement") and child:GetAttribute("VMaxSpoofedHat") then
            child:Destroy()
        end
    end
end

local function LoadAccessoryFromId(assetId)
    local loaded = nil
    pcall(function()
        if InsertService and type(InsertService.LoadLocalAsset) == "function" then
            loaded = InsertService:LoadLocalAsset("rbxassetid://" .. tostring(assetId))
        end
    end)
    if not loaded then
        pcall(function()
            if InsertService and type(InsertService.LoadAsset) == "function" then
                loaded = InsertService:LoadAsset(tonumber(assetId))
            end
        end)
    end
    if not loaded then return nil end

    if loaded:IsA("Accoutrement") then
        return loaded
    end

    local found = loaded:FindFirstChildWhichIsA("Accoutrement", true)
    if found then
        local cloned = found:Clone()
        loaded:Destroy()
        return cloned
    end

    loaded:Destroy()
    return nil
end

ApplyHatAccessory = function(character, assetId)
    if not character or not assetId then return false end
    local hum = character:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end

    ClearSpoofedHats(character)

    local acc = LoadAccessoryFromId(assetId)
    if not acc then return false end

    acc.Name = "VMax_Hat_" .. tostring(assetId)
    acc:SetAttribute("VMaxSpoofedHat", true)

    pcall(function()
        hum:AddAccessory(acc)
    end)
    if acc.Parent ~= character then
        acc.Parent = character
    end
    WeldHatToCharacter(acc, character)
    return true
end

EnableHatSpoofer = function(rawId, notifyOnSuccess)
    local id = ParseAccessoryId(rawId)
    if not id then
        if notifyOnSuccess then
            Notify("v-max xtreme red", "Enter a valid Hat Accessory ID first.", 4)
        end
        return false
    end

    HatSpoofer.enabled = true
    HatSpoofer.accessoryId = id
    config.hat_spoofer = true
    config.hat_accessory_id = tostring(id)

    local okApplied = false
    if not HatSpoofer.connCharAdded then
        HatSpoofer.connCharAdded = VMaxTrack(LocalPlayer.CharacterAdded:Connect(function(char)
            task.wait(0.4)
            if HatSpoofer.enabled and HatSpoofer.accessoryId then
                ApplyHatAccessory(char, HatSpoofer.accessoryId)
            end
        end))
    end

    task.spawn(function()
        if LocalPlayer.Character then
            okApplied = ApplyHatAccessory(LocalPlayer.Character, id)
        end
        if notifyOnSuccess then
            if okApplied then
                Notify("v-max xtreme red", "equipped hat ID: " .. tostring(id), 3)
            else
                Notify("v-max xtreme red", "could not load accessory ID " .. tostring(id) .. ".", 4)
            end
        end
    end)
end

DisableHatSpoofer = function()
    HatSpoofer.enabled = false
    config.hat_spoofer = false
    if HatSpoofer.connCharAdded then
        HatSpoofer.connCharAdded:Disconnect()
        HatSpoofer.connCharAdded = nil
    end
    if LocalPlayer.Character then
        ClearSpoofedHats(LocalPlayer.Character)
    end
end
RegisterCleanup(DisableHatSpoofer)

local WinstreakSpoofer = {
    enabled = false,
    updating = false,
    value = nil,
    connText = nil,
    connEnabled = nil,
    connChar = nil,
    originalText = nil,
    originalIcon = nil,
    originalEnabled = nil,
}

local function ApplyWinstreakFormat(iconObj, valueObj, streakStr)
    local num = tonumber(streakStr)
    if iconObj then
        iconObj.Image = (num and num >= 10) and "rbxassetid://75598166115655" or "rbxassetid://89658127170771"
    end
    if valueObj then
        valueObj.Text = string.format("<b><stroke color='rgb(0, 0, 0)' thickness='2'>%s</stroke></b>", streakStr)
    end
end

local function DisconnectWinstreakDisplayHooks()
    if WinstreakSpoofer.connText then
        WinstreakSpoofer.connText:Disconnect()
        WinstreakSpoofer.connText = nil
    end
    if WinstreakSpoofer.connEnabled then
        WinstreakSpoofer.connEnabled:Disconnect()
        WinstreakSpoofer.connEnabled = nil
    end
end

UpdateWinstreakDisplay = function()
    if not WinstreakSpoofer.enabled then return end
    local streakStr = tostring(config.spoof_winstreak or "1")
    if streakStr == "" then streakStr = "1" end
    WinstreakSpoofer.value = streakStr

    local char = LocalPlayer.Character
    if not char then return end
    local display = char:FindFirstChild("WinStreakDisplay")
    if not display then return end
    local main = display:FindFirstChild("Main")
    if not main then return end
    local icon = main:FindFirstChild("Icon")
    local valueLbl = main:FindFirstChild("Value")
    if not icon or not valueLbl then return end

    if WinstreakSpoofer.originalEnabled == nil then
        WinstreakSpoofer.originalEnabled = display.Enabled
    end
    if not WinstreakSpoofer.originalText or WinstreakSpoofer.originalText == "" then
        WinstreakSpoofer.originalText = valueLbl.Text
    end
    if not WinstreakSpoofer.originalIcon or WinstreakSpoofer.originalIcon == "" then
        WinstreakSpoofer.originalIcon = icon.Image
    end

    WinstreakSpoofer.updating = true
    ApplyWinstreakFormat(icon, valueLbl, streakStr)
    display.Enabled = true
    WinstreakSpoofer.updating = false

    DisconnectWinstreakDisplayHooks()

    WinstreakSpoofer.connText = VMaxTrack(valueLbl:GetPropertyChangedSignal("Text"):Connect(function()
        if not WinstreakSpoofer.enabled or WinstreakSpoofer.updating then return end
        WinstreakSpoofer.originalText = valueLbl.Text
        WinstreakSpoofer.updating = true
        local currentStreak = tostring(config.spoof_winstreak or "1")
        if currentStreak == "" then currentStreak = "1" end
        ApplyWinstreakFormat(icon, valueLbl, currentStreak)
        WinstreakSpoofer.updating = false
    end))

    WinstreakSpoofer.connEnabled = VMaxTrack(display:GetPropertyChangedSignal("Enabled"):Connect(function()
        if not WinstreakSpoofer.enabled or WinstreakSpoofer.updating then return end
        WinstreakSpoofer.originalEnabled = display.Enabled
        WinstreakSpoofer.updating = true
        display.Enabled = true
        WinstreakSpoofer.updating = false
    end))
end

EnableWinstreakSpoofer = function()
    WinstreakSpoofer.enabled = true
    if not WinstreakSpoofer.connChar then
        WinstreakSpoofer.connChar = VMaxTrack(LocalPlayer.CharacterAdded:Connect(function()
            WinstreakSpoofer.originalText = nil
            WinstreakSpoofer.originalIcon = nil
            WinstreakSpoofer.originalEnabled = nil
            DisconnectWinstreakDisplayHooks()
            task.delay(1.2, function()
                if WinstreakSpoofer.enabled then
                    pcall(UpdateWinstreakDisplay)
                end
            end)
        end))
    end
    pcall(UpdateWinstreakDisplay)
    if LocalPlayer.Character and not LocalPlayer.Character:FindFirstChild("WinStreakDisplay") then
        task.delay(1.2, function()
            if WinstreakSpoofer.enabled then
                pcall(UpdateWinstreakDisplay)
            end
        end)
    end
end

DisableWinstreakSpoofer = function()
    WinstreakSpoofer.enabled = false
    WinstreakSpoofer.value = nil
    if WinstreakSpoofer.connChar then
        WinstreakSpoofer.connChar:Disconnect()
        WinstreakSpoofer.connChar = nil
    end
    DisconnectWinstreakDisplayHooks()

    local char = LocalPlayer.Character
    if char then
        local display = char:FindFirstChild("WinStreakDisplay")
        if display then
            WinstreakSpoofer.updating = true
            local main = display:FindFirstChild("Main")
            if main then
                local icon = main:FindFirstChild("Icon")
                local valueLbl = main:FindFirstChild("Value")
                if icon and WinstreakSpoofer.originalIcon and WinstreakSpoofer.originalIcon ~= "" then
                    icon.Image = WinstreakSpoofer.originalIcon
                end
                if valueLbl and WinstreakSpoofer.originalText and WinstreakSpoofer.originalText ~= "" then
                    valueLbl.Text = WinstreakSpoofer.originalText
                end
            end
            if WinstreakSpoofer.originalEnabled ~= nil then
                display.Enabled = WinstreakSpoofer.originalEnabled
            end
            WinstreakSpoofer.updating = false
        end
    end

    WinstreakSpoofer.originalText = nil
    WinstreakSpoofer.originalIcon = nil
    WinstreakSpoofer.originalEnabled = nil
end
RegisterCleanup(DisableWinstreakSpoofer)

local PlayerCosmeticsCleanup = {}

local function GetPersistedCosmetics()
    local store = _G._417_cosmeticsCleanup
    if type(store) ~= "table" then
        store = setmetatable({}, { __mode = "k" })
        _G._417_cosmeticsCleanup = store
    end
    return store
end

local function SaveOriginalMeshes(char)
    local rightLeg = char:FindFirstChild("RightLeg") or char:FindFirstChild("Right Leg")
    if not rightLeg then return end
    local store = GetPersistedCosmetics()
    if store[char] and store[char].rightLegChildren then
        PlayerCosmeticsCleanup[char] = store[char]
        return
    end
    if not PlayerCosmeticsCleanup[char] then PlayerCosmeticsCleanup[char] = {} end
    if not PlayerCosmeticsCleanup[char].rightLegChildren then
        PlayerCosmeticsCleanup[char].rightLegChildren = {}
        for _, child in ipairs(rightLeg:GetChildren()) do
            if child:IsA("SpecialMesh") then
                table.insert(PlayerCosmeticsCleanup[char].rightLegChildren, {
                    MeshId = child.MeshId,
                    TextureId = child.TextureId,
                    Scale = child.Scale,
                })
            end
        end
        store[char] = PlayerCosmeticsCleanup[char]
    end
end

local function ApplyKorbloxMesh(char)
    local rightLeg = char:FindFirstChild("RightLeg") or char:FindFirstChild("Right Leg")
    if not rightLeg then return end
    for _, child in ipairs(rightLeg:GetChildren()) do
        if child:IsA("SpecialMesh") then child:Destroy() end
    end
    local mesh = Instance.new("SpecialMesh")
    mesh.MeshId = "rbxassetid://101851696"
    mesh.TextureId = "rbxassetid://115727863"
    mesh.Scale = Vector3.new(1, 1, 1)
    mesh.Parent = rightLeg
end

local function RestoreOriginalMeshes(char)
    local rightLeg = char:FindFirstChild("RightLeg") or char:FindFirstChild("Right Leg")
    if not rightLeg then return end
    for _, child in ipairs(rightLeg:GetChildren()) do
        if child:IsA("SpecialMesh") then child:Destroy() end
    end
    local entry = PlayerCosmeticsCleanup[char] or GetPersistedCosmetics()[char]
    if entry and entry.rightLegChildren then
        for _, data in ipairs(entry.rightLegChildren) do
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshId = data.MeshId
            mesh.TextureId = data.TextureId
            mesh.Scale = data.Scale
            mesh.Parent = rightLeg
        end
    end
end

local function ApplyHeadlessMesh(char)
    local head = char:FindFirstChild("Head")
    if not head then return end
    head.Transparency = 1
    for _, child in ipairs(head:GetChildren()) do
        if child:IsA("Decal") then child.Transparency = 1 end
    end
end

local function RestoreHead(char)
    local head = char:FindFirstChild("Head")
    if not head then return end
    head.Transparency = 0
    for _, child in ipairs(head:GetChildren()) do
        if child:IsA("Decal") then child.Transparency = 0 end
    end
end

UpdateKorbloxHeadless = function(char)
    if not char then return end
    SaveOriginalMeshes(char)
    if config.optim.korblox then ApplyKorbloxMesh(char) else RestoreOriginalMeshes(char) end
    if config.optim.headless then ApplyHeadlessMesh(char) else RestoreHead(char) end
end

local function ResetKorbloxHeadless()
    local char = LocalPlayer.Character
    if not char then return end
    pcall(RestoreOriginalMeshes, char)
    pcall(RestoreHead, char)
end
RegisterCleanup(ResetKorbloxHeadless)

if LocalPlayer.Character then UpdateKorbloxHeadless(LocalPlayer.Character) end
VMaxTrack(LocalPlayer.CharacterAdded:Connect(function(newChar)
    local store = GetPersistedCosmetics()
    for oldChar in pairs(PlayerCosmeticsCleanup) do
        if oldChar ~= newChar then
            PlayerCosmeticsCleanup[oldChar] = nil
            store[oldChar] = nil
        end
    end
    task.delay(0.5, function() UpdateKorbloxHeadless(newChar) end)
    VMaxTrack(newChar.Destroying:Connect(function()
        PlayerCosmeticsCleanup[newChar] = nil
        store[newChar] = nil
    end))
end))

do
    local Ignored_VFX = {
        "BallEmit","Upgrade","Arch2","MaxHook","Wave","Totem","TotemRange",
        "InfinityFX","maxTransmission","transmissionpart","Tornado","Barrier",
        "GUARDIAN_DRAGON","DRAGON_POSITIONER","SpiritDeflect","Vanity",
        "Platform","Swap","MaxBlink","dash","Summon","FinisherCameraRig",
    }
    local Ignored_VFX_Set = {}
    for _, name in ipairs(Ignored_VFX) do Ignored_VFX_Set[name] = true end

    local noRenderClasses = {
        ParticleEmitter = true, Beam = true, Trail = true, Smoke = true, Fire = true, Sparkles = true,
        PointLight = true, SpotLight = true, SurfaceLight = true,
        Decal = true, Texture = true, SurfaceGui = true, BillboardGui = true,
    }
    local noRenderPartRoots = {
        "Workspace.Spawn.Limited",
        "Workspace.Spawn.ItemDuelsNPC",
        "Workspace.Spawn.AFK",
        "Workspace.Spawn.GroupCrate",
        "Workspace.Spawn.Portal",
        "Workspace.Spawn.ExplosionCratesSign",
        "Workspace.Spawn.SwordCratesSign",
        "Workspace.Spawn.MenuRings",
        "Workspace.Spawn.Spinnyy",
        "Workspace.Leaderboards",
        "Workspace.Rhythm.Runtime.Map.Decoration",
        "Workspace.Rhythm.Runtime.Map.Visuals",
        "Workspace.Rhythm.Track",
    }
    local noRenderRootSet = {}
    local noRenderRootsAt = 0
    local noRenderCache = _G._417_noRenderCache
    if not noRenderCache then
        noRenderCache = setmetatable({}, { __mode = "k" })
        _G._417_noRenderCache = noRenderCache
    end
    local noRenderSweepConn = nil
    local noRenderTagConn = nil
    local noRenderActive = false

    local function rebuildNoRenderRoots()
        noRenderRootsAt = os.clock()
        table.clear(noRenderRootSet)
        for _, path in ipairs(noRenderPartRoots) do
            local node = workspace
            for name in string.gmatch(path, "[^%.]+") do
                if name ~= "Workspace" or node ~= workspace then
                    node = node and node:FindFirstChild(name)
                    if not node then break end
                end
            end
            if node then
                noRenderRootSet[node] = true
            end
        end
    end

    local function noRenderRestore()
        for inst, props in pairs(noRenderCache) do
            pcall(function()
                for prop, value in pairs(props) do
                    inst[prop] = value
                end
            end)
        end
        table.clear(noRenderCache)
    end

    local function noRenderProtected(inst)
        local node = inst
        while node and node ~= workspace do
            local name = node.Name
            if Ignored_VFX_Set[name] then return true end
            if name:find("PortalFor_", 1, true) or name:find("WaypointFor_", 1, true) then return true end
            if node:IsA("Model") and Players:GetPlayerFromCharacter(node) then return true end
            node = node.Parent
        end
        if inst:IsDescendantOf(BallsFolder) then return true end
        if cachedTrainingBalls and inst:IsDescendantOf(cachedTrainingBalls) then return true end
        return false
    end

    local function noRenderSave(inst, prop, value)
        local props = noRenderCache[inst]
        if not props then
            props = {}
            noRenderCache[inst] = props
        end
        if props[prop] == nil then
            props[prop] = inst[prop]
        end
        pcall(function() inst[prop] = value end)
    end

    local function noRenderSuppressVfx(inst)
        local className = inst.ClassName
        if not noRenderClasses[className] then return end
        if className == "ParticleEmitter" or className == "Beam" or className == "Trail"
            or className == "Smoke" or className == "Fire" or className == "Sparkles" then
            noRenderSave(inst, "Enabled", false)
            if className == "ParticleEmitter" or className == "Beam" or className == "Trail" then
                noRenderSave(inst, "Transparency", NumberSequence.new(1))
            end
            if className == "ParticleEmitter" then pcall(function() inst:Clear() end) end
        elseif className == "PointLight" or className == "SpotLight" or className == "SurfaceLight" then
            noRenderSave(inst, "Enabled", false)
        elseif className == "Decal" or className == "Texture" then
            noRenderSave(inst, "Transparency", 1)
        elseif className == "SurfaceGui" or className == "BillboardGui" then
            noRenderSave(inst, "Enabled", false)
        end
    end

    local function noRenderHidePart(inst)
        local node = inst
        while node and node ~= workspace do
            if noRenderRootSet[node] then
                noRenderSave(inst, "LocalTransparencyModifier", 1)
                return
            end
            if node:HasTag("ParryFX") then
                noRenderSave(inst, "LocalTransparencyModifier", 1)
                return
            end
            node = node.Parent
        end
        if RuntimeFolder and inst:IsDescendantOf(RuntimeFolder) and not noRenderProtected(inst) then
            noRenderSave(inst, "LocalTransparencyModifier", 1)
        end
    end

    local function noRenderIsParryFx(inst)
        local node = inst
        while node and node ~= workspace do
            if node:HasTag("ParryFX") then return true end
            node = node.Parent
        end
        return false
    end

    local function noRenderHideTaggedFx(root)
        if not noRenderActive then return end
        if root:IsA("BasePart") then
            noRenderSave(root, "LocalTransparencyModifier", 1)
        end
        for _, descendant in ipairs(root:GetDescendants()) do
            if descendant:IsA("BasePart") then
                noRenderSave(descendant, "LocalTransparencyModifier", 1)
            else
                noRenderSuppressVfx(descendant)
            end
        end
    end

    local function noRenderApply(inst)
        if not noRenderActive then return end
        if inst:IsA("BasePart") then
            noRenderHidePart(inst)
            return
        end
        if not noRenderClasses[inst.ClassName] then return end
        if not noRenderIsParryFx(inst) and noRenderProtected(inst) then return end
        noRenderSuppressVfx(inst)
    end

    local function noRenderEnsureClientFX()
        pcall(function()
            local fx = LocalPlayer:FindFirstChild("PlayerScripts")
                and LocalPlayer.PlayerScripts:FindFirstChild("EffectScripts")
                and LocalPlayer.PlayerScripts.EffectScripts:FindFirstChild("ClientFX")
            if fx and fx.Disabled then fx.Disabled = false end
        end)
    end

    StartNoRender = function()
        if noRenderActive then return end
        noRenderActive = true
        rebuildNoRenderRoots()
        -- ClientFX stays enabled on purpose: it owns the game's parry sound
        -- handlers. Visual FX are suppressed by the sweep below instead.
        noRenderEnsureClientFX()
        for _, inst in ipairs(workspace:GetDescendants()) do
            noRenderApply(inst)
        end
        noRenderSweepConn = VMaxTrack(workspace.DescendantAdded:Connect(function(inst)
            if not noRenderActive then return end
            if inst.Parent == workspace or os.clock() - noRenderRootsAt > 1 then
                rebuildNoRenderRoots()
            end
            noRenderApply(inst)
        end))

        local collectionService = game:GetService("CollectionService")
        for _, tagged in ipairs(collectionService:GetTagged("ParryFX")) do
            noRenderHideTaggedFx(tagged)
        end
        noRenderTagConn = VMaxTrack(collectionService:GetInstanceAddedSignal("ParryFX"):Connect(noRenderHideTaggedFx))
    end

    StopNoRender = function()
        if not noRenderActive then return end
        noRenderActive = false
        if noRenderSweepConn then noRenderSweepConn:Disconnect() noRenderSweepConn = nil end
        if noRenderTagConn then noRenderTagConn:Disconnect() noRenderTagConn = nil end
        noRenderRestore()
        noRenderEnsureClientFX()
    end

    -- Older builds disabled ClientFX for no-render; make sure the game's
    -- sound handlers are live again even before no-render is toggled.
    noRenderEnsureClientFX()

    RegisterCleanup(function()
        if noRenderActive then pcall(StopNoRender) end
    end)
end

local savedLightingState = _G._417_lightingState
local disabledEffectsCache = _G._417_disabledEffectsCache
if type(savedLightingState) ~= "table" then savedLightingState = nil end
if type(disabledEffectsCache) ~= "table" then disabledEffectsCache = {} end
_G._417_lightingState = savedLightingState
_G._417_disabledEffectsCache = disabledEffectsCache
local fpsBoostActive = false

local function CaptureLightingOnce()
    if savedLightingState then return end
    pcall(function()
        savedLightingState = {
            GlobalShadows = Lighting.GlobalShadows,
            EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
            EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            ColorShift_Top = Lighting.ColorShift_Top,
            ColorShift_Bottom = Lighting.ColorShift_Bottom,
        }
        for _, child in ipairs(Lighting:GetChildren()) do
            if child:IsA("PostEffect") or child:IsA("Atmosphere") then
                disabledEffectsCache[child] = child.Enabled
            end
        end
        _G._417_lightingState = savedLightingState
        _G._417_disabledEffectsCache = disabledEffectsCache
    end)
end

ApplyFPSBoost = function(enabled)
    config.optim.fpsBoost = enabled
    if enabled then
        fpsBoostActive = true
        CaptureLightingOnce()
        pcall(function()
            Lighting.GlobalShadows = false
            Lighting.EnvironmentSpecularScale = 0
            Lighting.EnvironmentDiffuseScale = 0
            workspace.Terrain.WaterWaveSize = 0
            workspace.Terrain.WaterWaveSpeed = 0
            for eff in pairs(disabledEffectsCache) do
                if eff and eff.Parent then
                    eff.Enabled = false
                end
            end
        end)
        pcall(function()
            if settings then
                local rs = settings():FindFirstChild("Rendering")
                if rs then
                    rs.QualityLevel = Enum.QualityLevel.Level01
                    rs.MeshPartDetailLevel = Enum.MeshPartDetailLevel.DistanceBased
                end
            end
        end)
    else
        fpsBoostActive = false
        if savedLightingState then
            pcall(function()
                Lighting.GlobalShadows = savedLightingState.GlobalShadows
                Lighting.EnvironmentSpecularScale = savedLightingState.EnvironmentSpecularScale
                Lighting.EnvironmentDiffuseScale = savedLightingState.EnvironmentDiffuseScale
                Lighting.Ambient = savedLightingState.Ambient
                Lighting.OutdoorAmbient = savedLightingState.OutdoorAmbient
                Lighting.ColorShift_Top = savedLightingState.ColorShift_Top
                Lighting.ColorShift_Bottom = savedLightingState.ColorShift_Bottom
                for eff, wasEnabled in pairs(disabledEffectsCache) do
                    if eff and eff.Parent then
                        eff.Enabled = wasEnabled
                    end
                end
            end)
        end
        pcall(function()
            workspace.Terrain.WaterWaveSize = 0.05
            workspace.Terrain.WaterWaveSpeed = 10
        end)
        pcall(function()
            if settings then
                local rs = settings():FindFirstChild("Rendering")
                if rs then
                    rs.QualityLevel = Enum.QualityLevel.Automatic
                    rs.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Automatic
                end
            end
        end)
    end
end
RegisterCleanup(function()
    if not fpsBoostActive then return end
    pcall(ApplyFPSBoost, false)
    _G._417_lightingState = savedLightingState
    _G._417_disabledEffectsCache = disabledEffectsCache
end)

local lagSpikeCooldown = 0
AntiLagTick = function(dt)
    if not config.optim.antiLag then return 1.0 end
    if lagSpikeCooldown > 0 then
        lagSpikeCooldown -= math.min(dt, 0.1)
    end
    if dt > 0.042 then
        lagSpikeCooldown = 0.35
        pcall(function()
            if RuntimeFolder then
                local children = RuntimeFolder:GetChildren()
                local overflow = #children - 16
                if overflow > 0 then
                    local limit = math.min(12, overflow)
                    local removed = 0
                    for i = 1, #children do
                        if removed >= limit then break end
                        local child = children[i]
                        local keep = false
                        pcall(function() keep = child:HasTag("ParryFX") end)
                        if not keep then
                            local hasSound = false
                            pcall(function()
                                hasSound = child:FindFirstChildWhichIsA("Sound", true) ~= nil
                            end)
                            if not hasSound then
                                Debris:AddItem(child, 0)
                                removed += 1
                            end
                        end
                    end
                end
            end
        end)
        return 0.45
    end
    return lagSpikeCooldown > 0 and 0.7 or 1.0
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VMax_spam_btn"
ScreenGui:SetAttribute("VMaxGen", _configGen)
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global

local coreGui = game:FindFirstChild("CoreGui")
if coreGui then pcall(function() ScreenGui.Parent = coreGui end) end
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local _isTouchMobile = VMaxIsTouch
local FIXED_MAIN_POS = _isTouchMobile and UDim2.new(0.5, -71, 0.22, 0) or UDim2.new(0.5, -160, 0.15, 0)
local draggableState = setmetatable({}, { __mode = "k" })
local dragLoopConn = nil

local function dragStep(dt)
    local step = math.min(math.clamp(dt, 0, 0.05) * 28, 1)
    local hadTarget = false
    for frame, state in pairs(draggableState) do
        local target = state.target
        if target then
            hadTarget = true
            local c = frame.Position
            local nx = c.X.Offset + (target.X.Offset - c.X.Offset) * step
            local ny = c.Y.Offset + (target.Y.Offset - c.Y.Offset) * step
            local settledX = math.abs(nx - target.X.Offset) < 0.5
            local settledY = math.abs(ny - target.Y.Offset) < 0.5
            if settledX then nx = target.X.Offset end
            if settledY then ny = target.Y.Offset end
            frame.Position = UDim2.new(target.X.Scale, nx, target.Y.Scale, ny)
            if state.onDrag then state.onDrag(frame.Position) end
            if settledX and settledY then state.target = nil end
        end
    end
    if not hadTarget and dragLoopConn then
        dragLoopConn:Disconnect()
        dragLoopConn = nil
    end
end

local function startDragLoop()
    if dragLoopConn then return end
    dragLoopConn = VMaxTrack(RunService.RenderStepped:Connect(dragStep))
end

MakeDraggable = function(frame, onDrag, dragSource, onTap)
    local source = dragSource or frame
    local state = { dragging = false, moved = false, target = nil, dragInput = nil, dragStart = nil, startPos = nil, onDrag = onDrag, onTap = onTap }
    draggableState[frame] = state
    VMaxTrack(source.InputBegan:Connect(function(input)
        local inputType = input.UserInputType
        if inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch then
            state.dragging = true
            state.moved = false
            state.dragInput = input
            state.dragStart = input.Position
            state.startPos = frame.Position
            state.target = state.startPos
        end
    end))
end

VMaxTrack(UserInputService.InputChanged:Connect(function(input)
    local inputType = input.UserInputType
    if inputType ~= Enum.UserInputType.MouseMovement and inputType ~= Enum.UserInputType.Touch then return end
    local position = input.Position
    local updated = false
    for _, state in pairs(draggableState) do
        if state.dragging and (input == state.dragInput or inputType == Enum.UserInputType.MouseMovement) then
            local d = position - state.dragStart
            if d.Magnitude > 7 then
                state.moved = true
            end
            local startPos = state.startPos
            state.target = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
            updated = true
        end
    end
    if updated then startDragLoop() end
end))

VMaxTrack(UserInputService.InputEnded:Connect(function(input)
    local inputType = input.UserInputType
    if inputType ~= Enum.UserInputType.MouseButton1 and inputType ~= Enum.UserInputType.Touch then return end
    for _, state in pairs(draggableState) do
        if state.dragging and input == state.dragInput then
            state.dragging = false
            state.dragInput = nil
            if not state.moved and state.onTap then
                state.onTap()
            end
        end
    end
end))

MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 142, 0, 64)
MainFrame.Position = CfgPos.decUDim2(config.hud_spam_pos, FIXED_MAIN_POS)
MainFrame.BackgroundColor3 = VANTA_BG
MainFrame.BackgroundTransparency = 0.04
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 0)
ApplyVantaShimmer(MainFrame, 50)
MainFrame.Visible = config.show_spam or false

local function CreateStyledButton(parent, text)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -16, 1, -16)
    Btn.Position = UDim2.new(0, 8, 0, 8)
    Btn.BackgroundColor3 = VANTA_CARD
    Btn.BorderSizePixel = 0
    Btn.Text = ""
    Btn.AutoButtonColor = false
    Btn.Parent = parent
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 0)
    ApplyVantaShimmer(Btn, 75)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -16, 1, 0)
    l.Position = UDim2.new(0, 8, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = PURE_WHITE
    l.Font = Enum.Font.ArialBold
    l.TextSize = 14
    l.Parent = Btn

    return Btn, l
end

SetButtonActive = function(active, btn, label)
    if active then
        TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundColor3 = RED_GLOW }):Play()
        TweenService:Create(label, TweenInfo.new(0.14), { TextColor3 = PURE_WHITE }):Play()
    else
        TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundColor3 = VANTA_CARD }):Play()
        TweenService:Create(label, TweenInfo.new(0.14), { TextColor3 = PURE_WHITE }):Play()
    end
end

StatusBtn, StatusLabel = CreateStyledButton(MainFrame, "SPAM")
spamActive = false
SpamAcc = 0

ToggleSpam = function()
    spamActive = not spamActive
    config.manual_spam = spamActive
    SetButtonActive(spamActive, StatusBtn, StatusLabel)
    StatusLabel.Text = spamActive and "SPAMMING" or "SPAM"
    SpamAcc = 0
    SaveConfig(false)
end

ballStats = { current = 0, peak = 0 }

GetBallSpeed = function()
    local maxSpeed = 0
    local function checkContainer(c)
        if not c then return end
        for _, v in ipairs(c:GetChildren()) do
            if v:GetAttribute("realBall") then
                local z = v:FindFirstChild("zoomies")
                if z and z.VectorVelocity.Magnitude > maxSpeed then
                    maxSpeed = z.VectorVelocity.Magnitude
                end
            end
        end
    end
    checkContainer(BallsFolder)
    checkContainer(cachedTrainingBalls)
    return maxSpeed
end

local SpeedGui = Instance.new("ScreenGui")
SpeedGui.Name = "VMax_ball_speed"
SpeedGui:SetAttribute("VMaxGen", _configGen)
SpeedGui.ResetOnSpawn = false
SpeedGui.IgnoreGuiInset = true
SpeedGui.ZIndexBehavior = Enum.ZIndexBehavior.Global

local coreGuiSpeed = game:FindFirstChild("CoreGui")
if coreGuiSpeed then pcall(function() SpeedGui.Parent = coreGuiSpeed end) end
if not SpeedGui.Parent then SpeedGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local FIXED_SPEED_POS = _isTouchMobile and UDim2.new(0.5, -125, 0, 44) or UDim2.new(0.5, -125, 0.015, 0)
SpeedFrame = Instance.new("Frame")
SpeedFrame.Size = UDim2.new(0, 250, 0, 44)
SpeedFrame.Position = CfgPos.decUDim2(config.hud_speed_pos, FIXED_SPEED_POS)
SpeedFrame.BackgroundColor3 = VANTA_BG
SpeedFrame.BackgroundTransparency = 0.25
SpeedFrame.BorderSizePixel = 0
SpeedFrame.Parent = SpeedGui
SpeedFrame.Visible = config.show_ball_speed or false
Instance.new("UICorner", SpeedFrame).CornerRadius = UDim.new(0, 0)

SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(1, -12, 0, 16)
SpeedLabel.Position = UDim2.new(0, 6, 0, 2)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = "BALL SPEED"
SpeedLabel.TextColor3 = RED_GLOW
SpeedLabel.TextStrokeTransparency = 0.45
SpeedLabel.TextStrokeColor3 = RED_SOFT
SpeedLabel.Font = Enum.Font.ArialBold
SpeedLabel.TextSize = 12
SpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
SpeedLabel.Parent = SpeedFrame

local SpeedHeader = Instance.new("Frame")
SpeedHeader.Size = UDim2.new(1, -12, 0, 12)
SpeedHeader.Position = UDim2.new(0, 6, 0, 20)
SpeedHeader.BackgroundTransparency = 1
SpeedHeader.Parent = SpeedFrame

local function speedHeaderLabel(text, x, width, align)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, width, 1, 0)
    label.Position = UDim2.new(0, x, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = MUTED_WHITE
    label.Font = Enum.Font.Arial
    label.TextSize = 10
    label.TextXAlignment = align
    label.Parent = SpeedHeader
    return label
end

speedHeaderLabel("BALL", 0, 68, Enum.TextXAlignment.Left)
speedHeaderLabel("SPEED", 68, 80, Enum.TextXAlignment.Right)
speedHeaderLabel("HIGH", 148, 80, Enum.TextXAlignment.Right)

local SpeedRows = Instance.new("Frame")
SpeedRows.Size = UDim2.new(1, -12, 0, 0)
SpeedRows.Position = UDim2.new(0, 6, 0, 34)
SpeedRows.BackgroundTransparency = 1
SpeedRows.Parent = SpeedFrame

local SpeedLayout = Instance.new("UIListLayout")
SpeedLayout.Padding = UDim.new(0, 1)
SpeedLayout.SortOrder = Enum.SortOrder.LayoutOrder
SpeedLayout.Parent = SpeedRows

BallSpeedRows = {}
BallSpeedPeaks = setmetatable({}, { __mode = "k" })

local function createSpeedRow(ball)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 16)
    frame.BackgroundColor3 = VANTA_CARD
    frame.BackgroundTransparency = 0.55
    frame.BorderSizePixel = 0
    frame.Parent = SpeedRows

    local name = Instance.new("TextLabel")
    name.Size = UDim2.new(0, 68, 1, 0)
    name.BackgroundTransparency = 1
    name.Text = ball.Name
    name.TextColor3 = PURE_WHITE
    name.Font = Enum.Font.ArialBold
    name.TextSize = 12
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.Parent = frame

    local cur = Instance.new("TextLabel")
    cur.Size = UDim2.new(0, 80, 1, 0)
    cur.Position = UDim2.new(0, 68, 0, 0)
    cur.BackgroundTransparency = 1
    cur.TextColor3 = PURE_WHITE
    cur.Font = Enum.Font.ArialBold
    cur.TextSize = 12
    cur.TextXAlignment = Enum.TextXAlignment.Right
    cur.Parent = frame

    local high = Instance.new("TextLabel")
    high.Size = UDim2.new(0, 80, 1, 0)
    high.Position = UDim2.new(0, 148, 0, 0)
    high.BackgroundTransparency = 1
    high.TextColor3 = RED_GLOW
    high.Font = Enum.Font.ArialBold
    high.TextSize = 12
    high.TextXAlignment = Enum.TextXAlignment.Right
    high.Parent = frame

    return { frame = frame, name = name, cur = cur, high = high }
end

local ballHudNext = 0
local ballHudList = {}
local ballHudSeen = setmetatable({}, { __mode = "k" })
local ballHudTick = 0
local ballHudRowCount = -1

local function ballHudScan(folder, list, seen, tick)
    if not folder or not folder.Parent then return end
    local children = folder:GetChildren()
    for i = 1, #children do
        local ball = children[i]
        if ball:GetAttribute("realBall") then
            local speed = ball.AssemblyLinearVelocity.Magnitude
            local zoom = ball:FindFirstChild("zoomies")
            if zoom and zoom:IsA("LinearVelocity") then
                local zoomSpeed = zoom.VectorVelocity.Magnitude
                if zoomSpeed > speed then speed = zoomSpeed end
            end
            local peak = BallSpeedPeaks[ball] or 0
            if speed > peak then
                peak = speed
                BallSpeedPeaks[ball] = peak
            end
            seen[ball] = tick
            list[#list + 1] = { ball = ball, speed = speed, peak = peak }
        end
    end
end

function UpdateBallSpeedHUD()
    if not SpeedFrame.Visible then return end
    local now = os.clock()
    if now < ballHudNext then return end
    ballHudNext = now + 0.05
    ballHudTick += 1
    local tick = ballHudTick
    local list = ballHudList
    table.clear(list)
    ballHudScan(BallsFolder, list, ballHudSeen, tick)
    ballHudScan(cachedTrainingBalls, list, ballHudSeen, tick)
    local count = #list
    if count > 1 then
        table.sort(list, function(a, b)
            if a.speed == b.speed then return a.ball.Name < b.ball.Name end
            return a.speed > b.speed
        end)
    end
    for index = 1, count do
        local entry = list[index]
        local ball = entry.ball
        local row = BallSpeedRows[ball]
        if not row or not row.frame.Parent then
            row = createSpeedRow(ball)
            BallSpeedRows[ball] = row
        end
        if row.order ~= index then
            row.order = index
            row.frame.LayoutOrder = index
        end
        local ballName = ball.Name
        if row.ballName ~= ballName then
            row.ballName = ballName
            row.name.Text = ballName
        end
        local curNum = math.floor(entry.speed + 0.5)
        if row.curNum ~= curNum then
            row.curNum = curNum
            row.cur.Text = tostring(curNum)
        end
        local highNum = math.floor(entry.peak + 0.5)
        if row.highNum ~= highNum then
            row.highNum = highNum
            row.high.Text = tostring(highNum)
        end
    end
    for ball, row in pairs(BallSpeedRows) do
        if ballHudSeen[ball] ~= tick then
            row.frame:Destroy()
            BallSpeedRows[ball] = nil
            BallSpeedPeaks[ball] = nil
        end
    end
    if count ~= ballHudRowCount then
        ballHudRowCount = count
        SpeedFrame.Size = UDim2.new(0, 250, 0, 40 + count * 17)
    end
end

MakeDraggable(SpeedFrame, CfgPos.saver("hud_speed_pos"))

local PeptideGui = Instance.new("ScreenGui")
PeptideGui.Name = "VMax_peptide_hud"
PeptideGui:SetAttribute("VMaxGen", _configGen)
PeptideGui.ResetOnSpawn = false
PeptideGui.IgnoreGuiInset = true
PeptideGui.ZIndexBehavior = Enum.ZIndexBehavior.Global

local coreGuiPeptide = game:FindFirstChild("CoreGui")
if coreGuiPeptide then pcall(function() PeptideGui.Parent = coreGuiPeptide end) end
if not PeptideGui.Parent then PeptideGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local FIXED_PEPTIDE_POS = _isTouchMobile and UDim2.new(0.5, -71, 0.22, 74) or UDim2.new(0.5, -312, 0.15, 0)
local PeptideFrame = Instance.new("Frame")
PeptideFrame.Size = UDim2.new(0, 142, 0, 24)
PeptideFrame.Position = CfgPos.decUDim2(config.hud_peptide_pos, FIXED_PEPTIDE_POS)
PeptideFrame.BackgroundColor3 = VANTA_BG
PeptideFrame.BackgroundTransparency = 0.04
PeptideFrame.BorderSizePixel = 0
PeptideFrame.Parent = PeptideGui
PeptideFrame.Visible = false
Instance.new("UICorner", PeptideFrame).CornerRadius = UDim.new(0, 0)
ApplyVantaShimmer(PeptideFrame, 50)
MakeDraggable(PeptideFrame, CfgPos.saver("hud_peptide_pos"))

local PeptideLabel = Instance.new("TextLabel")
PeptideLabel.Size = UDim2.new(1, -12, 1, 0)
PeptideLabel.Position = UDim2.new(0, 6, 0, 0)
PeptideLabel.BackgroundTransparency = 1
PeptideLabel.Text = "PEPTIDE: INACTIVE"
PeptideLabel.TextColor3 = PURE_WHITE
PeptideLabel.Font = Enum.Font.ArialBold
PeptideLabel.TextSize = 13
PeptideLabel.Parent = PeptideFrame

local FIXED_LAGGER_POS = _isTouchMobile and UDim2.new(0.5, -71, 0.22, 102) or UDim2.new(0.5, -312, 0.15, 28)
local LaggerFrame = Instance.new("Frame")
LaggerFrame.Size = UDim2.new(0, 142, 0, 40)
LaggerFrame.Position = CfgPos.decUDim2(config.hud_lagger_pos, FIXED_LAGGER_POS)
LaggerFrame.BackgroundColor3 = VANTA_BG
LaggerFrame.BackgroundTransparency = 0.04
LaggerFrame.BorderSizePixel = 0
LaggerFrame.Parent = PeptideGui
LaggerFrame.Visible = false
Instance.new("UICorner", LaggerFrame).CornerRadius = UDim.new(0, 0)
ApplyVantaShimmer(LaggerFrame, 50)

local LaggerBtn, LaggerLabel = CreateStyledButton(LaggerFrame, "LAG")
MakeDraggable(LaggerFrame, CfgPos.saver("hud_lagger_pos"), LaggerBtn, function()
    if _G._417_toggleLagger then _G._417_toggleLagger() end
end)

local FIXED_AP_POS = _isTouchMobile and UDim2.new(0.5, -71, 0.22, 146) or UDim2.new(0.5, -312, 0.15, 72)
local APFrame = Instance.new("Frame")
APFrame.Size = UDim2.new(0, 142, 0, 40)
APFrame.Position = CfgPos.decUDim2(config.hud_ap_pos, FIXED_AP_POS)
APFrame.BackgroundColor3 = VANTA_BG
APFrame.BackgroundTransparency = 0.04
APFrame.BorderSizePixel = 0
APFrame.Parent = PeptideGui
APFrame.Visible = config.show_ap == true
Instance.new("UICorner", APFrame).CornerRadius = UDim.new(0, 0)
ApplyVantaShimmer(APFrame, 50)

local APBtn, APLabel = CreateStyledButton(APFrame, "AP")
MakeDraggable(APFrame, CfgPos.saver("hud_ap_pos"), APBtn, function()
    if _G._417_toggleAP then _G._417_toggleAP() end
end)

local function UpdateAPButton()
    local active = config.auto_parry == true
    APLabel.Text = active and "AP ON" or "AP"
    SetButtonActive(active, APBtn, APLabel)
end
UpdateAPButton()

_G._417_apFrame = APFrame
_G._417_updateAPButton = UpdateAPButton
_G._417_setAPVisible = function(value)
    APFrame.Visible = value and true or false
    config.show_ap = value and true or false
    SaveConfig(false)
end
_G._417_toggleAP = function()
    local target = not config.auto_parry
    if _G._417_setAutoParry then
        _G._417_setAutoParry(target, false)
    else
        config.auto_parry = target
        UpdateAPButton()
    end
    SaveConfig(false)
end

function UpdatePeptideHUD(enabled, showOverride)
    if enabled == nil then
        enabled = config.peptide_spam == true
    end
    local show = showOverride
    if show == nil then
        show = config.show_lagger == true
    end
    PeptideFrame.Visible = enabled
    if PeptideRunning then
        PeptideLabel.Text = "PEPTIDE: ACTIVE"
        PeptideLabel.TextColor3 = RED_GLOW
    else
        PeptideLabel.Text = "PEPTIDE: INACTIVE"
        PeptideLabel.TextColor3 = PURE_WHITE
    end
    LaggerFrame.Visible = show
    LaggerLabel.Text = PeptideRunning and "LAGGING" or "LAG"
    SetButtonActive(PeptideRunning, LaggerBtn, LaggerLabel)
end
UpdatePeptideHUD()

function StopPeptideTracks(char)
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
    if not animator then return 0 end
    local stopped = 0
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        local id = ""
        pcall(function() id = tostring(track.Animation and track.Animation.AnimationId or "") end)
        if id:find("507770677", 1, true) or id:find("14556917319", 1, true) then
            pcall(function() track:Stop(0) end)
            stopped += 1
        end
    end
    return stopped
end

function RestoreSwordPose()
    local char = LocalPlayer.Character
    if not char then return end
    local sword = char:GetAttribute("CurrentlyEquippedSword")
    if type(sword) ~= "string" or sword == "" then return end
    Skin_State.ApplyingSword = true
    pcall(function()
        local renderer = Achaotic_SwordInstances
        if renderer then
            if type(renderer.ForceEquipSwordTo) == "function" then
                renderer:ForceEquipSwordTo(char, sword)
            elseif type(renderer.EquipSwordTo) == "function" then
                renderer:EquipSwordTo(char, sword)
            end
        end
        char:SetAttribute("CurrentlyEquippedSword", sword)
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local rem = remotes and remotes:FindFirstChild("FireSwordInfo")
        if rem and rem:IsA("RemoteEvent") then
            rem:FireServer(sword)
        end
    end)
    Skin_State.ApplyingSword = false

    local controller = Skin_State.Controller
    if not controller then
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local rem = remotes and remotes:FindFirstChild("FireSwordInfo")
        if rem then
            local ok, conns = pcall(getconnections, rem.OnClientEvent)
            if ok and conns then
                for _, connection in ipairs(conns) do
                    if connection.Function then
                        local ok2, ups = pcall(getupvalues, connection.Function)
                        if ok2 and #ups == 1 and type(ups[1]) == "table" and rawget(ups[1], "SetSword") then
                            controller = ups[1]
                            Skin_State.Controller = controller
                            break
                        end
                    end
                end
            end
        end
    end
    if controller and type(controller.SetSword) == "function" then
        pcall(function() controller:SetSword(sword) end)
    end
    task.delay(0.6, function()
        local current = LocalPlayer.Character
        if not current or current:GetAttribute("CurrentlyEquippedSword") ~= sword then return end
        local Controller = Skin_State.Controller
        if Controller and type(Controller.SetSword) == "function" then
            pcall(function() Controller:SetSword(sword) end)
        end
    end)
end

function RestoreDefaultAnimations(delaySeconds)
    local restoreGen = _G._417_gen
    task.delay(delaySeconds or 1, function()
        if _G._417_gen ~= restoreGen then return end
        local char = LocalPlayer.Character
        if not char then return end
        StopPeptideTracks(char)
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        local animate = char:FindFirstChild("Animate")
        if animate and animate:IsA("BaseScript") then
            pcall(function() animate.Disabled = true end)
            task.wait(0.12)
            if _G._417_gen ~= restoreGen then return end
            pcall(function() animate.Disabled = false end)
        elseif humanoid then
            pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.Landed) end)
        end
        task.wait(0.1)
        if _G._417_gen ~= restoreGen then return end
        StopPeptideTracks(char)
        RestoreSwordPose()
        local deadline = os.clock() + 3.5
        while os.clock() < deadline do
            if _G._417_gen ~= restoreGen or PeptideRunning then return end
            StopPeptideTracks(char)
            task.wait(0.15)
        end
        StopPeptideTracks(char)
    end)
end

TogglePeptideFromKeybind = function()
    if config.peptide_spam ~= true then return end
    
    local wasRunning = PeptideRunning
    PeptideRunning = not PeptideRunning
    if wasRunning then
        RestoreDefaultAnimations(1)
    end
    
    UpdatePeptideHUD()
end

ToggleLaggerHUD = function()
    local wasRunning = PeptideRunning
    PeptideRunning = not PeptideRunning
    if wasRunning then
        RestoreDefaultAnimations(1)
    elseif config.peptide_spam ~= true then
        config.peptide_spam = true
        SaveConfig(false)
    end
    UpdatePeptideHUD()
end
_G._417_toggleLagger = ToggleLaggerHUD
_G._417_peptideFrame = PeptideFrame

local lastBallId = nil
do
    local ballGen = _G._417_gen
    task.spawn(function()
        while _G._417_gen == ballGen do
            local newId = nil
            local function scan(c)
                if not c or newId then return end
                for _, v in ipairs(c:GetChildren()) do
                    if v:GetAttribute("realBall") then newId = v:GetDebugId(); return end
                end
            end
            scan(BallsFolder)
            if not newId then scan(cachedTrainingBalls) end
            if newId and newId ~= lastBallId then ballStats.peak = 0; lastBallId = newId end
            task.wait(0.3)
        end
    end)
end

Connections = {}
BallHelper = {
    ball = {
        properties = {
            aerodynamic_time = os.clock(),
            last_warping = os.clock(),
            lerp_radians = 0,
            curving = os.clock(),
        },
    },
}
CurrentTarget = nil
Ball_Zoomies_Cache = setmetatable({}, { __mode = "k" })
Tracked_Ball, Real_Ball_Position = nil

pcall(function()
    local net = require(ReplicatedStorage.Packages._Index["sleitnick_net@0.1.0"].net)
    for _, child in ipairs(net:GetChildren()) do
        if child:IsA("UnreliableRemoteEvent") and child.Name ~= "URE/ReplicateBallPosition" then
            VMaxTrack(child.OnClientEvent:Connect(function(ball, pos)
                if not ball or not ball.Parent then
                    if ball == Tracked_Ball then Tracked_Ball, Real_Ball_Position = nil, nil end
                    return
                end
                Tracked_Ball, Real_Ball_Position = ball, pos
            end))
        end
    end
end)

local sendParry
do
    local ok, result = pcall(function()
        local Replion = require(ReplicatedStorage.Packages.Replion)
        local serverInfo = require(ReplicatedStorage.ServerInfo)
        local universeIds = require(ReplicatedStorage.Shared.UniverseIds)
        local noobParry = not serverInfo.isDungeonsMatchServer()
            and game.PlaceId ~= universeIds.RankedMatches.PlaceId
            and game.PlaceId ~= universeIds.RankedMatchesNoAbility.PlaceId
            and not serverInfo.isMedalServer()
            and not serverInfo.isClanWarServer()
            and not serverInfo.isTournamentMatchServer()
            and require(ReplicatedStorage.Common.Utils).FFlag.GetInstantFFlag("NoobParryEnabled", true)
        local Controllers = ReplicatedStorage:FindFirstChild("Controllers")
        if not Controllers then error("no Controllers") end
        local SwordsCtrl
        for _, c in ipairs(Controllers:GetChildren()) do
            if c.Name:find("SwordsController") then SwordsCtrl = c; break end
        end
        if not SwordsCtrl then error("no SwordsController folder") end
        local PRY = SwordsCtrl:FindFirstChild("PRY")
        if not PRY then error("no PRY") end
        local parryFunction = require(PRY)
        local encoder = debug.getupvalue(parryFunction, 4)
        local hash = debug.getupvalue(parryFunction, 8)
        if type(encoder) ~= "function" or hash == nil then error("bad PRY upvalues") end
        local SignalLib
        local pk = ReplicatedStorage:FindFirstChild("Packages")
        if pk then
            local direct = pk:FindFirstChild("Signal")
            if direct then
                local okS, lib = pcall(require, direct)
                if okS then SignalLib = lib end
            end
            if not SignalLib then
                local idx = pk:FindFirstChild("_Index")
                if idx then
                    for _, c in ipairs(idx:GetChildren()) do
                        if c.Name:find("Signal") then
                            local okS, lib = pcall(require, c)
                            if okS then SignalLib = lib; break end
                        end
                    end
                end
            end
        end
        if not SignalLib then error("no Signal lib") end
        local remote, key, timeKey
        local timeHash = {}
        local durations = {1.5, 1.25, 1, 0.75, 0.625}
        local signal = SignalLib.new()
        VMaxTrack(signal:Connect(parryFunction))
        local function capture(event, eventHash, eventKey, proof, duration, direction, targets, aim, flag)
            if eventHash == hash and type(eventKey) == "string" and type(proof) == "string"
                and type(duration) == "number" and typeof(direction) == "CFrame"
                and type(targets) == "table" and type(aim) == "table" and type(flag) == "boolean" then
                remote, key = event, eventKey
            end
        end
        local fireServer
        fireServer = hookfunction(Instance.new("RemoteEvent").FireServer, newcclosure(function(event, ...)
            local caller = (not checkcaller) or (function()
                local ok, r = pcall(checkcaller); return ok and r
            end)()
            if not remote and not caller then capture(event, ...) end
            return fireServer(event, ...)
        end))
        local pd = Replion.Client:WaitReplion("Data")
        return function(direction, targets, aim)
            local tp = pd and pd:Get("timesParried") or 0
            local duration = durations[tp + 1] or 0.5
            if noobParry then
                local kills = pd:Get("TotalStats.Kills") or 0
                duration = kills < 20 and duration * kills / 20 or duration
            end
            if not key then signal:Fire(duration, direction, targets, aim, false) return true end
            timeKey = timeKey or encoder(key, "TIME")
            if type(timeKey) ~= "string" or #timeKey == 0 then return false end
            local stamp = tostring(math.floor(workspace:GetServerTimeNow() * 100))
            table.clear(timeHash)
            for i = 1, #stamp do
                timeHash[i] = string.char(bit32.bxor(
                    (string.byte(stamp, i) + i) % 256,
                    string.byte(timeKey, (i - 1) % #timeKey + 1)
                ))
            end
            fireServer(remote, hash, key, table.concat(timeHash), duration, direction, targets, aim, false)
            return true
        end
    end)
    if ok and result then
        sendParry = result
    end
end

if not sendParry then
    local replicated_storage = ReplicatedStorage
    local _token
    local controllersFolder = replicated_storage:FindFirstChild("Controllers")
    if controllersFolder and debug and debug.info and debug.getupvalues then
        for _, desc in ipairs(controllersFolder:GetDescendants()) do
            if desc:IsA("ModuleScript") and desc.Name:find("PRY", 1, true) then
                local okM, mod = pcall(require, desc)
                if okM and type(mod) == "function" then
                    for _, v in debug.getupvalues(mod) do
                        if type(v) == "function" then _token = v; break end
                    end
                end
                if _token then break end
            end
        end
    end
    local function _tokenize(uid)
        if type(_token) ~= "function" or type(uid) ~= "string" then return nil end
        local time = tostring(math.floor(workspace:GetServerTimeNow() * 100))
        local key = _token(uid, "TIME")
        if type(key) ~= "string" or #key == 0 then return nil end
        local chars = table.create(#time)
        for i = 1, #time do
            chars[i] = string.char(bit32.bxor(
                (string.byte(time, i) + i) % 256,
                string.byte(key, (i - 1) % #key + 1)
            ))
        end
        return table.concat(chars)
    end
    local _reverted, _original = {}, {}
    local function _is_valid(a)
        return #a == 8 and type(a[2]) == "string" and type(a[3]) == "string"
            and type(a[4]) == "number" and typeof(a[5]) == "CFrame"
            and type(a[6]) == "table" and type(a[7]) == "table" and type(a[8]) == "boolean"
    end
    local function _hook(remote)
        if _reverted[remote] then return end
        local meta = getrawmetatable(remote)
        if not meta or _original[meta] then return end
        _original[meta] = true
        setreadonly(meta, false)
        local oldIndex = meta.__index
        meta.__index = function(self, k)
            if (k == "FireServer" and self:IsA("RemoteEvent")) or (k == "InvokeServer" and self:IsA("RemoteFunction")) then
                return function(_, ...)
                    local a = {...}
                    if _is_valid(a) and not _reverted[self] then _reverted[self] = a end
                    return oldIndex(self, k)(_, table.unpack(a))
                end
            end
            return oldIndex(self, k)
        end
        setreadonly(meta, true)
    end
    if getrawmetatable and setreadonly then
        local remotesFolder = replicated_storage:FindFirstChild("Remotes")
        local scanRoot = remotesFolder or replicated_storage
        for _, rem in ipairs(scanRoot:GetDescendants()) do
            if rem:IsA("RemoteEvent") or rem:IsA("RemoteFunction") then _hook(rem) end
        end
    end
    task.wait(0.5)
    local function getScrieieRemote()
        for rem, args in pairs(_reverted) do
            if rem and rem.Parent and rem:IsA("RemoteEvent") and type(args) == "table" then
                return rem, args
            end
        end
    end
    sendParry = function(direction, targets, aim)
        local rem, args = getScrieieRemote()
        if not rem or not args then return false end
        local token = _tokenize(args[2])
        if not token then return false end
        rem:FireServer(args[1], args[2], token, 0.5, direction, targets, aim, false)
        return true
    end
end

if not sendParry then
    sendParry = function() return false end
end

linear_predict = function(a, b, t)
    return a + (b - a) * t
end

function BallHelper.get_ball()
    for _, b in ipairs(BallsFolder:GetChildren()) do
        if b:GetAttribute("realBall") then return b end
    end
    if cachedTrainingBalls then
        for _, b in ipairs(cachedTrainingBalls:GetChildren()) do
            if b:GetAttribute("realBall") then return b end
        end
    end
end

local function select_target_by_mouse()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local aimX, aimY
    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        local vp = cam.ViewportSize
        aimX, aimY = vp.X * 0.5, vp.Y * 0.5
    else
        local mp = UserInputService:GetMouseLocation()
        aimX, aimY = mp.X, mp.Y
    end
    local ray = cam:ScreenPointToRay(aimX, aimY)
    local best, bestDot = nil, -math.huge
    local camPos = cam.CFrame.Position
    for _, c in ipairs(AliveFolder:GetChildren()) do
        if c.Name ~= LocalPlayer.Name and c.PrimaryPart then
            local dir = (c.PrimaryPart.Position - camPos)
            local mag = dir.Magnitude
            if mag > 0.001 then
                local dot = ray.Direction:Dot(dir / mag)
                if dot > bestDot then bestDot = dot; best = c end
            end
        end
    end
    CurrentTarget = best
    return best
end

local function IsMouseTargetValid(character)
    if not character or character == LocalPlayer.Character then return false end
    if character:GetAttribute("Dead") then return false end
    return true
end

local function GetMouseTarget()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local mouseX, mouseY
    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        local vp = cam.ViewportSize
        mouseX, mouseY = vp.X * 0.5, vp.Y * 0.5
    else
        local mp = UserInputService:GetMouseLocation()
        mouseX, mouseY = mp.X, mp.Y
    end
    local best, bestDist = nil, math.huge
    for _, c in ipairs(AliveFolder:GetChildren()) do
        if c.PrimaryPart and IsMouseTargetValid(c) then
            local pt, onScreen = cam:WorldToViewportPoint(c.PrimaryPart.Position)
            if onScreen then
                local dist = (Vector2.new(pt.X, pt.Y) - Vector2.new(mouseX, mouseY)).Magnitude
                if dist < bestDist then bestDist = dist; best = c end
            end
        end
    end
    return best, mouseX, mouseY
end

local function LeadTargetPosition(origin, character)
    local part = character and (character.PrimaryPart or character:FindFirstChild("HumanoidRootPart"))
    if not part then return nil end
    local pos = part.Position
    local vel = part.AssemblyLinearVelocity
    if vel and vel.Magnitude > 1 then
        local lead = math.clamp((pos - origin).Magnitude / 220, 0, 0.35)
        pos += Vector3.new(vel.X, 0, vel.Z) * lead
    end
    return pos
end

local function GetDotCFrame(base)
    local char = LocalPlayer.Character
    local cp = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
    if not cp then return base end
    local nearest, bestD = nil, math.huge
    for _, e in ipairs(AliveFolder:GetChildren()) do
        if e ~= char and e:FindFirstChild("HumanoidRootPart") then
            local d = (cp.Position - e.HumanoidRootPart.Position).Magnitude
            if d < bestD then bestD = d; nearest = e end
        end
    end
    if nearest then
        return CFrame.lookAt(base.Position, nearest.HumanoidRootPart.Position + Vector3.new(0, 1.75, 0))
    end
    return base
end

local function ApplyCurveToCFrame(base, isClashSpam)
    if isClashSpam then
        return base
    end
    local curveType = config.curve_method or "camera"
    if curveType == "camera" then return base end
    if curveType == "dot" then
        return GetDotCFrame(base)
    end
    local r = CFrame.new()
    if curveType == "backwards" then r = CFrame.Angles(0, math.rad(180), 0)
    elseif curveType == "down" then r = CFrame.Angles(math.rad(-45), 0, 0)
    elseif curveType == "up" then r = CFrame.Angles(math.rad(45), 0, 0) end
    return base * r
end

Snapshot = {
    cachedAt = 0,
    pingAt = 0,
    screenPositions = {},
    aim = {0, 0},
    curveCFrame = CFrame.new(),
    neutralCFrame = CFrame.new(),
    dotCFrame = CFrame.new(),
    ping = 0,
}
local SNAP_INTERVAL = 1/30
local PING_INTERVAL = 0.6

local function RefreshSnapshot(now)
    if now - Snapshot.pingAt > PING_INTERVAL then
        Snapshot.pingAt = now
        local ok, val = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
        if ok and type(val) == "number" then
            Snapshot.ping = val
        end
    end
    if now - Snapshot.cachedAt < SNAP_INTERVAL then return end
    Snapshot.cachedAt = now
    local cam = workspace.CurrentCamera
    if not cam then return end
    select_target_by_mouse()
    local baseCf = cam.CFrame
    local vp = cam.ViewportSize
    if config.aim_targeting == "mouse" then
        local target, mouseX, mouseY = GetMouseTarget()
        local targetPos = target and LeadTargetPosition(cam.CFrame.Position, target)
        if targetPos then
            baseCf = CFrame.lookAt(cam.CFrame.Position, targetPos)
            Snapshot.aim = { mouseX, mouseY }
        else
            Snapshot.aim = { vp.X * 0.5, vp.Y * 0.5 }
        end
    else
        Snapshot.aim = { vp.X * 0.5, vp.Y * 0.5 }
    end
    Snapshot.neutralCFrame = baseCf
    Snapshot.curveCFrame = ApplyCurveToCFrame(baseCf, false)
    Snapshot.dotCFrame = GetDotCFrame(baseCf)
    table.clear(Snapshot.screenPositions)
    for _, c in ipairs(AliveFolder:GetChildren()) do
        if c.PrimaryPart then
            local pt, onScreen = cam:WorldToScreenPoint(c.PrimaryPart.Position)
            if onScreen then Snapshot.screenPositions[c.Name] = pt end
        end
    end
end
_G._417_refreshSnapshotNow = function()
    Snapshot.cachedAt = 0
    RefreshSnapshot(os.clock())
end
VMaxTrack(RunService.PreSimulation:Connect(function() RefreshSnapshot(os.clock()) end))

local cachedInClash = false
local lastClashCheck = 0

IsInClash = function()
    local now = os.clock()
    if now - lastClashCheck < 0.06 then
        return cachedInClash
    end
    lastClashCheck = now
    local char = LocalPlayer.Character
    if not char or not char.PrimaryPart then
        cachedInClash = false
        return false
    end
    local myPos = char.PrimaryPart.Position
    local ball = Tracked_Ball and Tracked_Ball.Parent and Tracked_Ball or BallHelper.get_ball()
    if ball then
        local ballPos = (ball == Tracked_Ball and Real_Ball_Position) or ball.Position
        if (myPos - ballPos).Magnitude <= 38 then
            cachedInClash = true
            return true
        end
    end
    local aliveChildren = AliveFolder:GetChildren()
    for i = 1, #aliveChildren do
        local other = aliveChildren[i]
        if other ~= char and other.PrimaryPart then
            if (myPos - other.PrimaryPart.Position).Magnitude <= 28 then
                cachedInClash = true
                return true
            end
        end
    end
    cachedInClash = false
    return false
end

function BallHelper.parry(forceNeutralNoCurve)
    if _G._417_parryWindow then _G._417_parryWindow() end
    if isInLobby() then
        if not hasBallAnywhere() then return end
    end
    local useNeutral = forceNeutralNoCurve or (spamActive and IsInClash())
    local dirCFrame
    if useNeutral then
        dirCFrame = (config.clash_dot and IsInClash()) and Snapshot.dotCFrame or Snapshot.neutralCFrame
    else
        dirCFrame = Snapshot.curveCFrame
    end
    if not dirCFrame then return end
    pcall(sendParry, dirCFrame, Snapshot.screenPositions, Snapshot.aim)
end

end
local spamCPS, resetPI, parryActive, parried_balls, SetAutoParry, ToggleAutoParryFromKeybind, VMaxFireAbility
do
spamCPS = math.clamp((tonumber(config.spam_cps) or 480), 120, 2000)
local SPAM_MAX_DT = 0.035
local SPAM_MAX_PER_FRAME = 10
local SPAM_MAX_BURST = 4

local PI = {
    targetRate = spamCPS,
    measuredRate = 0,
    integral = 0,
    integralMin = -4000,
    integralMax = 4000,
    kp = 0.28,
    ki = 0.04,
    window = 0.08,
    windowTime = 0,
    windowFires = 0,
    effectiveRate = spamCPS,
}

resetPI = function()
    if config.spam_ver == "bursts" then
        SPAM_MAX_DT = 0.05
        SPAM_MAX_PER_FRAME = math.clamp(math.ceil(spamCPS / 24), 8, 32)
        SPAM_MAX_BURST = math.clamp(math.ceil(spamCPS / 40), 4, 12)
        PI.integralMin = -8000
        PI.integralMax = 8000
        PI.kp = 0.35
        PI.ki = 0.06
        PI.window = 0.05
    else
        SPAM_MAX_DT = 0.035
        SPAM_MAX_PER_FRAME = math.clamp(math.ceil(spamCPS / 28), 4, 16)
        SPAM_MAX_BURST = math.clamp(math.ceil(spamCPS / 45), 2, 6)
        PI.integralMin = -4000
        PI.integralMax = 4000
        PI.kp = 0.28
        PI.ki = 0.04
        PI.window = 0.08
    end
    PI.targetRate = spamCPS
    PI.effectiveRate = spamCPS
    PI.integral = 0
    PI.measuredRate = 0
    PI.windowTime = 0
    PI.windowFires = 0
    SpamAcc = 0
end

local function SendParry()
    return pcall(BallHelper.parry, true)
end

local hudUpdateAcc = 0

VMaxTrack(RunService.Heartbeat:Connect(function(dt)
    StepVisualAnimations(dt)

    local safeDt = math.clamp(dt, 0, SPAM_MAX_DT)
    local antiLagScale = AntiLagTick(dt)

    if spamActive then
        TriggerSpamAnimation()
    end

    if not spamActive then
        SpamAcc = 0
        PI.integral = 0
        PI.windowTime = 0
        PI.windowFires = 0
    else
        if is_player_alive_and_in_alive() and LocalPlayer.Character and LocalPlayer.Character.PrimaryPart then
            local activeTargetRate = PI.targetRate * antiLagScale
            PI.windowTime = PI.windowTime + safeDt
            if PI.windowTime >= PI.window then
                local measured = PI.windowFires / PI.windowTime
                PI.measuredRate = PI.measuredRate * 0.6 + measured * 0.4
                local err = activeTargetRate - PI.measuredRate
                PI.integral = math.clamp(PI.integral + err * PI.windowTime, PI.integralMin, PI.integralMax)
                local correction = PI.kp * err + PI.ki * PI.integral
                local rateMin, rateMax = 0.65, 1.45
                if config.spam_ver == "bursts" then
                    rateMin, rateMax = 0.75, 1.65
                end
                PI.effectiveRate = math.clamp(activeTargetRate + correction, activeTargetRate * rateMin, activeTargetRate * rateMax)
                PI.windowTime = 0
                PI.windowFires = 0
            end

            local interval = 1 / math.max(PI.effectiveRate, 1)
            SpamAcc = SpamAcc + safeDt
            local maxBurstAcc = interval * SPAM_MAX_BURST
            if SpamAcc > maxBurstAcc then
                SpamAcc = maxBurstAcc
            end

            local clashThrottle = 1
            if config.spam_ver == "bursts" and (antiLagScale < 1.0 or safeDt > 0.025) then
                clashThrottle = 0.65
            end
            local maxFrameFires = math.max(1, math.floor(SPAM_MAX_PER_FRAME * antiLagScale * clashThrottle))
            local fires = math.floor(SpamAcc / interval)
            if fires > maxFrameFires then fires = maxFrameFires end
            if fires > 0 then
                SpamAcc = SpamAcc - fires * interval
                if SpamAcc < 0 then SpamAcc = 0 end
                PI.windowFires = PI.windowFires + fires
                for _ = 1, fires do
                    SendParry()
                end
            end
        else
            SpamAcc = 0
        end
    end

    if SpeedFrame.Visible then
        hudUpdateAcc += safeDt
        if hudUpdateAcc >= 0.08 then
            hudUpdateAcc = 0
            UpdateBallSpeedHUD()
        end
    else
        hudUpdateAcc = 0
    end
end))

function BallHelper.ball_curved(ball)
    ball = ball or BallHelper.get_ball()
    if not ball then return false end
    local props = BallHelper.ball.properties
    local zoomies = Ball_Zoomies_Cache[ball] or ball:FindFirstChild("zoomies")
    if not zoomies then return false end
    Ball_Zoomies_Cache[ball] = zoomies
    local velocity = zoomies.VectorVelocity
    if velocity.Magnitude < 1 then return false end
    local velUnit = velocity.Unit
    local ballPos = (ball == Tracked_Ball and Real_Ball_Position) or ball.Position
    local myPos = LocalPlayer.Character and LocalPlayer.Character.PrimaryPart and LocalPlayer.Character.PrimaryPart.Position
    if not myPos then return false end
    local deltaPos = myPos - ballPos
    local distance = deltaPos.Magnitude
    if distance < 0.01 then return false end
    local toMe = deltaPos / distance
    local dotProduct = toMe:Dot(velUnit)
    local speed = velocity.Magnitude
    local speedFactor = math.min(speed / 100, 40)
    local accelDir = (velUnit - velocity).Unit
    local crossDot = toMe:Dot(accelDir)
    local dotDifference = dotProduct - crossDot
    local pingMs = Snapshot.ping
    local pingThreshold = 0.5 - (pingMs / 1000)
    local timeToImpact = distance / speed - (pingMs / 1000)
    local minDistance = 15 - math.min(distance / 1000, 15) + speedFactor
    local clampedDot = math.clamp(dotProduct, -1, 1)
    local angleRad = math.rad(math.asin(clampedDot))
    props.lerp_radians = linear_predict(props.lerp_radians, angleRad, 0.8)
    if speed > 100 and timeToImpact > pingMs / 10 then
        minDistance = math.max(minDistance - 15, 15)
    end
    if distance < minDistance then return false end
    if dotDifference < pingThreshold then return true end
    if props.lerp_radians < 0.018 then props.last_warping = os.clock() end
    if (os.clock() - props.last_warping) < (timeToImpact / 1.5) then return true end
    if (os.clock() - props.curving) < (timeToImpact / 1.5) then return true end
    return dotProduct < pingThreshold
end

local function GetEffectiveAccuracyValue()
    if config.random_accuracy_35_75 then
        local low = math.clamp(math.floor(tonumber(config.random_accuracy_min) or 35), 1, 100)
        local high = math.clamp(math.floor(tonumber(config.random_accuracy_max) or 75), 1, 100)
        if low > high then low, high = high, low end
        if high <= low then
            _G._417_accRoll = low
            return low
        end
        local rolled = math.random(low, high)
        _G._417_accRoll = rolled
        return rolled
    end
    local value = math.clamp(tonumber(config.accuracy) or 100, 1, 100)
    _G._417_accRoll = value
    return value
end

local function GetAccuracyMultiplier(value)
    return 1.285 * (math.clamp(tonumber(value) or 100, 1, 100) / 100)
end

_G._417_getAcc = GetEffectiveAccuracyValue

parryActive = false
parried_balls = setmetatable({}, { __mode = "k" })
local tracked_balls = setmetatable({}, { __mode = "k" })
local _reusableBalls = {}

local function collectRealBallsInto(out)
    table.clear(out)
    local firstReal = nil
    for _, b in ipairs(BallsFolder:GetChildren()) do
        if b:GetAttribute("realBall") then
            out[#out + 1] = b
            if not firstReal then firstReal = b end
        end
    end
    if cachedTrainingBalls then
        for _, b in ipairs(cachedTrainingBalls:GetChildren()) do
            if b:GetAttribute("realBall") then
                out[#out + 1] = b
                if not firstReal then firstReal = b end
            end
        end
    end
    return firstReal
end

local FallbackAbilityNames = {
    phantom = "Phantom",
    sof = "Sword Of Fire",
    sing = "Sing",
    inf = "Infinity",
    tsunami = "Tsunami",
    fracture = "Fracture",
    rd = "Raging Deflection",
    calmigdeflection = "Calming Deflection",
    flashcounter = "Flash Counter",
    doppelganger = "Doppelganger",
    deathslash = "Death Slash",
    ninjadash = "Ninja Dash",
    aerodynamic = "Aerodynamic Slash",
    galesedge = "Gale's Edge",
    necromancer = "Necromancer",
    rapture = "Rapture",
    telekenesis = "Telekinesis",
    dribble = "Dribble",
    dragonspirit = "Dragon Spirit",
    timehole = "Time Hole",
    freeze = "Freeze",
    forcefield = "Forcefield",
    quantumarena = "Quantum Arena",
}

local function VMaxNormalizeAbility(s2)
    return tostring(s2 or ""):lower():gsub("[^%a]", "")
end

local FallbackAbilitySet = {}
for short, full in pairs(FallbackAbilityNames) do
    FallbackAbilitySet[short] = true
    FallbackAbilitySet[VMaxNormalizeAbility(full)] = true
end

local function VMaxEquippedAbilityName()
    local ability = LocalPlayer:GetAttribute("CurrentlyEquippedAbility")
    if not ability or ability == "" then
        ability = LocalPlayer:GetAttribute("EquippedAbility")
    end
    return ability
end

local function MyEquippedAbilityQualifies()
    local ability = VMaxEquippedAbilityName()
    if not ability or ability == "" then return false end
    return FallbackAbilitySet[VMaxNormalizeAbility(ability)] == true
end

local ABILITY_READY_MARGIN = 0.35
local lastAbilityFire = 0
local abilityFireSanitized = nil
VMaxFireAbility = function()
    if os.clock() - lastAbilityFire < 1 then return false end
    if not is_player_alive_and_in_alive() then return false end
    if not workspace:GetAttribute("GameActive") then return false end
    local char = LocalPlayer.Character
    if not char then return false end
    if char:GetAttribute("PULSED") then return false end
    if char:GetAttribute("Stunned") then return false end
    if char:GetAttribute("AbilityActive") then return false end
    local expires = char:GetAttribute("CooldownExpiration")
    local pingSec = (Snapshot.ping or 0) / 1000
    if expires and workspace:GetServerTimeNow() < expires + ABILITY_READY_MARGIN + pingSec then
        return false
    end
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    local hotbar = playerGui and playerGui:FindFirstChild("Hotbar")
    local abilityButton = hotbar and hotbar:FindFirstChild("Ability")
    if not abilityButton or not abilityButton.Visible then
        abilityButton = hotbar and (hotbar:FindFirstChild("NewAbilityButton") or abilityButton)
    end
    if abilityButton then
        local gradient = abilityButton:FindFirstChild("UIGradient")
        if gradient and gradient.Offset.Y < 0.45 then return false end
        local ready = abilityButton:FindFirstChild("ready")
        if ready and not ready.Visible then return false end
        local duration = abilityButton:FindFirstChild("Duration")
        if duration and duration.Visible then return false end
        local red = abilityButton:FindFirstChild("Red")
        if red and red.Visible then return false end
    end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local button = remotes and remotes:FindFirstChild("AbilityButtonPress")
    if not button or not button:IsA("BindableEvent") then return false end
    lastAbilityFire = os.clock()
    if not abilityFireSanitized then
        abilityFireSanitized = function(target)
            target:Fire()
        end
        pcall(setfenv, abilityFireSanitized, {})
    end
    return (pcall(abilityFireSanitized, button))
end

local FALLBACK_TTI = 0.15
local FALLBACK_DOT = 0.7
local FALLBACK_RANGE = 100
local FALLBACK_SUCCESS_HOLD = 0.5
local parryAttemptAt = setmetatable({}, { __mode = "k" })
local ballPrevPos = setmetatable({}, { __mode = "k" })
local ballPrevTime = setmetatable({}, { __mode = "k" })
local ballMoveVel = setmetatable({}, { __mode = "k" })
local ballAccRoll = setmetatable({}, { __mode = "k" })
_G._417_resetAccRolls = function()
    table.clear(ballAccRoll)
end

_G._417_cdGuard.getCooldownState = function()
    local cd = _G._417_cdGuard
    local failedAt = cd and cd.failedAt or 0
    local failedRecently = failedAt > 0 and (os.clock() - failedAt) < 2
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    local hotbar = playerGui and playerGui:FindFirstChild("Hotbar")
    local block = hotbar and hotbar:FindFirstChild("Block")
    if block and not block.Visible then
        block = hotbar:FindFirstChild("NewBlockButton") or block
    end
    local gradient = block and block:FindFirstChild("UIGradient")
    if gradient then
        return gradient.Offset.Y < 0.45 or failedRecently
    end
    return failedRecently
end

_G._417_cdGuard.tryFallback = function(ball)
    if not config.cooldown_protection then return false end
    local cd = _G._417_cdGuard
    local now = os.clock()
    if now - (cd.lastFallbackAt or 0) < 0.5 then return false end
    if not MyEquippedAbilityQualifies() then return false end
    if cd.handledBall == ball and now - cd.handledAt < 2 then return false end
    local lastSuccess = _G._417_parrySuccessAt
    if lastSuccess and now - lastSuccess < FALLBACK_SUCCESS_HOLD then return false end
    if not VMaxFireAbility() then return false end
    cd.lastFallbackAt = now
    cd.failedAt = 0
    cd.handledBall = ball
    cd.handledAt = now
    if ball then parried_balls[ball] = true end
    return true
end

local function onAutoParryHeartbeat()
    local cd = _G._417_cdGuard
    if cd then
        cd.ticks = (cd.ticks or 0) + 1
        cd.lastTickAt = os.clock()
    end
    if isInLobby() then return end
    if not is_player_alive_and_in_alive() then return end
    local char = LocalPlayer.Character
    if not char or not char.PrimaryPart then return end

    local realBall = collectRealBallsInto(_reusableBalls)
    if #_reusableBalls == 0 then return end
    if _G._417_parryWindow then _G._417_parryWindow() end

    local props = BallHelper.ball.properties
    local realBallTarget = realBall and realBall:GetAttribute("target")
    local pingMs = Snapshot.ping
    local pingSec = pingMs / 1000
    local pingBase = math.clamp((pingMs / 10) / 10, 4.5, 16)
    local myPos = char.PrimaryPart.Position
    local myName = LocalPlayer.Name
    local parryOnCd = cd and cd.getCooldownState()

    for i = 1, #_reusableBalls do
        local ball = _reusableBalls[i]
        local zoomies = Ball_Zoomies_Cache[ball] or ball:FindFirstChild("zoomies")
        if zoomies then
            Ball_Zoomies_Cache[ball] = zoomies
            local ballUnparryable = false
            local ballPosNow = (ball == Tracked_Ball and Real_Ball_Position) or ball.Position
            local nowT = os.clock()
            local prevPos = ballPrevPos[ball]
            local prevT = ballPrevTime[ball]
            local moveVel = prevPos and prevT and (ballPosNow - prevPos) / math.max(nowT - prevT, 0.001) or Vector3.zero
            if moveVel.Magnitude > 1 then ballMoveVel[ball] = moveVel end
            moveVel = ballMoveVel[ball] or Vector3.zero
            ballPrevPos[ball] = ballPosNow
            ballPrevTime[ball] = nowT
            if not tracked_balls[ball] then
                tracked_balls[ball] = true
                VMaxTrack(ball:GetAttributeChangedSignal("target"):Connect(function()
                    parried_balls[ball] = nil
                    parryAttemptAt[ball] = nil
                    ballAccRoll[ball] = nil
                    parryActive = false
                end))
                VMaxTrack(ball.Destroying:Connect(function()
                    parried_balls[ball] = nil
                    parryAttemptAt[ball] = nil
                    ballAccRoll[ball] = nil
                    tracked_balls[ball] = nil
                    Ball_Zoomies_Cache[ball] = nil
                end))
            end

            if config.auto_parry and not parried_balls[ball] and not parryActive and ball:GetAttribute("target") == myName then
                local ballPos = (ball == Tracked_Ball and Real_Ball_Position) or ball.Position
                local velocity = zoomies.VectorVelocity
                local rawSpeed = velocity.Magnitude
                if rawSpeed >= 1 then
                    local deltaPos = myPos - ballPos
                    local distance = deltaPos.Magnitude
                    local toPlayer = distance > 0.001 and (deltaPos / distance) or Vector3.zero
                    local closingDot = velocity.Unit:Dot(toPlayer)

                    local predictedPos = ballPos + velocity * (pingSec + 0.012)
                    local predictedDist = (myPos - predictedPos).Magnitude

                    local speedAdjusted = math.min(math.max(rawSpeed - 8.0, 0), 850)
                    local speedCoefficient = 2.55 + speedAdjusted * 0.0019
                    local minPossibleMult = GetAccuracyMultiplier(
                        config.random_accuracy_35_75
                            and math.min(
                                math.clamp(math.floor(tonumber(config.random_accuracy_min) or 35), 1, 100),
                                math.clamp(math.floor(tonumber(config.random_accuracy_max) or 75), 1, 100)
                            )
                            or (tonumber(config.accuracy) or 100)
                    )
                    local maxTargetDistance = pingBase + math.max(rawSpeed / math.max(speedCoefficient * minPossibleMult, 0.35), 9.0)

                    if closingDot > 0.15 and (distance <= maxTargetDistance or predictedDist <= maxTargetDistance) then
                        local rolledAcc = ballAccRoll[ball]
                        if not rolledAcc then
                            rolledAcc = GetEffectiveAccuracyValue()
                            ballAccRoll[ball] = rolledAcc
                        end
                        local rolledMult = GetAccuracyMultiplier(rolledAcc)
                        local scaledAg = math.max(speedCoefficient * rolledMult, 0.35)
                        local targetDistance = pingBase + math.max(rawSpeed / scaledAg, 9.0)

                        local isCurving = BallHelper.ball_curved(ball)
                        local skipParry = false
                        if ball:FindFirstChild("AeroDynamicSlashVFX") then
                            Debris:AddItem(ball.AeroDynamicSlashVFX, 0)
                            props.aerodynamic_time = os.clock()
                        end
                        if RuntimeFolder:FindFirstChild("Tornado") then
                            local tTime = RuntimeFolder.Tornado:GetAttribute("TornadoTime") or 1
                            if (os.clock() - props.aerodynamic_time) < tTime + 0.314159 then
                                skipParry = true
                            end
                        end
                        if not skipParry and realBallTarget == myName and isCurving then
                            skipParry = true
                        end
                        ballUnparryable = skipParry

                        if not skipParry and (distance <= targetDistance or predictedDist <= targetDistance) then
                            parried_balls[ball] = true
                            parryActive = true
                            _G._417_lastParryAt = os.clock()
                            if cd and cd.markAttempt then cd.markAttempt() end
                            parryAttemptAt[ball] = _G._417_lastParryAt
                            BallHelper.parry(false)
                            local token = os.clock()
                            task.delay(0.28, function()
                                if os.clock() - token >= 0.28 then parryActive = false end
                            end)
                        end
                    end
                end
            end
            if ball:GetAttribute("target") == myName and not parried_balls[ball] and not parryActive then
                local deltaPos = myPos - ballPosNow
                local distance = deltaPos.Magnitude
                local relVel = moveVel - char.PrimaryPart.AssemblyLinearVelocity
                local speed = relVel.Magnitude
                local lastSuccess = _G._417_parrySuccessAt
                if distance > 0.001 and distance <= FALLBACK_RANGE and speed > 1
                    and not (lastSuccess and os.clock() - lastSuccess < FALLBACK_SUCCESS_HOLD) then
                    local attempt = parryAttemptAt[ball]
                    local now = os.clock()
                    local resolved = attempt == nil or (now - attempt) >= math.max(0.14, pingSec + 0.08)
                    local lastAttempt = _G._417_lastParryAt
                    if not parryOnCd and attempt == nil and not ballUnparryable then
                        ballUnparryable = BallHelper.ball_curved(ball)
                    end
                    local allow = false
                    if ballUnparryable and attempt == nil then
                        allow = true
                    elseif parryOnCd then
                        allow = not lastAttempt or (now - lastAttempt) >= math.max(0.18, pingSec + 0.12)
                    end
                    local tti = distance / speed
                    if allow and resolved and relVel.Unit:Dot(deltaPos / distance) > FALLBACK_DOT
                        and tti <= (parryOnCd and 0.35 or FALLBACK_TTI) then
                        cd.tryFallback(ball)
                    end
                end
            end
        end
    end
end

SetAutoParry = function(enabled, skipUiSync)
    local nextState = enabled and true or false
    local shouldRun = nextState or config.cooldown_protection
    if config.auto_parry == nextState and ((shouldRun and Connections.auto_parry ~= nil) or (not shouldRun and Connections.auto_parry == nil)) then
        return
    end
    config.auto_parry = nextState

    if shouldRun then
        if not Connections.auto_parry then
            Connections.auto_parry = VMaxTrack(RunService.PreSimulation:Connect(onAutoParryHeartbeat))
        end
    else
        if Connections.auto_parry then
            Connections.auto_parry:Disconnect()
            Connections.auto_parry = nil
        end
        parryActive = false
    end
    if not skipUiSync and _G._417_apToggleState then
        pcall(function()
            if _G._417_apToggleState:get() ~= nextState then
                _G._417_apToggleState:set(nextState)
            end
        end)
    end
    if _G._417_updateAPButton then _G._417_updateAPButton() end
end
_G._417_setAutoParry = SetAutoParry

ToggleAutoParryFromKeybind = function()
    SetAutoParry(not config.auto_parry, false)
    SaveConfig(false)
end
end

local EnableAvatarSpoofer, DisableAvatarSpoofer, AbilityESP_Enable, AbilityESP_Disable
do
local AvatarSpooferState = { userId = nil, applied = false, connAdded = nil, connKillFeed = nil }

local function WeldAccessory(accessory, character)
    local handle = accessory:FindFirstChild("Handle")
    if not handle then return end
    local attachment = handle:FindFirstChildOfClass("Attachment")
    if not attachment then return end
    local target = character:FindFirstChild(attachment.Name, true)
    if not target then return end
    local weld = Instance.new("Weld")
    weld.Part0 = handle
    weld.Part1 = target.Parent
    weld.C0 = attachment.CFrame
    weld.C1 = target.CFrame
    weld.Parent = handle
    handle.Anchored = false
end

local function NormalizeUserId(value)
    local n = tonumber(value)
    if not n or n < 1 then return nil end
    return math.floor(n)
end

local function ApplyAvatar(character, userId, attributeName, suppressHat)
    userId = NormalizeUserId(userId)
    if not character or not userId then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    local attrName = attributeName or "VMaxApplied"
    if character:GetAttribute(attrName) == userId then return end
    character:SetAttribute(attrName, userId)
    local ok, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserId(userId) end)
    if not ok or not desc then character:SetAttribute(attrName, nil) return end
    local ok2, model = pcall(function() return Players:CreateHumanoidModelFromDescription(desc, humanoid.RigType) end)
    if not ok2 or not model then character:SetAttribute(attrName, nil) return end
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Accessory") or child:IsA("Shirt") or child:IsA("Pants") or child:IsA("ShirtGraphic") or child:IsA("BodyColors") or child:IsA("CharacterMesh") then
            child:Destroy()
        end
    end
    local function getMeshId(part)
        if part:IsA("MeshPart") then return part.MeshId end
        local sm = part:FindFirstChildOfClass("SpecialMesh")
        return sm and sm.MeshId or ""
    end
    for _, child in ipairs(model:GetChildren()) do
        if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" then
            local mine = character:FindFirstChild(child.Name)
            if mine and getMeshId(child) ~= getMeshId(mine) then
                local sm = mine:FindFirstChildOfClass("SpecialMesh")
                if sm then sm:Destroy() end
                local sm2 = child:FindFirstChildOfClass("SpecialMesh")
                if sm2 then sm2:Clone().Parent = mine end
                if child:IsA("MeshPart") and mine:IsA("MeshPart") then
                    mine.MeshId = child.MeshId
                    mine.TextureID = child.TextureID
                end
            end
        elseif child:IsA("CharacterMesh") then
            child:Clone().Parent = character
        end
    end
    for _, child in ipairs(model:GetChildren()) do
        if child:IsA("Shirt") or child:IsA("Pants") or child:IsA("ShirtGraphic") or child:IsA("BodyColors") then
            child:Clone().Parent = character
        end
    end
    for _, child in ipairs(model:GetChildren()) do
        if child:IsA("Accessory") then
            local clone = child:Clone()
            humanoid:AddAccessory(clone)
            WeldAccessory(clone, character)
        end
    end
    local head = character:FindFirstChild("Head")
    local head2 = model:FindFirstChild("Head")
    if head and head2 then
        local decal = head:FindFirstChildOfClass("Decal")
        local decal2 = head2:FindFirstChildOfClass("Decal")
        if decal2 then
            if decal then decal.Texture = decal2.Texture else decal2:Clone().Parent = head end
        elseif decal then
            decal:Destroy()
        end
    end
    model:Destroy()
    AvatarSpooferState.applied = true
    if not suppressHat and HatSpoofer.enabled and HatSpoofer.accessoryId then
        task.defer(function()
            ApplyHatAccessory(character, HatSpoofer.accessoryId)
        end)
    end
end
_G._417_applyAvatarCore = function(character, userId, attributeName, suppressHat)
    return ApplyAvatar(character, userId, attributeName, suppressHat)
end

EnableAvatarSpoofer = function(userId)
    userId = NormalizeUserId(userId)
    if not userId then return end
    AvatarSpooferState.userId = userId
    task.spawn(function()
        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        if AvatarSpooferState.userId == userId then
            pcall(ApplyAvatar, char, userId)
        end
    end)
    if AvatarSpooferState.connAdded then AvatarSpooferState.connAdded:Disconnect() end
    AvatarSpooferState.connAdded = VMaxTrack(LocalPlayer.CharacterAdded:Connect(function(c)
        task.wait(0.5)
        if AvatarSpooferState.userId then ApplyAvatar(c, AvatarSpooferState.userId) end
    end))
    if AvatarSpooferState.connKillFeed then AvatarSpooferState.connKillFeed:Disconnect() end
    pcall(function()
        AvatarSpooferState.connKillFeed = VMaxTrack(LocalPlayer.PlayerGui.KillFeed.Frame.ChildAdded:Connect(function(child)
            local holder = child:FindFirstChild("Holder")
            if holder and holder:FindFirstChild("Left") then
                local vec = holder.Left:FindFirstChild("Vector")
                if vec then vec.Image = "rbxthumb://type=AvatarHeadShot&id=" .. userId .. "&w=100&h=100" end
            end
        end))
    end)
end

DisableAvatarSpoofer = function(immediate)
    local wasEnabled = AvatarSpooferState.userId ~= nil
    AvatarSpooferState.userId = nil
    AvatarSpooferState.applied = false
    if AvatarSpooferState.connAdded then
        AvatarSpooferState.connAdded:Disconnect()
        AvatarSpooferState.connAdded = nil
    end
    if AvatarSpooferState.connKillFeed then
        AvatarSpooferState.connKillFeed:Disconnect()
        AvatarSpooferState.connKillFeed = nil
    end
    if wasEnabled then
        local char = LocalPlayer.Character
        if char then
            char:SetAttribute("VMaxApplied", nil)
            if immediate then
                pcall(ApplyAvatar, char, LocalPlayer.UserId)
            else
                task.spawn(function()
                    task.wait(0.1)
                    if LocalPlayer.Character then
                        ApplyAvatar(LocalPlayer.Character, LocalPlayer.UserId)
                    end
                end)
            end
        end
    end
end
RegisterCleanup(function()
    DisableAvatarSpoofer(true)
end)

do
local OthersAvatar = {
    enabled = false,
    userId = nil,
    token = 0,
    connAdded = nil,
    connKillFeed = nil,
    playerConns = setmetatable({}, { __mode = "k" }),
}

local function applyToCharacter(char, userId)
    if not char or not userId or not char.Parent then return end
    pcall(function()
        _G._417_applyAvatarCore(char, userId, "VMaxOtherApplied", true)
    end)
end

local function watchPlayer(player)
    if not player or player == LocalPlayer then return end
    if not OthersAvatar.playerConns[player] then
        OthersAvatar.playerConns[player] = VMaxTrack(player.CharacterAdded:Connect(function(char)
            task.wait(0.5)
            if OthersAvatar.enabled and OthersAvatar.userId then
                applyToCharacter(char, OthersAvatar.userId)
            end
        end))
    end
    local char = player.Character
    if char then
        task.spawn(function()
            task.wait(0.3)
            if OthersAvatar.enabled and OthersAvatar.userId and char.Parent then
                applyToCharacter(char, OthersAvatar.userId)
            end
        end)
    end
end

local function unwatchAll()
    for player, conn in pairs(OthersAvatar.playerConns) do
        pcall(function() conn:Disconnect() end)
    end
    OthersAvatar.playerConns = setmetatable({}, { __mode = "k" })
end

local function restoreAll()
    local token = OthersAvatar.token
    local epoch = _G._417_othersAvatarEpoch or 0
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            if char:GetAttribute("VMaxOtherApplied") then
                char:SetAttribute("VMaxOtherApplied", nil)
                task.spawn(function()
                    task.wait(0.05)
                    if char.Parent and OthersAvatar.token == token and not OthersAvatar.enabled
                        and (_G._417_othersAvatarEpoch or 0) == epoch then
                        pcall(function()
                            _G._417_applyAvatarCore(char, player.UserId, "VMaxOtherApplied", true)
                        end)
                        char:SetAttribute("VMaxOtherApplied", nil)
                    end
                end)
            end
        end
    end
end

local function applyKillFeed(child)
    if not OthersAvatar.enabled or not OthersAvatar.userId then return end
    if config.avatar_spoofer then return end
    local holder = child:FindFirstChild("Holder")
    if holder and holder:FindFirstChild("Left") then
        local vec = holder.Left:FindFirstChild("Vector")
        if vec then
            vec.Image = "rbxthumb://type=AvatarHeadShot&id=" .. OthersAvatar.userId .. "&w=100&h=100"
        end
    end
end

local function bindKillFeed()
    if OthersAvatar.connKillFeed then
        pcall(function() OthersAvatar.connKillFeed:Disconnect() end)
        OthersAvatar.connKillFeed = nil
    end
    pcall(function()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if not pg then return end
        local kf = pg:FindFirstChild("KillFeed")
        if not kf then return end
        local frame = kf:FindFirstChild("Frame")
        if not frame then return end
        OthersAvatar.connKillFeed = VMaxTrack(frame.ChildAdded:Connect(applyKillFeed))
    end)
end

EnableOthersAvatarSpoofer = function(userId)
    userId = tonumber(userId)
    if not userId or userId < 1 then return end
    userId = math.floor(userId)
    _G._417_othersAvatarEpoch = (_G._417_othersAvatarEpoch or 0) + 1
    OthersAvatar.token += 1
    OthersAvatar.enabled = true
    OthersAvatar.userId = userId
    if OthersAvatar.connAdded then
        pcall(function() OthersAvatar.connAdded:Disconnect() end)
        OthersAvatar.connAdded = nil
    end
    OthersAvatar.connAdded = VMaxTrack(Players.PlayerAdded:Connect(watchPlayer))
    for _, player in ipairs(Players:GetPlayers()) do
        watchPlayer(player)
    end
    bindKillFeed()
    task.spawn(function()
        task.wait(0.4)
        if not OthersAvatar.enabled or OthersAvatar.userId ~= userId then return end
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                applyToCharacter(player.Character, userId)
            end
        end
    end)
end

DisableOthersAvatarSpoofer = function()
    OthersAvatar.token += 1
    OthersAvatar.enabled = false
    OthersAvatar.userId = nil
    if OthersAvatar.connAdded then
        pcall(function() OthersAvatar.connAdded:Disconnect() end)
        OthersAvatar.connAdded = nil
    end
    if OthersAvatar.connKillFeed then
        pcall(function() OthersAvatar.connKillFeed:Disconnect() end)
        OthersAvatar.connKillFeed = nil
    end
    unwatchAll()
    restoreAll()
end

_G._417_othersAvatar = OthersAvatar
_G._417_enableOthersAvatar = function(userId)
    return EnableOthersAvatarSpoofer(userId)
end
_G._417_disableOthersAvatar = function()
    return DisableOthersAvatarSpoofer()
end
RegisterCleanup(function()
    DisableOthersAvatarSpoofer()
end)
end

do
    local UserSpoof = {
        enabled = false,
        spoofName = "",
        realName = "",
        realDisplay = "",
        conns = {},
        extraRoots = {},
        labelConns = setmetatable({}, { __mode = "k" }),
        destroyConns = setmetatable({}, { __mode = "k" }),
        originals = setmetatable({}, { __mode = "k" }),
        applied = setmetatable({}, { __mode = "k" }),
        characterAddedConn = nil,
        charDescConn = nil,
        humConn = nil,
        hum = nil,
        humOriginal = nil,
        applying = nil,
        playerGui = nil,
        coreGui = nil,
        watchersActive = false,
        othersEnabled = false,
        othersName = "",
        otherTokens = {},
        otherPlayers = {},
        otherCharConns = setmetatable({}, { __mode = "k" }),
        otherHumConns = setmetatable({}, { __mode = "k" }),
        otherHumOriginals = setmetatable({}, { __mode = "k" }),
        playerConns = setmetatable({}, { __mode = "k" }),
        playerAddedConn = nil,
    }
    _G._417_userSpoof = UserSpoof

    local function sanitize(value)
        local name = tostring(value or "")
        name = name:gsub("^%s+", ""):gsub("%s+$", "")
        name = name:gsub("^@+", "")
        name = name:gsub("[%c<>]", "")
        name = name:gsub("^%s+", ""):gsub("%s+$", "")
        if #name > 20 then name = string.sub(name, 1, 20) end
        return name
    end

    local function isOwnGui(obj)
        local node = obj
        while node do
            local name = node.Name
            if name == "Iris_Window" or name == "VMax_Notifications" or name == "VMax_Error"
                or name == "VMax_KeySystem" or name == "VMax_spam_btn"
                or name == "VMax_ball_speed" or name == "VMax_peptide_hud" or name == "VMax_mobile_toggle" then
                return true
            end
            node = node.Parent
        end
        return false
    end

    local function replaceToken(text, token, replacement)
        if token == "" or replacement == "" then return text end
        local init = 1
        local parts = nil
        while true do
            local s, e = string.find(text, token, init, true)
            if not s then break end
            local before = s > 1 and string.sub(text, s - 1, s - 1) or ""
            local after = e < #text and string.sub(text, e + 1, e + 1) or ""
            local beforeOk = before == "" or not string.match(before, "[%w_]")
            local afterOk = after == "" or not string.match(after, "[%w_]")
            if beforeOk and afterOk then
                parts = parts or {}
                parts[#parts + 1] = string.sub(text, init, s - 1)
                parts[#parts + 1] = replacement
                init = e + 1
            elseif parts then
                parts[#parts + 1] = string.sub(text, init, e)
                init = e + 1
            else
                init = e + 1
            end
        end
        if not parts then return text end
        parts[#parts + 1] = string.sub(text, init)
        return table.concat(parts)
    end

    local function transform(text)
        if type(text) ~= "string" or text == "" then return text end
        if not UserSpoof.enabled and not UserSpoof.othersEnabled then return text end
        local out = text
        if UserSpoof.enabled then
            if UserSpoof.realName ~= "" then
                out = replaceToken(out, UserSpoof.realName, UserSpoof.spoofName)
            end
            if UserSpoof.realDisplay ~= "" and UserSpoof.realDisplay ~= UserSpoof.realName then
                out = replaceToken(out, UserSpoof.realDisplay, UserSpoof.spoofName)
            end
        end
        if UserSpoof.othersEnabled and UserSpoof.othersName ~= "" then
            for _, entry in ipairs(UserSpoof.otherTokens) do
                out = replaceToken(out, entry.token, entry.replacement)
            end
        end
        return out
    end

    local function rebuildOtherTokens()
        local tokens = {}
        local seen = {}
        local ownName, ownDisplay = LocalPlayer.Name, LocalPlayer.DisplayName
        for player in pairs(UserSpoof.otherPlayers) do
            for _, token in ipairs({ player.Name, player.DisplayName }) do
                if type(token) == "string" and token ~= ""
                    and token ~= ownName and token ~= ownDisplay
                    and not seen[token] then
                    seen[token] = true
                    tokens[#tokens + 1] = { token = token, replacement = UserSpoof.othersName }
                end
            end
        end
        UserSpoof.otherTokens = tokens
    end

    local function applyLabel(label)
        if (not UserSpoof.enabled and not UserSpoof.othersEnabled) or UserSpoof.applying == label then return end
        if not label or not label.Parent then return end
        if isOwnGui(label) then return end
        local ok, current = pcall(function() return label.Text end)
        if not ok or type(current) ~= "string" then return end
        if UserSpoof.applied[label] == current then return end
        local newText = transform(current)
        if newText ~= current then
            UserSpoof.originals[label] = current
            UserSpoof.applied[label] = newText
            UserSpoof.applying = label
            pcall(function() label.Text = newText end)
            UserSpoof.applying = nil
        elseif UserSpoof.applied[label] and current ~= UserSpoof.applied[label] then
            UserSpoof.originals[label] = nil
            UserSpoof.applied[label] = nil
        end
    end

    local function isNameLabel(label)
        local lname = string.lower(label.Name)
        return string.find(lname, "name", 1, true) ~= nil
            or string.find(lname, "user", 1, true) ~= nil
            or string.find(lname, "title", 1, true) ~= nil
            or string.find(lname, "caller", 1, true) ~= nil
            or string.find(lname, "host", 1, true) ~= nil
            or string.find(lname, "owner", 1, true) ~= nil
            or string.find(lname, "sender", 1, true) ~= nil
            or string.find(lname, "recipient", 1, true) ~= nil
    end

    local function textMatches(label)
        local ok, current = pcall(function() return label.Text end)
        if not ok or type(current) ~= "string" or current == "" then return false end
        if UserSpoof.realName ~= "" and string.find(current, UserSpoof.realName, 1, true) then return true end
        if UserSpoof.realDisplay ~= "" and string.find(current, UserSpoof.realDisplay, 1, true) then return true end
        return false
    end

    local function watchLabel(label, force)
        if not label or not label.Parent then return end
        if not (label:IsA("TextLabel") or label:IsA("TextButton")) then return end
        if UserSpoof.labelConns[label] then
            applyLabel(label)
            return
        end
        if not force and not isNameLabel(label) and not textMatches(label) then return end
        local ok, conn = pcall(function()
            return label:GetPropertyChangedSignal("Text"):Connect(function()
                applyLabel(label)
            end)
        end)
        if not ok or not conn then return end
        UserSpoof.labelConns[label] = conn
        local ok2, destroyConn = pcall(function()
            return label.Destroying:Connect(function()
                local textConn = UserSpoof.labelConns[label]
                if textConn then
                    pcall(function() textConn:Disconnect() end)
                    UserSpoof.labelConns[label] = nil
                end
                local destroy = UserSpoof.destroyConns[label]
                if destroy then
                    pcall(function() destroy:Disconnect() end)
                    UserSpoof.destroyConns[label] = nil
                end
                UserSpoof.originals[label] = nil
                UserSpoof.applied[label] = nil
            end)
        end)
        if ok2 and destroyConn then
            UserSpoof.destroyConns[label] = destroyConn
        end
        applyLabel(label)
    end

    local function sweep(root, force)
        if not root then return end
        local ok, descendants = pcall(function() return root:GetDescendants() end)
        if not ok then return end
        for _, obj in ipairs(descendants) do
            watchLabel(obj, force)
        end
    end

    local function connectRoot(root, force)
        if not root then return end
        sweep(root, force)
        local ok, conn = pcall(function()
            return root.DescendantAdded:Connect(function(obj)
                watchLabel(obj, force)
            end)
        end)
        if ok and conn then
            UserSpoof.conns[#UserSpoof.conns + 1] = conn
        end
    end

    local function applyHumanoid(hum)
        if not UserSpoof.enabled or not hum then return end
        if UserSpoof.humConn then
            UserSpoof.humConn:Disconnect()
            UserSpoof.humConn = nil
        end
        if UserSpoof.hum ~= hum then
            UserSpoof.hum = hum
            UserSpoof.humOriginal = hum.DisplayName
        end
        pcall(function() hum.DisplayName = UserSpoof.spoofName end)
        UserSpoof.humConn = hum:GetPropertyChangedSignal("DisplayName"):Connect(function()
            if UserSpoof.enabled and hum.DisplayName ~= UserSpoof.spoofName then
                pcall(function() hum.DisplayName = UserSpoof.spoofName end)
            end
        end)
    end

    local function applyCharacter(char)
        if not UserSpoof.enabled or not char then return end
        if UserSpoof.charDescConn then
            UserSpoof.charDescConn:Disconnect()
            UserSpoof.charDescConn = nil
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then applyHumanoid(hum) end
        sweep(char, true)
        UserSpoof.charDescConn = char.DescendantAdded:Connect(function(obj)
            if obj:IsA("Humanoid") then
                applyHumanoid(obj)
            else
                watchLabel(obj, true)
            end
        end)
    end

    local function connectWorkspaceRoots()
        local function add(root)
            if root then
                UserSpoof.extraRoots[#UserSpoof.extraRoots + 1] = root
                connectRoot(root)
            end
        end
        add(workspace:FindFirstChild("Leaderboards"))
        local spawn = workspace:FindFirstChild("Spawn")
        add(spawn and spawn:FindFirstChild("Leaderboards"))
    end

    local function applyOtherHumanoid(hum)
        if not UserSpoof.othersEnabled or not hum then return end
        if UserSpoof.otherHumOriginals[hum] == nil then
            UserSpoof.otherHumOriginals[hum] = hum.DisplayName
        end
        pcall(function() hum.DisplayName = UserSpoof.othersName end)
        if not UserSpoof.otherHumConns[hum] then
            UserSpoof.otherHumConns[hum] = VMaxTrack(hum:GetPropertyChangedSignal("DisplayName"):Connect(function()
                if UserSpoof.othersEnabled and hum.DisplayName ~= UserSpoof.othersName then
                    pcall(function() hum.DisplayName = UserSpoof.othersName end)
                end
            end))
        end
    end

    local function watchOtherCharacter(player, char)
        if not char or UserSpoof.otherCharConns[char] then return end
        local conns = {}
        UserSpoof.otherCharConns[char] = conns
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then applyOtherHumanoid(hum) end
        for _, obj in ipairs(char:GetDescendants()) do
            if obj:IsA("Humanoid") then
                applyOtherHumanoid(obj)
            else
                watchLabel(obj, true)
            end
        end
        conns[#conns + 1] = VMaxTrack(char.DescendantAdded:Connect(function(obj)
            if obj:IsA("Humanoid") then
                applyOtherHumanoid(obj)
            else
                watchLabel(obj, true)
            end
        end))
        conns[#conns + 1] = VMaxTrack(char.Destroying:Connect(function()
            for _, conn in ipairs(conns) do
                pcall(function() conn:Disconnect() end)
            end
            UserSpoof.otherCharConns[char] = nil
        end))
        sweep(char, true)
    end

    local function applyOtherCharacter(player, char)
        if not UserSpoof.othersEnabled or not char or player == LocalPlayer then return end
        watchOtherCharacter(player, char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then applyOtherHumanoid(hum) end
    end

    local function addOtherPlayer(player, skipSweep)
        if not player or player == LocalPlayer then return end
        if not UserSpoof.otherPlayers[player] then
            UserSpoof.otherPlayers[player] = true
            rebuildOtherTokens()
        end
        if not UserSpoof.othersEnabled then return end
        if not UserSpoof.playerConns[player] then
            UserSpoof.playerConns[player] = VMaxTrack(player.CharacterAdded:Connect(function(char)
                task.wait(0.1)
                if UserSpoof.othersEnabled then
                    applyOtherCharacter(player, char)
                end
            end))
        end
        if player.Character then
            applyOtherCharacter(player, player.Character)
        end
        if not skipSweep then
            sweep(UserSpoof.playerGui)
            sweep(UserSpoof.coreGui)
            for _, root in ipairs(UserSpoof.extraRoots) do
                sweep(root)
            end
        end
    end

    local function restoreLabels()
        for label, appliedText in pairs(UserSpoof.applied) do
            if label and label.Parent then
                local ok, current = pcall(function() return label.Text end)
                if ok and current == appliedText then
                    local original = UserSpoof.originals[label]
                    if original then
                        pcall(function() label.Text = original end)
                    end
                end
            end
        end
        UserSpoof.originals = setmetatable({}, { __mode = "k" })
        UserSpoof.applied = setmetatable({}, { __mode = "k" })
    end

    local function disconnectAll()
        for _, conn in ipairs(UserSpoof.conns) do
            pcall(function() conn:Disconnect() end)
        end
        UserSpoof.conns = {}
        UserSpoof.extraRoots = {}
        for _, conn in pairs(UserSpoof.labelConns) do
            pcall(function() conn:Disconnect() end)
        end
        UserSpoof.labelConns = setmetatable({}, { __mode = "k" })
        for _, conn in pairs(UserSpoof.destroyConns) do
            pcall(function() conn:Disconnect() end)
        end
        UserSpoof.destroyConns = setmetatable({}, { __mode = "k" })
        if UserSpoof.characterAddedConn then
            pcall(function() UserSpoof.characterAddedConn:Disconnect() end)
            UserSpoof.characterAddedConn = nil
        end
        if UserSpoof.charDescConn then
            pcall(function() UserSpoof.charDescConn:Disconnect() end)
            UserSpoof.charDescConn = nil
        end
        if UserSpoof.humConn then
            pcall(function() UserSpoof.humConn:Disconnect() end)
            UserSpoof.humConn = nil
        end
    end

    local function sweepSharedRoots()
        sweep(UserSpoof.playerGui)
        sweep(UserSpoof.coreGui)
        for _, root in ipairs(UserSpoof.extraRoots) do
            sweep(root)
        end
    end

    local function ensureWatchers()
        if UserSpoof.watchersActive then return end
        UserSpoof.watchersActive = true
        UserSpoof.playerGui = LocalPlayer:FindFirstChild("PlayerGui")
        UserSpoof.coreGui = game:FindFirstChild("CoreGui")
        if not UserSpoof.playerGui then
            task.spawn(function()
                local pg = LocalPlayer:WaitForChild("PlayerGui", 10)
                if pg and UserSpoof.watchersActive then
                    UserSpoof.playerGui = pg
                    connectRoot(pg)
                end
            end)
        else
            connectRoot(UserSpoof.playerGui)
        end
        if UserSpoof.coreGui then connectRoot(UserSpoof.coreGui, true) end
        connectWorkspaceRoots()
        UserSpoof.characterAddedConn = VMaxTrack(LocalPlayer.CharacterAdded:Connect(function(char)
            task.wait(0.1)
            if UserSpoof.enabled then applyCharacter(char) end
        end))
        UserSpoof.playerAddedConn = VMaxTrack(Players.PlayerAdded:Connect(function(player)
            addOtherPlayer(player)
        end))
        for _, player in ipairs(Players:GetPlayers()) do
            addOtherPlayer(player, true)
        end
    end

    local function stopWatchers()
        if not UserSpoof.watchersActive then return end
        UserSpoof.watchersActive = false
        disconnectAll()
        if UserSpoof.playerAddedConn then
            pcall(function() UserSpoof.playerAddedConn:Disconnect() end)
            UserSpoof.playerAddedConn = nil
        end
        for char, conns in pairs(UserSpoof.otherCharConns) do
            for _, conn in ipairs(conns) do
                pcall(function() conn:Disconnect() end)
            end
            UserSpoof.otherCharConns[char] = nil
        end
        UserSpoof.otherCharConns = setmetatable({}, { __mode = "k" })
        for player, conn in pairs(UserSpoof.playerConns) do
            pcall(function() conn:Disconnect() end)
        end
        UserSpoof.playerConns = setmetatable({}, { __mode = "k" })
        UserSpoof.playerGui = nil
        UserSpoof.coreGui = nil
    end

    function UserSpoof.enable(name)
        name = sanitize(name)
        if name == "" then return false end
        local same = UserSpoof.enabled and UserSpoof.spoofName == name
        UserSpoof.enabled = true
        UserSpoof.spoofName = name
        UserSpoof.realName = LocalPlayer.Name
        UserSpoof.realDisplay = LocalPlayer.DisplayName
        ensureWatchers()
        if not same then
            restoreLabels()
            sweepSharedRoots()
            for player in pairs(UserSpoof.otherPlayers) do
                if player.Character then sweep(player.Character, true) end
            end
        end
        if LocalPlayer.Character then
            task.spawn(function()
                task.wait(0.1)
                if UserSpoof.enabled and LocalPlayer.Character then
                    applyCharacter(LocalPlayer.Character)
                end
            end)
        end
        return true
    end

    function UserSpoof.disable()
        if not UserSpoof.enabled then return end
        UserSpoof.enabled = false
        UserSpoof.spoofName = ""
        if UserSpoof.charDescConn then
            pcall(function() UserSpoof.charDescConn:Disconnect() end)
            UserSpoof.charDescConn = nil
        end
        if UserSpoof.humConn then
            pcall(function() UserSpoof.humConn:Disconnect() end)
            UserSpoof.humConn = nil
        end
        if UserSpoof.hum and UserSpoof.hum.Parent then
            pcall(function()
                UserSpoof.hum.DisplayName = UserSpoof.humOriginal or LocalPlayer.DisplayName
            end)
        end
        UserSpoof.hum = nil
        UserSpoof.humOriginal = nil
        if UserSpoof.othersEnabled then
            restoreLabels()
            sweepSharedRoots()
        else
            stopWatchers()
            restoreLabels()
        end
    end

    function UserSpoof.enableOthers(name)
        name = sanitize(name)
        if name == "" then return false end
        local same = UserSpoof.othersEnabled and UserSpoof.othersName == name
        UserSpoof.othersEnabled = true
        UserSpoof.othersName = name
        ensureWatchers()
        rebuildOtherTokens()
        if not same then restoreLabels() end
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                addOtherPlayer(player, true)
                if player.Character then
                    applyOtherCharacter(player, player.Character)
                end
            end
        end
        sweepSharedRoots()
        for player in pairs(UserSpoof.otherPlayers) do
            if player.Character then
                local hum = player.Character:FindFirstChildOfClass("Humanoid")
                if hum then applyOtherHumanoid(hum) end
                sweep(player.Character, true)
            end
        end
        return true
    end

    function UserSpoof.disableOthers()
        if not UserSpoof.othersEnabled then return end
        UserSpoof.othersEnabled = false
        UserSpoof.othersName = ""
        for hum, original in pairs(UserSpoof.otherHumOriginals) do
            if hum and hum.Parent then
                pcall(function() hum.DisplayName = original end)
            end
        end
        UserSpoof.otherHumOriginals = setmetatable({}, { __mode = "k" })
        for hum, conn in pairs(UserSpoof.otherHumConns) do
            pcall(function() conn:Disconnect() end)
        end
        UserSpoof.otherHumConns = setmetatable({}, { __mode = "k" })
        for char, conns in pairs(UserSpoof.otherCharConns) do
            for _, conn in ipairs(conns) do
                pcall(function() conn:Disconnect() end)
            end
            UserSpoof.otherCharConns[char] = nil
        end
        UserSpoof.otherCharConns = setmetatable({}, { __mode = "k" })
        for player, conn in pairs(UserSpoof.playerConns) do
            pcall(function() conn:Disconnect() end)
        end
        UserSpoof.playerConns = setmetatable({}, { __mode = "k" })
        UserSpoof.otherPlayers = {}
        UserSpoof.otherTokens = {}
        if UserSpoof.enabled then
            restoreLabels()
            sweepSharedRoots()
            if LocalPlayer.Character then applyCharacter(LocalPlayer.Character) end
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    sweep(player.Character, true)
                end
            end
        else
            stopWatchers()
            restoreLabels()
        end
    end

    function UserSpoof.uninstall()
        UserSpoof.disableOthers()
        UserSpoof.disable()
        UserSpoof.realName = ""
        UserSpoof.realDisplay = ""
        UserSpoof.playerGui = nil
        UserSpoof.coreGui = nil
    end

    SanitizeUsername = sanitize

    EnableUsernameSpoofer = function(name)
        return UserSpoof.enable(name)
    end

    DisableUsernameSpoofer = function()
        UserSpoof.disable()
    end

    EnableOthersUsernameSpoofer = function(name)
        return UserSpoof.enableOthers(name)
    end

    DisableOthersUsernameSpoofer = function()
        UserSpoof.disableOthers()
    end
end

local ESP_COLOR = PURE_WHITE
local function Color3ToRGBString(color)
    return string.format("rgb(%d,%d,%d)",
        math.floor(color.R * 255 + 0.5),
        math.floor(color.G * 255 + 0.5),
        math.floor(color.B * 255 + 0.5))
end
local ESP_RGB_STR = Color3ToRGBString(ESP_COLOR)
local ABILITY_PASSIVE_RGB = Color3ToRGBString(Color3.fromRGB(210, 195, 198))
local ABILITY_READY_RGB = ESP_RGB_STR
local ABILITY_ACTIVE_RGB = Color3ToRGBString(RED_GLOW)
local ABILITY_COUNTDOWN_RGB = Color3ToRGBString(Color3.fromRGB(220, 175, 180))

local AbilityESP = {
    enabled = false,
    billboards = {},
    abilitiesModule = nil,
    connAdded = nil,
    updateConn = nil,
    lastUpdate = 0,
}

local PassiveAbilities = {
    "Quad Jump", "Luck", "Reaper", "Misfortune", "Martyrdom",
    "Golden Ball", "Tact", "Scopophobia", "Bounty", "Qi-Charge",
    "Guardian Angel", "Virus",
}
local PassiveSet = {}
for _, n in ipairs(PassiveAbilities) do PassiveSet[n] = true end

local ChargeAbilities = {
    ["Guardian Angel"] = { ChargeAttr = "GuardianAngelParriesLeft", MaxCharges = 2 },
    ["Quantum Arena"] = { ChargeAttr = "QuantumArenaCharge", MaxCharges = 3 },
    Necromancer = { ChargeAttr = "NecromancersLeft", MaxCharges = 3 },
    Blink = { ChargeAttr = "BlinkLeft", MaxCharges = 3 },
}

local function TryRequireAbilities()
    if AbilityESP.abilitiesModule then return true end
    local ok, mod = pcall(function() return require(ReplicatedStorage.Shared.Abilities) end)
    if ok and type(mod) == "table" then AbilityESP.abilitiesModule = mod return true end
    return false
end

local function GetAbilityCooldownTotal(player, ability)
    if not ability or ability == "" then return nil end
    if not TryRequireAbilities() then return nil end
    local getter = AbilityESP.abilitiesModule.getAbilityCooldown
    if type(getter) ~= "function" then return nil end
    local ok, value = pcall(getter, player, ability)
    if ok and type(value) == "number" and value > 0 then
        return value
    end
    return nil
end

local function CreateAbilityBillboard(player, character)
    if player == LocalPlayer then return end
    local head = character:FindFirstChild("Head") or character:WaitForChild("Head", 5)
    if not head then return end
    local existing = AbilityESP.billboards[player]
    if existing and existing.gui and existing.gui.Parent and existing.head == head then
        existing.gui.Enabled = AbilityESP.enabled
        return
    end
    if existing and existing.gui then existing.gui:Destroy() end
    local bb = Instance.new("BillboardGui")
    bb.Name = "VMax_AbilityESP"
    bb.Adornee = head
    bb.Size = UDim2.new(0, 320, 0, 26)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Parent = head
    bb.Enabled = AbilityESP.enabled

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = ESP_COLOR
    label.RichText = true
    label.TextScaled = false
    label.TextSize = 9
    label.Font = Enum.Font.ArialBold
    label.TextStrokeTransparency = 0.35
    label.TextStrokeColor3 = VANTA_BG
    label.Text = string.format('<font color="%s">%s</font>', ESP_RGB_STR, player.DisplayName)
    label.Parent = bb

    local barTrack = Instance.new("Frame")
    barTrack.Name = "CooldownTrack"
    barTrack.AnchorPoint = Vector2.new(0, 1)
    barTrack.Position = UDim2.new(0, 0, 1, 0)
    barTrack.Size = UDim2.new(1, 0, 0, 3)
    barTrack.BackgroundColor3 = VANTA_BG
    barTrack.BackgroundTransparency = 0.2
    barTrack.BorderSizePixel = 0
    barTrack.Visible = false
    barTrack.Parent = bb

    local barFill = Instance.new("Frame")
    barFill.Name = "CooldownFill"
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = RED_GLOW
    barFill.BorderSizePixel = 0
    barFill.Parent = barTrack

    AbilityESP.billboards[player] = {
        gui = bb, label = label, head = head, barTrack = barTrack, barFill = barFill,
        ability = nil, activeStart = nil, activeTotal = nil, wasActive = false,
    }
end

local function EnsureAbilityBillboard(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    local existing = AbilityESP.billboards[player]
    if existing and existing.gui and existing.gui.Parent and existing.head == head then return end
    CreateAbilityBillboard(player, char)
end

local function UpdateAbilityBillboard(player, data)
    if player == LocalPlayer then return end
    local char = player.Character
    local gui = data.gui
    if not char or not char.Parent or char.Parent ~= workspace.Alive then
        if gui.Enabled then gui.Enabled = false end
        return
    end
    if gui.Enabled ~= AbilityESP.enabled then gui.Enabled = AbilityESP.enabled end
    if not AbilityESP.enabled then return end

    local ability = player:GetAttribute("CurrentlyEquippedAbility")
    if not ability or ability == "" then
        ability = player:GetAttribute("EquippedAbility")
    end
    if not ability or ability == "" then
        local labelText = string.format('<font color="%s">%s</font>', ESP_RGB_STR, player.DisplayName)
        if data.lastLabel ~= labelText then
            data.lastLabel = labelText
            data.label.Text = labelText
        end
        if data.barTrack and data.barTrack.Visible then data.barTrack.Visible = false end
        return
    end

    local now = workspace:GetServerTimeNow()
    local expiration = math.max(
        tonumber(char:GetAttribute("CooldownExpiration")) or 0,
        tonumber(player:GetAttribute("CooldownExpiration")) or 0
    )
    local remaining = math.max(expiration - now, 0)
    local isActive = char:GetAttribute("AbilityActive") == true

    if data.ability ~= ability then
        data.ability = ability
        data.activeStart = nil
        data.activeTotal = nil
        data.wasActive = isActive
        data.total = nil
        data.totalAt = 0
    end
    if isActive and not data.wasActive then
        data.activeStart = now
        data.activeTotal = GetAbilityCooldownTotal(player, ability)
    end
    data.wasActive = isActive
    if data.activeStart and data.activeTotal and data.activeTotal > 0 then
        local estimated = data.activeTotal - (now - data.activeStart)
        if estimated <= 0 then
            data.activeStart = nil
            data.activeTotal = nil
        elseif estimated > remaining then
            remaining = estimated
        end
    end

    local status, statusRGB
    if PassiveSet[ability] then
        status = "Passive"
        statusRGB = ABILITY_PASSIVE_RGB
    elseif ChargeAbilities[ability] then
        local ci = ChargeAbilities[ability]
        local charges = char:GetAttribute(ci.ChargeAttr) or player:GetAttribute(ci.ChargeAttr) or 0
        if charges > 0 then
            status = "Ready"
            statusRGB = ABILITY_READY_RGB
        else
            status = remaining > 0.05 and string.format("Empty %.1fs", remaining) or "Empty"
            statusRGB = ABILITY_ACTIVE_RGB
        end
    elseif isActive then
        status = remaining > 0.05 and string.format("ACTIVE %.1fs", remaining) or "ACTIVE"
        statusRGB = ABILITY_ACTIVE_RGB
    elseif remaining > 0.05 then
        status = string.format("%.1fs", remaining)
        statusRGB = ABILITY_COUNTDOWN_RGB
    else
        status = "Ready"
        statusRGB = ABILITY_READY_RGB
    end

    local total = data.total
    if not total or now - (data.totalAt or 0) > 2 then
        data.totalAt = now
        local refreshed = GetAbilityCooldownTotal(player, ability)
        if refreshed then
            data.total = refreshed
            total = refreshed
        end
    end
    total = total or data.activeTotal
    local showBar = false
    if not PassiveSet[ability] and not ChargeAbilities[ability] and remaining > 0.05 and total and total > 0.1 then
        showBar = true
        if data.barFill then
            local progress = math.clamp(1 - remaining / total, 0, 1)
            if math.abs(progress - (data.barProgress or -1)) >= 0.01 then
                data.barProgress = progress
                data.barFill.Size = UDim2.new(progress, 0, 1, 0)
            end
        end
    end
    if data.barTrack and data.barTrack.Visible ~= showBar then
        data.barTrack.Visible = showBar
        if not showBar then data.barProgress = nil end
    end

    local labelText = string.format(
        '<font color="%s">%s</font> [<font color="%s">%s</font> | <font color="%s">%s</font>]',
        ESP_RGB_STR, player.DisplayName,
        ESP_RGB_STR, ability,
        statusRGB, status
    )
    if data.lastLabel ~= labelText then
        data.lastLabel = labelText
        data.label.Text = labelText
    end
end

AbilityESP_Enable = function()
    AbilityESP.enabled = true
    TryRequireAbilities()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            task.spawn(EnsureAbilityBillboard, player)
        end
    end
    if AbilityESP.connAdded then AbilityESP.connAdded:Disconnect() AbilityESP.connAdded = nil end
    if AbilityESP.updateConn then AbilityESP.updateConn:Disconnect() end
    AbilityESP.updateConn = VMaxTrack(RunService.Heartbeat:Connect(function()
        if not AbilityESP.enabled then return end
        local now = os.clock()
        if now - AbilityESP.lastUpdate < 0.10 then return end
        AbilityESP.lastUpdate = now
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                EnsureAbilityBillboard(player)
                local data = AbilityESP.billboards[player]
                if data then UpdateAbilityBillboard(player, data) end
            end
        end
    end))
end

AbilityESP_Disable = function()
    AbilityESP.enabled = false
    if AbilityESP.connAdded then AbilityESP.connAdded:Disconnect() AbilityESP.connAdded = nil end
    if AbilityESP.updateConn then AbilityESP.updateConn:Disconnect() AbilityESP.updateConn = nil end
    for _, data in pairs(AbilityESP.billboards) do
        if data.gui then data.gui.Enabled = false end
    end
end

VMaxTrack(Players.PlayerRemoving:Connect(function(player)
    if AbilityESP.billboards[player] then
        if AbilityESP.billboards[player].gui then AbilityESP.billboards[player].gui:Destroy() end
        AbilityESP.billboards[player] = nil
    end
end))
end

local VMaxCurveOptions = { "camera", "dot", "backwards", "up", "down" }
local VMaxAimTargetOptions = { "mouse", "camera" }
local VMaxClashCurveOptions = { "neutral", "dot" }
local VMaxKeybindCapture = nil
local VMaxKeybindActiveState = nil

local function VMaxBeginKeybindCapture(state, callback)
    if VMaxKeybindActiveState and VMaxKeybindActiveState ~= state then
        VMaxKeybindActiveState:set(false)
    end
    VMaxKeybindActiveState = state
    state:set(true)
    VMaxKeybindCapture = function(keyName)
        state:set(false)
        VMaxKeybindActiveState = nil
        if keyName ~= "Escape" then
            callback(keyName)
        end
    end
end

_G._417_input_conn = VMaxTrack(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if VMaxKeybindCapture then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local callback = VMaxKeybindCapture
            VMaxKeybindCapture = nil
            callback(input.KeyCode.Name)
        end
        return
    end
    if gameProcessed then return end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

    local key = input.KeyCode.Name
    if key == config.auto_parry_keybind then
        ToggleAutoParryFromKeybind()
    elseif key == config.spam_keybind then
        ToggleSpam()
    elseif key == config.peptide_keybind then
        TogglePeptideFromKeybind()
    end
end))

local function VMaxToggle(label, tbl, key, onChange, writeTable, saveNow)
    local state = Iris.TableState(tbl, key, function(value)
        if writeTable ~= false then
            tbl[key] = value
        end
        if onChange then
            onChange(value)
        end
        SaveConfig(saveNow == true)
        return writeTable ~= false
    end)
    Iris.Checkbox({ label }, { isChecked = state })
    return state
end

local function VMaxInput(label, hint, tbl, key, onChange, writeTable, saveNow)
    local state = Iris.TableState(tbl, key, function(value)
        value = tostring(value or "")
        if writeTable ~= false then
            tbl[key] = value
        end
        if onChange then
            onChange(value)
        end
        SaveConfig(saveNow == true)
        return writeTable ~= false
    end)
    Iris.InputText({ label, hint }, { text = state })
end

local function VMaxSpoofToggle(label, tbl, key, onChange, writeTable)
    return VMaxToggle(label, tbl, key, onChange, writeTable, true)
end

local function VMaxSpoofInput(label, hint, tbl, key, onChange, writeTable)
    return VMaxInput(label, hint, tbl, key, onChange, writeTable, true)
end

local function VMaxKeybind(label, currentKey, onChanged)
    if VMaxIsTouch then
        local keyState = Iris.State(tostring(currentKey or ""))
        Iris.InputText({ label, "key name" }, { text = keyState })
        if keyState:changed() then
            local raw = tostring(keyState:get() or ""):gsub("%s+", "")
            local resolved = nil
            if raw ~= "" then
                local ok, direct = pcall(function()
                    return Enum.KeyCode[raw]
                end)
                if ok and direct then
                    resolved = direct
                else
                    local upper = raw:upper()
                    for _, item in ipairs(Enum.KeyCode:GetEnumItems()) do
                        if item.Name:upper() == upper then
                            resolved = item
                            break
                        end
                    end
                end
            end
            if resolved and resolved.Name ~= tostring(currentKey or "") then
                onChanged(resolved.Name)
            end
        end
        return
    end
    local listening = Iris.State(false)
    local shownKey = tostring(currentKey or "")
    if shownKey == "" then
        shownKey = "?"
    end
    local text = label .. "   [" .. shownKey .. "]"
    if listening:get() then
        text = label .. "   press a key..."
    end
    if Iris.Button({ text }).clicked() then
        VMaxBeginKeybindCapture(listening, function(newKey)
            onChanged(newKey)
        end)
    end
end

function BuildVMaxUI()
    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local margin = VMaxIsTouch and 8 or 16
    local topInset = 0
    if VMaxIsTouch then
        pcall(function()
            topInset = game:GetService("GuiService"):GetGuiInset().Y
        end)
    end
    local maxWidth = math.max(240, viewport.X - margin * 2)
    local maxHeight = math.max(200, viewport.Y - margin * 2)
    local targetWidth = math.min(430, maxWidth)
    local targetHeight = math.clamp(viewport.Y * (VMaxIsTouch and 0.72 or 0.55), 320, 520)
    targetHeight = math.min(targetHeight, maxHeight)
    local savedSize = CfgPos.decVec2(config.window_size)
    local initWidth = targetWidth
    local initHeight = targetHeight
    if savedSize then
        initWidth = math.clamp(savedSize.X, 220, maxWidth)
        initHeight = math.clamp(savedSize.Y, 180, maxHeight)
    end
    local defaultPos = Vector2.new(
        math.max(margin, (viewport.X - initWidth) * 0.5),
        math.max(margin + topInset, (viewport.Y - initHeight) * 0.5)
    )
    local windowSize = Iris.State(Vector2.new(initWidth, initHeight))
    local windowPos = Iris.State(CfgPos.decVec2(config.window_pos, defaultPos))
    if not windowSize.__vmaxBound then
        windowSize.__vmaxBound = true
        windowSize:onChange(function(value)
            local encoded = CfgPos.encVec2(value)
            if encoded then
                config.window_size = encoded
                SaveConfig(false)
            end
        end)
    end
    if not windowPos.__vmaxBound then
        windowPos.__vmaxBound = true
        windowPos:onChange(function(value)
            local encoded = CfgPos.encVec2(value)
            if encoded then
                config.window_pos = encoded
                SaveConfig(false)
            end
        end)
    end
    _G._417_windowSize = windowSize
    _G._417_windowPos = windowPos

    local window = Iris.Window({ "v-max xtreme red" }, { size = windowSize, position = windowPos })
    if window and window.Instance then
        local windowInstance = window.Instance
        _G._417_window = windowInstance
        _G._417_windowWidget = window
        if _G._417_windowSetupInstance ~= windowInstance then
            _G._417_windowSetupInstance = windowInstance
            pcall(VMaxSweepStaleUi, _configGen)
            -- Iris mutates state.value directly while dragging/resizing, so onChange does not fire for those; poll the live state and persist real changes.
            task.spawn(function()
                local gen = _G._417_gen
                local lastSize, lastPos = windowSize:get(), windowPos:get()
                while _G._417_gen == gen and _G._417_window == windowInstance and windowInstance.Parent ~= nil do
                    local size = windowSize:get()
                    local pos = windowPos:get()
                    local changed = false
                    if size and size ~= lastSize then
                        local encoded = CfgPos.encVec2(size)
                        if encoded then
                            config.window_size = encoded
                            lastSize = size
                            changed = true
                        end
                    end
                    if pos and pos ~= lastPos then
                        local encoded = CfgPos.encVec2(pos)
                        if encoded then
                            config.window_pos = encoded
                            lastPos = pos
                            changed = true
                        end
                    end
                    if changed then SaveConfig(false) end
                    task.wait(0.4)
                end
            end)
            if VMaxIsTouch then
                local container = windowInstance:FindFirstChild("WindowContainer", true)
                if container and container:IsA("ScrollingFrame") then
                    container.ScrollingDirection = Enum.ScrollingDirection.Y
                end
            end
        end
    end
    VMaxApplyIrisBackground(window)

    local function VMaxSliderBox(label, state, minValue, maxValue, format)
        Iris.SameLine({ 4 })
            local slider = Iris.SliderNum({ label, 1, minValue, maxValue, format }, { number = state })
            local box = Iris.InputNum({ "", 1, minValue, maxValue, format, true }, { number = state })
            if slider and slider.Instance then
                slider.Instance.Size = UDim2.new(0.62, 0, 0, 0)
            end
            if box and box.Instance then
                box.Instance.Size = UDim2.new(0.34, 0, 0, 0)
                local field = box.Instance:FindFirstChild("InputField1")
                local textLabel = box.Instance:FindFirstChild("TextLabel")
                if field then
                    field.Size = UDim2.new(1, 0, 0, 0)
                end
                if textLabel then
                    textLabel.Visible = false
                end
            end
        Iris.End()
    end

    Iris.TabBar()

    Iris.Tab({ "v-ap" })
        Iris.SeparatorText({ "auto parry" })
        local apToggleState = VMaxToggle("ap", config, "auto_parry", function(value)
            SetAutoParry(value, true)
        end, false)
        _G._417_apToggleState = apToggleState
        VMaxToggle("mobile button", config, "show_ap", function(value)
            if _G._417_setAPVisible then _G._417_setAPVisible(value) end
        end)
        VMaxKeybind("ap keybind", config.auto_parry_keybind, function(newKey)
            config.auto_parry_keybind = newKey
            SaveConfig(false)
        end)

        Iris.SeparatorText({ "cooldown protection" })
        VMaxToggle("cd prot", config, "cooldown_protection", function(value)
            config.cooldown_protection = value
            SetAutoParry(config.auto_parry, true)
        end)

        Iris.SeparatorText({ "aim" })
        local accuracyState = Iris.TableState(config, "accuracy", function(value)
            config.accuracy = math.clamp(math.floor(tonumber(value) or 75), 1, 100)
            SaveConfig(false)
            return true
        end)
        VMaxSliderBox("accuracy", accuracyState, 1, 100, "%d%%")

        VMaxToggle("random accuracy", config, "random_accuracy_35_75", function()
            if _G._417_resetAccRolls then _G._417_resetAccRolls() end
        end)

        local randomMinState, randomMaxState
        randomMinState = Iris.TableState(config, "random_accuracy_min", function(value)
            local v = math.clamp(math.floor(tonumber(value) or 35), 1, 100)
            config.random_accuracy_min = v
            if config.random_accuracy_max < v then
                config.random_accuracy_max = v
                if randomMaxState then randomMaxState:set(v) end
            end
            if _G._417_resetAccRolls then _G._417_resetAccRolls() end
            SaveConfig(false)
            return true
        end)
        VMaxSliderBox("random min", randomMinState, 1, 100, "%d%%")

        randomMaxState = Iris.TableState(config, "random_accuracy_max", function(value)
            local v = math.clamp(math.floor(tonumber(value) or 75), 1, 100)
            config.random_accuracy_max = v
            if config.random_accuracy_min > v then
                config.random_accuracy_min = v
                if randomMinState then randomMinState:set(v) end
            end
            if _G._417_resetAccRolls then _G._417_resetAccRolls() end
            SaveConfig(false)
            return true
        end)
        VMaxSliderBox("random max", randomMaxState, 1, 100, "%d%%")

        local curveState = Iris.State(config.curve_method or "camera")
        if not curveState.__vmaxBound then
            curveState.__vmaxBound = true
            curveState:onChange(function(value)
                local name = tostring(value)
                if name ~= "" then
                    config.curve_method = name
                    SaveConfig(false)
                end
            end)
        end
        Iris.Combo({ "curve" }, { index = curveState })
            for _, name in ipairs(VMaxCurveOptions) do
                Iris.Selectable({ name, name }, { index = curveState })
            end
        Iris.End()

        local aimTargetState = Iris.State(config.aim_targeting or "mouse")
        if not aimTargetState.__vmaxBound then
            aimTargetState.__vmaxBound = true
            aimTargetState:onChange(function(value)
                local name = tostring(value)
                if name ~= "" then
                    config.aim_targeting = name
                    SaveConfig(false)
                end
            end)
        end
        Iris.Combo({ "target" }, { index = aimTargetState })
            for _, name in ipairs(VMaxAimTargetOptions) do
                Iris.Selectable({ name, name }, { index = aimTargetState })
            end
        Iris.End()

        VMaxToggle("anim fix", config, "animfix", function(value)
            if not value then
                ParryProcessing = false
                ParryCooldownActive = false
                ParryLocked = false
            end
        end)
    Iris.End()

    Iris.Tab({ "v-apm" })
        Iris.SeparatorText({ "spam" })
        local cpsState = Iris.TableState(config, "spam_cps", function(value)
            local n = tonumber(value)
            if not n then return false end
            spamCPS = math.clamp(math.floor(n + 0.5), 120, 2000)
            config.spam_cps = spamCPS
            resetPI()
            SaveConfig(false)
            return false
        end)
        VMaxSliderBox("cps", cpsState, 120, 2000, "%d CPS")
        local spamVerState = Iris.State(config.spam_ver or "true spam")
        if not spamVerState.__vmaxBound then
            spamVerState.__vmaxBound = true
            spamVerState:onChange(function(value)
                local name = tostring(value)
                if name ~= "true spam" and name ~= "bursts" then return end
                config.spam_ver = name
                resetPI()
                SaveConfig(false)
            end)
        end
        Iris.Combo({ "ver" }, { index = spamVerState })
            for _, name in ipairs({ "true spam", "bursts" }) do
                Iris.Selectable({ name, name }, { index = spamVerState })
            end
        Iris.End()
        VMaxToggle("sword legitimacy", config, "animfix", function(value)
            if not value then
                ParryProcessing = false
                ParryCooldownActive = false
                ParryLocked = false
            end
        end)
        local clashCurveState = Iris.State(config.clash_dot and "dot" or "neutral")
        if not clashCurveState.__vmaxBound then
            clashCurveState.__vmaxBound = true
            clashCurveState:onChange(function(value)
                config.clash_dot = tostring(value) == "dot"
                SaveConfig(false)
            end)
        end
        Iris.Combo({ "curve" }, { index = clashCurveState })
            for _, name in ipairs(VMaxClashCurveOptions) do
                Iris.Selectable({ name, name }, { index = clashCurveState })
            end
        Iris.End()
        VMaxToggle("mobile button", config, "show_spam", function(value)
            MainFrame.Visible = value
        end)
        VMaxKeybind("spam keybind", config.spam_keybind, function(newKey)
            config.spam_keybind = newKey
            SaveConfig(false)
        end)
    Iris.End()

    Iris.Tab({ "spoof" })
        Iris.SeparatorText({ "username" })
        local usernameToggleState
        usernameToggleState = VMaxSpoofToggle("your username", config, "username_spoofer", function(value)
            if value then
                local name = SanitizeUsername(config.username_spoof)
                if name == "" then
                    Notify("v-max xtreme red", "enter a username first.", 4)
                    task.defer(function()
                        if _G._417_gen ~= _configGen then return end
                        if usernameToggleState then usernameToggleState:set(false) end
                        config.username_spoofer = false
                        SaveConfig(true)
                    end)
                    return
                end
                EnableUsernameSpoofer(name)
            else
                DisableUsernameSpoofer()
            end
        end)
        local usernameInputToken = 0
        VMaxSpoofInput("", "username", config, "username_spoof", function(value)
            config.username_spoof = value
            if not config.username_spoofer then return end
            usernameInputToken = usernameInputToken + 1
            local token = usernameInputToken
            task.delay(0.35, function()
                if _G._417_gen ~= _configGen then return end
                if usernameInputToken ~= token or not config.username_spoofer then return end
                local name = SanitizeUsername(config.username_spoof)
                if name ~= "" then
                    EnableUsernameSpoofer(name)
                else
                    DisableUsernameSpoofer()
                    config.username_spoofer = false
                    if usernameToggleState then usernameToggleState:set(false) end
                    SaveConfig(true)
                end
            end)
        end)

        local othersUsernameToggleState
        othersUsernameToggleState = VMaxSpoofToggle("others username", config, "others_username_spoofer", function(value)
            if value then
                local name = SanitizeUsername(config.others_username_spoof)
                if name == "" then
                    Notify("v-max xtreme red", "enter an others username first.", 4)
                    task.defer(function()
                        if _G._417_gen ~= _configGen then return end
                        if othersUsernameToggleState then othersUsernameToggleState:set(false) end
                        config.others_username_spoofer = false
                        SaveConfig(true)
                    end)
                    return
                end
                EnableOthersUsernameSpoofer(name)
            else
                DisableOthersUsernameSpoofer()
            end
        end)
        local othersUsernameInputToken = 0
        VMaxSpoofInput("", "username", config, "others_username_spoof", function(value)
            config.others_username_spoof = value
            if not config.others_username_spoofer then return end
            othersUsernameInputToken = othersUsernameInputToken + 1
            local token = othersUsernameInputToken
            task.delay(0.35, function()
                if _G._417_gen ~= _configGen then return end
                if othersUsernameInputToken ~= token or not config.others_username_spoofer then return end
                local name = SanitizeUsername(config.others_username_spoof)
                if name ~= "" then
                    EnableOthersUsernameSpoofer(name)
                else
                    DisableOthersUsernameSpoofer()
                    config.others_username_spoofer = false
                    if othersUsernameToggleState then othersUsernameToggleState:set(false) end
                    SaveConfig(true)
                end
            end)
        end)

        Iris.SeparatorText({ "hat accessory" })
        VMaxSpoofToggle("equip hat", config, "hat_spoofer", function(value)
            if value then
                EnableHatSpoofer(config.hat_accessory_id, true)
            else
                DisableHatSpoofer()
            end
        end)
        local hatIdToken = 0
        VMaxSpoofInput("", "ID", config, "hat_accessory_id", function(value)
            config.hat_accessory_id = value
            if not config.hat_spoofer or value == "" then return end
            hatIdToken = hatIdToken + 1
            local token = hatIdToken
            task.delay(0.7, function()
                if _G._417_gen ~= _configGen then return end
                if hatIdToken == token and config.hat_spoofer and config.hat_accessory_id == value then
                    EnableHatSpoofer(value, true)
                end
            end)
        end)
        if Iris.Button({ "refresh" }).clicked() then
            if config.hat_accessory_id == "" then
                Notify("v-max xtreme red", "enter a hat ID first.", 3)
            else
                config.hat_spoofer = true
                EnableHatSpoofer(config.hat_accessory_id, true)
                SaveConfig(true)
            end
        end
        if Iris.Button({ "debug" }).clicked() then
            DisableHatSpoofer()
            config.hat_spoofer = false
            SaveConfig(true)
            Notify("v-max xtreme red", "removed hats.", 3)
        end

        local function ParseAvatarInput(value)
            local str = tostring(value or ""):match("^%s*(.-)%s*$")
            local digits = str:match("^%d+$") or str:match("users/(%d+)") or str:match("[?&]id=(%d+)")
            return digits and tonumber(digits) or nil
        end
        Iris.SeparatorText({ "avatar" })
        VMaxSpoofToggle("your avatar", config, "avatar_spoofer", function(value)
            if value then
                local raw = tostring(config.avatar_id or ""):match("^%s*(.-)%s*$")
                if raw ~= "" then
                    local id = ParseAvatarInput(raw)
                    if not id then
                        task.spawn(function()
                            if _G._417_gen ~= _configGen then return end
                            local ok, resolved = pcall(function()
                                return Players:GetUserIdFromNameAsync(raw)
                            end)
                            if _G._417_gen ~= _configGen then return end
                            if ok and resolved then
                                config.avatar_id = tostring(resolved)
                                SaveConfig(true)
                                EnableAvatarSpoofer(resolved)
                            else
                                Notify("v-max xtreme red", "could not resolve avatar id/name", 4)
                            end
                        end)
                    else
                        EnableAvatarSpoofer(id)
                    end
                else
                    Notify("v-max xtreme red", "enter avatar id/name first", 5)
                end
            else
                DisableAvatarSpoofer()
            end
        end)
        local avatarInputToken = 0
        VMaxSpoofInput("", "ID / username", config, "avatar_id", function(value)
            config.avatar_id = value
            if not config.avatar_spoofer or value == "" then return end
            avatarInputToken = avatarInputToken + 1
            local token = avatarInputToken
            task.delay(0.6, function()
                if _G._417_gen ~= _configGen then return end
                if avatarInputToken ~= token or not config.avatar_spoofer or config.avatar_id ~= value then return end
                local id = ParseAvatarInput(value)
                if id then
                    EnableAvatarSpoofer(id)
                else
                    local raw = tostring(value):match("^%s*(.-)%s*$")
                    local ok, resolved = pcall(function()
                        return Players:GetUserIdFromNameAsync(raw)
                    end)
                    if ok and resolved and avatarInputToken == token and _G._417_gen == _configGen then
                        config.avatar_id = tostring(resolved)
                        SaveConfig(true)
                        EnableAvatarSpoofer(resolved)
                    end
                end
            end)
        end)

        VMaxSpoofToggle("others avatar", config, "others_avatar_spoofer", function(value)
            if value then
                local raw = tostring(config.others_avatar_id or ""):match("^%s*(.-)%s*$")
                if raw ~= "" then
                    local id = ParseAvatarInput(raw)
                    if not id then
                        task.spawn(function()
                            if _G._417_gen ~= _configGen then return end
                            local ok, resolved = pcall(function()
                                return Players:GetUserIdFromNameAsync(raw)
                            end)
                            if _G._417_gen ~= _configGen then return end
                            if ok and resolved then
                                config.others_avatar_id = tostring(resolved)
                                SaveConfig(true)
                                EnableOthersAvatarSpoofer(resolved)
                            else
                                Notify("v-max xtreme red", "could not resolve others avatar id/name", 4)
                            end
                        end)
                    else
                        EnableOthersAvatarSpoofer(id)
                    end
                else
                    Notify("v-max xtreme red", "enter others avatar id/name first", 5)
                end
            else
                DisableOthersAvatarSpoofer()
            end
        end)
        local othersAvatarInputToken = 0
        VMaxSpoofInput("", "ID / username", config, "others_avatar_id", function(value)
            config.others_avatar_id = value
            if not config.others_avatar_spoofer or value == "" then return end
            othersAvatarInputToken = othersAvatarInputToken + 1
            local token = othersAvatarInputToken
            task.delay(0.6, function()
                if _G._417_gen ~= _configGen then return end
                if othersAvatarInputToken ~= token or not config.others_avatar_spoofer or config.others_avatar_id ~= value then return end
                local id = ParseAvatarInput(value)
                if id then
                    EnableOthersAvatarSpoofer(id)
                else
                    local raw = tostring(value):match("^%s*(.-)%s*$")
                    local ok, resolved = pcall(function()
                        return Players:GetUserIdFromNameAsync(raw)
                    end)
                    if ok and resolved and othersAvatarInputToken == token and _G._417_gen == _configGen then
                        config.others_avatar_id = tostring(resolved)
                        SaveConfig(true)
                        EnableOthersAvatarSpoofer(resolved)
                    end
                end
            end)
        end)

        Iris.SeparatorText({ "device" })
        local deviceProfileState = Iris.State(config.device_spoof or "Off")
        if not deviceProfileState.__vmaxBound then
            deviceProfileState.__vmaxBound = true
            deviceProfileState:onChange(function(value)
                local name = tostring(value)
                if name == "" then return end
                config.device_spoof = name
                config.device_spoofer = name ~= "Off"
                SaveConfig(true)
                EnableDeviceSpoofer(name)
            end)
        end
        Iris.Combo({ "device" }, { index = deviceProfileState })
            for _, name in ipairs({ "Off", "PC", "Phone", "Tablet", "Console" }) do
                Iris.Selectable({ name, name }, { index = deviceProfileState })
            end
        Iris.End()
        if Iris.Button({ "set device & rejoin" }).clicked() then
            if EnableDeviceSpoofer(config.device_spoof) then
                if config.device_spoof == "Off" then
                    Notify("v-max xtreme red", "device spoof off. rejoin to restore your real device.", 5)
                else
                    Notify("v-max xtreme red", "others will see " .. config.device_spoof .. ". rejoining now.", 4)
                    task.delay(1.5, RejoinDeviceSpoofer)
                end
            else
                Notify("v-max xtreme red", "executor can't queue scripts, so the profile device won't change.", 5)
            end
        end

        local deviceScreenState = Iris.State(config.device_screen or "Off")
        if not deviceScreenState.__vmaxBound then
            deviceScreenState.__vmaxBound = true
            deviceScreenState:onChange(function(value)
                local name = tostring(value)
                if name == "" then return end
                config.device_screen = name
                SaveConfig(true)
                SetDeviceScreen(name)
            end)
        end
        Iris.Combo({ "screen" }, { index = deviceScreenState })
            for _, name in ipairs({ "Off", "PC", "Phone", "Tablet", "Console" }) do
                Iris.Selectable({ name, name }, { index = deviceScreenState })
            end
        Iris.End()
        if Iris.Button({ "apply" }).clicked() then
            SetDeviceScreen(config.device_screen)
            if config.device_screen == "Off" then
                Notify("v-max xtreme red", "screen back to normal. rejoin to fully clear the mobile layout.", 5)
            else
                Notify("v-max xtreme red", "your screen now acts like " .. config.device_screen .. ".", 4)
            end
        end
        local shownDevice = config.device_spoof ~= "Off" and config.device_spoof or "real"
        local shownScreen = config.device_screen ~= "Off" and config.device_screen or "normal"
        Iris.Text({ ("real: %s  |  profile: %s  |  screen: %s"):format(GetRealDevice(), shownDevice, shownScreen), true })
        Iris.Text({ "profile needs a rejoin - screen is instant", true })

        Iris.SeparatorText({ "winstreak" })
        VMaxSpoofToggle("winstreak spoofer", config, "winstreak_spoofer", function(value)
            if value then
                EnableWinstreakSpoofer()
            else
                DisableWinstreakSpoofer()
            end
        end)
        VMaxSpoofInput("", "1007", config, "spoof_winstreak", function(value)
            if value == "" then
                value = "1007"
            end
            config.spoof_winstreak = value
            if config.winstreak_spoofer then
                pcall(UpdateWinstreakDisplay)
            end
        end, false)
        if Iris.Button({ "debug" }).clicked() then
            if config.winstreak_spoofer then
                EnableWinstreakSpoofer()
                Notify("v-max xtreme red", "winstreak display refreshed.", 3)
            else
                Notify("v-max xtreme red", "enable winstreak spoofer first.", 3)
            end
        end

        Iris.SeparatorText({ "sword" })
        VMaxSpoofToggle("sword changer", config, "sword_changer", function(value)
            if value then
                if config.sword_name ~= "" then
                    EnableSwordChanger(config.sword_name)
                else
                    Notify("v-max xtreme red", "enter a sword name first", 4)
                end
            else
                DisableSwordChanger()
            end
        end)
        local swordNameToken = 0
        VMaxSpoofInput("", "Witch's Curse", config, "sword_name", function(value)
            config.sword_name = value
            if value == "" or not config.sword_changer then return end
            swordNameToken = swordNameToken + 1
            local token = swordNameToken
            task.delay(0.6, function()
                if _G._417_gen ~= _configGen then return end
                if swordNameToken == token and config.sword_changer and config.sword_name == value then
                    EnableSwordChanger(value)
                end
            end)
        end, false)
        if Iris.Button({ "debug" }).clicked() then
            task.spawn(RestoreSwordPose)
            Notify("v-max xtreme red", "sword position and animation restored.", 4)
        end

        Iris.SeparatorText({ "explosion" })
        local explosionToggle
        explosionToggle = VMaxSpoofToggle("explosion changer", config, "explosion_changer", function(value)
            if value then
                if config.explosion_name == "" then
                    Notify("v-max xtreme red", "enter an explosion name first", 4)
                    explosionToggle:set(false)
                elseif not EnableExplosionChanger(config.explosion_name) then
                    Notify("v-max xtreme red", "no explosion found with that name", 4)
                    explosionToggle:set(false)
                end
            else
                DisableExplosionChanger()
            end
        end)
        local explosionNameToken = 0
        VMaxSpoofInput("", "Red Moon Katana Explosion", config, "explosion_name", function(value)
            config.explosion_name = value
            if value == "" or not config.explosion_changer then return end
            explosionNameToken = explosionNameToken + 1
            local token = explosionNameToken
            task.delay(0.6, function()
                if _G._417_gen ~= _configGen then return end
                if explosionNameToken == token and config.explosion_changer and config.explosion_name == value then
                    EnableExplosionChanger(value)
                end
            end)
        end, false)
        if Iris.Button({ "debug" }).clicked() then
            if explosionToggle then
                explosionToggle:set(false)
            else
                DisableExplosionChanger()
            end
            config.explosion_changer = false
            SaveConfig(true)
            Notify("v-max xtreme red", "explosion restored.", 4)
        end

        Iris.SeparatorText({ "cosmetics" })
        VMaxSpoofToggle("headless", config.optim, "headless", function(_)
            if LocalPlayer.Character then
                UpdateKorbloxHeadless(LocalPlayer.Character)
            end
        end)
        VMaxSpoofToggle("korblox", config.optim, "korblox", function(_)
            if LocalPlayer.Character then
                UpdateKorbloxHeadless(LocalPlayer.Character)
            end
        end)
    Iris.End()

    Iris.Tab({ "opti" })
        Iris.SeparatorText({ "performance" })
        VMaxToggle("spike guard", config.optim, "antiLag")
        VMaxToggle("fps boost", config.optim, "fpsBoost", function(value)
            ApplyFPSBoost(value)
        end)
        VMaxToggle("no render", config.optim, "noRender", function(value)
            if value then
                StartNoRender()
            else
                StopNoRender()
            end
        end)
    Iris.End()

    Iris.Tab({ "vis" })
        Iris.SeparatorText({ "overlays" })
        VMaxToggle("ball speed", config, "show_ball_speed", function(value)
            SpeedFrame.Visible = value
            if not value then
                for _, row in pairs(BallSpeedRows) do
                    row.frame:Destroy()
                end
                table.clear(BallSpeedRows)
                table.clear(BallSpeedPeaks)
            end
        end)
        VMaxToggle("ability esp", config, "ability_esp", function(value)
            if value then
                AbilityESP_Enable()
            else
                AbilityESP_Disable()
            end
        end)
    Iris.End()

    Iris.Tab({ "blatant" })
        Iris.SeparatorText({ "abilities" })
        VMaxToggle("no thunder dash cd", config, "thunder_nocd", function(value)
            _G._417_setThunderNoCD(value)
        end)
        Iris.SeparatorText({ "desync" })
        VMaxToggle("immortality (indev)", config, "immortality", function(value)
            if value then
                _G._417_startImmortality()
            else
                _G._417_stopImmortality()
            end
        end)
        local immortalModeLabel = (config.immortal_mode == "true") and "true orbit" or (config.immortal_mode or "circle")
        local immortalModeState = Iris.State(immortalModeLabel)
        if not immortalModeState.__vmaxBound then
            immortalModeState.__vmaxBound = true
            immortalModeState:onChange(function(value)
                local name = tostring(value)
                local mode = (name == "true orbit") and "true" or name
                if mode ~= "circle" and mode ~= "triangle" and mode ~= "true" then return end
                config.immortal_mode = mode
                if _G._417_setImmortalMode then _G._417_setImmortalMode(mode) end
                SaveConfig(false)
            end)
        end
        Iris.Combo({ "pattern" }, { index = immortalModeState })
            for _, name in ipairs({ "circle", "triangle", "true orbit" }) do
                Iris.Selectable({ name, name }, { index = immortalModeState })
            end
        Iris.End()
        Iris.SeparatorText({ "peptide" })
        VMaxToggle("peptide lag", config, "peptide_spam", function(value)
            if not value then
                local wasRunning = PeptideRunning
                PeptideRunning = false
                if wasRunning then
                    RestoreDefaultAnimations(1)
                end
            end
            UpdatePeptideHUD(value)
        end)
        VMaxToggle("mobile button", config, "show_lagger", function(value)
            UpdatePeptideHUD(nil, value)
        end)
        VMaxKeybind("lag keybind", config.peptide_keybind, function(newKey)
            config.peptide_keybind = newKey
            SaveConfig(false)
        end)
    Iris.End()

    Iris.End() -- TabBar
    Iris.End() -- Window
end

task.defer(function()
    if _G._417_gen ~= _configGen then return end
    SetAutoParry(config.auto_parry, false)
    if config.thunder_nocd then _G._417_setThunderNoCD(true) end
    if config.immortality then _G._417_startImmortality() end
    if config.optim.noRender then StartNoRender() end
    if config.optim.fpsBoost then ApplyFPSBoost(true) end
    if config.show_ball_speed then SpeedFrame.Visible = true end
    if config.winstreak_spoofer then EnableWinstreakSpoofer() end
    if config.username_spoofer then
        local name = SanitizeUsername(config.username_spoof)
        if name ~= "" then
            EnableUsernameSpoofer(name)
        else
            config.username_spoofer = false
            SaveConfig(true)
        end
    end
    if config.others_username_spoofer then
        local name = SanitizeUsername(config.others_username_spoof)
        if name ~= "" then
            EnableOthersUsernameSpoofer(name)
        else
            config.others_username_spoofer = false
            SaveConfig(true)
        end
    end
    task.spawn(function()
        task.wait(1)
        if _G._417_gen ~= _configGen then return end
        EnableDeviceSpoofer(config.device_spoof)
    end)
    if config.device_screen ~= "Off" then
        task.spawn(function()
            task.wait(1)
            for _ = 1, 20 do
                if _G._417_gen ~= _configGen then return end
                if SetDeviceScreen(config.device_screen) then return end
                task.wait(0.5)
            end
        end)
    end
    if config.sword_changer and config.sword_name ~= "" then
        task.spawn(function()
            task.wait(0.8)
            if _G._417_gen ~= _configGen then return end
            EnableSwordChanger(config.sword_name)
        end)
    end
    if config.explosion_changer and config.explosion_name ~= "" then
        task.spawn(function()
            task.wait(0.8)
            if _G._417_gen ~= _configGen then return end
            EnableExplosionChanger(config.explosion_name)
        end)
    end
    if config.avatar_spoofer and config.avatar_id ~= "" then
        task.spawn(function()
            if _G._417_gen ~= _configGen then return end
            local raw = tostring(config.avatar_id):match("^%s*(.-)%s*$")
            local digits = raw:match("^%d+$") or raw:match("users/(%d+)") or raw:match("[?&]id=(%d+)")
            local id = digits and tonumber(digits) or nil
            if not id then
                local ok, resolved = pcall(function()
                    return Players:GetUserIdFromNameAsync(raw)
                end)
                if ok and resolved and _G._417_gen == _configGen then
                    config.avatar_id = tostring(resolved)
                    SaveConfig(true)
                    id = resolved
                end
            end
            if id then EnableAvatarSpoofer(id) end
        end)
    end
    if config.others_avatar_spoofer and config.others_avatar_id ~= "" then
        task.spawn(function()
            if _G._417_gen ~= _configGen then return end
            local raw = tostring(config.others_avatar_id):match("^%s*(.-)%s*$")
            local digits = raw:match("^%d+$") or raw:match("users/(%d+)") or raw:match("[?&]id=(%d+)")
            local id = digits and tonumber(digits) or nil
            if not id then
                local ok, resolved = pcall(function()
                    return Players:GetUserIdFromNameAsync(raw)
                end)
                if ok and resolved and _G._417_gen == _configGen then
                    config.others_avatar_id = tostring(resolved)
                    SaveConfig(true)
                    id = resolved
                end
            end
            if id then EnableOthersAvatarSpoofer(id) end
        end)
    end
    if config.hat_spoofer and config.hat_accessory_id ~= "" then
        task.spawn(function()
            task.wait(0.6)
            if _G._417_gen ~= _configGen then return end
            EnableHatSpoofer(config.hat_accessory_id, false)
        end)
    end
    if config.ability_esp then AbilityESP_Enable() end
end)

pcall(function()
    VMaxTrack(ReplicatedStorage.Remotes.ParrySuccessAll.OnClientEvent:Connect(function(_, parrier)
        if isInLobby() then return end
        if not is_player_alive_and_in_alive() then return end
        if parrier and parrier.Parent and parrier.Parent ~= LocalPlayer.Character then
            if parrier.Parent.Parent ~= workspace.Alive then return end
        end
        local ball = BallHelper.get_ball()
        if not ball or not CurrentTarget or not CurrentTarget.PrimaryPart then return end
        local ballPos = (ball == Tracked_Ball and Real_Ball_Position) or ball.Position
        local myPos = LocalPlayer.Character.PrimaryPart.Position
        local distT = (myPos - CurrentTarget.PrimaryPart.Position).Magnitude
        local distB = (myPos - ballPos).Magnitude
        local toBall = (myPos - ballPos).Unit
        local dot = toBall:Dot(ball.AssemblyLinearVelocity.Unit)
        if distT < 15 and distB < 15 and dot > -0.25 then
            if _G._417_lastParryAt and os.clock() - _G._417_lastParryAt < 0.4 then return end
            if BallHelper.ball_curved(ball) then
                _G._417_lastParryAt = os.clock()
                local cd = _G._417_cdGuard
                if cd and cd.markAttempt then cd.markAttempt() end
                BallHelper.parry(false)
            end
        end
    end))

    VMaxTrack(ReplicatedStorage.Remotes.ParrySuccessAll.OnClientEvent:Connect(function(_, parrier)
        if isInLobby() then return end
        local myHrp = LocalPlayer.Character and LocalPlayer.Character.PrimaryPart
        if not myHrp then return end
        if parrier == myHrp then
            _G._417_parrySuccessAt = os.clock()
            local cd = _G._417_cdGuard
            if cd then
                cd.failedAt = 0
                cd.pendingToken = cd.pendingToken + 1
            end
        end
        local ball = BallHelper.get_ball()
        if not ball then return end
        local zoomies = ball:FindFirstChild("zoomies")
        if not zoomies then return end
        local ballPos = (ball == Tracked_Ball and Real_Ball_Position) or ball.Position
        local speed = zoomies.VectorVelocity.Magnitude
        if speed < 1 then return end
        local distance = (myHrp.Position - ballPos).Magnitude
        local pingMs = Snapshot.ping
        local speedFactor = math.min(speed / 100, 40)
        local timeToImpact = distance / speed - (pingMs / 1000)
        local isFast = speed > 100
        local minDistance = 15 - math.min(distance / 1000, 15) + speedFactor
        if isFast and timeToImpact > pingMs / 10 then
            minDistance = math.max(minDistance - 15, 15)
        end
        if parrier ~= myHrp and distance > minDistance then
            BallHelper.ball.properties.curving = os.clock()
        end
    end))
end)

VMaxTrack(BallsFolder.ChildRemoved:Connect(function()
    CurrentTarget = nil
    parried_balls = setmetatable({}, { __mode = "k" })
    parryActive = false
    Ball_Zoomies_Cache = setmetatable({}, { __mode = "k" })
end))

task.defer(function()
    if cachedTrainingBalls then
        VMaxTrack(cachedTrainingBalls.ChildRemoved:Connect(function() CurrentTarget = nil end))
    end
end)

spamActive = config.manual_spam or false
resetPI()
SetButtonActive(spamActive, StatusBtn, StatusLabel)
StatusLabel.Text = spamActive and "SPAMMING" or "SPAM"
MakeDraggable(MainFrame, CfgPos.saver("hud_spam_pos"), StatusBtn, ToggleSpam)

task.spawn(function()
    task.wait(1.2)
    Notify("v-max xtreme red", "v-max xtreme red edition active.", 8)
end)

local function VMaxApplyViewportLayout()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize
    if not vp then return end
    local sizeState = _G._417_windowSize
    local posState = _G._417_windowPos
    if not (sizeState and posState) then return end
    local size = sizeState:get()
    local w = math.min(size.X, math.max(220, vp.X - 16))
    local h = math.min(size.Y, math.max(180, vp.Y - 16))
    if w ~= size.X or h ~= size.Y then
        sizeState:set(Vector2.new(w, h))
    end
    local pos = posState:get()
    local keepX = math.min(96, w)
    local keepY = math.min(48, h)
    local topInset = 8
    if VMaxIsTouch then
        pcall(function()
            topInset = math.max(topInset, game:GetService("GuiService"):GetGuiInset().Y + 8)
        end)
    end
    local minX = 8 - (w - keepX)
    local minY = topInset - (h - keepY)
    local maxX = vp.X - 8 - keepX
    local maxY = vp.Y - 8 - keepY
    local x = math.clamp(pos.X, math.min(minX, maxX), math.max(minX, maxX))
    local y = math.clamp(pos.Y, math.min(minY, maxY), math.max(minY, maxY))
    if x ~= pos.X or y ~= pos.Y then
        posState:set(Vector2.new(x, y))
    end
end
_G._417_applyViewport = VMaxApplyViewportLayout

do
    local function bindViewport()
        local cam = workspace.CurrentCamera
        if not cam then return end
        VMaxTrack(cam:GetPropertyChangedSignal("ViewportSize"):Connect(VMaxApplyViewportLayout))
    end
    bindViewport()
    VMaxTrack(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindViewport))
    task.delay(1.5, VMaxApplyViewportLayout)
end

if VMaxIsTouch then
    do
        local host = game:FindFirstChild("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")
        local gui = Instance.new("ScreenGui")
        gui.Name = "VMax_mobile_toggle"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 1001
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
        gui.Parent = host

        local btn = Instance.new("TextButton")
        btn.Name = "VMaxMenuButton"
        btn.Size = UDim2.fromOffset(60, 60)
        btn.Position = CfgPos.decUDim2(config.hud_mobile_pos, UDim2.new(1, -76, 0, 94))
        btn.BackgroundColor3 = VANTA_CARD
        btn.BackgroundTransparency = 0.08
        btn.BorderSizePixel = 0
        btn.Text = "V"
        btn.TextColor3 = RED_GLOW
        btn.TextSize = 27
        btn.Font = Enum.Font.ArialBold
        btn.AutoButtonColor = false
        btn.Parent = gui

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 0)
        corner.Parent = btn

        local stroke = Instance.new("UIStroke")
        stroke.Color = RED_SOFT
        stroke.Thickness = 1.5
        stroke.Transparency = 0.15
        stroke.Parent = btn

        MakeDraggable(btn, CfgPos.saver("hud_mobile_pos"), nil, function()
            local widget = _G._417_windowWidget
            if widget and widget.state and widget.state.isOpened then
                widget.state.isOpened:set(not widget.state.isOpened:get())
            end
        end)

        _G._417_mobile_toggle = btn
    end
end
