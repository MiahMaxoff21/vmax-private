_G._417_gen = (_G._417_gen or 0) + 1
local _configGen = _G._417_gen
pcall(function()
    if _G._417_setContinuityNoCD then _G._417_setContinuityNoCD(false) end
end)
_G._417_setContinuityNoCD = nil
_G._417_conns = _G._417_conns or {}
local function GrimeraTrack(conn)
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

local function GrimeraStopIrisCycles(keepInternal)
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
        local clouds = _G._417_noRenderClouds
        if type(clouds) == "table" then
            for _, entry in ipairs(clouds) do
                local inst, parent = entry.inst, entry.parent
                if inst and parent then
                    pcall(function()
                        if inst.Parent == nil then inst.Parent = parent end
                    end)
                end
            end
            _G._417_noRenderClouds = nil
        end
    end)
    pcall(function()
        -- Older no-render builds muted the music SoundGroups. Put the base
        -- volumes back so music is never stuck silent after a reload.
        local groups = _G._417_musicBaseVolumes
        if type(groups) == "table" then
            for group, volume in pairs(groups) do
                pcall(function() group.Volume = volume end)
            end
            _G._417_musicBaseVolumes = nil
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
        if _G._417_setWindCloakNoCD then _G._417_setWindCloakNoCD(false) end
        if _G._417_setShadowStepNoCD then _G._417_setShadowStepNoCD(false) end
        if _G._417_setNinjaDashNoCD then _G._417_setNinjaDashNoCD(false) end
    end)
    pcall(function()
        GrimeraStopIrisCycles(nil)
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
                    if child.Name == "Iris_Root" or child.Name == "Grimera_Notifications" or child.Name == "Iris_Window"
                        or child.Name == "Grimera_Error" or child.Name == "Grimera_KeySystem"
                        or child.Name == "Grimera_spam_btn" or child.Name == "Grimera_ball_speed"
                        or child.Name == "Grimera_peptide_hud" or child.Name == "Grimera_mobile_toggle" then
                        child:Destroy()
                    end
                end
            end
        end
    end)
    pcall(function()
        for _, d in ipairs(workspace:GetDescendants()) do
            if d.Name == "Grimera_AbilityESP" then
                d:Destroy()
            end
        end
    end)
    _G._417_window = nil
    _G._417_windowSetupInstance = nil
    _G._417_uiRoot = nil
    _G._417_irisInternal = nil
    _G._417_shutdown = nil
    _G._417_setWindCloakNoCD = nil
    _G._417_setShadowStepNoCD = nil
    _G._417_setNinjaDashNoCD = nil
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

local GRIMERA_STALE_UI_NAMES = {
    Grimera_Notifications = true,
    Grimera_spam_btn = true,
    Grimera_ball_speed = true,
    Grimera_peptide_hud = true,
}

local function GrimeraUiParents()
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

local function GrimeraSweepStaleUi(gen)
    local keepInternal = _G._417_irisInternal
    if keepInternal ~= nil then
        pcall(GrimeraStopIrisCycles, keepInternal)
    end
    for _, parent in ipairs(GrimeraUiParents()) do
        for _, child in ipairs(parent:GetChildren()) do
            if child.Name == "Iris_Root" then
                if child:GetAttribute("GrimeraOwner") ~= gen then
                    pcall(function() child:Destroy() end)
                end
            elseif GRIMERA_STALE_UI_NAMES[child.Name] then
                if child:GetAttribute("GrimeraGen") ~= gen then
                    pcall(function() child:Destroy() end)
                end
            end
        end
    end
end

local function GrimeraWatchStrayUi(gen)
    local function watch(parent)
        GrimeraTrack(parent.ChildAdded:Connect(function(child)
            if _G._417_gen ~= gen then return end
            if child.Name == "Iris_Root" then
                task.defer(function()
                    if _G._417_gen ~= gen then return end
                    if child.Parent and child:GetAttribute("GrimeraOwner") ~= gen then
                        local keepInternal = _G._417_irisInternal
                        if keepInternal ~= nil then
                            pcall(GrimeraStopIrisCycles, keepInternal)
                        end
                        pcall(function() child:Destroy() end)
                    end
                end)
            elseif GRIMERA_STALE_UI_NAMES[child.Name] then
                task.defer(function()
                    if _G._417_gen ~= gen then return end
                    if child.Parent and child:GetAttribute("GrimeraGen") ~= gen then
                        pcall(function() child:Destroy() end)
                    end
                end)
            end
        end))
    end
    for _, parent in ipairs(GrimeraUiParents()) do watch(parent) end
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

    local DEVICE_FILE = "Grimera_Device_" .. tostring(game.GameId) .. ".txt"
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

local BallsFolder, AliveFolder, RuntimeFolder, ReplicatedStorage, UserInputService, RunService, Players, Debris, Stats, TweenService, Lighting, InsertService, LocalPlayer, PeptideRunning, config, SaveConfig, CfgPos, VANTA_BG, VANTA_CARD, PURE_WHITE, RED_GLOW, RED_SOFT, MUTED_WHITE, ApplyVantaShimmer, StepVisualAnimations, cachedTrainingBalls, isInLobby, is_player_alive_and_in_alive, hasBallAnywhere, GrimeraDiag, irisOk, Iris, Notify, GrimeraApplyIrisBackground, GrimeraIsTouch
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
    GrimeraTrack(LocalPlayer.CharacterAdded:Connect(updatePeptideAnim))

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
    dash_nocd = false,
    super_jump_nocd = false,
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

local CONFIG_FILE = "grimera_config.json"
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
                dash_nocd = config.dash_nocd,
                super_jump_nocd = config.super_jump_nocd,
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
            if data.dash_nocd ~= nil then config.dash_nocd = data.dash_nocd end
            if data.super_jump_nocd ~= nil then config.super_jump_nocd = data.super_jump_nocd end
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

_G._417_setConfig = function(key, value)
    if type(key) ~= "string" or config[key] == nil then return false end
    config[key] = value
    SaveConfig(true)
    return true
end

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

    do
        local AbilityNoCD = {
            dash = { name = "Dash", enabled = false, module = nil, original = nil, token = 0 },
            super_jump = { name = "Super Jump", enabled = false, module = nil, original = nil, token = 0 },
            hotbarConn = nil,
            nextHotbarCheck = 0,
            nextModuleCheck = 0,
        }
        _G._417_abilityNoCD = AbilityNoCD
        local abilityStates = {
            AbilityNoCD.dash,
            AbilityNoCD.super_jump,
        }

        local function findAbilityModule(name)
            local shared = ReplicatedStorage:FindFirstChild("Shared")
            local abilities = shared and shared:FindFirstChild("Abilities")
            local mod = abilities and abilities:FindFirstChild(name)
            if not mod then
                local direct = ReplicatedStorage:FindFirstChild("Abilities")
                mod = direct and direct:FindFirstChild(name)
            end
            if not mod then return nil end
            local ok, required = pcall(require, mod)
            if ok and type(required) == "table" then return required end
            return nil
        end

        local function restoreAbility(state)
            local module = state.module
            local original = state.original
            if module and original then
                pcall(function()
                    module.cooldown = original.cooldown
                    module.cooldownReductionPerUpgrade = original.cooldownReductionPerUpgrade
                end)
            end
            state.module = nil
            state.original = nil
        end

        local function applyAbility(state)
            local module = state.module or findAbilityModule(state.name)
            if not module then return false end
            state.module = module
            if not state.original then
                state.original = {
                    cooldown = rawget(module, "cooldown"),
                    cooldownReductionPerUpgrade = rawget(module, "cooldownReductionPerUpgrade"),
                }
            end
            module.cooldown = 0
            module.cooldownReductionPerUpgrade = 0
            return true
        end

        local function anyNoCDEnabled()
            for _, state in ipairs(abilityStates) do
                if state.enabled then return true end
            end
            return false
        end

        local function equippedMatches(state)
            if not state.enabled then return false end
            if LocalPlayer:GetAttribute("CurrentlyEquippedAbility") == state.name then return true end
            local char = LocalPlayer.Character
            return char ~= nil and char:GetAttribute("Ability") == state.name
        end

        local function forceHotbarReady()
            local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
            local hotbar = playerGui and playerGui:FindFirstChild("Hotbar")
            local ability = hotbar and hotbar:FindFirstChild("Ability")
            if not ability then return end
            local equipped = false
            for _, state in ipairs(abilityStates) do
                if equippedMatches(state) then
                    equipped = true
                    break
                end
            end
            if not equipped then return end
            local red = ability:FindFirstChild("Red")
            if red and red:IsA("GuiObject") and red.Visible then
                red.Visible = false
            end
            local gradient = ability:FindFirstChild("UIGradient")
            if gradient and gradient:IsA("UIGradient") and gradient.Offset.Y < 0.5 then
                gradient.Offset = Vector2.new(gradient.Offset.X, 0.5)
            end
        end

        local function refreshAbility(state)
            if not state.enabled then return end
            local module = findAbilityModule(state.name)
            if not module then return end
            if module ~= state.module then
                state.module = nil
                state.original = nil
                applyAbility(state)
                return
            end
            if rawget(module, "cooldown") ~= 0 then
                module.cooldown = 0
            end
            if rawget(module, "cooldownReductionPerUpgrade") ~= 0 then
                module.cooldownReductionPerUpgrade = 0
            end
        end

        local function ensureHotbarWatcher()
            if AbilityNoCD.hotbarConn then return end
            AbilityNoCD.hotbarConn = RunService.Heartbeat:Connect(function()
                if not anyNoCDEnabled() then return end
                local now = os.clock()
                if now >= AbilityNoCD.nextModuleCheck then
                    AbilityNoCD.nextModuleCheck = now + 1
                    for _, state in ipairs(abilityStates) do
                        refreshAbility(state)
                    end
                end
                if now < AbilityNoCD.nextHotbarCheck then return end
                AbilityNoCD.nextHotbarCheck = now + 0.1
                forceHotbarReady()
            end)
        end

        local function stopHotbarWatcher()
            if AbilityNoCD.hotbarConn then
                AbilityNoCD.hotbarConn:Disconnect()
                AbilityNoCD.hotbarConn = nil
            end
        end

        local function setAbilityNoCD(state, enabled)
            state.enabled = enabled and true or false
            state.token = state.token + 1
            if not state.enabled then
                restoreAbility(state)
                if not anyNoCDEnabled() then
                    stopHotbarWatcher()
                end
                return
            end
            local token = state.token
            if applyAbility(state) then
                ensureHotbarWatcher()
                return
            end
            task.spawn(function()
                while state.enabled and state.token == token and not state.module do
                    if applyAbility(state) then break end
                    task.wait(0.5)
                end
                if state.enabled then
                    ensureHotbarWatcher()
                end
            end)
        end

        _G._417_setDashNoCD = function(enabled)
            setAbilityNoCD(AbilityNoCD.dash, enabled)
        end
        _G._417_setSuperJumpNoCD = function(enabled)
            setAbilityNoCD(AbilityNoCD.super_jump, enabled)
        end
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
        anchor = workspace:FindFirstChild("Grimera_CamAnchor")
        if not anchor then
            anchor = Instance.new("Part")
            anchor.Name = "Grimera_CamAnchor"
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
        local oldAnchor = workspace:FindFirstChild("Grimera_CamAnchor")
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
            Immortal.conn = GrimeraTrack(RunService.Heartbeat:Connect(immortalTick))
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

    GrimeraTrack(RunService.PreSimulation:Connect(function()
        if Immortal.enabled and spamActive then openParryWindow() end
    end))

    pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local parrySuccess = remotes and remotes:FindFirstChild("ParrySuccess")
        if parrySuccess then
            GrimeraTrack(parrySuccess.OnClientEvent:Connect(function()
                if Immortal.enabled and os.clock() < Immortal.parryUntil then
                    Immortal.parryUntil = os.clock() + 0.05
                end
            end))
        end
    end)

    GrimeraTrack(LocalPlayer.CharacterAdded:Connect(function()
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
    if config.dash_nocd then
        _G._417_setDashNoCD(true)
    end
    if config.super_jump_nocd then
        _G._417_setSuperJumpNoCD(true)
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
GrimeraTrack(workspace.ChildAdded:Connect(function(child)
    if child.Name == "TrainingBalls" then cachedTrainingBalls = child end
end))
GrimeraTrack(workspace.ChildRemoved:Connect(function(child)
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


GrimeraDiag = { shown = false, buildBroken = false }

function GrimeraDiag.fatal(message)
    warn("[grimera] " .. tostring(message))
    if GrimeraDiag.shown then return end
    GrimeraDiag.shown = true
    pcall(function()
        local gui = Instance.new("ScreenGui")
        gui.Name = "Grimera_Error"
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
        title.Text = "grimera - load error"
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

local function GrimeraLoadIris()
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

    print("[grimera] downloading Iris " .. IRIS_VERSION .. " (" .. #IRIS_MODULES .. " modules)")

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
    print("[grimera] Iris downloaded, compiling")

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

    local function GrimeraReplaceAll(text, needle, replacement)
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

    local function GrimeraPatchTouch(source, varName)
        local pattern = varName .. ".UserInputType == Enum.UserInputType.MouseButton1"
        return GrimeraReplaceAll(source, pattern,
            "(" .. pattern .. " or " .. varName .. ".UserInputType == Enum.UserInputType.Touch)")
    end

    local function GrimeraPatchTouchMouse(source)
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
            "        if widgets.GrimeraTouchPosition then",
            "            return widgets.GrimeraTouchPosition - widgets.MouseOffset",
            "        end",
            "        return widgets.UserInputService:GetMouseLocation() - widgets.MouseOffset",
            "    end",
            "",
            "    widgets.GrimeraTouchPosition = nil",
            "    widgets.GrimeraTouchActive = false",
            "    widgets.UserInputService.InputBegan:Connect(function(input)",
            "        if input.UserInputType == Enum.UserInputType.Touch then",
            "            widgets.GrimeraTouchActive = true",
            "            widgets.GrimeraTouchPosition = Vector2.new(input.Position.X, input.Position.Y)",
            "        elseif (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseMovement) and not widgets.GrimeraTouchActive then",
            "            widgets.GrimeraTouchPosition = nil",
            "        end",
            "    end)",
            "    widgets.UserInputService.InputChanged:Connect(function(input)",
            "        if input.UserInputType == Enum.UserInputType.Touch then",
            "            widgets.GrimeraTouchPosition = Vector2.new(input.Position.X, input.Position.Y)",
            "        elseif input.UserInputType == Enum.UserInputType.MouseMovement and not widgets.GrimeraTouchActive then",
            "            widgets.GrimeraTouchPosition = nil",
            "        end",
            "    end)",
            "    widgets.UserInputService.InputEnded:Connect(function(input)",
            "        if input.UserInputType == Enum.UserInputType.Touch then",
            "            widgets.GrimeraTouchActive = false",
            "            widgets.GrimeraTouchPosition = nil",
            "        elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not widgets.GrimeraTouchActive then",
            "            widgets.GrimeraTouchPosition = nil",
            "        end",
            "    end)",
        }, "\n")
        source = source:sub(1, startIdx - 1) .. replacement .. source:sub(endIdx + #"\n    end")

        local downStart = source:find("function widgets.applyButtonDown(", 1, true)
        if downStart then
            local downMarker = "local position = Vector2.new(x, y) - widgets.MouseOffset"
            local downIdx = source:find(downMarker, downStart, true)
            if downIdx then
                source = source:sub(1, downIdx - 1) .. downMarker .. "\n            widgets.GrimeraTouchPosition = Vector2.new(x, y)" .. source:sub(downIdx + #downMarker)
            end
        end
        return source
    end

    local function GrimeraPatchSliderTouch(source)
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
            "                widgets.GrimeraTouchPosition = Vector2.new(inputObject.Position.X, inputObject.Position.Y)",
            "            end",
            "            if not Iris._started then",
            "                return",
            "            end",
            "            updateActiveSlider()",
            "        end)",
        }, "\n")
        return GrimeraReplaceAll(source, target, replacement)
    end

    local function GrimeraPatchWindowBounds(source)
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
            error("grimera: missing Iris module " .. tostring(path), 0)
        end

        if modulePath == "widgets/init" then
            local ok, patched = pcall(GrimeraPatchTouch, source, "input")
            if ok and type(patched) == "string" then
                source = patched
            end
            local ok2, sharp = pcall(GrimeraReplaceAll, source,
                "UICornerInstance.CornerRadius = UDim.new(PxRounding and 0 or 1, PxRounding or 0)",
                "UICornerInstance.CornerRadius = UDim.new(0, PxRounding or 0)")
            if ok2 and type(sharp) == "string" then
                source = sharp
            end
            local okMouse, mousePatched = pcall(GrimeraPatchTouchMouse, source)
            if okMouse and type(mousePatched) == "string" then
                source = mousePatched
            end
        elseif modulePath == "widgets/Input" then
            local ok, patched = pcall(GrimeraPatchTouch, source, "inputObject")
            if ok and type(patched) == "string" then
                source = patched
            end
            local okSlider, sliderPatched = pcall(GrimeraPatchSliderTouch, source)
            if okSlider and type(sliderPatched) == "string" then
                source = sliderPatched
            end
        elseif modulePath == "widgets/Window" then
            local ok, patched = pcall(GrimeraPatchWindowBounds, source)
            if ok and type(patched) == "string" then
                source = patched
            end
        elseif modulePath == "Internal" then
            local ok, patched = pcall(GrimeraReplaceAll, source,
                "UICorner(SelectionImageObject, 2)",
                "UICorner(SelectionImageObject, 0)")
            if ok and type(patched) == "string" then
                source = patched
            end
        end

        source = source:gsub("require%s*%(%s*script([%w_%.]*)%s*%)", function(chain)
            return "__grimeraRequire(" .. string.format("%q", ResolvePath(modulePath, chain)) .. ")"
        end)

        local chunk, compileError = loadstring("return function(__grimeraRequire)\n" .. source .. "\nend", "Iris/" .. path)
        if not chunk then
            error("grimera: Iris compile error (" .. path .. "): " .. tostring(compileError), 0)
        end
        local loader = chunk()
        if type(loader) ~= "function" then
            error("grimera: Iris module did not compile to a function (" .. path .. ")", 0)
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
    print("[grimera] Iris ready")
    return IrisLib
end

irisOk, Iris = pcall(GrimeraLoadIris)
if not irisOk then
    GrimeraDiag.fatal("Iris could not be loaded.\n\n" .. tostring(Iris))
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
        GrimeraDiag.fatal("Iris.Init failed for parent " .. tostring(irisParent) .. ":\n" .. tostring(initErr))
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
            root:SetAttribute("GrimeraOwner", _configGen)
            _G._417_uiRoot = root
        end
    end
    tagOwnedRoot(uiRoot)
    local irisInternal = Iris.Internal
    if irisInternal then
        _G._417_irisInternal = irisInternal
    end
    if irisInternal and type(irisInternal._generateRootInstance) == "function"
        and not irisInternal.__grimeraRootTagged then
        irisInternal.__grimeraRootTagged = true
        local originalGenerateRoot = irisInternal._generateRootInstance
        irisInternal._generateRootInstance = function(...)
            originalGenerateRoot(...)
            tagOwnedRoot(irisInternal._rootInstance)
        end
    end
    if irisInternal then
        pcall(GrimeraStopIrisCycles, irisInternal)
    end
    GrimeraSweepStaleUi(_configGen)
    GrimeraWatchStrayUi(_configGen)
    for _, delay in ipairs({ 1, 4, 10 }) do
        task.delay(delay, function()
            if _G._417_gen == _configGen then
                GrimeraSweepStaleUi(_configGen)
            end
        end)
    end
    print("[grimera] Iris initialised in " .. tostring(irisParent))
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
        if _G._417_setDashNoCD then _G._417_setDashNoCD(false) end
    end)
    pcall(function()
        if _G._417_setSuperJumpNoCD then _G._417_setSuperJumpNoCD(false) end
    end)
    pcall(function()
        for _, d in ipairs(workspace:GetDescendants()) do
            if d.Name == "Grimera_AbilityESP" then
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
    GrimeraDiag.fatal("Iris theme error:\n" .. tostring(themeErr))
end

GrimeraIsTouch = UserInputService.TouchEnabled and (not UserInputService.MouseEnabled or (workspace.CurrentCamera ~= nil and workspace.CurrentCamera.ViewportSize.X < 1024))

if GrimeraIsTouch then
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

local GrimeraToastGui
local GrimeraToastOrder = 0

Notify = function(title, content, duration)
    pcall(function()
        if not GrimeraToastGui or not GrimeraToastGui.Parent then
            local gui = Instance.new("ScreenGui")
            gui.Name = "Grimera_Notifications"
            gui:SetAttribute("GrimeraGen", _configGen)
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
                local stale = parent:FindFirstChild("Grimera_Notifications")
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
                local stale = playerGui:FindFirstChild("Grimera_Notifications")
                if stale then
                    stale:Destroy()
                end
                gui.Parent = playerGui
            end
            GrimeraToastGui = gui
        end

        local holder = GrimeraToastGui:FindFirstChild("Holder")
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

        GrimeraToastOrder += 1
        local card = Instance.new("CanvasGroup")
        card.Size = UDim2.new(1, 0, 0, 0)
        card.AutomaticSize = Enum.AutomaticSize.Y
        card.BackgroundColor3 = VANTA_CARD
        card.BackgroundTransparency = 0.03
        card.BorderSizePixel = 0
        card.GroupTransparency = 1
        card.LayoutOrder = GrimeraToastOrder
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
        titleLabel.Text = tostring(title or "grimera")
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

GrimeraApplyIrisBackground = nil
do
    local BG_IMAGE_NAME = "grimera_bg.jpg"

    local GrimeraBase64Lookup = {}
    do
        local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        for i = 1, 64 do
            GrimeraBase64Lookup[string.byte(alphabet, i)] = i - 1
        end
    end

    local function GrimeraBase64Decode(data)
        local length = #data
        local out = table.create((length * 3) // 4)
        local buffer, bits = 0, 0
        for i = 1, length do
            local byte = string.byte(data, i)
            if byte == 61 then
                break
            end
            local value = GrimeraBase64Lookup[byte]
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

    -- GRIMERA_BG_DATA_START
    local GrimeraBgBase64 = table.concat({
        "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",
        "PVDuXtD5kODDkIeB+pY48Tf+FT+3NlMGggxx5Gr4QeIJzoyV7QaCjwnLZnXD788YvhG7+Eh1rj0YD1e0qP0MXwHSUBauhFsZw2nl4OaINMErLs1/AlInBUu2",
        "3vBpyIY2CHJMZYuPQ+4g6INvKSkp+lCAdIklYBiWsQ3l+8d9ONmtMbohm/Ir8DDw0E0Vk85H8TghDRM9vkYPuD+hRgtWiG3vc1lmJ2JfyY+8IvTsSwoLbOra",
        "AOEw842qQMTQ885qzMLKpGAlesG1JOBrNsPeU0IeMW4EbIpMpdyJlWHWX7BHi57lCax6yaAe6WajEtT6z7KRmqSipEAG7yB8EHdGEIIMtaJYRhhwf8ZXqeic",
        "AgPWRBlxZVGSaIJPA2Irhozz1ejMuEvaJuiOcsXtAJrcQzBAh1zExWvharEI4sNZTv8AoKVZa+tiWh7zgPeAaJTOX4A2pV6xLIlfHiZg9pAryBtB8B2RnEMx",
        "Y5ltrHiRuBFZszlq9/mMEXGsuiFpv9pUhThu8BvNM6DgPzeFpRBNosQ1lW6Kxh1mbriaQ9LAM0x0gXcgIZwekU28NosaOSv2q8mpKlTAJG2MXDIu3GDfuvqN",
        "YLY1honioEtzSDpzuGeHqcf04zdJgW/5M0kNF4VsRlLuGyL1JpGyjgc6X4itJWSs5XnKQFmohd2y1EXSFqVvU9aZY7qJXvaD9jgbUJwfQ17zg052cg2gSg4w",
        "PJWG84nhaIGAbJX8ATql411WI/8AKTgi5TGjmkqsPom/HVNTD0lCq8Kyv4Kl1JThDyf/2gAMAwEAAgADAAAAEPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP",
        "PPPPPPPPPPPPPPPPPPPPPPOPuJsvPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPEKLRydvPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPA7PYX/VtPPPPPPPPPPPPP",
        "PPPPPPPPPPPPPPPPPPDxdE73TevPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPNLI1haUivPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPOmJCPrDcvPPPPPPPPPPPPPPP",
        "PPPPPPPPPPPPPPPGEkkkrZLvPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPpIOfjb0NPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPrujT3YtkvfPPPPPPPPPPPPPPPP",
        "PPPPPPPPPPPPKELHCGggT1PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPBFpQPCoyjNPPPPONPPPPPPPPPPPPPPPPPPPPPPPFq7IeLhFbXvPPPIAPPPPPPPPPPPPP",
        "PPPPPPPPPPMm8F6jeb2lPPONLCPPPPPPPPPPPPPPPPPPPPPPtOt+u6FdU4PPPPLPPPPPPPPPPPPPPPPPPPPPPPM1uIvS4NTXbPPPPPPPPPPPPPPPPPPPPPPP",
        "PPPPPB3NHsw4LSY8vPPPPPPPPPPPPPPPPPPPPPPPPPPPPJFnFvw0/R+PPPPPPPPPPPPPPPPPPPPPPPPPOdNIcKPdCay/2wfPPPPPPPPPPPPPPPPPPPPPPPIm",
        "AOgzGrSY9vXW+UvPPPPPPPPPPPPPPPPPPPPPPP8ATzEQjr/x28IG1t4bDTzzzzzzzzzzzzzzzzzzzwlRwsD3EdCmRSaiCRwJbzzyjzzzzzzzzzzzzzzzzwyi",
        "nPXVL+SdTwV2vzwyapjzzzzzzzzzzzzzzzzzzz2zgnIThqKzzqmzzzzxx57zzzzzzzzzzzzzzzzzzzywbnV4Bdwzv/7zzzzzyxaDTzzzzzzzzzzzzzzzzzzy",
        "yLM0MLV8DTzzzzzzyxbzzzzzzzzzzzzzzzzzzzz6Ff4/d+1bTyjzzzzzyzzzzzzzzzzzzzzzzzzjyRVy/l7Sio0zT7KaYrKI4DzzzzzzzzzzzzzzxzgarFqX",
        "/jWEwmv27TZzxywhTzzzzzzzzzzzzzzzzwyBq6XkHDKnzzzzzzzzzzzzzzzzzzzzzzzzzzzzzyyAqxyxzzzzzzzzzzzzzzzz/8QAIREBAAICAgMBAAMAAAAA",
        "AAAAAQARECExUCBAQVFgYXH/2gAIAQMBAT8Q/kPPSnT/ACGETnphqbCOCavoggu2A0IlsR1Fs6IlBRFxNMdL6MrAMCUJD6yujNRlROZDepaMJXQhLNy1NW42",
        "gzbod2JHNR6DmHcXd+wb8L6EUkF2/MB0nJg3f96J7OUH7PwnEUajgP28E4j7125uql4VNy0rp78V9oTLQwkflErXmHs2MqXKwOJyD3jKm81gblUuX5r7NTLG",
        "DEdEoLIQNETBGBH26J9KXiJdFOIbmUyFLfJ9o/b3hqLyyEE0ypNaGEblsHXQ8pbSXDcMMqp0L6RwIIH9sW99AbgqmCCA7ju2BH3x5iYshzRVuEIte/Y1GC0r",
        "hCmBwWL91I2QbmVbIhozfbf/xAAeEQADAAIDAQEBAAAAAAAAAAAAAREQITFAUCBBMP/aAAgBAgEBPxD2kJwanjjXhCFlYY/ATKyRz8K2KHQsGrnhTEi6bYUS",
        "V+CfY2Ki5Ggu54JEqFMQFSHAVtSeAj8Lso0VNwkw14LEabFu8QffX1Zh99PBsphvLaH3kfpwNWXwTyKcRCy+8nBjd8MRzZBdCXw33ruixQSEy/L8BwHhFGhl",
        "Gu00I+SudkEGIbEh9mBb8MY9XDwsN9rkIeUwy3xb+H2KIahtlA2XIxuV4KiEBkkaxCuQv8KRWghY7cfwck6sFXARuDW6jdRjbEa1wfmF9qcj6ywMJXhRiwbk",
        "Gxvvx0XDGxSY38m+q3Bq7ljmgpYhvwJLLGzFrFhRMwhMTE62oQYY078CUzSl7VFBAX6oQuRaGG/Cb6n/xAAsEAEAAgEDAwMEAgMBAQEAAAABABEhMUFRYXGB",
        "EJGhULHB8NHhIDBg8UBw/9oACAEBAAE/EP8A9DXFupSeWdNHfb0Xosn683oIMRNBvww/4csuNX5OCyuhH7CsS1uGh93tPghAZFodIDpLbpbphNNhCw7Cn5nE",
        "DBP0cPYeY9dhfrQ3MP8AwtPwiGlt02G84lIsPDoOhrvcVrymuuohA2tWIOBgwGdfGDOibnRxCdsguC47d7bQ/wCC6hs2hsdXQ7y/nABbD0ehb3VYYWwL6ll1",
        "4jrTEuZTYTW4EfSSzvIUMrFdjyOiSnHetpar/ggbmn3XtDL1YdbO83W5EQ8zEYawQ1MqDppLy3W7cyuTSAjYZ/a6iFgt0g77x3i6vfoekH/ABJbX4i631crn",
        "+PEWx3lFDSGB4i9NhMU4Solg6sJK4fWKPW+u4g4MjeOS0p8iFw9GLatolxMe+2eavz/wC3dGH7vwMz2n8tj2W0/LE0N/xKRKxF0KmBqTbtooprvxLk0tXzsl",
        "/aAr1eCdFq/iXnhQDpcwXqjDdWtszoebeYfX80bMdD/qIgtO75fzFiwIA5XB50Tvk+ZWVOhLH5/0SmnAOu8cqGWxKLrMXFb5uU+6Qx0Dj7eZxDd+5AL+yCPy",
        "YP19+rCep51fDK/0MywdxfiCU5TkOh80w+uxv+QImhTC2WjufaM3KG20yjs8Nv4RLnLHCqMXKOgiu8QCk4A01BXtK5rCR+GWQ+v0cMfcIq0alRKnDHDv2aGg",
        "OaWRMrHeZ/xnMhsAbBcYGIhpksl3PKzM6TshLTau2ApSsXuvFzWCxRtu38fM+QQqnwqIR0bojMT1RTv9fPG+3QB+Fir85P1NIlt0MtbDlvC7iyM0z3jxc0eE",
        "f6l6KiupE2atG6CXcr06cWLFgNCtXMyacmoM3/MZk0LClBZ9yKBvP3GL/u9QWFdiztCE2MdjCJowKfBP2nH1+r0g5aH2mhIU1k7EoANCBLvXBz2lbPUhqwqW",
        "Na6IpfRDYMwJSD3qRYYzkblrFVRLl8ANTUcoUULaxcb7yiSb+IkGFrq9478WZtyUU5aT+YnhfiUvlouQb+86OFfX9I986h+YpOc9yLOuER5EO5kjkPNFdada",
        "jXHxoJcBLKqJ7CDdgmxgpElkukEdPwCgB6q4DjyKfMFA2Se1r7MP10mjrno7MsAS/AeT/gcqtfcA9j7y5b7PbWW6DE0NwrVCJBAFbvSIWW6TLTEjVru3VVbe",
        "sWLFUQHzmCz7SqeHoCxPckIT1TOXjcEo9hgRXV71+wKepNQr6sXSvwf8Do3p1lWg9M4esmTkcM4+NZcusWRN9wbn5lHqgqprINThutyYJT352xPS5PSppLwu",
        "Q6rJMH3RrzmthJFhqnLm3GJYPNvglgZD7oe4Q8trFbi3nFrnpMmQ80FhURgCkwzvBlgWmt1tjiH19NUSyQFvsEhR0zwMMwsAJEugtie1aYGLGQ+yxz5PePaN",
        "ATaoD5G8LIOlA+bQTMtAIgbZNNi4k1cVxlfTqxiHQ/MowYfV4q7FOZ+fBe7Bv0dZczvXFB7rvqQdZGznVfze8s+vVEhygmeQTzKsQYW6bTiQcdz7zKSo43+Z",
        "lHbPv/Es9/vMfQ89OFRZHAdIDcuMd694YXcWprPQ/KYLr+8wK6hwVQblg+JioawguO0nDl6P40jU5JS7H/jYN/XReKi7hT8MU5XewD9ogXN2WK7ZgkwpfA/M",
        "Wgso7H9y+wfO5fCbDXofu0V1YUaVp5G2NjoLpW+Viye0AndSNx5FFkXix/MtXv3l1K21dR0HfYdJt9cQzUJKKNXVWPuqjTRooikzevZh8KcBrSA3SgG6ys1I",
        "23bh+7TlRdb3cH3nsW4qIyUNaOTMkt7wUxWwFafoXTLrXO9B8Ermiz9P0wRC41qYkIBr7wBa/oVN26lL7B71T0YuN5/uqX7NIfW2XaY92IheW4/ZOxL4GDbX",
        "hHAHA/oqLrZF+9Zg56odh/LLHtUA+e8o5Bx7GqXVHtLFykXGEQKUwS7LnciNbMNh4YFBdNTWvGhW+N1n8Q+Ah9caiX2SpIoOusz5XxQfmG2lwi3pX2YR+2nx",
        "f5iyej3MGC5we0vOG/tf3gqvM3hqntgyse4vMF64PiNnKI6ZUaxu0j6apN2PYgd5fXKv9/L8TJ8hK6M+IGfglKvAPvBju34ZnZsdyf1PEnxmKw2D3RpTmTEP",
        "MjEYt+A/MurVpHDHtcyzU9K9EWMoRX9fVeSA/wBQ10sMBGxrKii1Y4Bp0gNZ+nm9+t/xLm6I2yKzTgZNXW1/BLTxT4m6tD77xVmmb8H8Tqs+zMe0WjGlJVfM",
        "FVdbiXYtPgfiK4zpO8NC9orN5lQh07sTrHKjOm6PjX7wK/1ClwygMWmeCJbqQ0VhXe/p7pNwaOy/uEN7f7wbFs3If5oBOG7S4VbIe6TEnMe5BmygNCHYyVpB",
        "Ij2cvPeKltKfiItHRa91/EPH4sTrMZy8xd6BqSici9OTWGY8X2Xh17Spbqwx4gC7abQ/yuOJZ87sQvktFBbaUuVAjd0I6j+IKKIFhulMu+xdGFtgE1gnSAZc",
        "5L7P1C8H4lR/dMxrQmX4D3hNGEmBSHeQo9ZaAz8BhUVfu1PyohGro652fNeJ3woLPhfZP1MsE0MdIptpg1NHZUHa7r8O+EW/9FyteEaBV1qYYrrdkl5jmUwY",
        "b7R3Zc5raNO57xFCWwWVWfz4hVztQqRXOrj6hqANdP5uZr1A9iE+3UW/M1Fod7R0VqL5TrOz0Efi4QstXsfjUq64NNQ3h2hL+PkjvrCHB1KedX7xmctg1lAb",
        "sWOr3jER0QIh5TxE/wBFS+gQN2ANg7WSPsh7wAbjHun8D4l98YTAwwtBgqjhvDY2aGJj96e0oBdIfTka+9hPsfEZrfoJgQbXUD8BM9Wqjggs7h7sNrvmTfeJ",
        "WOA9yaG/uMLxv3hfc/MkoK5InvTUMEJUl1LEjYt3yL3AHj/VUWnPlKKAB4th80SwnUNMC5aLlelfS1qbd32r3qD/ADFnuToy3bRvW7YWN4AeIuo/mEvPCLr/",
        "AC0D/wBawVdtj5CwZis26tmPiH6hPw/mGZtBX+ilWjVfmFs6D7xnDxB0+h1pKAUH1rj/ACiVNA9KK/H+ur5tJRpNsBnqrDP05jAqUsiu7yQ1OMC3sjfBjSZd",
        "Y0WYQQ4wiY6QKWCf3FztMmtZVNh8uYwrRRRqWMDZxcEzC1IotNAKhenfR7xLLNa7zWSI3JZDteZsAPncSNQW8iKD+8rBySzB+7lgu8FAND0KTvGsFJTWedLy",
        "PrTLcBtXLwaY90AUDGyWC+mZqyBJraGxQWusZtDvBQW6abNKcxSAEVcl6m/tGvKm6KlfUSDVxAg1YG6MGCKzaV2ZWNrQ+GMLMt95bp+JigjR7SwOkwJFbXYx",
        "apW1o07ytDdT0CdHbhdoziA4valaIyvrL9AaturEdTTSr6xN26Fb3NQdMwLx+oL8Fh6XUew1FC2H1W1em0uZKYKNqLej50i62OjFovziYcbgWCWNh2g7RsJv",
        "BeXCY4RigMBtxio8DEnvglTRbT5yDuA+0pDxrFCtVDlCAEstljhhJXHnQSCvaH1lIm07qC77ym5QCjDYl/ahUq7wIC3Rq4OeIuRQNi7+M3G/xGR3Vjp98TOh",
        "7VrgSc0hfFzHnI92B30lC+a9yJYaGfv8XDMikloSocxr2jkPXwjsvFxKZfM3+8SyYTmhH/qxQdF4g/WqlD9GfEPxmV4TrD1j30DdNOQbjIjlGxViwtjdA95O",
        "nutZNd5vvQ9y8sX4NXxFT8J8F95WzmgXbWFPqV9PNvjMyurGtQdqimr6C/KdvHYC67mn1vuwlA8w178TBfia90y9IoVLzW9/yTEwV52IvaRehaFutVcOkFxj",
        "mlb+G6aJuM6B0gYKBrv7zA4D0MYcr7LpBXalF8Q/O6rouhnB9Tv0ZUuWS41htBW+aZ4mmPwAjLCTm/5ar8zeJpzvRj7RCLGlrmf2byvDvE4Bs24HTmUELJ01",
        "hvqtwsbhAHEFL59BGXDxKoUIbxadENZfxRp+nV8fUlgrCrCVOQZrrHQI5P4FsSdnG+S/iAMTuPsCW3Tqz2g3F7l+nuAI2YlnwCfZisd6K4lJklUh0TQ3RFAv",
        "tCZymdEMmqUmEkMEONkpyFao7iunxL9pgs2zsvHaVqkVyjIB/gBGNjWfrSpjMq30MqIrbDPyqU7a14LmH09lQOsIsPI36G8V0au6flb/ALUSglQh6XGOYwY1",
        "tsAnB2ounwkxrM5Yd3yQbNnrEuHZD9NShGwPMylTgxKNfQTXExZtnCpoPp7zV2aC5eZaHwaHb+fQz/w+mX6JHSOEMHbKvisT3khcA7RWur1l7Rab9ITmoehE",
        "wp6RKmslRMq9p3i6YcDSEALCwqk0Cs1UBT9heYS/pxtNO9APwvpzJb0Wv+Jo5mD01zU76/4L4FKCMWrIvYi2vVhDOJbwRREcriIhHVAbqG5ZNtXym9e9Dr9b",
        "pQQmsvOaR5iOC9iyBbLtJXr/ACDCMYuudRkO57TEkilZwNnowfpmmSXtj5IL20HZ9CDqXHRvWy5hlxjB8qaeZqCcC/b/AATFnrQjFTdQ/lM1iKz9NCGmTCC2",
        "hSYLamAP5TSEbo1BDGtrLBKGqV+n0N2W0R9tZCxlWvHnAtf+EC70+zT9oq7a76WYgHFYjY3oammESNFPChbuV3U7TQvrMvD5O4QfpQuo7zVq9G/CdtXY5lAY",
        "9ZS0sdyOHvxb7jDyxeSDU78nWE0y7c8mISFet54lOAU/DLbi7XdfglAhT6C/ZRBcBiVF5hv13KGCyF3ocBf3op3mUcktFIvaA4GktugPm3Soylc0Gnb5PJ5g",
        "OXZN+5abdYrttnOadTqWdY+oMuzuma94qXAuAaDg+VLLsLzK4XJBs/zPoLLmI0XmH8aMCDcA0DW3RN9RZtmHoAl8c9IaDXOqIX4D8S2o5iu4NXUmEjITqcPU",
        "j6S9RjOJWpY2g0xFoIGw8jS8wceLY9E1znE6aH+IN2jRhJ6oEqdi51fZPpVQ21LQL86i7QvUPDHs+zKEiBlfWVudSzrL64tFPRBPeMMoFgfL/SxULLR57kh/",
        "ifQqhVmplA0TZOYNTVo1do9w9uIqJpHjlBAXs2sPdQDx1TDaWAVUuByEyTFHivA8r3GaX4MeNpehetY3ndEy/cih5dDrCDaorNpjcE0NEedwqIdZwV41Y6db",
        "UHYKCXUZKNqB4Jpjj09p9Ilz9tweiwBdPSl9vWvTUIiMyd9Rdo/VJaoOMR2Uesqdxe+Y2lvh2nmhMnhIVY9NZHS33A7x1+f0zmuuSFvozHw22ZlBxjHx/wCu",
        "8M4zCJp3HJ5i6zKm1KmcyXi9i90g45VSUQYZaIb8D/VB9+9y1K24Eb23L2WQNkrDJZg1nDswY9RHAAQM5HPkZPmae3tRaElV8xyAvnAQbpcVD20/MqtRw/Zc",
        "XKvu/aBMP2rDlqHszWj5kjegfTEoMGB9FTf3RMi8Tr3/AJ+qLkNG3yeSUOPJvB2PZ7xopG0TuJt5lhG7BzyI+InkuqToGDzp7wxQZW0vD5XeXL+ipDy1+JEy",
        "eIbQLRwxgy/A9yPrI6QW7HcTfrBWTMaRtLCdKEZkAVI0RMj1IOoqAG2DRcWnDZNQHbdAPukJfHo8lXBA3YPv0Ft2tYXfNBcNr3StWtLoR5fQPROEzcepqLsz",
        "WMhFi61o668jBFLUfFRAV6WIq4DrvTDTAWNj8R/oTEJgaYun5HRshe2mg7Hd9/ZvHdX7MyV3svazU6OIOM6KaOofptBxXZHnEPotRl+xw787EeQh9mHnuLgr",
        "XjzD0CKmDLvMYdYCakSsNzDJBlyBGjaCHxWhbfs94gUgHS6xXOp4KIYEAwB6rwQpcRgppD0sLAvr93R32iwaUYtRNmDUSaxe7N+QeS+wuEAwGIf6K9BmtdqL",
        "7Pdr1h3krV5bq+nuZguhqoe1NbYdB0M69Za/Gz++9X/ox2X9GqV0mY5NIb9r7pQyXFwnWtn2lrfcrBRmKXR5jrzBBgalZQ1ekC80G6QtSCBMnoJGcM1Q3RhU",
        "wZtmO2mXFG3oUaTVlVuqX2f8Sv8AYILaGBwjrE4kVyHqyrtZ0miUJu9oDqS3mUPeKcdZs7NnaYNmVbbt+Qsg/RxZML7AD62a+blouEKs4q/YrtPfc0WwudDS",
        "JLP65+DWVAjSKVyvdzMSBBmCBLJZKCZp5uYNBoV8J66HZZ08ipjMHhnY0ekigJPOBTvY5hk/3bD10q51F1IcZFDUHGh8HvLKqlv1C/KKaG3/ADDbTDZ0gbXM",
        "GfTrMGS8tt30DACB0RPo9SpRQSvYF+BJkjTTlNaMrd0ed4nD1ArocTW4D6sDEoY2ixFqiacw36lZ+OqfgFl6W6dcAbAwENIm8N6M1wg0sv2L8/76lRlceHDh",
        "G8dZ8axsphCr7D7VPhmV1gG79bDFjDm3Rh+ksR5YUNU4Dy0QCagzVMr7wb9A9BZi+nZHXu0HMWJbubQZ1D/xKI04MymR3MZGFjamt97PhD/4KOIxlhNbUR1l",
        "GWVrjrk6Ncs8Q0TFK2lkIGC9W3h+ksve02nLA9re0IQgxRiv0z8EOWKiG3LQvqJ7tcZFSlF0wHMsi+RDdC0LQqTrEFdAwLQAwEPrdxSRFIWaDdTbXcrcFo6h",
        "gvpCEGDF9Yyq8EqWeYgmivGwa6G8dgSD1kmQDrccu0FJ5FDEnTCGWx2ZkELFDxqwCs9O2fYveB/8l/R8pfoLSXbbXYW9ILpBCOdlnJlaWyhGHpcVb+jSwryi",
        "FAaq7EeVdoQ3vzZrgvaaAp+JURMBqxx1liJgZYAmJro73LWxdH9zMUTySziz95SF1Ww0vulM0esdoDOt6gN+q1FctTU1wDPprVpNdVNfjaTzSAaKeZbe0JQ3",
        "V8yoPoC1Lj0einaK/liPpU024JpdDssIfyv5nvShP+Z5mgQb9HT0O15gIy1z9jeW+5NSg7g9NoKR2+xANzGR+J0nZujFjjp/yKHLta+8wEVgC3SL0BL5ehpR",
        "kp7EEHqY6KMRfNoR946KP7uJc4TLM4Uam6jIrhwhSj41tkqbbTAuOdfTzAmVeQhrbruS7p0XrTxy4rj7JrpmTToUGp6y8BPRllhL4hltZ/8AvWo3aX3MDzWJ",
        "jo6xU1doQlY6UtO6BHvkI/wOiBp7XWfeKmBAdJigm2UO3Vi2c57PL1mWi+E+AJ5YQjcrYU2JRKUcTQ17IXR4oQZ9rgzrx3mlWnszoFanidNRmIGAMES1KMtc",
        "YapWGn5hArOgCiUF1dkDq4BmUTBtO0B1MOBAITXQuJn2UVSSLkwZhUoA6Q9BX/3pK1ME1qO61OSOgNFmw909sNItP7iDWnclZ5vm+L2CKHEshJ65mNuJShra",
        "VdfXjgjO1wmTF8l8EtGFa5Jt1TavPaK5rzCEu9E35TKkpmgs62MZLpJwN6DSVSOmLp+IV7+FkpQbughk8Sk12C22NKJpjcAaf5V/gwFbel/QalHBKG6lOCU4",
        "IbXSAvwTOZ8M0cnSUNCjM3+Jh8QKYGbVojxDEFmPWGnuB9peVwLYtyWyw9dV7o7TUuBYDg2OgAmE3QnZAKxMEHlq9wJTmeckAsLjJDnukU94aF7G0IWFICVU",
        "A2SvrG9BzAA1bdNtB2mmLnNo25nD2cdpwxYT9LaYh7i98iNo9jE9RL7EEU1HVKjw8DoVKI8LoUEMBhsBU/Ck/OJDAKMYuowttAr0PriQhBZHjWgsSnM9YfLb",
        "W0MNDsIVAGxFAlXlBdW5YJEpEuK7ShsQK/4NOZoYysqldoAK+j//2Q==",
    })
    -- GRIMERA_BG_DATA_END

    local GrimeraBgAsset = nil
    local GrimeraBgApplied = false
    local GrimeraFrameStyled = false
    local GrimeraBgWaitStart = os.clock()

    local function GrimeraLoadBackground()
        local ok, asset = pcall(function()
            if not (writefile and getcustomasset) then
                return nil
            end
            local decoded = GrimeraBase64Decode(GrimeraBgBase64)
            local needsWrite = true
            if isfile and isfile(BG_IMAGE_NAME) then
                local sizeOk, size = pcall(function()
                    return #readfile(BG_IMAGE_NAME)
                end)
                needsWrite = not (sizeOk and type(size) == "number" and size == #decoded)
            end
            if needsWrite then
                writefile(BG_IMAGE_NAME, decoded)
            end
            return getcustomasset(BG_IMAGE_NAME)
        end)
        if ok and type(asset) == "string" and asset ~= "" then
            return asset
        end
        return nil
    end

    task.spawn(function()
        local asset = GrimeraLoadBackground()
        if asset then
            GrimeraBgAsset = asset
        end
    end)

    GrimeraApplyIrisBackground = function(windowWidget)
        if GrimeraBgApplied and GrimeraFrameStyled then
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

        if not GrimeraFrameStyled then
            GrimeraFrameStyled = true
            pcall(function()
                if content then
                    local accent = Instance.new("Frame")
                    accent.Name = "GrimeraTitleAccent"
                    accent.Size = UDim2.new(1, 0, 0, 2)
                    accent.Position = UDim2.new(0, 0, 0, 0)
                    accent.BackgroundColor3 = RED_GLOW
                    accent.BorderSizePixel = 0
                    accent.ZIndex = 60
                    accent.Parent = content

                    local rule = Instance.new("Frame")
                    rule.Name = "GrimeraTitleRule"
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

        if GrimeraBgApplied then
            return
        end

        if not GrimeraBgAsset then
            -- no custom asset support / decode failed: restore a solid window background
            if os.clock() - GrimeraBgWaitStart > 8 then
                if container then
                    container.BackgroundTransparency = 0.06
                end
                GrimeraBgApplied = true
            end
            return
        end

        GrimeraBgApplied = true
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
            img.Name = "GrimeraBgImage"
            img.Size = UDim2.fromScale(1, 1)
            img.BackgroundTransparency = 1
            img.BorderSizePixel = 0
            img.Image = GrimeraBgAsset
            img.ImageTransparency = 0
            img.ScaleType = Enum.ScaleType.Stretch
            img.ZIndex = 0
            img.Active = false
            img.Parent = button

            local imgCorner = Instance.new("UICorner")
            imgCorner.CornerRadius = UDim.new(0, 0)
            imgCorner.Parent = img

            local tint = Instance.new("Frame")
            tint.Name = "GrimeraBgTint"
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

local BuildGrimeraUI
GrimeraTrack(Iris:Connect(function()
    if GrimeraDiag.buildBroken or not BuildGrimeraUI then
        return
    end
    local ok, err = pcall(BuildGrimeraUI)
    if not ok then
        GrimeraDiag.buildBroken = true
        GrimeraDiag.fatal("UI build error:\n" .. tostring(err))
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
        -- Prefer the grab variant so the parry plays the catch animation
        -- whenever the sword has one, and fall back to the normal swing.
        local ok, animations = pcall(function()
            return Achaotic_SwordAPI:GetAnimations(character, {"GrabParry", "Parry"}, animationType, swordType)
        end)
        if ok and type(animations) == "table" then
            for _, anim in pairs(animations) do
                if typeof(anim) == "Instance" then
                    if not animation then animation = anim end
                    if anim:GetAttribute("GrabParry") then animation = anim break end
                end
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

local lastGrabAnimAt = 0
local GRAB_ANIM_COOLDOWN = 0.3

local function PlayParry_Animation()
    if not config.animfix then return end
    if isInLobby() or not is_player_alive_and_in_alive() then return end
    local now = os.clock()
    if now - lastGrabAnimAt < GRAB_ANIM_COOLDOWN then return end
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
    lastGrabAnimAt = now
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
        GrimeraTrack(m1StopRemote.Event:Connect(function(value) ParryM1Stop = value end))
    end
end)

pcall(function()
    GrimeraTrack(ReplicatedStorage.Remotes.ParrySuccess.OnClientEvent:Connect(function()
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
    GrimeraTrack(LocalPlayer.CharacterAdded:Connect(HookParryCooldownTracker))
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
                        Entry.Wrap = GrimeraTrack(Remote.OnClientEvent:Connect(OurFunc))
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
        Skin_State.ConnEquipAttr = GrimeraTrack(char:GetAttributeChangedSignal("CurrentlyEquippedSword"):Connect(function()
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
        Skin_State.ConnCharAdded = GrimeraTrack(LocalPlayer.CharacterAdded:Connect(function()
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
            weld.Name = "Grimera_HatWeld"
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
        weld.Name = "Grimera_HatWeld"
        weld.Part0 = handle
        weld.Part1 = head
        weld.C0 = CFrame.new(0, -0.55, 0)
        weld.Parent = handle
    end
end

local function ClearSpoofedHats(character)
    if not character then return end
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Accoutrement") and child:GetAttribute("GrimeraSpoofedHat") then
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

    acc.Name = "Grimera_Hat_" .. tostring(assetId)
    acc:SetAttribute("GrimeraSpoofedHat", true)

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
            Notify("grimera", "Enter a valid Hat Accessory ID first.", 4)
        end
        return false
    end

    HatSpoofer.enabled = true
    HatSpoofer.accessoryId = id
    config.hat_spoofer = true
    config.hat_accessory_id = tostring(id)

    local okApplied = false
    if not HatSpoofer.connCharAdded then
        HatSpoofer.connCharAdded = GrimeraTrack(LocalPlayer.CharacterAdded:Connect(function(char)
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
                Notify("grimera", "equipped hat ID: " .. tostring(id), 3)
            else
                Notify("grimera", "could not load accessory ID " .. tostring(id) .. ".", 4)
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

    WinstreakSpoofer.connText = GrimeraTrack(valueLbl:GetPropertyChangedSignal("Text"):Connect(function()
        if not WinstreakSpoofer.enabled or WinstreakSpoofer.updating then return end
        WinstreakSpoofer.originalText = valueLbl.Text
        WinstreakSpoofer.updating = true
        local currentStreak = tostring(config.spoof_winstreak or "1")
        if currentStreak == "" then currentStreak = "1" end
        ApplyWinstreakFormat(icon, valueLbl, currentStreak)
        WinstreakSpoofer.updating = false
    end))

    WinstreakSpoofer.connEnabled = GrimeraTrack(display:GetPropertyChangedSignal("Enabled"):Connect(function()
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
        WinstreakSpoofer.connChar = GrimeraTrack(LocalPlayer.CharacterAdded:Connect(function()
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

local function IsKorbloxSpoofMesh(child)
    return child:GetAttribute("GrimeraKorbloxMesh") == true
        or string.find(child.MeshId or "", "101851696", 1, true) ~= nil
end

local function RememberLegMesh(entry, child)
    if not entry or not entry.rightLegChildren then return end
    if not child:IsA("SpecialMesh") then return end
    if IsKorbloxSpoofMesh(child) then return end
    for _, existing in ipairs(entry.rightLegChildren) do
        if existing.MeshId == child.MeshId then
            existing.Name = child.Name
            existing.TextureId = child.TextureId
            existing.Scale = child.Scale
            return
        end
    end
    table.insert(entry.rightLegChildren, {
        Name = child.Name,
        MeshId = child.MeshId,
        TextureId = child.TextureId,
        Scale = child.Scale,
    })
end

local function SaveOriginalMeshes(char)
    local rightLeg = char:FindFirstChild("RightLeg") or char:FindFirstChild("Right Leg")
    if not rightLeg then return end
    local store = GetPersistedCosmetics()
    local entry = store[char]
    if not entry then
        entry = {}
        store[char] = entry
    end
    PlayerCosmeticsCleanup[char] = entry
    if not entry.rightLegChildren then
        entry.rightLegChildren = {}
    end
    -- Capture every real leg mesh (package meshes can arrive late) but never
    -- our own Korblox spoof, so toggling off restores the actual leg.
    for _, child in ipairs(rightLeg:GetChildren()) do
        RememberLegMesh(entry, child)
    end
end

local function ApplyKorbloxMesh(char)
    local rightLeg = char:FindFirstChild("RightLeg") or char:FindFirstChild("Right Leg")
    if not rightLeg then return end
    for _, child in ipairs(rightLeg:GetChildren()) do
        if child:IsA("SpecialMesh") then child:Destroy() end
    end
    local mesh = Instance.new("SpecialMesh")
    mesh.Name = "Mesh"
    mesh:SetAttribute("GrimeraKorbloxMesh", true)
    mesh.MeshId = "rbxassetid://101851696"
    mesh.TextureId = "rbxassetid://115727863"
    mesh.Scale = Vector3.new(1, 1, 1)
    mesh.Parent = rightLeg
end

-- The avatar loader can replace the leg mesh a moment after CharacterAdded
-- (and an older generation's cleanup can land late). Re-apply whenever a
-- foreign SpecialMesh appears so the toggle never ends up checked but bare.
-- The guard is per-generation: re-injecting disconnects old connections, so a
-- persistent attribute would wrongly suppress the new watcher.
local KorbloxWatchedLegs = setmetatable({}, { __mode = "k" })
local function WatchKorbloxLeg(char)
    local rightLeg = char:FindFirstChild("RightLeg") or char:FindFirstChild("Right Leg")
    if not rightLeg then return end
    if KorbloxWatchedLegs[rightLeg] then return end
    KorbloxWatchedLegs[rightLeg] = true
    GrimeraTrack(rightLeg.ChildAdded:Connect(function(child)
        if not config.optim.korblox then return end
        if not child:IsA("SpecialMesh") then return end
        if IsKorbloxSpoofMesh(child) then return end
        -- A package mesh can arrive after the first save; keep it so toggling
        -- Korblox off restores the real leg instead of a bare block.
        local entry = PlayerCosmeticsCleanup[char] or GetPersistedCosmetics()[char]
        if not entry then
            entry = {}
            GetPersistedCosmetics()[char] = entry
            PlayerCosmeticsCleanup[char] = entry
        end
        if not entry.rightLegChildren then entry.rightLegChildren = {} end
        RememberLegMesh(entry, child)
        task.defer(function()
            if config.optim.korblox and LocalPlayer.Character == char and char.Parent then
                ApplyKorbloxMesh(char)
            end
        end)
    end))
    -- The loader can also clear the leg without adding a replacement. If our
    -- spoof mesh disappears, put it back (the deferred check sees the fresh
    -- spoof created by ApplyKorbloxMesh and does nothing, so this cannot loop).
    GrimeraTrack(rightLeg.ChildRemoved:Connect(function(child)
        if not config.optim.korblox then return end
        if not child:IsA("SpecialMesh") then return end
        if not IsKorbloxSpoofMesh(child) then return end
        task.defer(function()
            if not config.optim.korblox then return end
            if LocalPlayer.Character ~= char or not char.Parent then return end
            local leg = char:FindFirstChild("RightLeg") or char:FindFirstChild("Right Leg")
            if leg ~= rightLeg then return end
            for _, c in ipairs(rightLeg:GetChildren()) do
                if c:IsA("SpecialMesh") and IsKorbloxSpoofMesh(c) then return end
            end
            ApplyKorbloxMesh(char)
        end)
    end))
end

local function RestoreOriginalMeshes(char)
    local rightLeg = char:FindFirstChild("RightLeg") or char:FindFirstChild("Right Leg")
    if not rightLeg then return end
    local hasSpoof = false
    for _, child in ipairs(rightLeg:GetChildren()) do
        if child:IsA("SpecialMesh") and IsKorbloxSpoofMesh(child) then
            hasSpoof = true
            break
        end
    end
    -- Nothing of ours to undo: leave the game's own leg mesh untouched
    -- instead of destroying and recreating it on every refresh.
    if not hasSpoof then return end
    for _, child in ipairs(rightLeg:GetChildren()) do
        if child:IsA("SpecialMesh") then child:Destroy() end
    end
    local entry = PlayerCosmeticsCleanup[char] or GetPersistedCosmetics()[char]
    if entry and entry.rightLegChildren then
        for _, data in ipairs(entry.rightLegChildren) do
            -- Older builds could save the spoof itself as the "original"
            -- (those entries have no Name). Never re-add it.
            local staleSpoof = data.Name == nil and string.find(data.MeshId or "", "101851696", 1, true) ~= nil
            if not staleSpoof then
                local mesh = Instance.new("SpecialMesh")
                if data.Name and data.Name ~= "" then mesh.Name = data.Name end
                mesh.MeshId = data.MeshId
                mesh.TextureId = data.TextureId
                mesh.Scale = data.Scale or Vector3.new(1, 1, 1)
                mesh.Parent = rightLeg
            end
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
    WatchKorbloxLeg(char)
end

local function RefreshKorbloxHeadlessSoon(char)
    if not char then return end
    for _, delay in ipairs({ 0.4, 1.0, 2.0, 3.0 }) do
        task.delay(delay, function()
            -- A re-injection must not let an older generation's delayed
            -- refresh re-apply a stale Korblox/headless state.
            if _G._417_gen ~= _configGen then return end
            if LocalPlayer.Character ~= char then return end
            if not char.Parent then return end
            UpdateKorbloxHeadless(char)
        end)
    end
end

local function ResetKorbloxHeadless()
    local char = LocalPlayer.Character
    if not char then return end
    pcall(RestoreOriginalMeshes, char)
    pcall(RestoreHead, char)
end
RegisterCleanup(ResetKorbloxHeadless)

if LocalPlayer.Character then
    UpdateKorbloxHeadless(LocalPlayer.Character)
    RefreshKorbloxHeadlessSoon(LocalPlayer.Character)
end
GrimeraTrack(LocalPlayer.CharacterAdded:Connect(function(newChar)
    local store = GetPersistedCosmetics()
    for oldChar in pairs(PlayerCosmeticsCleanup) do
        if oldChar ~= newChar then
            PlayerCosmeticsCleanup[oldChar] = nil
            store[oldChar] = nil
        end
    end
    RefreshKorbloxHeadlessSoon(newChar)
    GrimeraTrack(newChar.Destroying:Connect(function()
        PlayerCosmeticsCleanup[newChar] = nil
        store[newChar] = nil
    end))
end))

-- Effects-only no-render: all parts, meshes, maps, decals, GUIs, sky and
-- lighting stay fully loaded. It only disables short-lived visual effects that
-- pile up during fast clashes (particles, beams, trails, lights, explosions).
do
    local noRenderCache = _G._417_noRenderCache
    if not noRenderCache then
        noRenderCache = setmetatable({}, { __mode = "k" })
        _G._417_noRenderCache = noRenderCache
    end
    local noRenderActive = false
    local noRenderConn = nil
    local noRenderLightingConn = nil
    local noRenderEffectClasses = {
        ParticleEmitter = true, Beam = true, Trail = true, Smoke = true, Fire = true, Sparkles = true,
        PointLight = true, SpotLight = true, SurfaceLight = true,
        Explosion = true,
    }

    local function noRenderSave(inst, prop, value)
        local props = noRenderCache[inst]
        if not props then
            props = {}
            noRenderCache[inst] = props
        end
        if props[prop] == nil then
            local ok, current = pcall(function() return inst[prop] end)
            if not ok then return end
            props[prop] = current
        end
        pcall(function() inst[prop] = value end)
    end

    local function noRenderSuppress(inst)
        if not noRenderActive or not inst or not inst.Parent then return end
        local class = inst.ClassName
        if class == "ParticleEmitter" or class == "Beam" or class == "Trail"
            or class == "Smoke" or class == "Fire" or class == "Sparkles" then
            noRenderSave(inst, "Enabled", false)
            if class == "ParticleEmitter" or class == "Beam" or class == "Trail" then
                noRenderSave(inst, "Transparency", NumberSequence.new(1))
            end
            if class == "ParticleEmitter" then pcall(function() inst:Clear() end) end
        elseif class == "PointLight" or class == "SpotLight" or class == "SurfaceLight" then
            noRenderSave(inst, "Enabled", false)
        elseif class == "Explosion" then
            noRenderSave(inst, "Visible", false)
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

    StartNoRender = function()
        if noRenderActive then return end
        noRenderActive = true
        for _, inst in ipairs(workspace:GetDescendants()) do
            if noRenderEffectClasses[inst.ClassName] then
                noRenderSuppress(inst)
            end
        end
        local lighting = game:GetService("Lighting")
        for _, inst in ipairs(lighting:GetDescendants()) do
            if noRenderEffectClasses[inst.ClassName] then
                noRenderSuppress(inst)
            end
        end
        noRenderConn = GrimeraTrack(workspace.DescendantAdded:Connect(function(inst)
            if not noRenderActive then return end
            if noRenderEffectClasses[inst.ClassName] then
                noRenderSuppress(inst)
            end
        end))
        noRenderLightingConn = GrimeraTrack(lighting.DescendantAdded:Connect(function(inst)
            if not noRenderActive then return end
            if noRenderEffectClasses[inst.ClassName] then
                noRenderSuppress(inst)
            end
        end))
    end

    StopNoRender = function()
        if not noRenderActive then return end
        noRenderActive = false
        if noRenderConn then noRenderConn:Disconnect() noRenderConn = nil end
        if noRenderLightingConn then noRenderLightingConn:Disconnect() noRenderLightingConn = nil end
        noRenderRestore()
    end

    local function setNoRender(value)
        if value then
            StartNoRender()
        else
            StopNoRender()
        end
    end
    _G._417_setNoRender = setNoRender

    RegisterCleanup(function()
        if noRenderActive then pcall(StopNoRender) end
        if _G._417_setNoRender == setNoRender then _G._417_setNoRender = nil end
    end)
end

-- The game attaches a large HardcodedJuggernautUI mecha badge above every
-- player. Remove it everywhere and keep it gone across spawns/respawns,
-- including when the game names the instance after parenting it.
do
    local JUGGERNAUT_UI_NAME = "HardcodedJuggernautUI"
    local function stripJuggernaut(root)
        if not root then return end
        local direct = root:FindFirstChild(JUGGERNAUT_UI_NAME)
        if direct then pcall(function() direct:Destroy() end) end
        for _, d in ipairs(root:GetDescendants()) do
            if d.Name == JUGGERNAUT_UI_NAME then
                pcall(function() d:Destroy() end)
            end
        end
    end
    local function watchFolder(folder)
        if not folder then return end
        for _, child in ipairs(folder:GetChildren()) do
            stripJuggernaut(child)
        end
        GrimeraTrack(folder.ChildAdded:Connect(function(child)
            stripJuggernaut(child)
        end))
    end
    for _, folderName in ipairs({ "Alive", "Dead" }) do
        watchFolder(workspace:FindFirstChild(folderName))
    end
    GrimeraTrack(workspace.ChildAdded:Connect(function(child)
        if child.Name == "Alive" or child.Name == "Dead" then
            watchFolder(child)
        end
    end))
    GrimeraTrack(workspace.DescendantAdded:Connect(function(inst)
        if inst.Name == JUGGERNAUT_UI_NAME then
            pcall(function() inst:Destroy() end)
        end
    end))
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character then stripJuggernaut(player.Character) end
        GrimeraTrack(player.CharacterAdded:Connect(function(char)
            stripJuggernaut(char)
        end))
    end
    GrimeraTrack(Players.PlayerAdded:Connect(function(player)
        if player.Character then stripJuggernaut(player.Character) end
        GrimeraTrack(player.CharacterAdded:Connect(function(char)
            stripJuggernaut(char)
        end))
    end))
    task.spawn(function()
        local gen = _G._417_gen
        while _G._417_gen == gen do
            for _, player in ipairs(Players:GetPlayers()) do
                if player.Character then stripJuggernaut(player.Character) end
            end
            for _, folderName in ipairs({ "Alive", "Dead" }) do
                local folder = workspace:FindFirstChild(folderName)
                if folder then
                    for _, child in ipairs(folder:GetChildren()) do
                        stripJuggernaut(child)
                    end
                end
            end
            task.wait(2)
        end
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

-- Reacts to both slow frames and sudden ping jumps. It only scales the spam
-- rate down smoothly; it never destroys runtime effects (the old version did,
-- which could cause extra hitches), and it recovers without a hard snap back.
local lagGuard = { cooldown = 0, strength = 0, frameAvg = 1 / 60, pingBase = 0 }
AntiLagTick = function(dt)
    if not config.optim.antiLag then
        lagGuard.cooldown = 0
        lagGuard.strength = 0
        lagGuard.frameAvg = 1 / 60
        lagGuard.pingBase = 0
        return 1.0
    end
    local frameDt = math.clamp(dt, 0, 0.25)
    local frameWeight = frameDt > lagGuard.frameAvg and 0.35 or 0.06
    lagGuard.frameAvg = lagGuard.frameAvg + (frameDt - lagGuard.frameAvg) * frameWeight

    local ping = tonumber(Snapshot and Snapshot.ping) or 0
    local pingSpike = false
    if ping > 0 then
        if lagGuard.pingBase <= 0 then
            lagGuard.pingBase = ping
        elseif ping > lagGuard.pingBase + 90 then
            pingSpike = true
            -- Let the baseline creep up slowly so a long spike still ends.
            lagGuard.pingBase = lagGuard.pingBase + (ping - lagGuard.pingBase) * 0.02
        else
            lagGuard.pingBase = lagGuard.pingBase + (ping - lagGuard.pingBase) * 0.12
        end
    end

    if frameDt > 0.05 or lagGuard.frameAvg > 0.042 or pingSpike then
        lagGuard.cooldown = 0.4
        lagGuard.strength = math.min(1, lagGuard.strength + 0.65)
    elseif lagGuard.cooldown > 0 then
        lagGuard.cooldown -= math.max(dt, 0)
        lagGuard.strength = math.max(lagGuard.strength, 0.45)
    else
        lagGuard.strength = math.max(0, lagGuard.strength - math.max(dt, 0) * 1.8)
    end

    return 1 - 0.45 * lagGuard.strength
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Grimera_spam_btn"
ScreenGui:SetAttribute("GrimeraGen", _configGen)
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global

local coreGui = game:FindFirstChild("CoreGui")
if coreGui then pcall(function() ScreenGui.Parent = coreGui end) end
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local _isTouchMobile = GrimeraIsTouch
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
    dragLoopConn = GrimeraTrack(RunService.RenderStepped:Connect(dragStep))
end

MakeDraggable = function(frame, onDrag, dragSource, onTap)
    local source = dragSource or frame
    local state = { dragging = false, moved = false, target = nil, dragInput = nil, dragStart = nil, startPos = nil, onDrag = onDrag, onTap = onTap }
    draggableState[frame] = state
    GrimeraTrack(source.InputBegan:Connect(function(input)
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

GrimeraTrack(UserInputService.InputChanged:Connect(function(input)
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

GrimeraTrack(UserInputService.InputEnded:Connect(function(input)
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
SpeedGui.Name = "Grimera_ball_speed"
SpeedGui:SetAttribute("GrimeraGen", _configGen)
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
PeptideGui.Name = "Grimera_peptide_hud"
PeptideGui:SetAttribute("GrimeraGen", _configGen)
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
            GrimeraTrack(child.OnClientEvent:Connect(function(ball, pos)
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
        GrimeraTrack(signal:Connect(parryFunction))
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
GrimeraTrack(RunService.PreSimulation:Connect(function() RefreshSnapshot(os.clock()) end))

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
    if config.animfix then
        local now = os.clock()
        if now - lastAnimTime >= ANIM_INTERVAL then
            lastAnimTime = now
            SpamParry_Animation()
        end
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
local spamCPS, resetPI, parryActive, parried_balls, SetAutoParry, ToggleAutoParryFromKeybind, GrimeraFireAbility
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

GrimeraTrack(RunService.Heartbeat:Connect(function(dt)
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

local function IsForcefieldShielded(character)
    local root = character and character.PrimaryPart
    if not root then return false end
    return root:FindFirstChild("Shield") ~= nil or root:FindFirstChild("MaxShield") ~= nil
end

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
    sof = "Slashes Of Fury",
    sing = "Singularity",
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

local function GrimeraNormalizeAbility(s2)
    return tostring(s2 or ""):lower():gsub("[^%a]", "")
end

local FallbackAbilitySet = {}
for short, full in pairs(FallbackAbilityNames) do
    FallbackAbilitySet[short] = true
    FallbackAbilitySet[GrimeraNormalizeAbility(full)] = true
end

local function GrimeraEquippedAbilityName()
    local ability = LocalPlayer:GetAttribute("CurrentlyEquippedAbility")
    if not ability or ability == "" then
        ability = LocalPlayer:GetAttribute("EquippedAbility")
    end
    return ability
end

local function MyEquippedAbilityQualifies()
    local ability = GrimeraEquippedAbilityName()
    if not ability or ability == "" then return false end
    return FallbackAbilitySet[GrimeraNormalizeAbility(ability)] == true
end

local ABILITY_READY_MARGIN = 0.35
local lastAbilityFire = 0
local abilityFireSanitized = nil
GrimeraFireAbility = function()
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
    if not GrimeraFireAbility() then return false end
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
    -- Forcefield makes parrying pointless: pause AP fully, then resume the instant the shield drops.
    if IsForcefieldShielded(char) then
        parryActive = false
        if cd then cd.failedAt = 0 end
        return
    end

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
                GrimeraTrack(ball:GetAttributeChangedSignal("target"):Connect(function()
                    parried_balls[ball] = nil
                    parryAttemptAt[ball] = nil
                    ballAccRoll[ball] = nil
                    parryActive = false
                end))
                GrimeraTrack(ball.Destroying:Connect(function()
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
            Connections.auto_parry = GrimeraTrack(RunService.PreSimulation:Connect(onAutoParryHeartbeat))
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
    local attrName = attributeName or "GrimeraApplied"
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
    AvatarSpooferState.connAdded = GrimeraTrack(LocalPlayer.CharacterAdded:Connect(function(c)
        task.wait(0.5)
        if AvatarSpooferState.userId then ApplyAvatar(c, AvatarSpooferState.userId) end
    end))
    if AvatarSpooferState.connKillFeed then AvatarSpooferState.connKillFeed:Disconnect() end
    pcall(function()
        AvatarSpooferState.connKillFeed = GrimeraTrack(LocalPlayer.PlayerGui.KillFeed.Frame.ChildAdded:Connect(function(child)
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
            char:SetAttribute("GrimeraApplied", nil)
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
        _G._417_applyAvatarCore(char, userId, "GrimeraOtherApplied", true)
    end)
end

local function watchPlayer(player)
    if not player or player == LocalPlayer then return end
    if not OthersAvatar.playerConns[player] then
        OthersAvatar.playerConns[player] = GrimeraTrack(player.CharacterAdded:Connect(function(char)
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
            if char:GetAttribute("GrimeraOtherApplied") then
                char:SetAttribute("GrimeraOtherApplied", nil)
                task.spawn(function()
                    task.wait(0.05)
                    if char.Parent and OthersAvatar.token == token and not OthersAvatar.enabled
                        and (_G._417_othersAvatarEpoch or 0) == epoch then
                        pcall(function()
                            _G._417_applyAvatarCore(char, player.UserId, "GrimeraOtherApplied", true)
                        end)
                        char:SetAttribute("GrimeraOtherApplied", nil)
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
        OthersAvatar.connKillFeed = GrimeraTrack(frame.ChildAdded:Connect(applyKillFeed))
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
    OthersAvatar.connAdded = GrimeraTrack(Players.PlayerAdded:Connect(watchPlayer))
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
            if name == "Iris_Window" or name == "Grimera_Notifications" or name == "Grimera_Error"
                or name == "Grimera_KeySystem" or name == "Grimera_spam_btn"
                or name == "Grimera_ball_speed" or name == "Grimera_peptide_hud" or name == "Grimera_mobile_toggle" then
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
            UserSpoof.otherHumConns[hum] = GrimeraTrack(hum:GetPropertyChangedSignal("DisplayName"):Connect(function()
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
        conns[#conns + 1] = GrimeraTrack(char.DescendantAdded:Connect(function(obj)
            if obj:IsA("Humanoid") then
                applyOtherHumanoid(obj)
            else
                watchLabel(obj, true)
            end
        end))
        conns[#conns + 1] = GrimeraTrack(char.Destroying:Connect(function()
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
            UserSpoof.playerConns[player] = GrimeraTrack(player.CharacterAdded:Connect(function(char)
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
        UserSpoof.characterAddedConn = GrimeraTrack(LocalPlayer.CharacterAdded:Connect(function(char)
            task.wait(0.1)
            if UserSpoof.enabled then applyCharacter(char) end
        end))
        UserSpoof.playerAddedConn = GrimeraTrack(Players.PlayerAdded:Connect(function(player)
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
    bb.Name = "Grimera_AbilityESP"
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
    AbilityESP.updateConn = GrimeraTrack(RunService.Heartbeat:Connect(function()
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

GrimeraTrack(Players.PlayerRemoving:Connect(function(player)
    if AbilityESP.billboards[player] then
        if AbilityESP.billboards[player].gui then AbilityESP.billboards[player].gui:Destroy() end
        AbilityESP.billboards[player] = nil
    end
end))
end

local GrimeraCurveOptions = { "camera", "dot", "backwards", "up", "down" }
local GrimeraAimTargetOptions = { "mouse", "camera" }
local GrimeraClashCurveOptions = { "neutral", "dot" }
local GrimeraKeybindCapture = nil
local GrimeraKeybindActiveState = nil

local function GrimeraBeginKeybindCapture(state, callback)
    if GrimeraKeybindActiveState and GrimeraKeybindActiveState ~= state then
        GrimeraKeybindActiveState:set(false)
    end
    GrimeraKeybindActiveState = state
    state:set(true)
    GrimeraKeybindCapture = function(keyName)
        state:set(false)
        GrimeraKeybindActiveState = nil
        if keyName ~= "Escape" then
            callback(keyName)
        end
    end
end

_G._417_input_conn = GrimeraTrack(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if GrimeraKeybindCapture then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local callback = GrimeraKeybindCapture
            GrimeraKeybindCapture = nil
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

local function GrimeraToggle(label, tbl, key, onChange, writeTable, saveNow)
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

local function GrimeraInput(label, hint, tbl, key, onChange, writeTable, saveNow)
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

local function GrimeraSpoofToggle(label, tbl, key, onChange, writeTable)
    return GrimeraToggle(label, tbl, key, onChange, writeTable, true)
end

local function GrimeraSpoofInput(label, hint, tbl, key, onChange, writeTable)
    return GrimeraInput(label, hint, tbl, key, onChange, writeTable, true)
end

local function GrimeraKeybind(label, currentKey, onChanged)
    if GrimeraIsTouch then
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
        GrimeraBeginKeybindCapture(listening, function(newKey)
            onChanged(newKey)
        end)
    end
end

function BuildGrimeraUI()
    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local margin = GrimeraIsTouch and 8 or 16
    local topInset = 0
    if GrimeraIsTouch then
        pcall(function()
            topInset = game:GetService("GuiService"):GetGuiInset().Y
        end)
    end
    local maxWidth = math.max(240, viewport.X - margin * 2)
    local maxHeight = math.max(200, viewport.Y - margin * 2)
    local targetWidth = math.min(430, maxWidth)
    local targetHeight = math.clamp(viewport.Y * (GrimeraIsTouch and 0.72 or 0.55), 320, 520)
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
    if not windowSize.__grimeraBound then
        windowSize.__grimeraBound = true
        windowSize:onChange(function(value)
            local encoded = CfgPos.encVec2(value)
            if encoded then
                config.window_size = encoded
                SaveConfig(false)
            end
        end)
    end
    if not windowPos.__grimeraBound then
        windowPos.__grimeraBound = true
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

    local window = Iris.Window({ "grimera" }, { size = windowSize, position = windowPos })
    if window and window.Instance then
        local windowInstance = window.Instance
        _G._417_window = windowInstance
        _G._417_windowWidget = window
        if _G._417_windowSetupInstance ~= windowInstance then
            _G._417_windowSetupInstance = windowInstance
            pcall(GrimeraSweepStaleUi, _configGen)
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
            if GrimeraIsTouch then
                local container = windowInstance:FindFirstChild("WindowContainer", true)
                if container and container:IsA("ScrollingFrame") then
                    container.ScrollingDirection = Enum.ScrollingDirection.Y
                end
            end
        end
    end
    GrimeraApplyIrisBackground(window)

    local function GrimeraSliderBox(label, state, minValue, maxValue, format)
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

    Iris.Tab({ "ap" })
        Iris.SeparatorText({ "auto parry" })
        local apToggleState = GrimeraToggle("ap", config, "auto_parry", function(value)
            SetAutoParry(value, true)
        end, false)
        _G._417_apToggleState = apToggleState
        GrimeraToggle("mobile button", config, "show_ap", function(value)
            if _G._417_setAPVisible then _G._417_setAPVisible(value) end
        end)
        GrimeraKeybind("ap keybind", config.auto_parry_keybind, function(newKey)
            config.auto_parry_keybind = newKey
            SaveConfig(false)
        end)

        Iris.SeparatorText({ "cooldown protection" })
        GrimeraToggle("cd prot", config, "cooldown_protection", function(value)
            config.cooldown_protection = value
            SetAutoParry(config.auto_parry, true)
        end)

        Iris.SeparatorText({ "aim" })
        local accuracyState = Iris.TableState(config, "accuracy", function(value)
            config.accuracy = math.clamp(math.floor(tonumber(value) or 75), 1, 100)
            SaveConfig(false)
            return true
        end)
        GrimeraSliderBox("accuracy", accuracyState, 1, 100, "%d%%")

        GrimeraToggle("random accuracy", config, "random_accuracy_35_75", function()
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
        GrimeraSliderBox("random min", randomMinState, 1, 100, "%d%%")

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
        GrimeraSliderBox("random max", randomMaxState, 1, 100, "%d%%")

        local curveState = Iris.State(config.curve_method or "camera")
        if not curveState.__grimeraBound then
            curveState.__grimeraBound = true
            curveState:onChange(function(value)
                local name = tostring(value)
                if name ~= "" then
                    config.curve_method = name
                    SaveConfig(false)
                end
            end)
        end
        Iris.Combo({ "curve" }, { index = curveState })
            for _, name in ipairs(GrimeraCurveOptions) do
                Iris.Selectable({ name, name }, { index = curveState })
            end
        Iris.End()

        local aimTargetState = Iris.State(config.aim_targeting or "mouse")
        if not aimTargetState.__grimeraBound then
            aimTargetState.__grimeraBound = true
            aimTargetState:onChange(function(value)
                local name = tostring(value)
                if name ~= "" then
                    config.aim_targeting = name
                    SaveConfig(false)
                end
            end)
        end
        Iris.Combo({ "target" }, { index = aimTargetState })
            for _, name in ipairs(GrimeraAimTargetOptions) do
                Iris.Selectable({ name, name }, { index = aimTargetState })
            end
        Iris.End()

        GrimeraToggle("anim fix", config, "animfix", function(value)
            if not value then
                ParryProcessing = false
                ParryCooldownActive = false
                ParryLocked = false
            end
        end)
    Iris.End()

    Iris.Tab({ "apm" })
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
        GrimeraSliderBox("cps", cpsState, 120, 2000, "%d CPS")
        local spamVerState = Iris.State(config.spam_ver or "true spam")
        if not spamVerState.__grimeraBound then
            spamVerState.__grimeraBound = true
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
        GrimeraToggle("sword legitimacy", config, "animfix", function(value)
            if not value then
                ParryProcessing = false
                ParryCooldownActive = false
                ParryLocked = false
            end
        end)
        local clashCurveState = Iris.State(config.clash_dot and "dot" or "neutral")
        if not clashCurveState.__grimeraBound then
            clashCurveState.__grimeraBound = true
            clashCurveState:onChange(function(value)
                config.clash_dot = tostring(value) == "dot"
                SaveConfig(false)
            end)
        end
        Iris.Combo({ "curve" }, { index = clashCurveState })
            for _, name in ipairs(GrimeraClashCurveOptions) do
                Iris.Selectable({ name, name }, { index = clashCurveState })
            end
        Iris.End()
        GrimeraToggle("mobile button", config, "show_spam", function(value)
            MainFrame.Visible = value
        end)
        GrimeraKeybind("spam keybind", config.spam_keybind, function(newKey)
            config.spam_keybind = newKey
            SaveConfig(false)
        end)
    Iris.End()

    Iris.Tab({ "spoof" })
        Iris.SeparatorText({ "username" })
        local usernameToggleState
        usernameToggleState = GrimeraSpoofToggle("your username", config, "username_spoofer", function(value)
            if value then
                local name = SanitizeUsername(config.username_spoof)
                if name == "" then
                    Notify("grimera", "enter a username first.", 4)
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
        GrimeraSpoofInput("", "username", config, "username_spoof", function(value)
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
        othersUsernameToggleState = GrimeraSpoofToggle("others username", config, "others_username_spoofer", function(value)
            if value then
                local name = SanitizeUsername(config.others_username_spoof)
                if name == "" then
                    Notify("grimera", "enter an others username first.", 4)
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
        GrimeraSpoofInput("", "username", config, "others_username_spoof", function(value)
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
        GrimeraSpoofToggle("equip hat", config, "hat_spoofer", function(value)
            if value then
                EnableHatSpoofer(config.hat_accessory_id, true)
            else
                DisableHatSpoofer()
            end
        end)
        local hatIdToken = 0
        GrimeraSpoofInput("", "ID", config, "hat_accessory_id", function(value)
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
                Notify("grimera", "enter a hat ID first.", 3)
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
            Notify("grimera", "removed hats.", 3)
        end

        local function ParseAvatarInput(value)
            local str = tostring(value or ""):match("^%s*(.-)%s*$")
            local digits = str:match("^%d+$") or str:match("users/(%d+)") or str:match("[?&]id=(%d+)")
            return digits and tonumber(digits) or nil
        end
        Iris.SeparatorText({ "avatar" })
        GrimeraSpoofToggle("your avatar", config, "avatar_spoofer", function(value)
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
                                Notify("grimera", "could not resolve avatar id/name", 4)
                            end
                        end)
                    else
                        EnableAvatarSpoofer(id)
                    end
                else
                    Notify("grimera", "enter avatar id/name first", 5)
                end
            else
                DisableAvatarSpoofer()
            end
        end)
        local avatarInputToken = 0
        GrimeraSpoofInput("", "ID / username", config, "avatar_id", function(value)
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

        GrimeraSpoofToggle("others avatar", config, "others_avatar_spoofer", function(value)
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
                                Notify("grimera", "could not resolve others avatar id/name", 4)
                            end
                        end)
                    else
                        EnableOthersAvatarSpoofer(id)
                    end
                else
                    Notify("grimera", "enter others avatar id/name first", 5)
                end
            else
                DisableOthersAvatarSpoofer()
            end
        end)
        local othersAvatarInputToken = 0
        GrimeraSpoofInput("", "ID / username", config, "others_avatar_id", function(value)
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
        if not deviceProfileState.__grimeraBound then
            deviceProfileState.__grimeraBound = true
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
                    Notify("grimera", "device spoof off. rejoin to restore your real device.", 5)
                else
                    Notify("grimera", "others will see " .. config.device_spoof .. ". rejoining now.", 4)
                    task.delay(1.5, RejoinDeviceSpoofer)
                end
            else
                Notify("grimera", "executor can't queue scripts, so the profile device won't change.", 5)
            end
        end

        local deviceScreenState = Iris.State(config.device_screen or "Off")
        if not deviceScreenState.__grimeraBound then
            deviceScreenState.__grimeraBound = true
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
                Notify("grimera", "screen back to normal. rejoin to fully clear the mobile layout.", 5)
            else
                Notify("grimera", "your screen now acts like " .. config.device_screen .. ".", 4)
            end
        end
        local shownDevice = config.device_spoof ~= "Off" and config.device_spoof or "real"
        local shownScreen = config.device_screen ~= "Off" and config.device_screen or "normal"
        Iris.Text({ ("real: %s  |  profile: %s  |  screen: %s"):format(GetRealDevice(), shownDevice, shownScreen), true })
        Iris.Text({ "profile needs a rejoin - screen is instant", true })

        Iris.SeparatorText({ "winstreak" })
        GrimeraSpoofToggle("winstreak spoofer", config, "winstreak_spoofer", function(value)
            if value then
                EnableWinstreakSpoofer()
            else
                DisableWinstreakSpoofer()
            end
        end)
        GrimeraSpoofInput("", "1007", config, "spoof_winstreak", function(value)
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
                Notify("grimera", "winstreak display refreshed.", 3)
            else
                Notify("grimera", "enable winstreak spoofer first.", 3)
            end
        end

        Iris.SeparatorText({ "sword" })
        GrimeraSpoofToggle("sword changer", config, "sword_changer", function(value)
            if value then
                if config.sword_name ~= "" then
                    EnableSwordChanger(config.sword_name)
                else
                    Notify("grimera", "enter a sword name first", 4)
                end
            else
                DisableSwordChanger()
            end
        end)
        local swordNameToken = 0
        GrimeraSpoofInput("", "Witch's Curse", config, "sword_name", function(value)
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
            Notify("grimera", "sword position and animation restored.", 4)
        end

        Iris.SeparatorText({ "explosion" })
        local explosionToggle
        explosionToggle = GrimeraSpoofToggle("explosion changer", config, "explosion_changer", function(value)
            if value then
                if config.explosion_name == "" then
                    Notify("grimera", "enter an explosion name first", 4)
                    explosionToggle:set(false)
                elseif not EnableExplosionChanger(config.explosion_name) then
                    Notify("grimera", "no explosion found with that name", 4)
                    explosionToggle:set(false)
                end
            else
                DisableExplosionChanger()
            end
        end)
        local explosionNameToken = 0
        GrimeraSpoofInput("", "Red Moon Katana Explosion", config, "explosion_name", function(value)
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
            Notify("grimera", "explosion restored.", 4)
        end

        Iris.SeparatorText({ "cosmetics" })
        GrimeraSpoofToggle("headless", config.optim, "headless", function(_)
            if LocalPlayer.Character then
                UpdateKorbloxHeadless(LocalPlayer.Character)
            end
        end)
        GrimeraSpoofToggle("korblox", config.optim, "korblox", function(_)
            if LocalPlayer.Character then
                UpdateKorbloxHeadless(LocalPlayer.Character)
            end
        end)
    Iris.End()

    Iris.Tab({ "opti" })
        Iris.SeparatorText({ "performance" })
        GrimeraToggle("spike guard", config.optim, "antiLag")
        GrimeraToggle("fps boost", config.optim, "fpsBoost", function(value)
            ApplyFPSBoost(value)
        end)
        GrimeraToggle("no render", config.optim, "noRender", function(value)
            if value then
                StartNoRender()
            else
                StopNoRender()
            end
        end)
    Iris.End()

    Iris.Tab({ "vis" })
        Iris.SeparatorText({ "overlays" })
        GrimeraToggle("ball speed", config, "show_ball_speed", function(value)
            SpeedFrame.Visible = value
            if not value then
                for _, row in pairs(BallSpeedRows) do
                    row.frame:Destroy()
                end
                table.clear(BallSpeedRows)
                table.clear(BallSpeedPeaks)
            end
        end)
        GrimeraToggle("ability esp", config, "ability_esp", function(value)
            if value then
                AbilityESP_Enable()
            else
                AbilityESP_Disable()
            end
        end)
    Iris.End()

    Iris.Tab({ "blatant" })
        Iris.SeparatorText({ "abilities" })
        GrimeraToggle("no thunder dash cd", config, "thunder_nocd", function(value)
            _G._417_setThunderNoCD(value)
        end)
        GrimeraToggle("no dash cd", config, "dash_nocd", function(value)
            _G._417_setDashNoCD(value)
        end)
        GrimeraToggle("no super jump cd", config, "super_jump_nocd", function(value)
            _G._417_setSuperJumpNoCD(value)
        end)
        Iris.SeparatorText({ "desync" })
        GrimeraToggle("immortality (indev)", config, "immortality", function(value)
            if value then
                _G._417_startImmortality()
            else
                _G._417_stopImmortality()
            end
        end)
        local immortalModeLabel = (config.immortal_mode == "true") and "true orbit" or (config.immortal_mode or "circle")
        local immortalModeState = Iris.State(immortalModeLabel)
        if not immortalModeState.__grimeraBound then
            immortalModeState.__grimeraBound = true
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
        GrimeraToggle("peptide lag", config, "peptide_spam", function(value)
            if not value then
                local wasRunning = PeptideRunning
                PeptideRunning = false
                if wasRunning then
                    RestoreDefaultAnimations(1)
                end
            end
            UpdatePeptideHUD(value)
        end)
        GrimeraToggle("mobile button", config, "show_lagger", function(value)
            UpdatePeptideHUD(nil, value)
        end)
        GrimeraKeybind("lag keybind", config.peptide_keybind, function(newKey)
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
    if config.dash_nocd then _G._417_setDashNoCD(true) end
    if config.super_jump_nocd then _G._417_setSuperJumpNoCD(true) end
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
    GrimeraTrack(ReplicatedStorage.Remotes.ParrySuccessAll.OnClientEvent:Connect(function(_, parrier)
        if isInLobby() then return end
        if not is_player_alive_and_in_alive() then return end
        if IsForcefieldShielded(LocalPlayer.Character) then return end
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

    GrimeraTrack(ReplicatedStorage.Remotes.ParrySuccessAll.OnClientEvent:Connect(function(_, parrier)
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

GrimeraTrack(BallsFolder.ChildRemoved:Connect(function()
    CurrentTarget = nil
    parried_balls = setmetatable({}, { __mode = "k" })
    parryActive = false
    Ball_Zoomies_Cache = setmetatable({}, { __mode = "k" })
end))

task.defer(function()
    if cachedTrainingBalls then
        GrimeraTrack(cachedTrainingBalls.ChildRemoved:Connect(function() CurrentTarget = nil end))
    end
end)

spamActive = config.manual_spam or false
resetPI()
SetButtonActive(spamActive, StatusBtn, StatusLabel)
StatusLabel.Text = spamActive and "SPAMMING" or "SPAM"
MakeDraggable(MainFrame, CfgPos.saver("hud_spam_pos"), StatusBtn, ToggleSpam)

task.spawn(function()
    task.wait(1.2)
    Notify("grimera", "grimera active.", 8)
end)

local function GrimeraApplyViewportLayout()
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
    if GrimeraIsTouch then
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
_G._417_applyViewport = GrimeraApplyViewportLayout

do
    local function bindViewport()
        local cam = workspace.CurrentCamera
        if not cam then return end
        GrimeraTrack(cam:GetPropertyChangedSignal("ViewportSize"):Connect(GrimeraApplyViewportLayout))
    end
    bindViewport()
    GrimeraTrack(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindViewport))
    task.delay(1.5, GrimeraApplyViewportLayout)
end

if GrimeraIsTouch then
    do
        local host = game:FindFirstChild("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")
        local gui = Instance.new("ScreenGui")
        gui.Name = "Grimera_mobile_toggle"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 1001
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
        gui.Parent = host

        local btn = Instance.new("TextButton")
        btn.Name = "GrimeraMenuButton"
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
