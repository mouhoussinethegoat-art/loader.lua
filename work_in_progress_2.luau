-- TEXTURES BASSE QUALITE / ARMES FLOUES, SANS SUPPRIMER LES BRAINROTS
-- Ces FFlags sont appliques avant le chargement lorsqu'ils sont acceptes.
do
    local setter = nil
    local candidates = {
        "setfflag", "setfastflag", "set_fflag", "setFFlag", "fflag", "mfflags"
    }
    for _, name in ipairs(candidates) do
        local fn = nil
        pcall(function()
            fn = rawget(getfenv(), name) or (getgenv and getgenv()[name])
        end)
        if type(fn) == "function" then
            setter = fn
            break
        end
    end
    if type(setter) == "function" then
        local lowTextureFlags = {
            DFIntTaskSchedulerTargetFps = "9999",
            FFlagTaskSchedulerLimitTargetFpsToDevice = "False",
            FFlagEnableTextureStreaming = "True",
            FFlagEnableTextureStreamingForCSG = "True",
            DFFlagTextureStreamingPrefetchEnabled = "True",
            DFIntTextureStreamingPrefetchMaxRadius = "0",
            FFlagAdjustableTextureStreamingTargetMemory = "True",
            DFIntTextureStreamingTargetMemoryBudgetMb = "512",
            FFlagTM2SkipMipsForUnstreamable2 = "True",
            DFFlagTextureQualityOverrideEnabled = "True",
            DFIntTextureQualityOverride = "0",
            FIntDebugTextureManagerSkipMips = "8",
            DFIntDebugLimitMinTextureResolutionWhenSkipMips = "8",
            DFIntDebugFRMQualityLevelOverride = "1",
            FFlagRenderDynamicResolutionScale11 = "True",
            FFlagDisablePostProcess = "True",
            FFlagDisablePostFx = "True",
        }
        for flagName, flagValue in pairs(lowTextureFlags) do
            pcall(setter, flagName, flagValue)
        end
        print("[NOMIX] Texture/FPS FastFlags applied before game.Loaded")
    else
        warn("[NOMIX] No setfflag/fflag/mfflags function found")
    end
end

if not game:IsLoaded() then game.Loaded:Wait() end

-- BOOST FPS MAXIMAL AGRESSIF
-- Debloque pratiquement la limite si l'executor prend en charge setfpscap.
pcall(function()
    if type(setfpscap) == "function" then
        setfpscap(9999)
    end
end)

pcall(function()
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end)
pcall(function()
    settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
end)

local __PerformanceLighting = game:GetService("Lighting")
pcall(function()
    __PerformanceLighting.GlobalShadows = false
    __PerformanceLighting.FogEnd = 100000
    __PerformanceLighting.Brightness = 0
    __PerformanceLighting.EnvironmentDiffuseScale = 0
    __PerformanceLighting.EnvironmentSpecularScale = 0
    __PerformanceLighting.ShadowSoftness = 0
end)
pcall(function()
    if type(sethiddenproperty) == "function" then
        sethiddenproperty(__PerformanceLighting, "Technology", Enum.Technology.Compatibility)
    end
end)

local __Terrain = workspace:FindFirstChildOfClass("Terrain")
if __Terrain then
    pcall(function() __Terrain.WaterWaveSize = 0 end)
    pcall(function() __Terrain.WaterWaveSpeed = 0 end)
    pcall(function() __Terrain.WaterReflectance = 0 end)
    pcall(function() __Terrain.WaterTransparency = 1 end)
    pcall(function()
        if type(sethiddenproperty) == "function" then
            sethiddenproperty(__Terrain, "Decoration", false)
        end
    end)
end

function __optimizeForFPS(obj)
    pcall(function()
        local tool = obj:FindFirstAncestorOfClass("Tool")
        if obj:IsA("BasePart") then
            obj.CastShadow = false
            obj.Reflectance = 0
            -- Simplification directe des armes : visible meme si les FFlags sont ignores.
            if tool then
                obj.Material = Enum.Material.SmoothPlastic
                obj.Color = Color3.fromRGB(145, 145, 145)
                if obj:IsA("MeshPart") then
                    obj.RenderFidelity = Enum.RenderFidelity.Performance
                    obj.TextureID = ""
                end
            end
        elseif tool and (obj:IsA("Decal") or obj:IsA("Texture")) then
            obj.Transparency = 1
        elseif tool and obj:IsA("SurfaceAppearance") then
            obj:Destroy()
        elseif tool and obj:IsA("SpecialMesh") then
            obj.TextureId = ""
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail")
            or obj:IsA("Beam") or obj:IsA("Smoke")
            or obj:IsA("Fire") or obj:IsA("Sparkles") then
            obj.Enabled = false
        elseif obj:IsA("PointLight") or obj:IsA("SpotLight")
            or obj:IsA("SurfaceLight") then
            obj.Enabled = false
        elseif obj:IsA("Explosion") then
            obj.Visible = false
        elseif obj:IsA("PostEffect") then
            obj.Enabled = false
        end
    end)
end

for _, __obj in ipairs(game:GetDescendants()) do
    __optimizeForFPS(__obj)
end
game.DescendantAdded:Connect(__optimizeForFPS)

local __RS = game:GetService("RunService")
function _adaptWait(state, costMs)
    local target = (costMs * 10) / 1000
    if target > 0.05 then target = 0.05 end
    state.d = (state.d or 0) * 0.7 + target * 0.3
    if state.d < 0.004 then __RS.Heartbeat:Wait() else task.wait(state.d) end
end
_G._SXEReady = false
_G._SXEScanFrozenUntil = 0
function _scansFrozen() return os.clock() < (_G._SXEScanFrozenUntil or 0) end
-- RespawnTime=0 DESACTIVE (peut remoove / BAC)
local Players         = game:GetService("Players")
local RunService      = game:GetService("RunService")
local UserInputService= game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService    = game:GetService("TweenService")
local HttpService     = game:GetService("HttpService")
local Workspace       = game:GetService("Workspace")
local VirtualInputManager = game:GetService("VirtualInputManager")
local GuiService      = game:GetService("GuiService")
local LocalPlayer     = Players.LocalPlayer
local PlayerGui       = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)

-- ── Keep the hub in English ──────────────────────────────────────────
-- Nothing here is written in French: "Teleport" was rendering as "Téléporter"
-- because Roblox auto-translates GUI text at render time when the client's
-- locale isn't English. AutoLocalize=false on a ScreenGui opts its whole subtree
-- out of that, so our labels display exactly as written. Scoped to the hub's own
-- ScreenGuis by name -- the game's own UI is left alone and still translates.
do
    local OURS = {
        "SXE", "HubTest", "MiniNotif", "Von", "Utilities", "NiggaHub", "XiAdmin",
    }
    local function isOurs(name)
        for _, p in ipairs(OURS) do
            if name:sub(1, #p) == p then return true end
        end
        return false
    end
    local function strip(inst)
        if not inst:IsA("ScreenGui") then return end
        if isOurs(inst.Name) then
            pcall(function() inst.AutoLocalize = false end)
        else
            -- a few of ours are parented before they're named, so ChildAdded sees
            -- the placeholder name; look again once the frame has settled
            task.defer(function()
                if inst.Parent and isOurs(inst.Name) then
                    pcall(function() inst.AutoLocalize = false end)
                end
            end)
        end
    end
    if PlayerGui then
        for _, ch in ipairs(PlayerGui:GetChildren()) do pcall(strip, ch) end
        PlayerGui.ChildAdded:Connect(function(ch) pcall(strip, ch) end)
    end
end

local FileName = "NiggaHubMini.json"
local DefaultConfig = {
    UILocked = false, MenuKey = "LeftControl", TeleportKey = "T", CarpetSpeedKey = "Q", CarpetTool = "Flying Carpet", CarpetSpeed = 140,
    InfiniteJump = false, AntiRagdoll = false, XrayEnabled = false, ESPPlayerEnabled = false, ESPBaseOwnerEnabled = false, ProximityAPKey = "P", ProximityAPRange = 15,
    ProximityAPEnabled = false, CarpetSpeedEnabled = false,
    ClickToAPEnabled = false, AutoKickEnabled = false, AdminPanelEnabled = false,
    -- neon route lines the TP pathing draws; off by default
    PathDebugLines = false,
    AutoKickGuiX = false, AutoKickGuiY = false,
    -- "PS" = teleport to the private server, "Leave" = just leave the server
    AutoKickMode = "PS",
    AutoBuyEnabled = false, AutoBuyKey = "K", AutoBuyRange = 17,
    KickKey = "NONE",
    InvisStealKey = "NONE",
    WalkSpeedKey = "NONE",
    InstantCloneKey = "V",
    ClickToAPKey = "NONE",
    DropBrainrotKey = "G",
    ResetKey = "X",
    apBlacklist = {},
    AntiBeeDisco = true,
    PlaceboScreenEnabled = true,
    PlaceboScreenSeconds = 2.5,
    WalkSpeedValue = 28,
    WalkSpeedOnSteal = false,
    FOV = 70,
    PrivateServerLink = "",
    StealMode = "Priority", StealHighest = false, StealPriority = true, StealNearest = false,
    AutoStealEnabled = true, AutoTPPriority = true,
    InvisStealAngle = 225, SinkSliderValue = 7, AutoRecoverLagback = true, AutoInvisDuringSteal = false,
    PriorityList = nil, StealTargetUID = nil,
    SXEPositions = {},
    Visibilities = {["Steal Panel"]=false,["Invisible Steal Panel"]=false,["Steal Target"]=true,["TP Settings"]=false,["Priority List"]=false},
    TpSettings = {GrabbleTPSpeed=230,WalkTPSpeed=190,CloneDelayVal=0.05,TpOnLoad=true,TpDelay=1.5,Tool="Flying Carpet"},
    Positions = {Main = {X=0.72, Y=0.3}},
}
function deepMerge(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" and type(dst[k]) == "table" then deepMerge(dst[k], v) else dst[k] = v end
    end
end
local Config = {}
deepMerge(Config, DefaultConfig)
if isfile and isfile(FileName) then
    pcall(function()
        local ok, d = pcall(function() return HttpService:JSONDecode(readfile(FileName)) end)
        if ok and type(d) == "table" then deepMerge(Config, d) end
    end)
end
-- Expuesto para el bloque de placebo screen (corre antes de que este 'Config' local exista)
_G.SXE_PlaceboEnabled = Config.PlaceboScreenEnabled ~= false
_G.SXE_PlaceboSeconds = tonumber(Config.PlaceboScreenSeconds) or 2.5

-- Placebo: extiende la pantalla gris de carga (ahora corre DESPUES de cargar Config,
-- para que el toggle ON/OFF y los segundos ya esten disponibles a tiempo)
task.spawn(function()
    if _G.SXE_PlaceboEnabled == false then return end
    local _pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui", 10)
    if not _pg then return end
    local _sg = Instance.new("ScreenGui")
    _sg.Name = "SXELoadingPlacebo"
    _sg.ResetOnSpawn = false
    _sg.IgnoreGuiInset = true
    _sg.DisplayOrder = 2147483647
    _sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    _sg.Parent = _pg
    local _f = Instance.new("Frame", _sg)
    _f.Size = UDim2.new(1, 0, 1, 0)
    _f.BackgroundColor3 = Color3.fromRGB(163, 162, 165) -- gris exacto de Roblox
    _f.BackgroundTransparency = 0
    _f.BorderSizePixel = 0
    task.wait(_G.SXE_PlaceboSeconds or 2.5)
    local _ts = game:GetService("TweenService")
    -- flash blanco rapido
    _f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    local _flashIn = _ts:Create(_f, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 0})
    _flashIn:Play()
    _flashIn.Completed:Wait()
    -- fade out
    local _tw = _ts:Create(_f, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
    _tw:Play()
    _tw.Completed:Wait()
    _sg:Destroy()
end)

local function SaveConfig()
    if not writefile then return end
    -- A failed encode used to be swallowed here, which looked exactly like "the UI
    -- doesn't remember anything": every later save was lost too.
    local ok, err = pcall(function() writefile(FileName, HttpService:JSONEncode(Config)) end)
    if not ok then warn("[XiHub] config save failed: " .. tostring(err)) end
end
-- Panels save their position under their own title, and the title is not always
-- what the restore side asks for: "STEAL TARGET" vs "Steal Target", or a header
-- with a second line. Normalizing both sides is what makes a dragged panel come
-- back where you left it.
function posKey(name)
    local s = tostring(name or ""):match("^[^\n]*") or ""
    s = s:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
    return s:upper()
end
-- AbsolutePosition is screen space, but Position offsets inside a ScreenGui that
-- doesn't ignore the topbar inset are measured below that inset. Saving one and
-- restoring it as the other is what made panels creep down the screen a bit more
-- on every join.
function frameOffsetPos(frame)
    local abs = frame.AbsolutePosition
    local x, y = abs.X, abs.Y
    local sg = frame:FindFirstAncestorWhichIsA("ScreenGui")
    if sg and not sg.IgnoreGuiInset then
        local ok, inset = pcall(function() return GuiService:GetGuiInset() end)
        if ok and inset then x = x - inset.X; y = y - inset.Y end
    end
    return math.floor(x), math.floor(y)
end
local player = LocalPlayer
local UIS = UserInputService
local panels = {}
local ToggleState = {}
local Theme = {
    Background=Color3.fromRGB(12,12,12), MainBackground=Color3.fromRGB(6,6,6), Panel=Color3.fromRGB(20,20,20),
    Row=Color3.fromRGB(28,28,28), RowHover=Color3.fromRGB(40,40,40), Accent=Color3.fromRGB(200,200,200),
    AccentLight=Color3.fromRGB(255,255,255), Green=Color3.fromRGB(52,211,153), Red=Color3.fromRGB(248,113,113),
    Text=Color3.fromRGB(255,255,255), Dim=Color3.fromRGB(180,180,180), Stroke=Color3.fromRGB(55,55,55),
    SoftButton=Color3.fromRGB(30,30,30), SoftButtonHover=Color3.fromRGB(50,50,50),
    SoftAccent=Color3.fromRGB(35,35,35), SoftAccentHover=Color3.fromRGB(55,55,55),
    ToggleOff=Color3.fromRGB(35,35,35), ToggleOff2=Color3.fromRGB(35,35,35),
    InputBg=Color3.fromRGB(8,8,8), SliderBg=Color3.fromRGB(60,60,60),
    Surface=Color3.fromRGB(18,18,18), SurfaceHighlight=Color3.fromRGB(32,32,32),
    Accent1=Color3.fromRGB(255,255,255), Accent2=Color3.fromRGB(220,220,220),
    TextPrimary=Color3.fromRGB(255,255,255), TextSecondary=Color3.fromRGB(180,180,180),
    Success=Color3.fromRGB(52,211,153), Error=Color3.fromRGB(248,113,113),
    BlacklistHover=Color3.fromRGB(70,30,30), BlacklistLeave=Color3.fromRGB(40,24,24),
}
local function ShowNotification(title, text)
    local old = PlayerGui:FindFirstChild("MiniNotif"); if old then old:Destroy() end
    local sg = Instance.new("ScreenGui", PlayerGui); sg.Name = "MiniNotif"; sg.ResetOnSpawn = false
    local f = Instance.new("Frame", sg); f.Size = UDim2.new(0,290,0,54); f.Position = UDim2.new(0.5,-145,0,80)
    f.BackgroundColor3 = Color3.fromRGB(10,10,10); f.BackgroundTransparency = 0; f.BorderSizePixel = 0
    Instance.new("UICorner", f).CornerRadius = UDim.new(0,9)
    local t1 = Instance.new("TextLabel", f); t1.Size = UDim2.new(1,-22,0,18); t1.Position = UDim2.new(0,16,0,7)
    t1.BackgroundTransparency = 1; t1.Text = title:upper(); t1.Font = Enum.Font.GothamBlack; t1.TextSize = 11
    t1.TextColor3 = Theme.Accent1; t1.TextXAlignment = Enum.TextXAlignment.Left
    local t2 = Instance.new("TextLabel", f); t2.Size = UDim2.new(1,-22,0,15); t2.Position = UDim2.new(0,16,0,27)
    t2.BackgroundTransparency = 1; t2.Text = text; t2.Font = Enum.Font.GothamMedium; t2.TextSize = 10
    t2.TextColor3 = Theme.TextSecondary; t2.TextXAlignment = Enum.TextXAlignment.Left
    task.delay(2, function() if sg.Parent then sg:Destroy() end end)
end
function MakeDraggable(handle, target, saveKey)
    local dragging, dragInput, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if Config.UILocked then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if saveKey then
                        saveKey = posKey(saveKey)
                        if not Config.SXEPositions then Config.SXEPositions = {} end
                        -- freeze to offset pos to avoid AbsolutePosition/GuiInset drift
                        local xo, yo = frameOffsetPos(target)
                        local cam = Workspace.CurrentCamera
                        local vs = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
                        xo = math.clamp(xo, 0, math.max(0, vs.X - 50))
                        yo = math.clamp(yo, 40, math.max(40, vs.Y - 50))
                        target.Position = UDim2.fromOffset(xo, yo)
                        Config.SXEPositions[saveKey] = {xs=0, xo=xo, ys=0, yo=yo}
                        if not Config.Positions then Config.Positions = {} end
                        Config.Positions[saveKey] = {X = xo / math.max(1, vs.X), Y = yo / math.max(1, vs.Y)}
                        SaveConfig()
                    end
                end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UIS.InputChanged:Connect(function(input)
        if input == dragInput and dragging and not Config.UILocked then
            local d = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end
-- Removed: the "•••" bar across the bottom of every panel. Panels are still
-- draggable by their header (makeHeader wires that up), so it was a second way to
-- do something you could already do, at the cost of a strip of every panel.
-- Kept as a no-op so the call sites don't need to care.
function MakeBottomDragHandle(_target, _saveKey)
    return nil
end
function serializePos(pos) return {xs=pos.X.Scale,xo=pos.X.Offset,ys=pos.Y.Scale,yo=pos.Y.Offset} end
function rememberPosition(name, frame)
    if not name or not frame then return end
    name = posKey(name)
    if not Config.SXEPositions then Config.SXEPositions = {} end
    -- Prefer Position offsets (stable). AbsolutePosition can drift with GuiInset.
    local xo = frame.Position.X.Offset
    local yo = frame.Position.Y.Offset
    if frame.Position.X.Scale ~= 0 or frame.Position.Y.Scale ~= 0 then
        xo, yo = frameOffsetPos(frame)
        frame.Position = UDim2.fromOffset(xo, yo)
    end
    local cam = Workspace.CurrentCamera
    local vs = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
    xo = math.clamp(math.floor(xo), 0, math.max(0, vs.X - 50))
    yo = math.clamp(math.floor(yo), 40, math.max(40, vs.Y - 50))
    Config.SXEPositions[name] = {xs=0, xo=xo, ys=0, yo=yo}
    frame.Position = UDim2.fromOffset(xo, yo)
    SaveConfig()
end
function applySavedPosition(name, frame)
    if not name or not frame then return end
    local key = posKey(name)
    -- Buscar en SXEPositions primero (clave normalizada, luego la clave cruda de
    -- configs guardadas antes), y por ultimo el sistema viejo Config.Positions
    local d = Config.SXEPositions and (Config.SXEPositions[key] or Config.SXEPositions[name])
    if d and (d.xo or d.yo) then
        local cam = Workspace.CurrentCamera
        local vs = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
        local xo = math.clamp(math.floor(tonumber(d.xo) or 0), 0, math.max(0, vs.X - 60))
        local yo = math.clamp(math.floor(tonumber(d.yo) or 0), 40, math.max(40, vs.Y - 60))
        frame.Position = UDim2.fromOffset(xo, yo)
        return
    end
    -- Fallback: sistema viejo guardaba como porcentaje de pantalla
    local p = Config.Positions and (Config.Positions[key] or Config.Positions[name])
    if p then
        local ps = game:GetService("GuiService"):GetScreenResolution()
        frame.Position = UDim2.fromOffset(
            math.floor((p.X or 0) * ps.X),
            math.floor((p.Y or 0) * ps.Y)
        )
    end
end
local function regToggle(name, default)
    if not ToggleState[name] then ToggleState[name] = {value = default or false, listeners = {}} end
end
local function getToggle(name) return ToggleState[name] and ToggleState[name].value or false end
local function setToggle(name, val, skipNotify)
    regToggle(name)
    ToggleState[name].value = val
    if not skipNotify then for _, fn in ipairs(ToggleState[name].listeners) do pcall(fn, val) end end
end
local function onToggleChanged(name, fn) regToggle(name); table.insert(ToggleState[name].listeners, fn) end
Config.StealMode = "Priority" -- siempre Priority al arrancar
Config.StealHighest = false
Config.StealPriority = true
Config.StealNearest = false
-- Carpet boost always OFF on each new server / script load
Config.CarpetSpeedEnabled = false
-- AnimalsShared/GetGeneration = remoove (ISO2 test 2). Net/UseItem OK.
if Config.AutoStealEnabled == nil then Config.AutoStealEnabled = true end
Config.TpSettings = Config.TpSettings or {}
Config.TpSettings.TpOnLoad = true -- auto TP au spawn
if Config.TpSettings.TpDelay == nil then Config.TpSettings.TpDelay = 1.5 end
if Config.TpSettings.CloneDelayVal == nil then Config.TpSettings.CloneDelayVal = 0.05 end
if not Config.Positions then Config.Positions = DefaultConfig.Positions end
if not Config.Visibilities then Config.Visibilities = DefaultConfig.Visibilities end
for _, n in ipairs({"TP Settings","Priority List","Steal Panel","Invisible Steal Panel","Steal Target"}) do
    if Config.Visibilities[n] == nil then Config.Visibilities[n] = DefaultConfig.Visibilities[n] end
end
-- Steal Target always preferred on first load of this build
Config.Visibilities["Steal Target"] = true
-- Kick tracer (NO FireServer hook — hooking FireServer = remoove on this game)
do
    local setclip = (typeof(setclipboard) == "function" and setclipboard)
        or (typeof(toclipboard) == "function" and toclipboard)
        or (typeof(set_clipboard) == "function" and set_clipboard)
    local log = getgenv().__SXE_KickLog or {}
    getgenv().__SXE_KickLog = log
    local MAX = 40
    local function push(line)
        log[#log + 1] = string.format("[%.2f] %s", os.clock(), tostring(line))
        while #log > MAX do table.remove(log, 1) end
        _G.__SXE_LastAction = line
    end
    _G.SXE_Trace = push
    local function dump(reason)
        local body = "KICK/REMOOVE reason=" .. tostring(reason) .. "\nLAST=" .. tostring(_G.__SXE_LastAction) .. "\n----\n" .. table.concat(log, "\n")
        print("[SXE_KICKTRACE]\n" .. body)
        if setclip then pcall(setclip, body) end
    end
    _G.SXE_DumpKickTrace = dump
    pcall(function()
        LocalPlayer.AncestryChanged:Connect(function(_, parent)
            if parent == nil then dump("AncestryChanged(nil)") end
        end)
    end)
end

-- Net resolve SAFE (ISO2: Net/hash/FireServer OK — AnimalsShared/GetGeneration = remoove)
do
    local cache = getgenv().__SXE_RemoteCache or {}
    getgenv().__SXE_RemoteCache = cache
    _G.__tpRemotesReady = _G.__tpRemotesReady or false
    local NAME_HASH = {
        UseItem = "068a62948a73ec6c61f9f22ada765e9fc2add9b70cb9e2da5732837444a3f862",
    }
    local NAME_SUFFIX = {
        ["QuantumCloner/OnTeleport"] = "OnTeleport",
    }

    local function isRemoteInst(v)
        return typeof(v) == "Instance"
            and (v:IsA("RemoteEvent") or v:IsA("RemoteFunction") or v:IsA("UnreliableRemoteEvent"))
    end

    local function remember(name, inst)
        if not isRemoteInst(inst) then return end
        name = tostring(name)
        -- cache under logical name (slash OK). Skip only unknown RE/<hash> honeypots as keys.
        if name:match("^RE/") or name:match("^RF/") then return end
        cache[name] = inst
        if name == "UseItem" then
            _G.__tpUseItemRemote = inst
            _G.__tpRemotesReady = true
        elseif name == "QuantumCloner/OnTeleport" then
            _G.__tpOnTelRemote = inst
        end
    end

    local function lookupInFolder(name)
        local pkgs = ReplicatedStorage:FindFirstChild("Packages")
        local folder = pkgs and pkgs:FindFirstChild("Net")
        if not folder then return nil end
        local hash = NAME_HASH[name]
        local suf = NAME_SUFFIX[name]
        for _, d in ipairs(folder:GetDescendants()) do
            if isRemoteInst(d) then
                local dn = tostring(d.Name or "")
                if dn == name or (hash and dn == hash) then return d end
                if suf and (dn == suf or dn:sub(-#suf) == suf or dn:find(suf, 1, true)) then
                    return d
                end
            end
        end
        if hash then
            local hit = folder:FindFirstChild(hash, true)
            if isRemoteInst(hit) then return hit end
        end
        -- deep: exact logical path-style names
        local hit2 = folder:FindFirstChild(name, true)
        if isRemoteInst(hit2) then return hit2 end
        return nil
    end

    function _G.getRemote(method, name)
        name = tostring(name)
        local hit = cache[name]
        if hit and hit.Parent then return hit end
        if name == "UseItem" and _G.__tpUseItemRemote and _G.__tpUseItemRemote.Parent then
            return _G.__tpUseItemRemote
        end
        if name == "QuantumCloner/OnTeleport" and _G.__tpOnTelRemote and _G.__tpOnTelRemote.Parent then
            return _G.__tpOnTelRemote
        end
        hit = lookupInFolder(name)
        if hit then remember(name, hit); return hit end
        return nil
    end

    function _G.waitRemote(name, timeout)
        local hit = _G.getRemote(nil, name)
        if hit then return hit end
        local lim = tonumber(timeout) or 0
        if lim <= 0 then return nil end
        local t0 = os.clock()
        while os.clock() - t0 < lim do
            hit = _G.getRemote(nil, name)
            if hit then return hit end
            RunService.Heartbeat:Wait()
        end
        return _G.getRemote(nil, name)
    end

    -- Hook Net.RemoteEvent when module is around (cache only — never call it ourselves)
    function _G.SXE_HookNetRemoteEvent(net)
        if type(net) ~= "table" or net.__SXE_RE_HOOKED then return false end
        if typeof(hookfunction) ~= "function" then return false end
        local re = rawget(net, "RemoteEvent")
        if type(re) ~= "function" then return false end
        local old
        old = hookfunction(re, function(self, name, ...)
            local r = old(self, name, ...)
            if type(name) == "string" and typeof(r) == "Instance" then
                pcall(remember, name, r)
            end
            return r
        end)
        net.__SXE_RE_HOOKED = true
        return true
    end

    task.spawn(function()
        local _t0 = os.clock()
        while os.clock() - _t0 < 10 do
            _G.getRemote(nil, "UseItem")
            _G.getRemote(nil, "QuantumCloner/OnTeleport")
            if _G.__tpUseItemRemote and _G.__tpOnTelRemote then
                _G.__tpRemotesReady = true
                break
            end
            task.wait(0.2)
        end
    end)
end

-- Synchronizer bypass — VergentX V1.75 (imported from JewskiHub)
-- Scores every candidate table by CacheTable count to avoid false positives.
-- Probes Get upvalue 9/3, then deep-scans all module functions.
-- No getgc loops. AnimalsShared via _xenAnimShim shim.
local _xchan
local _lastTry, _attempts = 0, 0
local _deepScans, _lastDeep = 0, 0
local _mod

local MAX_ATTEMPTS, RETRY_GAP = 40, 0.5
local BOOT_T0, BOOT_BURST, BOOT_GAP = os.clock(), 3.0, 0.10
local MAX_DEEP, DEEP_GAP = 3, 1.5

local function _retryGap()
    if (os.clock() - BOOT_T0) < BOOT_BURST then return BOOT_GAP end
    return RETRY_GAP
end

local function _channelCount(t)
    if type(t) ~= "table" then return 0 end
    local ok, hits = pcall(function()
        local h, n = 0, 0
        for _, v in next, t do
            n = n + 1
            if type(v) == "table" and type(rawget(v, "CacheTable")) == "table" then h = h + 1 end
            if n >= 200 then break end
        end
        return h
    end)
    return (ok and hits) or 0
end

local function _module()
    if _mod then return _mod end
    local ok, m = pcall(function()
        return require(game:GetService("ReplicatedStorage").Packages.Synchronizer)
    end)
    if ok and type(m) == "table" then _mod = m; return _mod end
    local ok2, m2 = pcall(function()
        local pkgs = game:GetService("ReplicatedStorage"):FindFirstChild("Packages")
        local sync = pkgs and pkgs:FindFirstChild("Synchronizer")
        if not sync then return nil end
        return require(sync)
    end)
    if ok2 and type(m2) == "table" then _mod = m2 end
    return _mod
end

local function _probe(mod)
    local gu = (debug and debug.getupvalue) or getupvalue
    if type(gu) ~= "function" then return nil, 0, nil end
    local best, bestN, where = nil, 0, nil
    local function consider(t, tag)
        local n = _channelCount(t)
        if n > bestN then best, bestN, where = t, n, tag end
    end
    local ok, up = pcall(gu, mod.Get, 9)
    if ok and type(up) == "table" then
        consider(rawget(up, 3), "Get/9/3")
        if bestN > 0 then return best, bestN, where end
        consider(up, "Get/9")
        if bestN > 0 then return best, bestN, where end
    end
    return nil, 0, nil
end

local function _deepScan(mod)
    local gu = (debug and debug.getupvalue) or getupvalue
    if type(gu) ~= "function" then return nil, 0, nil end
    local best, bestN, where = nil, 0, nil
    local function consider(t, tag)
        local n = _channelCount(t)
        if n > bestN then best, bestN, where = t, n, tag end
    end
    for fname, fn in next, mod do
        if type(fn) == "function" then
            for i = 1, 24 do
                local o, u = pcall(gu, fn, i)
                if not o then break end
                if type(u) == "table" then
                    consider(u, tostring(fname) .. "/" .. i)
                    for j = 1, 4 do
                        consider(rawget(u, j), tostring(fname) .. "/" .. i .. "/" .. j)
                    end
                end
            end
        end
    end
    return best, bestN, where
end

local function _chans()
    if _xchan then return _xchan end
    if (os.clock() - _lastTry) <= _retryGap() then return nil end
    _lastTry = os.clock()
    local mod = _module()
    if not mod then return nil end
    -- Never permanently give up: soft-reset attempts every 15s so channels can appear late
    if _attempts >= MAX_ATTEMPTS then
        if (os.clock() - BOOT_T0) > 15 and (_attempts % MAX_ATTEMPTS == 0) then
            _deepScans = 0
        else
            -- still allow periodic deep retries
            if (os.clock() - _lastDeep) > 3 then
                _lastDeep = os.clock()
                _deepScans = math.min(_deepScans, MAX_DEEP - 1)
            else
                return nil
            end
        end
    end
    _attempts = _attempts + 1
    local found, n, where = _probe(mod)
    if not found and _deepScans < MAX_DEEP and (os.clock() - _lastDeep) > DEEP_GAP then
        _lastDeep = os.clock()
        _deepScans = _deepScans + 1
        found, n, where = _deepScan(mod)
    end
    if found then
        _xchan = found
        _G.XenSyncDiag = string.format("bypassed via %s - %d channels (attempt %d)", tostring(where), n, _attempts)
    elseif _attempts >= MAX_ATTEMPTS then
        _G.XenSyncDiag = "channels NOT found after " .. tostring(_attempts) .. " attempts (still retrying)"
    end
    return _xchan
end

_G.XenSyncAll = function() return _chans() end
_G.XenSyncGet = function(idx)
    local t = _chans()
    if not t or idx == nil then return nil end
    local ok, cd = pcall(rawget, t, idx)
    if ok and type(cd) == "table" then return cd end
    local ok2, cd2 = pcall(function() return t[idx] end)
    if ok2 and type(cd2) == "table" then return cd2 end
    return nil
end
_G._xenRawCT = function(plotName)
    local c = _G.XenSyncGet(plotName)
    if not c then return nil end
    return rawget(c, "CacheTable")
end
_G.sProp = function(ch, key)
    if type(ch) ~= "table" or key == nil then return nil end
    local ct = rawget(ch, "CacheTable")
    if type(ct) ~= "table" then
        local okC, c2 = pcall(function() return ch.CacheTable end)
        if okC and type(c2) == "table" then ct = c2 end
    end
    if type(ct) ~= "table" then return nil end
    local v = rawget(ct, key)
    if v ~= nil then return v end
    local okV, v2 = pcall(function() return ct[key] end)
    if okV then return v2 end
    return nil
end
local _AD, _MD, _TD
local function _data()
    if _AD then return true end
    local ok = pcall(function()
        local d = game:GetService("ReplicatedStorage"):WaitForChild("Datas")
        _AD = require(d:WaitForChild("Animals"))
        _MD = require(d:WaitForChild("Mutations"))
        _TD = require(d:WaitForChild("Traits"))
    end)
    return ok and _AD ~= nil
end
_G._xenGen = function(index, mutation, traits)
    if not _data() then return 0 end
    local info = _AD[index]
    if not info or not info.Generation then return 0 end
    local mult = 1
    if mutation and mutation ~= "None" and mutation ~= "" then
        local m = _MD[mutation]
        if m and m.Modifier then mult = mult + m.Modifier end
    end
    if type(traits) == "table" then
        for _, tr in ipairs(traits) do
            local t = _TD[tr]
            if t and t.MultiplierModifier then mult = mult + t.MultiplierModifier end
        end
    end
    return info.Generation * mult
end
_G._xenAnimShim = setmetatable({
    GetGeneration = function(_, index, mutation, traits)
        return _G._xenGen(index, mutation, traits)
    end
}, {
    __index = function(_, k)
        local ok, real = pcall(function()
            return require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Animals"))
        end)
        if ok and type(real) == "table" then return rawget(real, k) end
        return nil
    end
})
_G.stealthGet = function(n) return _G.XenSyncGet(n) end
_G.SyncInt = {_cache = {}, _data = nil}

-- Compat shims for code that still uses old SXE_ names
_G.SXE_ChannelGet = _G.sProp
_G.SXE_GetPlotChannel = function(name) return _G.XenSyncGet(tostring(name)) end
_G.SXE_AllCachedChannels = function() return _G.XenSyncAll() or {} end
_G.SXE_SynStatus = function()
    local t = _G.XenSyncAll(); local n = 0
    if type(t) == "table" then for _ in pairs(t) do n = n + 1 end end
    return {hookedReq = true, hookedGet = (_xchan ~= nil), channels = n}
end

-- Strip/getconnections DISABLED (can remoove)
local function Strip() end
local oldSXE = PlayerGui:FindFirstChild("HubTestPanels") or PlayerGui:FindFirstChild("HubTestPanels")
if oldSXE then oldSXE:Destroy() end
local gui_sg = Instance.new("ScreenGui")
gui_sg.Name = "HubTestPanels"; gui_sg.ResetOnSpawn = false; gui_sg.IgnoreGuiInset = true
gui_sg.DisplayOrder = 100000000; gui_sg.Parent = PlayerGui
local gui = Instance.new("Frame"); gui.Name = "DetachedPanelsRoot"; gui.BackgroundTransparency = 1
gui.Size = UDim2.new(1,0,1,0); gui.Parent = gui_sg
function makeOneWay(plat)
    if not plat then return end
    local rsConn
    local lastY = nil
    rsConn = game:GetService("RunService").Stepped:Connect(function()
        if not plat or not plat.Parent then
            if rsConn then rsConn:Disconnect() end
            return
        end
        local char = game.Players.LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local currentY = hrp.Position.Y
            if not lastY then lastY = currentY end
            local deltaY = currentY - lastY
            local isMovingUp = (hrp.AssemblyLinearVelocity.Y > 1) or (deltaY > 0.01 and deltaY < 5)
            if isMovingUp then
                plat.CanCollide = false
            else
                if currentY > plat.Position.Y + 0.1 then
                    plat.CanCollide = true
                else
                    plat.CanCollide = false
                end
            end
            lastY = currentY
        end
    end)
end
priorityList = {"Headless Horseman","Signore Carapace","Strawberry Elephant","Meowl","John Pork","Grabatron","Skibidi Toilet","Elefanto Frigo","Arcadragon","Griffin","Dragon Gingerini","Love Love Bear","Antonio","Dragon Aquanini","Jelly Moby","Digi Narwhal","Kraken","Moby Bros","Kalika Bros","La Supreme Combinasion","Hydra Bunny","Fishino Clownino","Bunny and Eggy","Tirilikalika Tirilikalako","Ginger Gerat","Sammyni Cakini","Hydra Dragon Cannelloni","Pancake and Syrup","Dragon Cannelloni","Ketupat Bros","Venuspino","Rico Dinero","Duggy Bros","Dug dug dug","La Casa Boo","Foxini Lanternini","Rosey and Teddy","Capitano Americano","Rubrikiko","Globa Steppa","Los Admins","Los Hackers","Fortunu and Cashuru","Quackini Snackini","Sammyni Fattini","Reinito Sleighito","Los Amigos","Los Sekolahs","Guest 666","Bearito Cabinito","Cerberus","Cooki and Milki","Cangurato Gelato","Fragrama and Chocrama","Popcuru and Fizzuru","Spooky and Pumpky","Celestial Pegasus","Capitano Moby","Burguro And Fryuro","Garama and Madundung","La Secret Combinasion","Festive 67","Fragola La La La","Tralaledon","Los Chillis","Boppin Bunny","Celularcini Viciosini","Cloverat Clapat","La Food Combinasion","Money Money Bros","Cash or Card","Los Hotspotsitos"}
if Config.PriorityList and #Config.PriorityList > 0 then priorityList = Config.PriorityList end
SharedState = {SelectedPetData=nil, AllAnimalsCache={}, InitialScanComplete=false}
task.spawn(function()
    local okA, AnimalsData = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Datas", 8):WaitForChild("Animals"))
    end)
    if not okA then AnimalsData = {} end

    local function ownerName(ch)
        local o = _G.SXE_ChannelGet and _G.SXE_ChannelGet(ch, "Owner")
        if typeof(o) == "Instance" and o:IsA("Player") then return o.Name end
        if type(o) == "table" and o.Name then return tostring(o.Name) end
        if type(o) == "string" then return o end
        if type(o) == "number" then
            local p = Players:GetPlayerByUserId(o)
            return p and p.Name
        end
        return nil
    end


    -- Helper: format MPS number
    local function _fmtMPS(v)
        if not v or v == 0 then return "$0/s" end
        if v >= 1e12 then return string.format("$%.1fT/s", v/1e12)
        elseif v >= 1e9 then return string.format("$%.1fB/s", v/1e9)
        elseif v >= 1e6 then return string.format("$%.1fM/s", v/1e6)
        elseif v >= 1e3 then return string.format("$%.1fK/s", v/1e3)
        else return string.format("$%.0f/s", v) end
    end
    -- Try to get MPS from AnimalList data fields
    local function _getMPS(ad, aName, info)
        -- Primary: local xen gen (safe, no AnimalsShared remoove)
        if _G._xenGen then
            local ok, gv = pcall(_G._xenGen, aName, ad and ad.Mutation, ad and ad.Traits)
            if ok and type(gv) == "number" and gv > 0 then return gv end
        end
        if AnimalsShared and type(AnimalsShared.GetGeneration) == "function" then
            local ok, gv = pcall(function()
                return AnimalsShared:GetGeneration(aName, ad.Mutation, ad.Traits, nil)
            end)
            if ok and type(gv) == "number" and gv > 0 then return gv end
        end
        local v = ad and (ad.CashPerSecond or ad.MPS or ad.Gen or ad.Generation
            or ad.CashGeneration or ad.Value or ad.BaseValue)
        if v and type(v) == "number" and v > 0 then return v end
        if info then
            v = info.CashPerSecond or info.MPS or info.BaseGen
                or info.Generation or info.Value or info.BaseValue
            if v and type(v) == "number" and v > 0 then return v end
        end
        return 0
    end

    local function _fmtGen(v)
        if NumberUtils then
            local ok, s = pcall(function() return "$"..NumberUtils:ToString(v).."/s" end)
            if ok then return s end
        end
        if v >= 1e12 then return string.format("$%.2fT/s", v/1e12)
        elseif v >= 1e9  then return string.format("$%.2fB/s", v/1e9)
        elseif v >= 1e6  then return string.format("$%.2fM/s", v/1e6)
        elseif v >= 1e3  then return string.format("$%.1fK/s", v/1e3)
        else return string.format("$%.0f/s", v) end
    end
    local function _readAnimalList(ch)
        if not ch then return nil end
        local keys = {"AnimalList", "Animals", "Pets", "AnimalData", "SlotAnimals"}
        for _, k in ipairs(keys) do
            local al = _G.SXE_ChannelGet and _G.SXE_ChannelGet(ch, k)
            if type(al) == "table" then
                -- detect if it looks like a slot map
                for _, v in pairs(al) do
                    if type(v) == "table" and (v.Index or v.Name or v.Animal or v.Mutation) then
                        return al
                    end
                end
            end
        end
        -- last resort: scan CacheTable keys
        local ct = rawget(ch, "CacheTable")
        if type(ct) ~= "table" then
            local ok, c2 = pcall(function() return ch.CacheTable end)
            if ok then ct = c2 end
        end
        if type(ct) == "table" then
            for k, v in pairs(ct) do
                if type(v) == "table" then
                    for _, item in pairs(v) do
                        if type(item) == "table" and (item.Index or item.Name or item.Animal) then
                            return v
                        end
                    end
                end
            end
        end
        return nil
    end

    local function _resolveChannel(plotName, all)
        local ch = (all and all[plotName]) or (_G.SXE_GetPlotChannel and _G.SXE_GetPlotChannel(plotName))
        if ch then return ch end
        -- try numeric / string variants
        local n = tonumber(plotName)
        if n and all then
            ch = all[n] or all[tostring(n)]
            if ch then return ch end
        end
        if type(all) == "table" then
            for k, v in pairs(all) do
                if tostring(k) == tostring(plotName) and type(v) == "table" then return v end
            end
        end
        return nil
    end

    local function _workspaceFallback(plots, cache, seen)
        -- Fallback when Synchronizer is down: read podium models / billboards
        for _, plot in ipairs(plots:GetChildren()) do
            local podiums = plot:FindFirstChild("AnimalPodiums")
            if not podiums then continue end
            for _, podium in ipairs(podiums:GetChildren()) do
                local slot = podium.Name
                local uid = plot.Name .. "_" .. tostring(slot)
                if seen[uid] then continue end
                local aName, mut = nil, "None"
                -- 1) attributes
                pcall(function()
                    aName = podium:GetAttribute("Index") or podium:GetAttribute("Animal") or podium:GetAttribute("Name")
                    mut = podium:GetAttribute("Mutation") or mut
                end)
                -- 2) child models (often named after the pet)
                if not aName then
                    for _, ch in ipairs(podium:GetChildren()) do
                        if ch:IsA("Model") and ch.Name ~= "Base" and ch.Name ~= "Decorations" and ch.Name ~= "Claim" then
                            if AnimalsData and AnimalsData[ch.Name] then
                                aName = ch.Name
                                break
                            end
                            -- keep candidate even if not in AnimalsData
                            if not aName and #ch.Name > 2 and ch.Name ~= "Animal" then
                                aName = ch.Name
                            end
                        end
                    end
                end
                -- 3) BillboardGui / TextLabels
                if not aName then
                    for _, d in ipairs(podium:GetDescendants()) do
                        if d:IsA("TextLabel") or d:IsA("TextButton") then
                            local t = (d.Text or ""):gsub("^%s+",""):gsub("%s+$","")
                            if t ~= "" and #t > 1 and not t:find("%$") and not t:find("/s") and t ~= "Claim" then
                                if AnimalsData and AnimalsData[t] then aName = t; break end
                                if not aName and #t < 40 then aName = t end
                            end
                        end
                    end
                end
                if not aName then continue end
                local info = AnimalsData and AnimalsData[aName]
                local mpsVal = 0
                if _G._xenGen then
                    local ok, g = pcall(_G._xenGen, aName, mut, nil)
                    if ok and type(g) == "number" then mpsVal = g end
                end
                if mpsVal == 0 and info then
                    mpsVal = info.Generation or info.CashPerSecond or info.MPS or info.BaseGen or info.Value or 0
                end
                seen[uid] = true
                table.insert(cache, {
                    name = (info and info.DisplayName) or tostring(aName),
                    index = tostring(aName),
                    genText = _fmtGen(mpsVal), genValue = mpsVal, mpsValue = mpsVal, petValue = mpsVal,
                    mutation = mut or "None", traits = "None", owner = "?",
                    plot = plot.Name, slot = tostring(slot),
                    uid = uid,
                })
            end
        end
    end

    local function rescan()
        local cache = {}
        local seen = {}
        local plots = Workspace:FindFirstChild("Plots")
        if not plots then
            SharedState.AllAnimalsCache = cache
            SharedState.LastScanDiag = "no Plots folder"
            return
        end
        -- force channel resolve
        local all = {}
        pcall(function()
            local raw = (_G.SXE_AllCachedChannels and _G.SXE_AllCachedChannels()) or (_G.XenSyncAll and _G.XenSyncAll())
            if type(raw) == "table" then all = raw end
        end)
        local chCount = 0
        for _ in pairs(all) do chCount = chCount + 1 end

        for _, plot in ipairs(plots:GetChildren()) do
            local ch = _resolveChannel(plot.Name, all)
            if not ch then continue end
            local on = ownerName(ch)
            if on == player.Name then continue end
            local al = _readAnimalList(ch)
            if type(al) ~= "table" then continue end
            for slot, ad in pairs(al) do
                if type(ad) == "table" then
                    local aName = ad.Index or ad.Name or ad.Animal or ad.AnimalIndex
                    if not aName then continue end
                    local info = AnimalsData and AnimalsData[aName]
                    local mut = ad.Mutation or "None"
                    if mut == "Yin Yang" then mut = "YinYang" end
                    local mpsVal = _getMPS(ad, aName, info)
                    if (not mpsVal or mpsVal == 0) and _G._xenGen then
                        local ok, g = pcall(_G._xenGen, aName, mut, ad.Traits)
                        if ok and type(g) == "number" then mpsVal = g end
                    end
                    local uid = plot.Name .. "_" .. tostring(slot)
                    seen[uid] = true
                    table.insert(cache, {
                        name = (info and info.DisplayName) or tostring(aName),
                        index = tostring(aName),
                        genText = _fmtGen(mpsVal or 0), genValue = mpsVal or 0, mpsValue = mpsVal or 0, petValue = mpsVal or 0,
                        mutation = mut, traits = "None", owner = on or "?",
                        plot = plot.Name, slot = tostring(slot),
                        uid = uid,
                    })
                end
            end
        end

        -- If sync gave nothing, use workspace podium fallback
        if #cache == 0 then
            pcall(_workspaceFallback, plots, cache, seen)
        end

        SharedState.AllAnimalsCache = cache
        SharedState.LastScanDiag = string.format("pets=%d channels=%d plots=%d %s",
            #cache, chCount, #plots:GetChildren(), tostring(_G.XenSyncDiag or ""))
    end

    SharedState.InitialScanComplete = true
    task.spawn(function()
        for _ = 1, 60 do
            pcall(rescan)
            if SharedState.AllAnimalsCache and #SharedState.AllAnimalsCache > 0 then
                pcall(function() if refreshTargetPanel then refreshTargetPanel() end end)
                break
            end
            task.wait(0.25)
        end
        while true do
            task.wait(1.5)
            pcall(rescan)
            pcall(function()
                if panels and panels["Steal Target"] and panels["Steal Target"].Visible and refreshTargetPanel then
                    refreshTargetPanel()
                end
            end)
        end
    end)
end)
do
    local HttpService   = game:GetService("HttpService")
    local Workspace     = game:GetService("Workspace")
    local UIS       = game:GetService("UserInputService")

    -- Persistence
    local INV_FILE = "wallah_invis_settings.json"
    local _invDefaults = {
        InvisStealAngle      = 213.5,
        SinkSliderValue      = 6.5,
        AutoRecoverLagback   = true,
        AutoInvisDuringSteal = true,
        WalkSpeedEnabled     = false,
        WalkSpeedValue       = 27,
        InvisKey             = "I",
        GuiX                 = false,
        GuiY                 = false,
    }
    local function _invLoad()
        if not (isfile and isfile(INV_FILE)) then return _invDefaults end
        local ok, t = pcall(function() return HttpService:JSONDecode(readfile(INV_FILE)) end)
        if ok and type(t)=="table" then
            -- [FIX] Antes se chequeaba "if _invDefaults[k]~=nil" -- pero
            -- GuiX/GuiY tienen nil como default a proposito (todavia no se
            -- guardo ninguna posicion), asi que esa condicion nunca dejaba
            -- pasar la posicion guardada. Ahora se chequea si el archivo
            -- guardado TIENE un valor para esa clave, no si el default es
            -- no-nil.
            for k in pairs(_invDefaults) do
                if t[k] ~= nil then _invDefaults[k] = t[k]
                elseif k == "GuiX" or k == "GuiY" then
                    _invDefaults[k] = t[k]
                end
            end
        end
        return _invDefaults
    end
    local function _invSave(cfg)
        pcall(function() writefile(INV_FILE, HttpService:JSONEncode(cfg)) end)
    end
    local InvCfg = _invLoad()

    -- Toggle state (local to this block)
    local _invState = {}
    local function _iReg(n,d) if not _invState[n] then _invState[n]={v=d,fns={}} end end
    local function _iGet(n) return _invState[n] and _invState[n].v or false end
    local function _iSet(n,v,skip)
        _iReg(n,false); _invState[n].v=v
        if not skip then for _,fn in ipairs(_invState[n].fns) do pcall(fn,v) end end
    end
    local function _iOn(n,fn) _iReg(n,false); table.insert(_invState[n].fns,fn) end

    _iSet("Invisible Steal",      false,           true)
    _iSet("Auto Recover Lagback", InvCfg.AutoRecoverLagback,   true)
    _iSet("Auto Invis During Steal", InvCfg.AutoInvisDuringSteal, true)
    _iSet("WalkSpeed",            InvCfg.WalkSpeedEnabled,     true)

    -- Anti-die
    local _adc, _addc, _adhbc
    local function _adHarden(hum)
        pcall(function() hum.BreakJointsOnDeath=false end)
        pcall(function() hum.RequiresNeck=false end)
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead,false) end)
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,false) end)
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false) end)
    end
    local function _adRevive(hum)
        pcall(function() hum.Health=hum.MaxHealth end)
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
    end
    local function _adBind()
        local char=player.Character
        local hum=char and char:FindFirstChildOfClass("Humanoid"); if not hum then return end
        _adHarden(hum)
        if _adc  then pcall(function() _adc:Disconnect()  end) end
        if _addc then pcall(function() _addc:Disconnect() end) end
        if _adhbc then pcall(function() _adhbc:Disconnect() end) end
        _adc  = hum:GetPropertyChangedSignal("Health"):Connect(function() if hum.Health<=0 then _adRevive(hum) end end)
        _addc = hum.Died:Connect(function() _adRevive(hum) end)
        local _lh=0
        _adhbc = RunService.Heartbeat:Connect(function()
            if not hum or not hum.Parent then return end
            local now=os.clock(); if now-_lh>=0.5 then _lh=now; _adHarden(hum) end
            if hum.Health<=0 then _adRevive(hum) end
            local st=hum:GetState()
            if st==Enum.HumanoidStateType.Dead or st==Enum.HumanoidStateType.Ragdoll or st==Enum.HumanoidStateType.FallingDown then
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
            end
        end)
    end
    _adBind()
    player.CharacterAdded:Connect(function(char)
        local hum=char:WaitForChild("Humanoid",5); if hum then _adHarden(hum) end
        task.wait(0.1); _adBind()
    end)

    -- WalkSpeed
    local _wsState={enabled=false,conn=nil,speed=InvCfg.WalkSpeedValue or 27}
    local function _wsSetEnabled(en)
        _wsState.enabled=en; InvCfg.WalkSpeedEnabled=en; _iSet("WalkSpeed",en)
        if _wsState.conn then _wsState.conn:Disconnect(); _wsState.conn=nil end
        if not en then return end
        _wsState.conn=RunService.Heartbeat:Connect(function(dt)
            local char=player.Character; if not char then return end
            local hum=char:FindFirstChildOfClass("Humanoid")
            local root=char:FindFirstChild("HumanoidRootPart")
            if not hum or not root or hum.Health<=0 then return end
            if hum.MoveDirection.Magnitude>0 and _wsState.speed>hum.WalkSpeed then
                root.CFrame=root.CFrame+(hum.MoveDirection*(_wsState.speed-hum.WalkSpeed)*dt)
            end
        end)
    end
    local function _wsSetValue(v)
        v=math.clamp(math.floor(v+0.5),15,50)
        _wsState.speed=v; InvCfg.WalkSpeedValue=v; return v
    end
    if InvCfg.WalkSpeedEnabled then task.defer(function() _wsSetEnabled(true) end) end
    -- (exposed after button creation below)

    -- Invisible steal core
    local RecoveryInProgress=false
    local _invTurnOff, _invTurnOn -- forward declare
    local _setInvBtnRef -- forward declare: setter visual del boton INVIS (asignado tras crear el panel)
    local function _invSyncBtn(v) if _setInvBtnRef then pcall(_setInvBtnRef, v) end end
    local _invAnim=false; local _invTracks={}
    local _invClone,_invOldRoot,_invHip,_invConn
    local _invFolderConns={}; local _invGhosts={}
    local _invLastLag=0; local _invLagCount=0; local _invLagWin=0
    local _invErrOrb=false; local _invCooldown=0; local _invEnabled=false

    local function _invCreateGhost(pos)
        if _invErrOrb then return end
        local now=tick(); if now-_invLastLag<0.05 then return end
        _invLastLag=now
        if now-_invLagWin>1 then _invLagCount=0; _invLagWin=now end
        _invLagCount=_invLagCount+1; if _invLagCount>=7 then _invErrOrb=true; return end
        for _,g in pairs(_invGhosts) do if g and g.Parent then g:Destroy() end end
        _invGhosts={}
        local g=Instance.new("Part"); g.Name="LagbackGhost"; g.Shape=Enum.PartType.Ball
        g.Size=Vector3.new(3,3,3); g.Color=Color3.fromRGB(151,133,234) -- Von purple
        g.Material=Enum.Material.Glass; g.Transparency=0.3
        g.CanCollide=false; g.Anchored=true; g.CastShadow=false
        g.Position=pos+Vector3.new(0,5,0); g.Parent=Workspace.CurrentCamera
        table.insert(_invGhosts,g)
    end
    local function _invClearGhosts()
        for _,g in pairs(_invGhosts) do pcall(function() if g and g.Parent then g:Destroy() end end) end
        _invGhosts={}; _invLagCount=0; _invLastLag=0
    end
    local function _invRemoveFolders()
        local pf=Workspace:FindFirstChild(player.Name); if not pf then return end
        local dr=pf:FindFirstChild("DoubleRig")
        if dr then
            local rr=dr:FindFirstChild("HumanoidRootPart") or dr:FindFirstChildWhichIsA("BasePart")
            if rr then _invCreateGhost(rr.Position) end; dr:Destroy()
        end
        local cs=pf:FindFirstChild("Constraints"); if cs then cs:Destroy() end
        local conn=pf.ChildAdded:Connect(function(child)
            if child.Name=="DoubleRig" then
                task.defer(function()
                    local rr=child:FindFirstChild("HumanoidRootPart") or child:FindFirstChildWhichIsA("BasePart")
                    if rr then _invCreateGhost(rr.Position) end; child:Destroy()
                end)
            elseif child.Name=="Constraints" then child:Destroy() end
        end)
        table.insert(_invFolderConns,conn)
    end
    local function _invDoClone()
        local char=player.Character
        if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health>0 then
            _invHip=char.Humanoid.HipHeight
            _invOldRoot=char:FindFirstChild("HumanoidRootPart")
            if not _invOldRoot or not _invOldRoot.Parent then return false end
            for _,c in pairs(_invOldRoot:GetChildren()) do
                if c:IsA("Attachment") and (c.Name:find("Beam") or c.Name:find("Attach")) then c:Destroy() end
            end
            for _,c in pairs(_invOldRoot:GetChildren()) do if c:IsA("Beam") then c:Destroy() end end
            local tmp=Instance.new("Model"); tmp.Parent=game
            char.Parent=tmp
            _invClone=_invOldRoot:Clone(); _invClone.Parent=char
            _invOldRoot.Parent=Workspace.CurrentCamera
            _invClone.CFrame=_invOldRoot.CFrame; char.PrimaryPart=_invClone
            char.Parent=Workspace
            for _,v in pairs(char:GetDescendants()) do
                if v:IsA("Weld") or v:IsA("Motor6D") then
                    if v.Part0==_invOldRoot then v.Part0=_invClone end
                    if v.Part1==_invOldRoot then v.Part1=_invClone end
                end
            end
            tmp:Destroy(); return true
        end
        return false
    end
    local function _invRevertClone()
        local char=player.Character
        if not _invOldRoot or not _invOldRoot:IsDescendantOf(Workspace) or not char or char.Humanoid.Health<=0 then return end
        local tmp=Instance.new("Model"); tmp.Parent=game
        char.Parent=tmp
        _invOldRoot.Parent=char; char.PrimaryPart=_invOldRoot
        char.Parent=Workspace; _invOldRoot.CanCollide=true
        for _,v in pairs(char:GetDescendants()) do
            if v:IsA("Weld") or v:IsA("Motor6D") then
                if v.Part0==_invClone then v.Part0=_invOldRoot end
                if v.Part1==_invClone then v.Part1=_invOldRoot end
            end
        end
        if _invClone then local p=_invClone.CFrame; _invClone:Destroy(); _invClone=nil; _invOldRoot.CFrame=p end
        _invOldRoot=nil
        if char and char.Humanoid then char.Humanoid.HipHeight=_invHip end
        _invClearGhosts()
    end
    local function _invAnimTrick()
        local char=player.Character
        if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health>0 then
            local anim=Instance.new("Animation")
            anim.AnimationId="http://www.roblox.com/asset/?id=18537363391"
            local hum=char.Humanoid
            local animator=hum:FindFirstChild("Animator") or Instance.new("Animator",hum)
            local track=animator:LoadAnimation(anim)
            track.Priority=Enum.AnimationPriority.Action4
            track:Play(0,1,0); anim:Destroy()
            table.insert(_invTracks,track)
            track.Stopped:Connect(function() if _invAnim then _invAnimTrick() end end)
            task.delay(0,function()
                track.TimePosition=0.7
                task.delay(0.3,function() if track then track:AdjustSpeed(math.huge) end end)
            end)
        end
    end
    _invTurnOff = function()
        _invClearGhosts()
        if not _invAnim then return end
        local char=player.Character
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        _invAnim=false; _invEnabled=false; _iSet("Invisible Steal",false); _invSyncBtn(false)
        for _,t in pairs(_invTracks) do pcall(function() t:Stop(0) end) end
        _invTracks={}
        if _invConn then _invConn:Disconnect(); _invConn=nil end
        for _,c in ipairs(_invFolderConns) do if c then c:Disconnect() end end
        _invFolderConns={}
        _invRevertClone(); _invClearGhosts()
        if hum then
            pcall(function()
                local animator=hum:FindFirstChildOfClass("Animator")
                if animator then
                    for _,track in ipairs(animator:GetPlayingAnimationTracks()) do
                        if track.Priority==Enum.AnimationPriority.Action4 or track.Priority==Enum.AnimationPriority.Action3 then track:Stop(0) end
                    end
                end
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                task.defer(function() if hum and hum.Parent then hum:ChangeState(Enum.HumanoidStateType.Running) end end)
            end)
        end
        _invCooldown=tick()
    end
    _invTurnOn = function()
        if _invAnim then return end
        local char=player.Character; if not char then return end
        local hum=char:FindFirstChildOfClass("Humanoid"); if not hum then return end
        _invAnim=true; _invEnabled=true; _iSet("Invisible Steal",true); _invSyncBtn(true)
        _invTracks={}; _invRemoveFolders()
        local success=_invDoClone()
        if success then
            task.wait(0.05); _invAnimTrick()
            task.delay(1,function()
                if _invEnabled and not _wsState.enabled and InvCfg.WalkSpeedEnabled then _wsSetEnabled(true) end
            end)
            local lastSetPosition=nil; local skipFrames=5
            _invConn=RunService.PreSimulation:Connect(function()
                if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health>0 and _invOldRoot then
                    local root=char.PrimaryPart or char:FindFirstChild("HumanoidRootPart")
                    if root then
                        if skipFrames>0 then skipFrames=skipFrames-1; lastSetPosition=nil
                        elseif lastSetPosition and not _invErrOrb then
                            local jumpDist=(_invOldRoot.Position-lastSetPosition).Magnitude
                            if jumpDist>6 and not RecoveryInProgress and player:GetAttribute("Stealing") then
                                lastSetPosition=nil; _invCreateGhost(_invOldRoot.Position)
                                if InvCfg.AutoRecoverLagback then
                                    RecoveryInProgress=true
                                    task.spawn(function()
                                        _invTurnOff(); task.wait(0.6)
                                        if player:GetAttribute("Stealing") then _invTurnOn() end
                                        RecoveryInProgress=false
                                    end)
                                end
                            end
                        end
                        if _invClone then _invClone.CanCollide=true end
                        if _invOldRoot and _invOldRoot.Parent then
                            for _,c in pairs(_invOldRoot:GetChildren()) do
                                if c:IsA("Attachment") or c:IsA("Beam") then c:Destroy() end
                            end
                            local sa=((_G.SinkSliderValue or InvCfg.SinkSliderValue) or 6.5)*0.5
                            local cf=root.CFrame-Vector3.new(0,sa,0)
                            _invOldRoot.CFrame=cf*CFrame.Angles(math.rad((_G.InvisStealAngle or InvCfg.InvisStealAngle) or 213.5),0,0)
                            _invOldRoot.AssemblyLinearVelocity=root.AssemblyLinearVelocity
                            _invOldRoot.CanCollide=false
                            lastSetPosition=_invOldRoot.Position
                        end
                    end
                end
            end)
        else
            -- clone failed, revert flags
            _invAnim=false; _invEnabled=false; _iSet("Invisible Steal",false); _invSyncBtn(false)
        end
    end
    local function _invForceToggle()
        if (tick()-_invCooldown)<0.3 then return end
        if _invAnim then _invTurnOff() else _invTurnOn() end
    end
    player.CharacterAdded:Connect(function()
        task.wait(0.1); _invClearGhosts()
        RecoveryInProgress=false
        pcall(function() for _,c in pairs(Workspace.CurrentCamera:GetChildren()) do if c:IsA("BasePart") and c.Name=="HumanoidRootPart" then c:Destroy() end end end)
        if _invOldRoot then pcall(function() _invOldRoot:Destroy() end); _invOldRoot=nil end
        if _invClone then pcall(function() _invClone:Destroy() end); _invClone=nil end
        _invAnim=false; _invEnabled=false; _iSet("Invisible Steal",false); _invSyncBtn(false)
    end)
    -- Auto Invis During Steal (logic from standalone)
    task.spawn(function()
        local wasStealingForInvis = false
        local autoEnabledInvis = false
        task.wait(1)
        while task.wait(0.15) do
            if not InvCfg.AutoInvisDuringSteal then
                wasStealingForInvis = false
                autoEnabledInvis = false
            else
                local isStealing = player:GetAttribute("Stealing")
                if isStealing and not wasStealingForInvis then
                    if not _invEnabled then
                        task.defer(function()
                            if player:GetAttribute("Stealing") and not _invEnabled then
                                pcall(_invForceToggle)
                                autoEnabledInvis = true
                            end
                        end)
                    end
                end
                if not isStealing and autoEnabledInvis and _invEnabled then
                    task.wait(0.3)
                    if not player:GetAttribute("Stealing") then
                        pcall(_invForceToggle)
                        autoEnabledInvis = false
                    end
                end
                wasStealingForInvis = isStealing
            end
        end
    end)

    -- ── GUI using UILib (same as Von TP) ─────────────────────────────
    -- ── Custom INVIS STEAL panel (diseño como foto) ──────────────────
    task.spawn(function()
        local PlayerGui2 = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui")
        local iScrn = Instance.new("ScreenGui")
        iScrn.Name = "VonInvisStealGui"
        iScrn.ResetOnSpawn = false
        iScrn.DisplayOrder = 9999
        iScrn.IgnoreGuiInset = true
        iScrn.Parent = PlayerGui2

        local iC = UILib and UILib.Theme or {}
        local iBG     = Color3.fromRGB(18,16,28)
        local iSURF   = Color3.fromRGB(26,23,40)
        local iACCENT = Color3.fromRGB(80,200,80)
        local iACCOFF = Color3.fromRGB(50,50,60)
        local iTEXT   = Color3.fromRGB(235,232,245)
        local iDIM    = Color3.fromRGB(130,125,150)
        local iSTROKE = Color3.fromRGB(50,45,70)
        local iFONT   = Enum.Font.GothamMedium
        local iFONTB  = Enum.Font.GothamBold
        local iW      = 220

        local function iCorner(o,r) local c=Instance.new("UICorner",o); c.CornerRadius=UDim.new(0,r or 8) end
        local function iStroke(o,t,col) local s=Instance.new("UIStroke",o); s.Thickness=t or 1; s.Color=col or iSTROKE; s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border end

        local iMain = Instance.new("Frame", iScrn)
        iMain.Name = "InvisStealMain"
        iMain.Size = UDim2.fromOffset(iW, 10)
        iMain.AutomaticSize = Enum.AutomaticSize.Y
        iMain.BackgroundColor3 = iBG
        iMain.BorderSizePixel = 0
        iMain.Position = (InvCfg.GuiX and InvCfg.GuiY and tonumber(InvCfg.GuiX))
            and UDim2.fromOffset(tonumber(InvCfg.GuiX), tonumber(InvCfg.GuiY))
            or  UDim2.fromOffset(200, 140)
        iCorner(iMain, 10)
        iStroke(iMain, 1.5, iSTROKE)

        -- Header/drag
        local iHead = Instance.new("Frame", iMain)
        iHead.Size = UDim2.new(1,0,0,30)
        iHead.BackgroundColor3 = iSURF
        iHead.BorderSizePixel = 0
        iCorner(iHead, 10)
        local iHeadFill = Instance.new("Frame", iHead)
        iHeadFill.Size = UDim2.new(1,0,0.5,0)
        iHeadFill.Position = UDim2.new(0,0,0.5,0)
        iHeadFill.BackgroundColor3 = iSURF
        iHeadFill.BorderSizePixel = 0
        local iTitle = Instance.new("TextLabel", iHead)
        iTitle.Size = UDim2.new(1,-10,1,0)
        iTitle.Position = UDim2.fromOffset(10,0)
        iTitle.BackgroundTransparency = 1
        iTitle.Text = "INVIS STEAL  << drag"
        iTitle.Font = iFONTB; iTitle.TextSize = 11
        iTitle.TextColor3 = iDIM
        iTitle.TextXAlignment = Enum.TextXAlignment.Left

        -- Drag (mismo sistema que TP+Steal, Steal Target, Admin Panel, etc.)
        local iDragInput, iDragStart, iStartPos
        local iDragging = false
        local function iStopDrag()
            if not iDragging then return end
            iDragging = false; iDragInput = nil
            InvCfg.GuiX = math.floor(iMain.AbsolutePosition.X)
            InvCfg.GuiY = math.floor(iMain.AbsolutePosition.Y)
            _invSave(InvCfg)
        end
        iHead.InputBegan:Connect(function(inp)
            if Config.UILocked then return end
            if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
                iDragging = true
                iDragStart = inp.Position
                iStartPos  = iMain.Position
                iDragInput = inp
                local conn
                conn = inp.Changed:Connect(function()
                    if inp.UserInputState == Enum.UserInputState.End then
                        if conn then conn:Disconnect() end
                        iStopDrag()
                    end
                end)
            end
        end)
        iHead.InputEnded:Connect(function(inp)
            if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
                iStopDrag()
            end
        end)
        iHead.InputChanged:Connect(function(inp)
            if inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch then
                iDragInput = inp
            end
        end)
        UIS.InputEnded:Connect(function(inp)
            if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
                iStopDrag()
            end
        end)
        UIS.InputChanged:Connect(function(inp)
            if Config.UILocked then iDragging = false; return end
            if iDragging and (inp == iDragInput or inp.UserInputType == Enum.UserInputType.MouseMovement) then
                local d = inp.Position - iDragStart
                iMain.Position = UDim2.new(iStartPos.X.Scale, iStartPos.X.Offset + d.X, iStartPos.Y.Scale, iStartPos.Y.Offset + d.Y)
            end
        end)

        -- Content
        local iCont = Instance.new("Frame", iMain)
        iCont.Size = UDim2.new(1,0,0,0)
        iCont.Position = UDim2.fromOffset(0,30)
        iCont.BackgroundTransparency = 1
        iCont.AutomaticSize = Enum.AutomaticSize.Y
        iCont.BorderSizePixel = 0
        local iLayout = Instance.new("UIListLayout", iCont)
        iLayout.Padding = UDim.new(0,4)
        iLayout.SortOrder = Enum.SortOrder.LayoutOrder
        local iPad = Instance.new("UIPadding", iCont)
        iPad.PaddingLeft=UDim.new(0,8); iPad.PaddingRight=UDim.new(0,8)
        iPad.PaddingTop=UDim.new(0,6);  iPad.PaddingBottom=UDim.new(0,8)

        -- Helper: big green toggle button
        local function makeBigToggle(parent, labelOn, labelOff, initState, lo, onChange)
            local btn = Instance.new("TextButton", parent)
            btn.Size = UDim2.new(1,0,0,32)
            btn.LayoutOrder = lo
            btn.BorderSizePixel = 0
            btn.AutoButtonColor = false
            btn.Font = iFONTB; btn.TextSize = 12
            btn.TextColor3 = Color3.new(1,1,1)
            iCorner(btn, 7)
            local state = initState
            local function refresh()
                btn.Text = state and labelOn or labelOff
                btn.BackgroundColor3 = state and iACCENT or iACCOFF
            end
            refresh()
            btn.MouseButton1Click:Connect(function()
                state = not state
                refresh()
                pcall(onChange, state)
            end)
            -- expose setter
            return btn, function(v) state=v; refresh() end
        end

        -- Helper: slider row with label + value display
        local function makeSlider(parent, label, minV, maxV, step, initV, fmt, lo, onChange)
            local row = Instance.new("Frame", parent)
            row.Size = UDim2.new(1,0,0,54)
            row.BackgroundTransparency = 1
            row.LayoutOrder = lo

            local lbl = Instance.new("TextLabel", row)
            lbl.Size = UDim2.new(1,0,0,18)
            lbl.BackgroundTransparency = 1
            lbl.Text = label .. ":  " .. string.format(fmt, initV)
            lbl.Font = iFONTB; lbl.TextSize = 11
            lbl.TextColor3 = iDIM
            lbl.TextXAlignment = Enum.TextXAlignment.Left

            local track = Instance.new("Frame", row)
            track.Size = UDim2.new(1,0,0,8)
            track.Position = UDim2.fromOffset(0,22)
            track.BackgroundColor3 = iSURF
            track.BorderSizePixel = 0
            iCorner(track, 4); iStroke(track, 1, iSTROKE)

            local fill = Instance.new("Frame", track)
            fill.BackgroundColor3 = iACCENT
            fill.BorderSizePixel = 0
            iCorner(fill, 4)

            local knob = Instance.new("Frame", track)
            knob.Size = UDim2.fromOffset(14,14)
            knob.AnchorPoint = Vector2.new(0.5,0.5)
            knob.BackgroundColor3 = Color3.new(1,1,1)
            knob.BorderSizePixel = 0
            iCorner(knob, 7)

            local val = initV
            local function setPct(pct)
                pct = math.clamp(pct,0,1)
                local raw = minV + pct*(maxV-minV)
                val = math.floor(raw/step+0.5)*step
                val = math.clamp(val,minV,maxV)
                fill.Size = UDim2.new(pct,0,1,0)
                knob.Position = UDim2.new(pct,0,0.5,0)
                lbl.Text = label .. ":  " .. string.format(fmt, val)
                pcall(onChange, val)
            end
            setPct((initV-minV)/(maxV-minV))

            local sDrag = false
            track.InputBegan:Connect(function(inp)
                if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
                    sDrag=true
                    local relX=(inp.Position.X-track.AbsolutePosition.X)/track.AbsoluteSize.X
                    setPct(relX)
                end
            end)
            UIS.InputChanged:Connect(function(inp)
                if not sDrag then return end
                if inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch then
                    local relX=(inp.Position.X-track.AbsolutePosition.X)/track.AbsoluteSize.X
                    setPct(relX)
                end
            end)
            UIS.InputEnded:Connect(function(inp)
                if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then sDrag=false end
            end)

            -- expose value setter
            return row, function(v)
                val=v; setPct((v-minV)/(maxV-minV))
            end
        end

        -- ── INVIS toggle
        local _invBtn, _setInvBtn = makeBigToggle(iCont,
            "INVIS: ON", "INVIS: OFF", _invEnabled, 1,
            function(v)
                if v and not _invAnim then pcall(_invTurnOn)
                else pcall(_invTurnOff) end
            end)
        _setInvBtnRef = _setInvBtn

        -- ── WALKSPEED toggle
        local _wsBtn, _setWsBtn = makeBigToggle(iCont,
            "WALKSPEED: ON", "WALKSPEED: OFF", InvCfg.WalkSpeedEnabled, 2,
            function(v) _wsSetEnabled(v); _invSave(InvCfg) end)
        -- Expose setter so keybind can update the button visual
        _G._SXE_InvWsSetEnabled = function(en)
            _wsSetEnabled(en)
            _setWsBtn(en)
            _invSave(InvCfg)
        end
        _G._SXE_InvWsGetEnabled = function() return _wsState.enabled end

        -- ── AUTO INVIS toggle
        makeBigToggle(iCont,
            "AUTO INVIS: ON", "AUTO INVIS: OFF", InvCfg.AutoInvisDuringSteal, 3,
            function(v) InvCfg.AutoInvisDuringSteal=v; _iSet("Auto Invis During Steal",v); _invSave(InvCfg) end)

        -- ── AUTO RECOVER toggle
        makeBigToggle(iCont,
            "AUTO RECOVER: ON", "AUTO RECOVER: OFF", InvCfg.AutoRecoverLagback, 4,
            function(v) InvCfg.AutoRecoverLagback=v; _iSet("Auto Recover Lagback",v); _invSave(InvCfg) end)

        -- ── Helper: +/- stepper row ─────────────────────────────────
        local function makeStepRow(parent, label, min, max, step, initVal, fmt, lo, onChange)
            local row = Instance.new("Frame", parent)
            row.Size = UDim2.new(1,0,0,32); row.BackgroundTransparency=1; row.LayoutOrder=lo
            local lbl = Instance.new("TextLabel", row)
            lbl.Size=UDim2.new(0.38,0,1,0); lbl.BackgroundTransparency=1
            lbl.Text=label; lbl.Font=iFONT; lbl.TextSize=11
            lbl.TextColor3=iTEXT; lbl.TextXAlignment=Enum.TextXAlignment.Left
            local val = initVal
            local valLbl = Instance.new("TextLabel", row)
            valLbl.Size=UDim2.new(0.28,0,1,0); valLbl.Position=UDim2.new(0.36,0,0,0)
            valLbl.BackgroundTransparency=1; valLbl.Font=iFONTB; valLbl.TextSize=12
            valLbl.TextColor3=Color3.new(1,1,1); valLbl.TextXAlignment=Enum.TextXAlignment.Center
            valLbl.Text=string.format(fmt, val)
            local function mkBtn(txt, xPos, delta)
                local b = Instance.new("TextButton", row)
                b.Size=UDim2.new(0,28,0,24); b.Position=UDim2.new(xPos,0,0.5,-12)
                b.BackgroundColor3=iACCENT; b.BorderSizePixel=0
                b.Font=iFONTB; b.TextSize=14; b.TextColor3=Color3.new(1,1,1)
                b.Text=txt; b.AutoButtonColor=false; iCorner(b,6)
                local function fire()
                    val=math.clamp(val+delta, min, max)
                    valLbl.Text=string.format(fmt, val); onChange(val)
                end
                b.MouseButton1Click:Connect(fire)
                b.MouseButton1Down:Connect(function()
                    task.spawn(function()
                        task.wait(0.35)
                        while b:IsMouseOver() do fire(); task.wait(0.08) end
                    end)
                end)
            end
            mkBtn("-", 0.66, -step); mkBtn("+", 0.84, step)
            return row, function(v) val=math.clamp(v,min,max); valLbl.Text=string.format(fmt,val) end
        end

        -- ── Rotation +/- ─────────────────────────────────────────────
        local _, setRotValue = makeStepRow(iCont,
            "Rotation", 0, 360, 0.5,
            InvCfg.InvisStealAngle or 213.5, "%.1f", 5,
            function(v) InvCfg.InvisStealAngle=v; _invSave(InvCfg) end)

        -- ── Depth +/- ────────────────────────────────────────────────
        makeStepRow(iCont, "Depth", 0, 18, 0.1,
            InvCfg.SinkSliderValue or 6.5, "%.1f", 6,
            function(v) InvCfg.SinkSliderValue=v; _invSave(InvCfg) end)

        -- ── WalkSpeed +/- ────────────────────────────────────────────
        makeStepRow(iCont, "WalkSpeed", 15, 50, 1,
            InvCfg.WalkSpeedValue or 27, "%.0f", 7,
            function(v) _wsSetValue(v); _invSave(InvCfg) end)

        -- ── Quick rotation buttons (180° / 220°) — below the steppers ─
        local qRow = Instance.new("Frame", iCont)
        qRow.Size=UDim2.new(1,0,0,28); qRow.BackgroundTransparency=1; qRow.LayoutOrder=8
        local qL=Instance.new("UIListLayout",qRow)
        qL.FillDirection=Enum.FillDirection.Horizontal; qL.Padding=UDim.new(0,6)
        qL.SortOrder=Enum.SortOrder.LayoutOrder
        for qi, qv in ipairs({180, 220}) do
            local qBtn=Instance.new("TextButton",qRow)
            qBtn.Size=UDim2.new(0.5,-3,1,0); qBtn.BackgroundColor3=iACCENT
            qBtn.BorderSizePixel=0; qBtn.Font=iFONTB; qBtn.TextSize=12
            qBtn.TextColor3=Color3.new(1,1,1); qBtn.Text=qv.."°"
            qBtn.AutoButtonColor=false; qBtn.LayoutOrder=qi; iCorner(qBtn,7)
            qBtn.MouseButton1Click:Connect(function()
                setRotValue(qv); InvCfg.InvisStealAngle=qv; _invSave(InvCfg)
            end)
        end

        -- ── Toggle key now lives in Actions panel ─────────────────────
        local _invKey = Enum.KeyCode[InvCfg.InvisKey or "I"] or Enum.KeyCode.I
        _G._invGetKey = function() return _invKey end
        _G._invSetKey = function(kc)
            _invKey=kc; InvCfg.InvisKey=kc.Name; _invSave(InvCfg)
            if _actKeys then _actKeys.InvisSteal=kc end
        end
        task.defer(function()
            if _actKeys then _actKeys.InvisSteal=_invKey end
        end)
        -- Still need input listener for the key
        UIS.InputBegan:Connect(function(inp,gp)
            if gp then return end
            if inp.UserInputType~=Enum.UserInputType.Keyboard then return end
            if inp.KeyCode==_invKey then pcall(_invForceToggle) end
        end)
    end)

    _G._invForceToggle = _invForceToggle
    print("[Von] Wallah Invisible loaded.")
    _G.toggleInvisibleSteal = _invForceToggle
    _G.invisibleStealEnabled = false
    print("[Von] Wallah Invisible loaded.")

    -- ── FIX: Brainrot visible mientras está sostenido ────────────────
    -- LocalTransparencyModifier es reseteado por el engine cada frame cuando
    -- el character sostiene un tool, por eso el one-shot no basta.
    -- Solución: loop RenderStepped que fuerza LTM=0 en el tool equipado
    -- actualmente, siempre que no sea el carpet ni el cloner.

    local CARPET_NAMES = {
        ["Flying Carpet"] = true,
        ["Quantum Cloner"] = true,
    }

    local _brainrotLoopConn = nil

    local function _forceToolVisible(tool)
        if not tool or not tool:IsA("Tool") then return end
        pcall(function()
            for _, part in ipairs(tool:GetDescendants()) do
                if part:IsA("BasePart") or part:IsA("UnionOperation") or part:IsA("MeshPart") then
                    part.LocalTransparencyModifier = 0
                    if part.Transparency >= 0.99 then
                        part.Transparency = 0
                    end
                end
            end
            local handle = tool:FindFirstChild("Handle")
            if handle and handle:IsA("BasePart") then
                handle.LocalTransparencyModifier = 0
                if handle.Transparency >= 0.99 then
                    handle.Transparency = 0
                end
            end
        end)
    end

    local function _startBrainrotVisLoop()
        if _brainrotLoopConn then return end
        _brainrotLoopConn = RunService.RenderStepped:Connect(function()
            local char = player.Character
            if not char then return end
            -- Buscar el tool actualmente equipado (hijo del character, no del backpack)
            for _, child in ipairs(char:GetChildren()) do
                if child:IsA("Tool") and not CARPET_NAMES[child.Name] then
                    _forceToolVisible(child)
                end
            end
        end)
    end

    local function _stopBrainrotVisLoop()
        if _brainrotLoopConn then
            _brainrotLoopConn:Disconnect()
            _brainrotLoopConn = nil
        end
    end

    -- Arrancar el loop al cargar y re-arrancarlo en cada respawn
    _startBrainrotVisLoop()
    player.CharacterAdded:Connect(function()
        task.wait(0.1)
        _stopBrainrotVisLoop()
        _startBrainrotVisLoop()
    end)
    -- ─────────────────────────────────────────────────────────────────
end
selectedTargetUID = nil
manuallySelectedUID = Config.StealTargetUID
if manuallySelectedUID then selectedTargetUID = manuallySelectedUID end
-- Green circle marker around selected brainrot in the world
local _targetMarkParts = {}
local _targetMarkConn = nil
local _targetMarkUID = nil

function _clearTargetMark()
    for _, p in ipairs(_targetMarkParts) do
        pcall(function() if p and p.Parent then p:Destroy() end end)
    end
    _targetMarkParts = {}
    if _targetMarkConn then
        pcall(function() _targetMarkConn:Disconnect() end)
        _targetMarkConn = nil
    end
    _targetMarkUID = nil
end

function _getTargetWorldPos(pet)
    if not pet then return nil end
    local ad = pet.animalData or { plot = pet.plot, slot = pet.slot }
    local adornee = findAdorneeGlobal and findAdorneeGlobal(ad)
    if adornee then
        if adornee:IsA("BasePart") then return adornee.Position end
        local ok, cf = pcall(function() return adornee:GetPivot() end)
        if ok and cf then return cf.Position end
    end
    local plots = Workspace:FindFirstChild("Plots")
    local plot = plots and plots:FindFirstChild(tostring(pet.plot or (ad and ad.plot)))
    if not plot then return nil end
    local podiums = plot:FindFirstChild("AnimalPodiums")
    local podium = podiums and podiums:FindFirstChild(tostring(pet.slot or (ad and ad.slot)))
    if podium then
        local base = podium:FindFirstChild("Base")
        local spawn = base and base:FindFirstChild("Spawn")
        if spawn and spawn:IsA("BasePart") then return spawn.Position end
        if base then
            local part = base:FindFirstChildWhichIsA("BasePart")
            if part then return part.Position end
        end
        local ok, cf = pcall(function() return podium:GetPivot() end)
        if ok and cf then return cf.Position end
    end
    return nil
end

function _makeRingPart(pos, radius, height, color, transparency)
    local p = Instance.new("Part")
    p.Name = "SXE_TargetRing"
    p.Shape = Enum.PartType.Cylinder
    p.Size = Vector3.new(height, radius * 2, radius * 2)
    p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Material = Enum.Material.Neon
    p.Color = color
    p.Transparency = transparency
    p.Parent = Workspace
    return p
end

function showTargetMark(pet)
    _clearTargetMark()
    if not pet then return end
    local pos = _getTargetWorldPos(pet)
    if not pos then
        -- retry shortly (podium may not be streamed yet)
        task.delay(0.35, function()
            if getStealTargetUID and getStealTargetUID() == (pet.uid or _targetMarkUID) then
                local p2 = _getTargetWorldPos(pet)
                if p2 then
                    -- recursive call without infinite loop: set uid first
                    _targetMarkUID = pet.uid
                    local base = p2 + Vector3.new(0, 0.15, 0)
                    local green = Color3.fromRGB(200, 255, 0)
                    table.insert(_targetMarkParts, _makeRingPart(base, 4.2, 0.25, green, 0.25))
                    table.insert(_targetMarkParts, _makeRingPart(base + Vector3.new(0, 0.05, 0), 3.4, 0.18, green, 0.45))
                    -- highlight podium model if possible
                    pcall(function()
                        local ad = pet.animalData or { plot = pet.plot, slot = pet.slot }
                        local plots = Workspace:FindFirstChild("Plots")
                        local plot = plots and plots:FindFirstChild(tostring(ad.plot))
                        local podiums = plot and plot:FindFirstChild("AnimalPodiums")
                        local podium = podiums and podiums:FindFirstChild(tostring(ad.slot))
                        if podium then
                            local hl = Instance.new("Highlight")
                            hl.Name = "SXE_TargetHL"
                            hl.FillColor = green
                            hl.OutlineColor = green
                            hl.FillTransparency = 0.75
                            hl.OutlineTransparency = 0
                            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                            hl.Adornee = podium
                            hl.Parent = podium
                            table.insert(_targetMarkParts, hl)
                        end
                    end)
                    local t0 = os.clock()
                    _targetMarkConn = RunService.Heartbeat:Connect(function()
                        if os.clock() - t0 > 120 then _clearTargetMark() return end
                        local np = _getTargetWorldPos(pet)
                        if not np then return end
                        for _, part in ipairs(_targetMarkParts) do
                            if part and part:IsA("BasePart") then
                                local y = part.Position.Y
                                part.CFrame = CFrame.new(np.X, y, np.Z) * CFrame.Angles(0, 0, math.rad(90))
                            end
                        end
                    end)
                end
            end
        end)
        return
    end
    _targetMarkUID = pet.uid
    local base = pos + Vector3.new(0, 0.15, 0)
    local green = Color3.fromRGB(200, 255, 0)
    -- double ring for visibility
    table.insert(_targetMarkParts, _makeRingPart(base, 4.2, 0.25, green, 0.25))
    table.insert(_targetMarkParts, _makeRingPart(base + Vector3.new(0, 0.05, 0), 3.4, 0.18, green, 0.45))
    -- green highlight on podium
    pcall(function()
        local ad = pet.animalData or { plot = pet.plot, slot = pet.slot }
        local plots = Workspace:FindFirstChild("Plots")
        local plot = plots and plots:FindFirstChild(tostring(ad.plot))
        local podiums = plot and plot:FindFirstChild("AnimalPodiums")
        local podium = podiums and podiums:FindFirstChild(tostring(ad.slot))
        if podium then
            local hl = Instance.new("Highlight")
            hl.Name = "SXE_TargetHL"
            hl.FillColor = green
            hl.OutlineColor = green
            hl.FillTransparency = 0.75
            hl.OutlineTransparency = 0
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Adornee = podium
            hl.Parent = podium
            table.insert(_targetMarkParts, hl)
        end
    end)
    local t0 = os.clock()
    _targetMarkConn = RunService.Heartbeat:Connect(function()
        if os.clock() - t0 > 120 then _clearTargetMark() return end
        local np = _getTargetWorldPos(pet)
        if not np then return end
        for _, part in ipairs(_targetMarkParts) do
            if part and part:IsA("BasePart") then
                local y = part.Position.Y
                part.CFrame = CFrame.new(np.X, y, np.Z) * CFrame.Angles(0, 0, math.rad(90))
            end
        end
    end)
end

_G.SXE_ShowTargetMark = showTargetMark
_G.SXE_ClearTargetMark = _clearTargetMark

local function saveStealTarget(uid)
    Config.StealTargetUID = uid
    manuallySelectedUID = uid
    selectedTargetUID = uid
    SaveConfig()
    -- green circle on selected brainrot
    local pet = nil
    if SharedState.SelectedPetData and SharedState.SelectedPetData.uid == uid then
        pet = SharedState.SelectedPetData
    else
        for _, p in ipairs(get_all_pets()) do
            if p.uid == uid then pet = p; break end
        end
    end
    if pet then
        task.defer(function() pcall(showTargetMark, pet) end)
    end
end
local function clearStealTarget()
    Config.StealTargetUID = nil
    manuallySelectedUID = nil
    selectedTargetUID = nil
    SharedState.SelectedPetData = nil
    SaveConfig()
    pcall(_clearTargetMark)
end
local function getStealTargetUID()
    return manuallySelectedUID or selectedTargetUID or (SharedState.SelectedPetData and (SharedState.SelectedPetData.uid or (SharedState.SelectedPetData.plot and SharedState.SelectedPetData.slot and (SharedState.SelectedPetData.plot.."_"..tostring(SharedState.SelectedPetData.slot))))) or Config.StealTargetUID
end
local function findPetByUID(pets, uid)
    if not uid then return nil end
    for _, pet in ipairs(pets) do
        if not pet.conveyor and pet.plot and pet.slot then
            if (pet.plot .. "_" .. tostring(pet.slot)) == uid then return pet end
        end
    end
    return nil
end
function setStealMode(mode)
    Config.StealMode = mode
    Config.StealHighest = (mode == "Highest")
    Config.StealPriority = (mode == "Priority")
    Config.StealNearest = (mode == "Nearest")
    SaveConfig()
    setToggle("Steal Highest", Config.StealHighest)
    setToggle("Steal Priority", Config.StealPriority)
    setToggle("Steal Nearest", Config.StealNearest)
end
function get_all_pets()
    local out = {}
    for _, a in ipairs(SharedState.AllAnimalsCache or {}) do
        if a.plot and a.slot then
            out[#out + 1] = {
                uid = a.plot .. "_" .. tostring(a.slot),
                petName = a.name or a.index,
                name = a.name or a.index,
                mpsValue = a.genValue or a.mpsValue or a.mps or 0,
                gen = a.genValue or a.mpsValue or 0,
                genText = a.genText,
                mutation = a.mutation,
                plot = a.plot,
                slot = a.slot,
                owner = a.owner,
                animalData = { plot = a.plot, slot = a.slot, name = a.name or a.index },
            }
        end
    end
    return out
end
local _adorneeCache = setmetatable({}, {__mode="v"})
local _adorneeCacheAt = {}
function findAdorneeGlobal(animalData)
    if not animalData then return nil end
    local _ck = tostring(animalData.plot) .. "_" .. tostring(animalData.slot)
    local _c = _adorneeCache[_ck]
    if _c and _c.Parent and (os.clock() - (_adorneeCacheAt[_ck] or 0)) < 2 then return _c end
    local plot = Workspace:FindFirstChild("Plots") and Workspace.Plots:FindFirstChild(animalData.plot)
    if plot then
        local podiums = plot:FindFirstChild("AnimalPodiums")
        if podiums then
            local podium = podiums:FindFirstChild(animalData.slot)
            if podium then
                local base = podium:FindFirstChild("Base")
                if base then
                    local spawn = base:FindFirstChild("Spawn")
                    if spawn then _adorneeCache[_ck]=spawn; _adorneeCacheAt[_ck]=os.clock(); return spawn end
                    local _r = base:FindFirstChildWhichIsA("BasePart") or base
                    _adorneeCache[_ck]=_r; _adorneeCacheAt[_ck]=os.clock(); return _r
                end
            end
        end
    end
    return nil
end
corner = function(o,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r); c.Parent=o; return c end
tw = function(o,p,t) TweenService:Create(o,TweenInfo.new(t or 0.14,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),p):Play() end
addOutline = function(f) local o=Instance.new("UIStroke"); o.Color=Color3.fromRGB(50,45,70); o.Thickness=1; o.Transparency=0.3; o.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; o.Parent=f; return o end
function clearBody(body) for _,c in ipairs(body:GetChildren()) do if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end end end
makeDraggable = function(frame, handle, saveName)
    local dragging, dragOffset = false, Vector2.new(0, 0)
    local function stopDrag()
        if not dragging then return end
        dragging = false
        task.defer(function()
            frame.Position = UDim2.fromOffset(frameOffsetPos(frame))
            if saveName then rememberPosition(saveName, frame) end
        end)
    end
    handle.InputBegan:Connect(function(input)
        if Config.UILocked then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            local m = UIS:GetMouseLocation()
            local abs = frame.AbsolutePosition
            dragOffset = Vector2.new(m.X - abs.X, m.Y - abs.Y)
        end
    end)
    handle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            stopDrag()
        end
    end)
    handle.InputChanged:Connect(function(input) end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            stopDrag()
        end
    end)
    RunService.RenderStepped:Connect(function()
        if not dragging or Config.UILocked then return end
        local m = UIS:GetMouseLocation()
        frame.Position = UDim2.fromOffset(m.X - dragOffset.X, m.Y - dragOffset.Y)
    end)
    -- dummy UIS.InputChanged to keep existing call sites working
    UIS.InputChanged:Connect(function(input)
        if false then end
    end)
end
-- Resize grip. The old one was a big grey square that sat on top of the last row
-- of every panel; this is a discreet grip that lives
-- in the panel's bottom-right padding: invisible until you hover it, so it doesn't
-- cover a row, and it still writes the size to Config.sizes.
makeResizable = function(frame, minSize, panelName)
    if not frame then return end
    local min = minSize or UDim2.new(0, 120, 0, 100)
    local h = Instance.new("TextButton")
    h.Name = "ResizeGrip"
    h.Size = UDim2.new(0, 16, 0, 16)
    h.Position = UDim2.new(1, -16, 1, -16)
    h.BackgroundColor3 = Color3.fromRGB(120, 125, 140)
    h.BackgroundTransparency = 1
    h.BorderSizePixel = 0
    h.Text = "◢"
    h.TextColor3 = Color3.fromRGB(120, 125, 140)
    h.TextSize = 11
    h.TextTransparency = 0.65
    h.Font = Enum.Font.GothamBold
    h.AutoButtonColor = false
    h.Active = true
    h.ZIndex = 400
    h.Parent = frame
    h.MouseEnter:Connect(function() h.TextTransparency = 0 end)
    h.MouseLeave:Connect(function() h.TextTransparency = 0.65 end)

    local sizing, startPos, startSize = false, nil, nil
    local function stop()
        if not sizing then return end
        sizing = false
        if panelName then
            if not Config.sizes then Config.sizes = {} end
            Config.sizes[posKey(panelName)] = {x = frame.Size.X.Offset, y = frame.Size.Y.Offset}
            SaveConfig()
        end
    end
    h.InputBegan:Connect(function(input)
        if Config.UILocked then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            sizing = true
            startPos = UIS:GetMouseLocation()
            startSize = frame.AbsoluteSize
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            stop()
        end
    end)
    RunService.RenderStepped:Connect(function()
        if not sizing then return end
        if Config.UILocked then stop() return end
        local m = UIS:GetMouseLocation()
        frame.Size = UDim2.new(
            0, math.max(min.X.Offset, startSize.X + (m.X - startPos.X)),
            0, math.max(min.Y.Offset, startSize.Y + (m.Y - startPos.Y))
        )
    end)
end
function makeHeader(f,t,isMain,saveKey) local h=Instance.new("TextButton"); h.Size=UDim2.new(1,0,0,42); h.BackgroundTransparency=1; h.Text=""; h.AutoButtonColor=false; h.Parent=f
    local parts={}; for s in string.gmatch(t,"([^\n]+)") do table.insert(parts,s) end
    if isMain then local l=Instance.new("TextLabel"); l.Size=UDim2.new(1,-50,0,24); l.Position=UDim2.new(0,13,0,8); l.BackgroundTransparency=1; l.Text=parts[1] or "Hub Test"; l.TextColor3=Theme.Text; l.Font=Enum.Font.GothamBlack; l.TextSize=16; l.TextXAlignment=Enum.TextXAlignment.Left; l.Active=false; l.Parent=h
    else local l=Instance.new("TextLabel"); l.Size=UDim2.new(1,-58,0,16); l.Position=UDim2.new(0,12,0,7); l.BackgroundTransparency=1; l.Text=parts[1] or "Hub Test"; l.TextColor3=Color3.new(1,1,1); l.Font=Enum.Font.GothamBlack; l.TextSize=13; l.TextXAlignment=Enum.TextXAlignment.Center; l.Active=false; l.Parent=h
        local s=Instance.new("TextLabel"); s.Size=UDim2.new(1,-58,0,13); s.Position=UDim2.new(0,12,0,21); s.BackgroundTransparency=1; s.Text=parts[2] or ""; s.TextColor3=Color3.fromRGB(220,220,220); s.Font=Enum.Font.GothamMedium; s.TextSize=10; s.TextXAlignment=Enum.TextXAlignment.Center; s.Active=false; s.Parent=h end
    local d=Instance.new("Frame"); d.Size=UDim2.new(1,-24,0,1); d.Position=UDim2.new(0,12,0,40); d.BackgroundColor3=Color3.fromRGB(50,45,70); d.BackgroundTransparency=isMain and 0.5 or 0.3; d.BorderSizePixel=0; d.Parent=f
    -- collapse button
    local collapseBtn = Instance.new("TextButton")
    collapseBtn.Size = UDim2.new(0, 24, 0, 24)
    collapseBtn.Position = UDim2.new(1, -28, 0, 9)
    collapseBtn.BackgroundColor3 = Theme.SoftButton
    collapseBtn.BackgroundTransparency = 0.3
    collapseBtn.Text = "▼"
    collapseBtn.TextColor3 = Theme.AccentLight
    collapseBtn.Font = Enum.Font.GothamBold
    collapseBtn.TextSize = 10
    collapseBtn.AutoButtonColor = false
    collapseBtn.ZIndex = 60
    collapseBtn.Parent = h
    corner(collapseBtn, 5)
    local _panelCollapsed = false
    local _panelFullSize = f.Size
    collapseBtn.MouseButton1Click:Connect(function()
        _panelCollapsed = not _panelCollapsed
        if _panelCollapsed then
            _panelFullSize = f.Size
            for _, child in ipairs(f:GetChildren()) do
                if child ~= h then child.Visible = false end
            end
            f.Size = UDim2.new(_panelFullSize.X.Scale, _panelFullSize.X.Offset, 0, h.Size.Y.Offset)
            collapseBtn.Text = "▶"
        else
            f.Size = _panelFullSize
            for _, child in ipairs(f:GetChildren()) do
                child.Visible = true
            end
            collapseBtn.Text = "▼"
        end
    end)
    makeDraggable(f,h,saveKey or t); return h end
function makeQuickPanel(t,size,pos,saveKey) local key=saveKey or t; local f=Instance.new("Frame"); f.Size=size; f.Position=pos; f.BackgroundColor3=Theme.Background; f.BackgroundTransparency=0.04; f.BorderSizePixel=0; f.ClipsDescendants=true; f.Parent=gui; f.Active=true; corner(f,12); addOutline(f); makeHeader(f,t,false,key); MakeBottomDragHandle(f,key)
    local body=Instance.new("ScrollingFrame"); body.Size=UDim2.new(1,-12,1,-50); body.Position=UDim2.new(0,6,0,46); body.BackgroundTransparency=1; body.BorderSizePixel=0; body.ScrollBarThickness=3; body.ScrollBarImageColor3=Theme.Accent; body.CanvasSize=UDim2.new(0,0,0,0); body.Active=true; body.Parent=f
    local lay=Instance.new("UIListLayout"); lay.Padding=UDim.new(0,6); lay.Parent=body
    lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() body.CanvasSize=UDim2.new(0,0,0,lay.AbsoluteContentSize.Y+10) end); 
    local sz = Config.sizes and (Config.sizes[posKey(key)] or Config.sizes[key] or Config.sizes[t])
    if sz then f.Size = UDim2.new(0, sz.x, 0, sz.y) end
    -- Drag and resize both save under the panel's key, so the panel has to be
    -- restored under that same key -- call sites used to pass a prettier name and
    -- silently miss what was saved.
    applySavedPosition(key, f)
    if not string.find(t, "Admin Command Panel") then makeResizable(f, UDim2.new(0, 120, 0, 100), key) end; return f,body end
-- Compact chrome for the panels that use the tight single-line style.
-- makeHeader always reserves 42px for a two-line title; these panels have a
-- one-line title, so that space is dead air above the first row. Shrinks the
-- header to 30px, drops the unused subtitle, and pulls the divider and body up
-- to meet it. Also strips the frame's outline for a flat edge.
function compactPanelChrome(frame, body)
    pcall(function()
        local hdr
        for _, ch in ipairs(frame:GetChildren()) do
            if ch:IsA("TextButton") and ch.Size == UDim2.new(1, 0, 0, 42) then hdr = ch break end
        end
        if hdr then
            hdr.Size = UDim2.new(1, 0, 0, 30)
            -- The panels use Sibling ZIndexBehavior and the body's cards draw at
            -- ZIndex 10-100, so a header left at the default 1 loses to them and
            -- the title reads as a faint smudge. Put the header on top.
            hdr.ZIndex = 300
            for _, ch in ipairs(hdr:GetChildren()) do
                if ch:IsA("TextLabel") then
                    if ch.Position.Y.Offset >= 20 then
                        ch:Destroy()
                    else
                        ch.Position = UDim2.new(0, 12, 0, 0)
                        ch.Size = UDim2.new(1, -46, 1, 0)
                        ch.TextSize = 13
                        ch.TextColor3 = Color3.fromRGB(255, 255, 255)
                        ch.TextTransparency = 0
                        ch.ZIndex = 301
                    end
                elseif ch:IsA("TextButton") then
                    ch.Size = UDim2.new(0, 20, 0, 20)
                    ch.Position = UDim2.new(1, -26, 0, 5)
                    ch.ZIndex = 301
                end
            end
            for _, ch in ipairs(frame:GetChildren()) do
                if ch:IsA("Frame") and ch.Size == UDim2.new(1, -24, 0, 1) then
                    ch.Position = UDim2.new(0, 12, 0, 29)
                end
            end
            if body then
                body.Position = UDim2.new(0, 6, 0, 34)
                body.Size = UDim2.new(1, -12, 1, -40)
            end
        end
        -- no outline: makeQuickPanel adds one via addOutline, which reads as a
        -- glow around the panel edge
        for _, ch in ipairs(frame:GetChildren()) do
            if ch:IsA("UIStroke") then ch:Destroy() end
        end
    end)
end
function makeSyncStateRow(parent,text,toggleName,callback)
    regToggle(toggleName,getToggle(toggleName))
    local row=Instance.new("Frame"); row.Size=UDim2.new(1,-4,0,34); row.BackgroundTransparency=1; row.Parent=parent
    local label=Instance.new("TextLabel"); label.Size=UDim2.new(1,-84,1,0); label.Position=UDim2.new(0,4,0,0); label.BackgroundTransparency=1; label.Text=text; label.TextColor3=Theme.Text; label.Font=Enum.Font.GothamSemibold; label.TextSize=12; label.TextXAlignment=Enum.TextXAlignment.Left; label.TextTruncate=Enum.TextTruncate.AtEnd; label.Parent=row
    local btn=Instance.new("TextButton"); btn.Name="WhiteTextBtn"; btn.Size=UDim2.new(0,72,0,30); btn.Position=UDim2.new(1,-74,0.5,-15); btn.TextColor3=Color3.new(1,1,1); btn.Font=Enum.Font.GothamBlack; btn.TextSize=12; btn.AutoButtonColor=false; btn.Parent=row; corner(btn,6)
    local function refresh(val) btn.BackgroundColor3=val and Theme.Green or Theme.ToggleOff2; btn.Text=val and "ON" or "OFF" end
    refresh(getToggle(toggleName)); onToggleChanged(toggleName,function(val) refresh(val) end)
    btn.MouseButton1Click:Connect(function() local nv=not getToggle(toggleName); setToggle(toggleName,nv); if callback then callback(nv) end end)
    return function(ns,fire) if typeof(ns)=="boolean" then setToggle(toggleName,ns); if fire~=false and callback then callback(ns) end end end, label
end
function makeQuickButton(parent,text,callback,bg) local b=Instance.new("TextButton"); b.Size=UDim2.new(1,-4,0,36); b.BackgroundColor3=bg or Theme.SoftButton; b.BackgroundTransparency=0.02; b.Text=text; b.TextColor3=Theme.Text; b.Font=Enum.Font.GothamBold; b.TextSize=13; b.AutoButtonColor=false; b.Parent=parent; corner(b,6)
    b.MouseEnter:Connect(function() tw(b,{BackgroundColor3=bg or Theme.SoftButtonHover},0.12) end); b.MouseLeave:Connect(function() tw(b,{BackgroundColor3=bg or Theme.SoftButton},0.12) end)
    b.MouseButton1Click:Connect(function() if callback then callback() end end); return b end
function makeQuickSlider(parent,text,min,max,default,callback,suffix,step) local holder=Instance.new("Frame"); holder.Size=UDim2.new(1,-4,0,50); holder.BackgroundTransparency=1; holder.Parent=parent
    step = step or 0.1
    local stepMult = math.max(1, math.floor((1 / step) + 0.001))
    local function roundVal(v) return math.floor(v * stepMult + 0.5) / stepMult end
    local label=Instance.new("TextLabel"); label.Size=UDim2.new(1,0,0,16); label.Position=UDim2.new(0,4,0,0); label.BackgroundTransparency=1; label.Text=text..": "..tostring(roundVal(default))..(suffix or ""); label.TextColor3=Theme.Text; label.Font=Enum.Font.GothamMedium; label.TextSize=10; label.TextXAlignment=Enum.TextXAlignment.Left; label.Parent=holder
    local bar=Instance.new("Frame"); bar.Size=UDim2.new(1,-10,0,6); bar.Position=UDim2.new(0,4,0,26); bar.BackgroundColor3=Theme.SliderBg; bar.BorderSizePixel=0; bar.Parent=holder; corner(bar,10)
    local fill=Instance.new("Frame"); fill.Size=UDim2.new(math.clamp((default-min)/(max-min),0,1),0,1,0); fill.BackgroundColor3=Theme.Accent; fill.BorderSizePixel=0; fill.Parent=bar; corner(fill,10)
    local knob=Instance.new("Frame"); knob.Size=UDim2.new(0,14,0,14); knob.AnchorPoint=Vector2.new(0.5,0.5); knob.Position=UDim2.new(math.clamp((default-min)/(max-min),0,1),0,0.5,0); knob.Name = "AccentSliderKnob"; knob.BackgroundColor3=Theme.Accent1; knob.BorderSizePixel=0; knob.Parent=bar; corner(knob,20)
    local dragging=false
    local function update(x) local rel=math.clamp((x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1); local v=roundVal(min+(max-min)*rel); fill.Size=UDim2.new(rel,0,1,0); knob.Position=UDim2.new(rel,0,0.5,0); label.Text=text..": "..tostring(v)..(suffix or ""); if callback then callback(v) end end
    bar.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true; update(i.Position.X) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
    UIS.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then update(i.Position.X) end end)
    local function setVal(v, silent)
        v = roundVal(math.clamp(v, min, max))
        local rel = (v - min) / (max - min)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        label.Text = text..": "..tostring(v)..(suffix or "")
        if callback and not silent then callback(v) end
    end
    return {Set = setVal}
end
do
    local RS = ReplicatedStorage
    local AnimalsData, AnimalsShared, NumberUtils

    -- Mutation color table (same as mvps)
    local MUT_COLORS = {
        gold        = Color3.fromRGB(255, 222, 89),
        diamond     = Color3.fromRGB(37,  196, 254),
        bloodrot    = Color3.fromRGB(145, 0,   27),
        rainbow     = Color3.fromRGB(255, 0,   251),
        candy       = Color3.fromRGB(255, 70,  246),
        lava        = Color3.fromRGB(255, 149, 0),
        galaxy      = Color3.fromRGB(170, 60,  255),
        yinyang     = Color3.fromRGB(255, 255, 255),
        radioactive = Color3.fromRGB(104, 245, 0),
        cursed      = Color3.fromRGB(245, 56,  56),
        divine      = Color3.fromRGB(255, 209, 59),
        cyber       = Color3.fromRGB(121, 219, 255),
        shiny       = Color3.fromRGB(255, 255, 120),
        secret      = Color3.fromRGB(200, 160, 255),
        phantom     = Color3.fromRGB(180, 180, 210),
    }
    local function getMutColor(mutation)
        if not mutation or mutation == "" or mutation == "None" then return nil end
        local key = mutation:gsub("%s+",""):lower()
        return MUT_COLORS[key]
    end

    local function loadModules()
        if AnimalsData then return true end
        local ok = pcall(function()
            local Datas  = RS:WaitForChild("Datas",   5)
            local Shared = RS:WaitForChild("Shared",  5)
            local Utils  = RS:WaitForChild("Utils",   5)
            AnimalsData   = require(Datas:WaitForChild("Animals"))
            AnimalsShared = require(Shared:WaitForChild("Animals"))
            NumberUtils   = require(Utils:WaitForChild("NumberUtils"))
        end)
        if not ok or not AnimalsData then
            -- fallback: try without Shared/Utils
            pcall(function()
                AnimalsData = require(RS:WaitForChild("Datas",5):WaitForChild("Animals"))
            end)
        end
        return AnimalsData ~= nil
    end
    local NetModule
    local function loadNet()
        if NetModule then
            pcall(function() if _G.SXE_HookNetRemoteEvent then _G.SXE_HookNetRemoteEvent(NetModule) end end)
            return true
        end
        local ok, mod = pcall(function()
            return require(RS:WaitForChild("Packages", 5):WaitForChild("Net", 5):FindFirstChildWhichIsA("ModuleScript", true))
        end)
        if not ok or type(mod) ~= "table" then
            mod = getgenv().__vanCatNet or _G.XenNet
        end
        if type(mod) ~= "table" then return false end
        NetModule = mod
        _G.XenNet = mod
        getgenv().__vanCatNet = mod
        pcall(function() if _G.SXE_HookNetRemoteEvent then _G.SXE_HookNetRemoteEvent(mod) end end)
        return true
    end
    local function getRemote(method, name)
        return _G.getRemote and _G.getRemote(method, name)
    end
    local function remoteOf(name, timeout)
        local r = getRemote("RemoteEvent", name)
        if r and r.Parent then return r end
        local t = tonumber(timeout)
        if not t or t <= 0 then return nil end
        if _G.waitRemote then return _G.waitRemote(name, t) end
        return nil
    end
    -- one short loop for several names (no stacked waits)
    local function waitRemotes(names, timeout)
        local t0 = os.clock()
        local lim = tonumber(timeout) or 0.35
        while os.clock() - t0 < lim do
            local all = true
            local out = {}
            for i, n in ipairs(names) do
                out[i] = remoteOf(n, 0)
                if not out[i] then all = false end
            end
            if all then return out end
            RunService.Heartbeat:Wait()
        end
        local out = {}
        for i, n in ipairs(names) do out[i] = remoteOf(n, 0) end
        return out
    end
    local SXESpeed = { CARPET = 400, INBASE = 250 }
    _G.SXESetCarpetSpeed = function(v) v = tonumber(v); if v and v > 0 then SXESpeed.CARPET = v end end
    if Config and Config.TpSettings then
        if tonumber(Config.TpSettings.GrabbleTPSpeed) then SXESpeed.CARPET = tonumber(Config.TpSettings.GrabbleTPSpeed) end
    end
    local CARPET_NAMES = { "Flying Carpet", "Carpet", "Cloud", "Witch's Broom", "Cupid's Wings", "Santa's Sleigh", "Magic Carpet" }
    local function findTool(name)
        local char = player.Character
        local bp = player:FindFirstChild("Backpack")
        return (char and char:FindFirstChild(name)) or (bp and bp:FindFirstChild(name))
    end
    local function equipCarpet()
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return nil end
        local preferred = Config and Config.TpSettings and Config.TpSettings.Tool
        if preferred then
            local pt = findTool(preferred)
            if pt and pt:IsA("Tool") then
                if pt.Parent ~= char then pcall(function() hum:EquipTool(pt) end) end
                return preferred
            end
        end
        for _, n in ipairs(CARPET_NAMES) do
            local t = findTool(n)
            if t and t:IsA("Tool") then
                if t.Parent ~= char then pcall(function() hum:EquipTool(t) end) end
                return n
            end
        end
        return nil
    end
    local _carpetReadyUntil = 0
    local function carpetEngage()
        local _c = player.Character
        if os.clock() < _carpetReadyUntil and _c then
            local pref = Config and Config.TpSettings and Config.TpSettings.Tool
            if pref and _c:FindFirstChild(pref) then return pref end
            for _, n in ipairs(CARPET_NAMES) do
                if _c:FindFirstChild(n) then return n end
            end
        end
        if not NetModule then pcall(loadNet) end
        local _t0 = os.clock()
        while not findTool("Grapple Hook") and os.clock() - _t0 < 5 do
            if not NetModule then pcall(loadNet) end
            RunService.Heartbeat:Wait()
        end
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum then return nil end
        if not char:FindFirstChild("Grapple Hook") then
            local g = findTool("Grapple Hook")
            if g then pcall(function() hum:EquipTool(g) end) end
        end
        task.wait(0.03)
        if player.Character and player.Character:FindFirstChild("Grapple Hook") then
            local _r = _G.__tpUseItemRemote or (_G.getRemote and _G.getRemote(nil, "UseItem"))
            if not _r and remoteOf then _r = remoteOf("UseItem", 0.35) end
            if _r then _G.__tpUseItemRemote = _r end
            pcall(function() if _r then _r:FireServer(2) end end)
        end
        task.wait(0.06)
        local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if h then pcall(function() h:UnequipTools() end) end
        task.wait(0.06)
        local cn
        local _tc = os.clock()
        repeat
            cn = equipCarpet()
            local c = player.Character
            if cn and c and c:FindFirstChild(cn) then break end
            RunService.Heartbeat:Wait()
        until os.clock() - _tc > 1
        if cn then _carpetReadyUntil = os.clock() + 20 end
        return cn
    end
    local PET_PRIORITY_TIERS = {
        [1]  = { pets = {"Headless Horseman"}, threshold = 0 },
        [2]  = { pets = {"Signore Carapace"}, threshold = 0 },
        [3]  = { pets = {"Strawberry Elephant"}, threshold = 0 },
        [4]  = { pets = {"Arcadragon"}, threshold = 0 },
        [5]  = { pets = {"Elefanto Frigo"}, threshold = 5e9 },
        [6]  = { pets = {"John Pork"}, threshold = 10e9 },
        [7]  = { pets = {"Meowl"}, threshold = 5e9 },
        [8]  = { pets = {"Skibidi Toilet"}, threshold = 5e9 },
        [9]  = { pets = {"Love Love Bear"}, threshold = 0 },
        [10] = { pets = {"Antonio"}, threshold = 0 },
        [11] = { pets = {"Pancake and Syrup"}, threshold = 0 },
        [12] = { pets = {"Griffin"}, threshold = 0 },
        [13] = { pets = {"La Supreme Combinasion","Fishino Clownino","Dragon Gingerini","Tirilikalika Tirilikalako"}, threshold = 5e9 },
        [14] = { pets = {"Ginger Gerat","Pet"}, threshold = 10e9 },
        [15] = { pets = {"Hydra Bunny","Digi Narwhal","Kalika Bros"}, threshold = 3e9 },
        [16] = { pets = {"Hydra Dragon Cannelloni","Dragon Cannelloni","Bunny and Eggy"}, threshold = 3e9 },
        [17] = { pets = {"Globa Steppa","Ketupat Bros","Rosey and Teddy","La Casa Boo","Fragola la la"}, threshold = 3e9 },
        [18] = { pets = {"Fragola La La La","Cerberus","Guest 666","Los Hackers"}, threshold = 1e9 },
        [19] = { pets = {"Garama and Madundung","Spooky and Pumpky","Reinito Sleighito","Burguro And Fryuro","Cooki and Milki","Fragrama and Chocrama","La Food Combinasion","Los Amigos","Foxini Lanternini","Capitano Moby","Fortunu and Cashuru","Los Sekolahs","Celestial Pegasus"}, threshold = 750e6 },
        [20] = { pets = {"La Secret Combinasion","Sammyni Fattini","Cloverat Clapat","Popcuru and Fizzuru"}, threshold = 1e9 },
    }
    local TIER_LOOKUP = {}
    for tier, data in pairs(PET_PRIORITY_TIERS) do
        for _, name in ipairs(data.pets) do TIER_LOOKUP[name] = tier end
    end
    local LOCKED_TIERS = { [1]=true,[2]=true,[3]=true,[4]=true }
    local DIRECT_THRESHOLDS = {
        [3] = { [4] = 10e9 },
        [4] = {},
        [5] = { [6] = math.huge },
        [6] = { [9] = math.huge, [10] = math.huge, [12] = 15e9 },
        [10] = { [12] = 20e9 },
        [11] = { [12] = 10e9 },
    }
    local MUTATION_PRIORITY = {
        ["Galaxy"]=1,["Candy"]=1,["Yin Yang"]=1,["YinYang"]=1,["Divine"]=1,
        ["Cursed"]=1,["Lava"]=1,["Radioactive"]=1,["Cyber"]=1,["Rainbow"]=1,["Bloodrot"]=2,
    }
    local MUTATED_BEATS_GRIFFIN = {
        ["Fishino Clownino"]=true,["Globa Steppa"]=true,
        ["La Supreme Combinasion"]=true,["Tirilikalika Tirilikalako"]=true,
    }
    local function getMutPrio(m)
        if not m or m == "" or m == "None" then return 0 end
        if MUTATION_PRIORITY[m] then return MUTATION_PRIORITY[m] end
        local n = tostring(m):lower():gsub("[%s%-_]","")
        if n == "bloodrot" then return 2 end
        if n == "yinyang" or n == "galaxy" or n == "candy" or n == "divine"
            or n == "cursed" or n == "lava" or n == "radioactive" or n == "cyber"
            or n == "rainbow" then return 1 end
        return 0
    end
    local function getCumThreshold(hi, lo)
        if DIRECT_THRESHOLDS[hi] and DIRECT_THRESHOLDS[hi][lo] then return DIRECT_THRESHOLDS[hi][lo] end
        if LOCKED_TIERS[hi] then return math.huge end
        local total = 0
        for t = hi + 1, lo do
            local td = PET_PRIORITY_TIERS[t]
            if td and td.threshold > 0 then total = total + td.threshold end
        end
        return total
    end
    local function petOutranks(aName, bName, aMut, bMut, aMPS, bMPS)
        if aName == "Strawberry Elephant" and bName == "John Pork" then return true end
        if aName == "John Pork" and bName == "Strawberry Elephant" then return false end
        if MUTATED_BEATS_GRIFFIN[aName] and bName == "Griffin" and getMutPrio(aMut) >= 1 then return true end
        if aName == "Griffin" and MUTATED_BEATS_GRIFFIN[bName] and getMutPrio(bMut) >= 1 then return false end
        if aName == "Antonio" and bName == "Elefanto Frigo" and getMutPrio(aMut) >= 1 then return true end
        if aName == "Elefanto Frigo" and bName == "Antonio" and getMutPrio(bMut) >= 1 then return false end
        local tA = TIER_LOOKUP[aName] or 99
        local tB = TIER_LOOKUP[bName] or 99
        if not (TIER_LOOKUP[aName] and TIER_LOOKUP[bName]) then
            if tA == tB then return (aMPS or 0) > (bMPS or 0) end
            return tA < tB
        end
        if tA == tB then
            local pA, pB = getMutPrio(aMut), getMutPrio(bMut)
            if pA ~= pB then return pA > pB end
            return (aMPS or 0) > (bMPS or 0)
        end
        if tA == 4 and tB == 3 then return true end
        if tA == 3 and tB == 4 then return false end
        local hi = math.min(tA, tB)
        local lo = math.max(tA, tB)
        local hiMPS = tA < tB and aMPS or bMPS
        local loMPS = tA < tB and bMPS or aMPS
        local cum = getCumThreshold(hi, lo)
        if cum > 0 and cum ~= math.huge then
            if (loMPS or 0) - (hiMPS or 0) > cum then return tA > tB end
        end
        return tA < tB
    end
    -- Pets from Synchronizer CHANNEL CACHE (require-hook). No AnimalsShared.
    local function channelGet(ch, key)
        return _G.SXE_ChannelGet and _G.SXE_ChannelGet(ch, key)
    end
    local function ownerName(ch)
        local o = channelGet(ch, "Owner")
        if typeof(o) == "Instance" and o:IsA("Player") then return o.Name end
        if type(o) == "table" and o.Name then return tostring(o.Name) end
        if type(o) == "string" then return o end
        return nil
    end
    local function isPlotUnlocked(plotName)
        local ch = _G.SXE_GetPlotChannel and _G.SXE_GetPlotChannel(plotName)
        if not ch then return true end
        return channelGet(ch, "BlockEndTimeFirstFloor") == nil
    end
    local function getPetPosition(plot, slot)
        local podiums = plot:FindFirstChild("AnimalPodiums")
        if not podiums then
            local ok, cf = pcall(function() return plot:GetPivot() end)
            return ok and cf.Position or nil
        end
        local podium = podiums:FindFirstChild(tostring(slot))
        if not podium then return nil end
        local base = podium:FindFirstChild("Base")
        local spawn = base and base:FindFirstChild("Spawn")
        if spawn and spawn:IsA("BasePart") then return spawn.Position end
        if base then
            local part = base:FindFirstChildWhichIsA("BasePart")
            if part then return part.Position end
        end
        local ok, cf = pcall(function() return podium:GetPivot() end)
        return ok and cf.Position or nil
    end
    local _BLOCKING = { Fuse=true, Duel=true, Trade=true, Crafting=true }
    local function isFusing(ad)
        local m = type(ad) == "table" and ad.Machine
        return type(m) == "table" and _BLOCKING[m.Type] and m.Active == true
    end
    local _scanCache, _scanCacheAt = nil, 0
    local function scanAllPets(forceRefresh)
        local now = os.clock()
        if not forceRefresh and _scanCache and (now - _scanCacheAt) < 0.2 then return _scanCache end
        local pets = {}
        loadModules()
        local Plots = workspace:FindFirstChild("Plots")
        local all = (_G.SXE_AllCachedChannels and _G.SXE_AllCachedChannels()) or {}
        if not Plots then return pets end
        for _, plot in ipairs(Plots:GetChildren()) do
            local ch = all[plot.Name]
            if not ch then
                local n = tonumber(plot.Name)
                if n then ch = all[n] or all[tostring(n)] end
            end
            if not ch then
                for k, v in pairs(all) do
                    if tostring(k) == tostring(plot.Name) and type(v) == "table" then ch = v; break end
                end
            end
            if not ch and _G.SXE_GetPlotChannel then ch = _G.SXE_GetPlotChannel(plot.Name) end
            if not ch then continue end
            if ownerName(ch) == player.Name then continue end
            local al = channelGet(ch, "AnimalList")
            if type(al) ~= "table" then
                al = channelGet(ch, "Animals") or channelGet(ch, "Pets")
            end
            if type(al) ~= "table" then continue end
            for slot, ad in pairs(al) do
                if type(ad) ~= "table" then continue end
                local aName = ad.Index or ad.Name or ad.Animal
                if not aName or isFusing(ad) then continue end
                local info = AnimalsData and AnimalsData[aName]
                local pos = getPetPosition(plot, slot)
                if not pos then
                    local ok, cf = pcall(function() return plot:GetPivot() end)
                    if ok then pos = cf.Position end
                end
                if pos then
                    local _mv = (ad.CashPerSecond or ad.MPS or ad.Gen or ad.Generation or ad.CashGeneration or ad.Value or 0)
                    if type(_mv) ~= "number" then _mv = 0 end
                    if _mv == 0 and info then _mv = info.CashPerSecond or info.MPS or info.BaseGen or info.Generation or info.Value or 0 end
                    table.insert(pets, {
                        name = (info and info.DisplayName) or tostring(aName),
                        index = tostring(aName), mps = _mv, mpsValue = _mv,
                        mutation = ad.Mutation or "None",
                        position = pos, plot = plot.Name, slot = tostring(slot),
                    })
                end
            end
        end
        table.sort(pets, function(a, b)
            return petOutranks(a.name, b.name, a.mutation, b.mutation, a.mps, b.mps)
        end)
        _scanCache = pets
        _scanCacheAt = now
        return pets
    end
    local UPPER = {
        B = {{coord=Vector3.new(-487.921448,16.850713,-75.768013),facing="NORTH"},{coord=Vector3.new(-332.379730,16.850722,-75.762100),facing="NORTH"},{coord=Vector3.new(-487.134918,16.850713,-18.094154),facing="SOUTH"},{coord=Vector3.new(-316.300171,16.850713,-17.845898),facing="SOUTH"}},
        C = {{coord=Vector3.new(-330.765381,16.850713,31.424425),facing="NORTH"},{coord=Vector3.new(-502.989349,16.850713,31.172430),facing="NORTH"},{coord=Vector3.new(-489.077087,16.850713,89.010147),facing="SOUTH"},{coord=Vector3.new(-330.908936,16.850713,88.930145),facing="SOUTH"}},
        D = {{coord=Vector3.new(-331.264893,16.850713,138.209167),facing="NORTH"},{coord=Vector3.new(-487.935181,16.850713,138.026321),facing="NORTH"},{coord=Vector3.new(-487.774933,16.850713,195.882538),facing="SOUTH"},{coord=Vector3.new(-330.799133,16.850575,196.022354),facing="SOUTH"}},
    }
    local LOWER = {
        B = {{coord=Vector3.new(-335.725586,-3.048217,-74.984589),facing="NORTH"},{coord=Vector3.new(-503.214233,-3.048217,-75.043137),facing="NORTH"},{coord=Vector3.new(-483.619385,-3.718430,-18.844337),facing="SOUTH"},{coord=Vector3.new(-316.147095,-3.048218,-18.818844),facing="SOUTH"}},
        C = {{coord=Vector3.new(-335.985413,-3.048218,32.051426),facing="NORTH"},{coord=Vector3.new(-503.277008,-3.048217,31.956175),facing="NORTH"},{coord=Vector3.new(-483.749390,-3.048218,88.147003),facing="SOUTH"},{coord=Vector3.new(-315.793823,-3.048217,88.163979),facing="SOUTH"}},
        D = {{coord=Vector3.new(-335.476654,-3.048218,139.001083),facing="NORTH"},{coord=Vector3.new(-503.710083,-3.048218,138.989883),facing="NORTH"},{coord=Vector3.new(-315.654938,-3.048218,195.302444),facing="SOUTH"},{coord=Vector3.new(-483.859253,-3.048218,195.269043),facing="SOUTH"}},
    }
    local UPPER_Y_THRESHOLD = 7
    local TALL_PETS = { ["La Secret Combinasion"]=true, ["La Jolly Grande"]=true }
    local TALL_OFFSET = 3
    local BASES_LOW = {
        [1]=Vector3.new(-476.52,-2,220.94),[2]=Vector3.new(-476.52,-2,113.77),
        [3]=Vector3.new(-476.52,-2,6.18),[4]=Vector3.new(-476.52,-2,-101.07),
        [5]=Vector3.new(-342.66,-2,221.45),[6]=Vector3.new(-342.66,-2,113.41),
        [7]=Vector3.new(-342.66,-2,6.25),[8]=Vector3.new(-342.66,-2,-99.73),
    }
    local BASES_HIGH = {
        [1]=Vector3.new(-479.51,18,220.94),[2]=Vector3.new(-479.51,18,113.77),
        [3]=Vector3.new(-479.51,18,6.18),[4]=Vector3.new(-479.51,18,-101.07),
        [5]=Vector3.new(-339.48,18,221.45),[6]=Vector3.new(-339.48,18,113.41),
        [7]=Vector3.new(-339.48,18,6.25),[8]=Vector3.new(-339.48,18,-99.73),
    }
    local FRONT_Y_LOW = -3.048217
    local FRONT_Y_HIGH = 16.850713
    local COLUMN_SPLIT_X = -410
    local FRONT_Z_CLAMP = 18
    local SIDE_NEAR_Z = 45
    local function getClosestBaseIdx(pos)
        local closest, dist = 1, math.huge
        for i = 1, 8 do
            local b = BASES_LOW[i]
            local d = (pos.X - b.X)^2 + (pos.Z - b.Z)^2
            if d < dist then dist = d; closest = i end
        end
        return closest
    end
    local function buildFrontCandidate(idx, isUpper, playerZ)
        local base = isUpper and BASES_HIGH[idx] or BASES_LOW[idx]
        local frontY = isUpper and FRONT_Y_HIGH or FRONT_Y_LOW
        local frontZ = math.clamp(playerZ - base.Z, -FRONT_Z_CLAMP, FRONT_Z_CLAMP) + base.Z
        local coord = Vector3.new(base.X, frontY, frontZ)
        local faceDir = (idx <= 4) and Vector3.new(-1, 0, 0) or Vector3.new(1, 0, 0)
        return coord, faceDir
    end
    local function plotSides(coordTable, idx)
        local base = BASES_LOW[idx]
        local isWest = idx <= 4
        local out = {}
        for _, coords in pairs(coordTable) do
            for _, data in ipairs(coords) do
                if ((data.coord.X < COLUMN_SPLIT_X) == isWest)
                   and math.abs(data.coord.Z - base.Z) < SIDE_NEAR_Z then
                    out[#out + 1] = data
                end
            end
        end
        return out
    end
    local function findClosest(petPos, coordTable)
        local best, bestKey, bestDist = nil, nil, math.huge
        for skyKey, coords in pairs(coordTable) do
            for _, data in ipairs(coords) do
                local c = data.coord
                local d = math.sqrt((petPos.X - c.X)^2 + (petPos.Z - c.Z)^2)
                if d < bestDist then bestDist = d; best = data; bestKey = skyKey end
            end
        end
        return best, bestKey
    end
    local ARRIVE = 8
    -- Within this many studs of the goal the follower stops using Humanoid jumps:
    -- the hop is what makes an arrival on a brainrot look like a bounce.
    local _JUMP_MUTE_DIST = 45
    -- Set further down, once _clearWide and voxelRoute exist. The follower is
    -- defined before both but needs them to corner-cut and to replan when stuck.
    local _pathClearHook, _pathReplanHook, _safestApproach
    local function vZero(hrp)
        if hrp then hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero end
    end
    local function setDirectVelocity(hrp, diff, speed)
        local mag = diff.Magnitude
        if mag < 0.1 then return end
        hrp.AssemblyLinearVelocity = (diff / mag) * speed
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
    local _vizFolder, _vizAnchor
    local function _vizEnsure()
        if _vizFolder and _vizFolder.Parent then return end
        _vizFolder = Instance.new("Folder")
        _vizFolder.Name = "SXEPathViz"
        _vizFolder.Parent = workspace
        _vizAnchor = Instance.new("Part")
        _vizAnchor.Name = "Anchor"
        _vizAnchor.Anchored = true; _vizAnchor.CanCollide = false; _vizAnchor.CanQuery = false
        _vizAnchor.CanTouch = false; _vizAnchor.Transparency = 1; _vizAnchor.Size = Vector3.one
        _vizAnchor.CFrame = CFrame.new()
        _vizAnchor.Parent = _vizFolder
    end
    local function clearViz()
        if _vizFolder then pcall(function() _vizFolder:Destroy() end) end
        _vizFolder, _vizAnchor = nil, nil
    end
    -- so the Path Debug Lines toggle can wipe lines already on screen
    _G.SXE_ClearPathViz = clearViz
    local function _ghost(cf, size, color, op)
        _vizEnsure()
        local a = Instance.new("BoxHandleAdornment")
        a.Adornee = _vizAnchor
        a.AlwaysOnTop = true
        a.ZIndex = 0
        pcall(function() a.Shading = Enum.AdornShading.XRayShaded end)
        a.Color3 = color
        a.Transparency = 1 - op
        a.Size = size
        a.CFrame = cf
        a.Parent = _vizAnchor
    end
    local function _neon(cf, size, color, ball)
        _vizEnsure()
        local p = Instance.new("Part")
        p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
        p.Material = Enum.Material.Neon; p.Color = color
        if ball then p.Shape = Enum.PartType.Ball end
        p.Size = size; p.CFrame = cf; p.Parent = _vizFolder
    end
    local function vizLine(a, b, color)
        local d = b - a
        if d.Magnitude < 0.05 then return end
        local cf = CFrame.lookAt((a + b) * 0.5, b)
        _neon(cf, Vector3.new(0.5, 0.5, d.Magnitude), color, false)
        _ghost(cf, Vector3.new(1.3, 1.3, d.Magnitude), color, 0.20)
        _ghost(cf, Vector3.new(0.4, 0.4, d.Magnitude), color, 0.9)
    end
    local function vizDot(pos, color, sz)
        _neon(CFrame.new(pos), Vector3.new(sz, sz, sz), color, true)
        _ghost(CFrame.new(pos), Vector3.new(sz * 1.9, sz * 1.9, sz * 1.9), color, 0.18)
        _ghost(CFrame.new(pos), Vector3.new(sz, sz, sz), color, 1)
    end
    local function vizPath(fromPos, waypoints)
        if not (Config and Config.PathDebugLines) then clearViz(); return end
        if not waypoints or #waypoints == 0 then return end
        clearViz()
        vizDot(fromPos, Color3.fromRGB(80, 255, 170), 2.4)
        local prev, n = fromPos, #waypoints
        for i, wp in ipairs(waypoints) do
            local t = (n > 1) and (i - 1) / (n - 1) or 0
            local col = Color3.fromHSV(0.5 + 0.34 * t, 0.9, 1)
            vizLine(prev, wp, col)
            if i < n then vizDot(wp, col, 1.4) end
            prev = wp
        end
        vizDot(waypoints[n], Color3.fromRGB(255, 70, 160), 2.6)
    end
    local function velGlideTo(hrp, goal, speed, faceDir, arriveDist)
        if not hrp or not hrp.Parent or not goal then return end
        pcall(vizPath, hrp.Position, { goal })
        pcall(equipCarpet)
        vZero(hrp)
        local arrive = arriveDist or 4
        local t0, lastDist, stall = os.clock(), math.huge, 0
        local _lastCarp = 0
        while hrp.Parent and os.clock() - t0 < 12 do
            if os.clock() - _lastCarp > 0.3 then _lastCarp = os.clock(); pcall(equipCarpet) end
            local diff = goal - hrp.Position
            local mag = diff.Magnitude
            if mag < arrive then break end
            if faceDir then
                pcall(function() hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + faceDir) end)
            end
            if mag > lastDist - 0.05 then stall = stall + 1 else stall = 0 end
            lastDist = mag
            if stall >= 35 then break end
            setDirectVelocity(hrp, diff, speed)
            RunService.Heartbeat:Wait()
        end
        vZero(hrp)
    end
    local function velMoveThrough(hrp, waypoints, speedOverride, allowJump, quickStart, rampMode, noSnap)
        if not hrp or not hrp.Parent or #waypoints == 0 then return end
        pcall(vizPath, hrp.Position, waypoints)
        local _runSpeed = speedOverride or SXESpeed.CARPET
        local wpIdx = 1
        local done = false
        local conn
        local function finish()
            if done then return end
            done = true
            if hrp and hrp.Parent and waypoints[#waypoints] then
                vZero(hrp)
                -- Drop any latched jump so the landing is a landing, not a hop.
                local hum = hrp.Parent:FindFirstChildOfClass("Humanoid")
                if hum then pcall(function() hum.Jump = false end) end
                -- Vanish: pas de snap CFrame (sinon serveur te tire en arriere)
                if not rampMode and not noSnap then
                    local _, y = hrp.CFrame:ToEulerAnglesYXZ()
                    hrp.CFrame = CFrame.new(waypoints[#waypoints]) * CFrame.Angles(0, y, 0)
                end
            end
            if conn then conn:Disconnect() end
        end
        local lastDist, stall = math.huge, 0
        local _ = quickStart
        local _lastCarpetChk = 0
        local finalGoal = waypoints[#waypoints]
        local curDir            -- smoothed heading, so corners are arcs not hard turns
        local needReplan = false
        local lookTick = 0
        conn = RunService.Heartbeat:Connect(function()
            if not hrp or not hrp.Parent or done then
                if conn then conn:Disconnect() end
                return
            end
            if needReplan then return end   -- outer loop is rebuilding the route
            local _nowC = os.clock()
            if _nowC - _lastCarpetChk > 0.3 then
                _lastCarpetChk = _nowC
                equipCarpet()
            end

            -- String-pulling: the planner emits waypoints on a 4-stud voxel grid, so
            -- following them one by one means steering through every grid corner even
            -- when the room is wide open. Aim instead at the furthest upcoming
            -- waypoint we still have a clear line to. Shorter route, and no turn at
            -- all where none is needed. Every 4th frame -- it costs casts.
            lookTick = lookTick + 1
            if _pathClearHook and lookTick % 4 == 0 and wpIdx < #waypoints then
                local limit = math.min(#waypoints, wpIdx + 6)
                for j = limit, wpIdx + 1, -1 do
                    local okLine = false
                    pcall(function() okLine = _pathClearHook(hrp.Position, waypoints[j]) and true or false end)
                    if okLine then
                        wpIdx = j
                        lastDist, stall = math.huge, 0
                        break
                    end
                end
            end

            local target = waypoints[wpIdx]
            if not target then finish(); return end
            local diff = target - hrp.Position
            local mag = diff.Magnitude
            local arriveDist = rampMode and 5 or ARRIVE
            if mag < arriveDist then
                wpIdx = wpIdx + 1
                if wpIdx > #waypoints then finish(); return end
                lastDist, stall = math.huge, 0
                target = waypoints[wpIdx]
                diff = target - hrp.Position
                mag = diff.Magnitude
            end
            -- Don't count a jump or a fall as being stuck: the arc genuinely makes
            -- no horizontal progress for a few frames, and replanning mid-air just
            -- thrashes.
            local _airborne = false
            do
                local hum = hrp.Parent and hrp.Parent:FindFirstChildOfClass("Humanoid")
                if hum then
                    local st = hum:GetState()
                    _airborne = st == Enum.HumanoidStateType.Freefall
                        or st == Enum.HumanoidStateType.Jumping
                        or st == Enum.HumanoidStateType.Landed
                end
            end
            if mag > lastDist - 0.05 and not _airborne then stall = stall + 1 else stall = 0 end
            lastDist = mag
            -- Was: give up at 60 frames. Grinding along a wall barely reduces the
            -- distance, so it burned a full second before quitting -- and quitting
            -- was all it did. Now it asks the outer loop for a fresh route.
            if stall >= 25 then needReplan = true; return end
            if mag >= 0.1 then
                -- Climbing is done with velocity, not with the Humanoid, so a jump
                -- adds nothing but the hop you see when arriving on top of a
                -- brainrot. Keep it for the long haul only, and never near the goal
                -- or on the last legs of the route.
                local nearGoal = (finalGoal - hrp.Position).Magnitude <= _JUMP_MUTE_DIST
                if allowJump and diff.Y > 5 and wpIdx < #waypoints - 1 and not nearGoal then
                    local hum = hrp.Parent and hrp.Parent:FindFirstChildOfClass("Humanoid")
                    if hum then
                        local st = hum:GetState()
                        if st ~= Enum.HumanoidStateType.Jumping and st ~= Enum.HumanoidStateType.Freefall then
                            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
                            pcall(function() hum.Jump = true end)
                        end
                    end
                elseif nearGoal then
                    local hum = hrp.Parent and hrp.Parent:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Jump then pcall(function() hum.Jump = false end) end
                end
                local want = diff / mag
                if curDir then
                    local blend = curDir + (want - curDir) * 0.35
                    if blend.Magnitude > 1e-4 then curDir = blend.Unit else curDir = want end
                else
                    curDir = want
                end
                setDirectVelocity(hrp, curDir, _runSpeed)
            end
        end)
        local function routeLength(pts, from)
            local total, prev = 0, from
            for _, wp in ipairs(pts) do total = total + (prev - wp).Magnitude; prev = wp end
            return total
        end
        -- Budget the trip generously: server-side slowdowns and lagbacks make the
        -- real trip longer than distance/speed, and cutting it short is exactly
        -- what left teleports stranded halfway.
        local function budget(pts, from)
            return math.min(routeLength(pts, from) / math.max(_runSpeed, 1) * 1.8 + 3, 30)
        end
        local timeout = budget(waypoints, hrp.Position)
        local elapsed, replans = 0, 0
        while not done and elapsed < timeout do
            if needReplan then
                -- Replanning is A*, so it runs here rather than inside the Heartbeat
                -- connection, where it would hitch the frame.
                if replans >= 6 or not _pathReplanHook or not hrp.Parent then finish(); break end
                replans = replans + 1
                vZero(hrp)
                -- Nudge before replanning: the planner would otherwise hand back the
                -- same blocked route from the exact spot we're wedged in. Straight up
                -- clears lips and step edges; if that keeps failing, climb higher and
                -- step sideways so a wall corner can't pin us in a loop.
                do
                    local lift = 3.5 + 4 * (replans - 1)
                    local nudge = Vector3.new(0, lift, 0)
                    if replans >= 3 then
                        local away = finalGoal - hrp.Position
                        local side = Vector3.new(-away.Z, 0, away.X)
                        if side.Magnitude > 0.1 then
                            local sign = (replans % 2 == 0) and 1 or -1
                            nudge = nudge + side.Unit * (6 * sign)
                        end
                    end
                    pcall(function() hrp.CFrame = hrp.CFrame + nudge end)
                end
                RunService.Heartbeat:Wait()
                local fresh
                pcall(function() fresh = _pathReplanHook(hrp.Position, finalGoal) end)
                if not fresh or #fresh == 0 then
                    -- voxelRoute returns a safe partial on failure, but if the hook
                    -- itself errored, build a partial here: walk the line, stop at
                    -- the last segment that clears geometry. Never raw-dest-snap.
                    fresh = {}
                    local _dir = finalGoal - hrp.Position
                    local _dist = _dir.Magnitude
                    if _dist > 0.1 then
                        local _STEP = 8
                        local _steps = math.max(2, math.floor(_dist / _STEP))
                        local _prev = hrp.Position
                        for _i = 1, _steps do
                            local _pt = hrp.Position + _dir * (_i / _steps)
                            if _clear(_prev, _pt) then
                                fresh[#fresh + 1] = _pt
                                _prev = _pt
                            else
                                break
                            end
                        end
                    end
                    if #fresh == 0 then
                        -- completely walled off even one step: stop cleanly
                        finish()
                        break
                    end
                end
                waypoints = fresh
                wpIdx = 1
                lastDist, stall = math.huge, 0
                curDir = nil
                pcall(vizPath, hrp.Position, waypoints)
                timeout = elapsed + budget(waypoints, hrp.Position)
                needReplan = false
            end
            task.wait(0.05)
            elapsed = elapsed + 0.05
        end
        finish()
        -- Close-out: the follower can stop short (timeout, replan budget) while the
        -- goal is by then in plain sight. Glide the rest instead of handing back a
        -- half-done move that the caller reports as a failed teleport.
        if hrp and hrp.Parent and finalGoal then
            local left = (finalGoal - hrp.Position).Magnitude
            if left > (rampMode and 6 or ARRIVE) + 2 then
                local okLine = false
                if _pathClearHook then
                    pcall(function() okLine = _pathClearHook(hrp.Position, finalGoal) and true or false end)
                end
                if okLine then
                    pcall(velGlideTo, hrp, finalGoal, _runSpeed, nil, rampMode and 5 or ARRIVE)
                end
            end
        end
        vZero(hrp)
    end
    local _DIRS = { Vector3.new(1,0,0), Vector3.new(-1,0,0), Vector3.new(0,0,1), Vector3.new(0,0,-1) }
    local _STRUCT = { ["structure base home"]=true, ["Wall"]=true, ["Floor"]=true, ["Roof"]=true }
    local _SKIP_NAME = { ["DeliveryHitbox"]=true, ["StealHitbox"]=true, ["LaserHitbox"]=true,
        ["AnimalTarget"]=true, ["Multiplier"]=true, ["Laser"]=true, ["Hitbox"]=true,
        ["Spawn"]=true, ["MainRoot"]=true, ["SecondFloor"]=true, ["ThirdFloor"]=true, ["Slope"]=true }
    local function _blocks(inst)
        if not inst then return false end
        if _SKIP_NAME[inst.Name] then return false end
        if inst.CanCollide then return true end
        if _STRUCT[inst.Name] then return true end
        local s = inst.Size
        if s and math.max(s.X * s.Y, s.X * s.Z, s.Y * s.Z) > 150 then return true end
        return false
    end
    local function _blocksWide(inst)
        if not inst then return false end
        if _SKIP_NAME[inst.Name] then return false end
        if inst.CanCollide then return true end
        if _STRUCT[inst.Name] then return true end
        local s = inst.Size
        if s and math.max(s.X * s.Y, s.X * s.Z, s.Y * s.Z) > 30 then return true end
        return false
    end
    local function _block(origin, target, blockFn)
        blockFn = blockFn or _blocks
        local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.IgnoreWater = true
        local skip = {}
        for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then skip[#skip + 1] = pl.Character end end
        local o = origin
        for _ = 1, 16 do
            rp.FilterDescendantsInstances = skip
            local d = target - o; if d.Magnitude < 0.05 then return nil end
            local res = workspace:Raycast(o, d, rp)
            if not res then return nil end
            if blockFn(res.Instance) then return res end
            skip[#skip + 1] = res.Instance; o = res.Position + d.Unit * 0.3
        end
        return nil
    end
    local function _clear(a, b) return _block(a, b) == nil end
    local function _clearWideRay(a, b) return _block(a, b, _blocksWide) == nil end
    local _ENDPOINT_SLACK = 6
    local _SWEEP_R = 4
    local _canSphere = nil
    local function _sweepDir(a, b)
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.IgnoreWater = true
        local skip = {}
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl.Character then skip[#skip + 1] = pl.Character end
        end
        local o = a
        for _ = 1, 24 do
            rp.FilterDescendantsInstances = skip
            local d = b - o
            if d.Magnitude < 0.05 then return false end
            local res
            local ok = pcall(function() res = workspace:Spherecast(o, _SWEEP_R, d, rp) end)
            if not ok then _canSphere = false; return nil end
            if not res then return false end
            if _blocksWide(res.Instance) then return true end
            skip[#skip + 1] = res.Instance
            local adv = (res.Distance or 0) - 0.05
            if adv > 0 then o = o + d.Unit * math.min(adv, d.Magnitude) end
        end
        return true
    end
    local function _sweepBlocked(a, b, slackA, slackB)
        if _canSphere == nil then
            _canSphere = pcall(function()
                workspace:Spherecast(Vector3.new(0, 10000, 0), 1, Vector3.new(0, -1, 0), RaycastParams.new())
            end)
        end
        if not _canSphere then return nil end
        local d = b - a
        local len = d.Magnitude
        if len < 0.1 then return false end
        local u = d / len
        local a2 = a + u * math.min(slackA or _ENDPOINT_SLACK, len * 0.4)
        local b2 = b - u * math.min(slackB or _ENDPOINT_SLACK, len * 0.4)
        local fwd = _sweepDir(a2, b2)
        if fwd == nil then return nil end
        if fwd then return true end
        local rev = _sweepDir(b2, a2)
        if rev == nil then return nil end
        return rev
    end
    local function _clearWide(a, b, slackA, slackB)
        local seg = b - a
        local len = seg.Magnitude
        if len < 0.1 then return true end
        local u = seg.Unit
        local a2 = a + u * math.min(slackA or _ENDPOINT_SLACK, len * 0.4)
        local b2 = b - u * math.min(slackB or _ENDPOINT_SLACK, len * 0.4)
        if not _clear(a2, b2) then return false end
        local sw = _sweepBlocked(a, b, slackA, slackB)
        if sw ~= nil then return not sw end
        local d = Vector3.new(b2.X - a2.X, 0, b2.Z - a2.Z)
        if d.Magnitude < 0.1 then return true end
        local _CLEARANCE = 10
        local perp = Vector3.new(-d.Z, 0, d.X).Unit * _CLEARANCE
        local up = Vector3.new(0, _CLEARANCE, 0)
        return _clearWideRay(a2 + perp, b2 + perp) and _clearWideRay(a2 - perp, b2 - perp)
            and _clearWideRay(a2 + up, b2 + up) and _clearWideRay(a2 - up, b2 - up)
    end
    -- Highest blocking surface inside the straight corridor between two points.
    -- Used to crest *over* whatever is in the way (bases, walls) instead of
    -- detouring around it: one downward probe per sample returns the first
    -- blocking hit, i.e. the roof of the tallest thing under the corridor.
    local _OVERFLY_CLEARANCE = 14
    local function _corridorTopY(a, b)
        local flat = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
        local dist = flat.Magnitude
        if dist < 1 then return nil end
        local samples = math.clamp(math.floor(dist / 12), 2, 24)
        local sky = math.max(a.Y, b.Y) + 400
        local floorY = math.min(a.Y, b.Y) - 10
        local top = nil
        for i = 0, samples do
            local t = i / samples
            local x = a.X + (b.X - a.X) * t
            local z = a.Z + (b.Z - a.Z) * t
            local res = _block(Vector3.new(x, sky, z), Vector3.new(x, floorY, z))
            if res and (not top or res.Position.Y > top) then top = res.Position.Y end
        end
        return top
    end
    local function _pullWide(pts)
        if #pts <= 2 then return pts end
        local out = { pts[1] }; local i = 1
        while i < #pts do
            local j = #pts
            while j > i + 1 and not _clearWide(out[#out], pts[j]) do j = j - 1 end
            out[#out + 1] = pts[j]; i = j
        end
        return out
    end
    local function _pushOffWalls(pts)
        if #pts <= 2 then return pts end
        local MARGIN = 10; local MAX_PUSH = 14
        local out = { pts[1] }
        for i = 2, #pts - 1 do
            local p = pts[i]; local shift = Vector3.zero
            for _, dr in ipairs(_DIRS) do
                local res = _block(p, p + dr * MARGIN, _blocks)
                if res then
                    local dist = (res.Position - p).Magnitude
                    if dist < MARGIN then shift = shift - dr * (MARGIN - dist) end
                end
            end
            if shift.Magnitude > 0.1 then
                if shift.Magnitude > MAX_PUSH then shift = shift.Unit * MAX_PUSH end
                local moved = p + shift
                if _clear(out[#out], moved) then out[#out + 1] = moved else out[#out + 1] = p end
            else
                out[#out + 1] = p
            end
        end
        out[#out + 1] = pts[#pts]
        return out
    end
    local PathfindingService = game:GetService("PathfindingService")
    local _OTHER_CLONES = _OTHER_CLONES or {}
    local voxelRoute
    do
    local _vxFloor, _vxSqrt = math.floor, math.sqrt
    local _vxMin, _vxMax = math.min, math.max
    local function _vxAbs(n) return n < 0 and -n or n end

    local _vxOverlap = OverlapParams.new()
    _vxOverlap.FilterType = Enum.RaycastFilterType.Exclude
    _vxOverlap.RespectCanCollide = true

    local _vxCast = RaycastParams.new()
    _vxCast.FilterType = Enum.RaycastFilterType.Exclude
    _vxCast.RespectCanCollide = true
    _vxCast.IgnoreWater = true

    local _vxOrigin
    local _vxDimX, _vxDimY, _vxDimZ = 0, 0, 0
    local _vxSz, _vxInflate = 4, 2.5
    local _vxSolid = {}
    local _vxHeight = 5

    local function _vxWorld(sz, x, y, z)
        local h = sz * 0.5
        return Vector3.new(_vxOrigin.X + x * sz + h, _vxOrigin.Y + y * sz + h, _vxOrigin.Z + z * sz + h)
    end
    local function _vxKey(x, y, z) return x + y * 1024 + z * 1048576 end

    local function _vxIsSolid(x, y, z)
        if x < 0 or y < 0 or z < 0 or x >= _vxDimX or y >= _vxDimY or z >= _vxDimZ then return true end
        local k = _vxKey(x, y, z)
        local c = _vxSolid[k]
        if c ~= nil then return c end
        local h = _vxSz * 0.5
        local cx = _vxOrigin.X + x * _vxSz + h
        local cy = _vxOrigin.Y + y * _vxSz + h
        local cz = _vxOrigin.Z + z * _vxSz + h
        local sxz = _vxSz + _vxInflate
        local vy = _vxHeight > _vxSz and _vxHeight or _vxSz
        local vcy = cy - h + vy * 0.5
        local parts = workspace:GetPartBoundsInBox(CFrame.new(cx, vcy, cz), Vector3.new(sxz, vy, sxz), _vxOverlap)
        local solid = #parts > 0
        _vxSolid[k] = solid
        return solid
    end

    local function _vxSegClear(from, to, radius, height, sample)
        local dir = to - from
        local mag = dir.Magnitude
        if mag < 0.05 then return true end
        if workspace:Raycast(from, dir, _vxCast) then return false end
        local r = radius > 1 and radius or 1
        if workspace:Blockcast(CFrame.new(from), Vector3.new(r * 2, height, r * 2), dir, _vxCast) ~= nil then return false end
        local n = _vxFloor(mag)
        if sample ~= false and n >= 2 then
            local step = dir / n
            local torso = Vector3.new(r * 2, 3, r * 2)
            for i = 1, n - 1 do
                local pt = from + step * i
                if #workspace:GetPartBoundsInBox(CFrame.new(pt), torso, _vxOverlap) > 0 then return false end
            end
        end
        return true
    end

    local _vxNeigh = {}
    do
        for dx = -1, 1 do
            for dy = -1, 1 do
                for dz = -1, 1 do
                    if dx ~= 0 or dy ~= 0 or dz ~= 0 then
                        local nz = (dx ~= 0 and 1 or 0) + (dy ~= 0 and 1 or 0) + (dz ~= 0 and 1 or 0)
                        local kd = dx + dy * 1024 + dz * 1048576
                        _vxNeigh[#_vxNeigh + 1] = { dx, dy, dz, _vxSqrt(dx * dx + dy * dy + dz * dz), nz, kd }
                    end
                end
            end
        end
    end

    local function _vxNoCorner(cx, cy, cz, off)
        if off[5] < 2 then return true end
        if off[1] ~= 0 and _vxIsSolid(cx + off[1], cy, cz) then return false end
        if off[2] ~= 0 and _vxIsSolid(cx, cy + off[2], cz) then return false end
        if off[3] ~= 0 and _vxIsSolid(cx, cy, cz + off[3]) then return false end
        return true
    end

    local function _vxSnapGoal(goalPos, x, y, z)
        if not _vxIsSolid(x, y, z) then return x, y, z end
        for r = 1, 16 do
            for dx = -r, r do
                for dy = -r, r do
                    for dz = -r, r do
                        if _vxMax(_vxAbs(dx), _vxAbs(dy), _vxAbs(dz)) == r then
                            local nx, ny, nz = x + dx, y + dy, z + dz
                            if not _vxIsSolid(nx, ny, nz) and (_vxWorld(_vxSz, nx, ny, nz) - goalPos).Magnitude <= 8 then
                                return nx, ny, nz
                            end
                        end
                    end
                end
            end
        end
        return x, y, z
    end
    local function _vxSnapStart(pos, x, y, z)
        if not _vxIsSolid(x, y, z) then return x, y, z end
        for r = 1, 16 do
            for dx = -r, r do
                for dy = -r, r do
                    for dz = -r, r do
                        if _vxMax(_vxAbs(dx), _vxAbs(dy), _vxAbs(dz)) == r then
                            local nx, ny, nz = x + dx, y + dy, z + dz
                            if not _vxIsSolid(nx, ny, nz) and not workspace:Raycast(pos, _vxWorld(_vxSz, nx, ny, nz) - pos, _vxCast) then
                                return nx, ny, nz
                            end
                        end
                    end
                end
            end
        end
        return x, y, z
    end

    local function _vxPush(h, f, key)
        local i = #h + 1
        h[i] = { f, key }
        while i > 1 do
            local p = _vxFloor(i * 0.5)
            if h[p][1] <= h[i][1] then break end
            h[p], h[i] = h[i], h[p]
            i = p
        end
    end
    local function _vxPop(h)
        local n = #h
        if n == 0 then return nil end
        local top = h[1]
        h[1] = h[n]
        h[n] = nil
        n -= 1
        local i = 1
        while true do
            local l, r, s = i + i, i + i + 1, i
            if l <= n and h[l][1] < h[s][1] then s = l end
            if r <= n and h[r][1] < h[s][1] then s = r end
            if s == i then break end
            h[i], h[s] = h[s], h[i]
            i = s
        end
        return top[2]
    end

    local _vxHeurW = 2
    local function _vxAStar(sz, startCell, goalCell, startPos, goalPos)
        local sx, sy, sz2 = _vxSnapStart(startPos, startCell.x, startCell.y, startCell.z)
        local gx, gy, gz = _vxSnapGoal(goalPos, goalCell.x, goalCell.y, goalCell.z)
        local goalKey = _vxKey(gx, gy, gz)
        local startKey = _vxKey(sx, sy, sz2)

        local nodes = { [startKey] = { x = sx, y = sy, z = sz2, g = 0, parent = nil } }
        local closed = {}
        local heap = {}
        _vxPush(heap, 0, startKey)

        local function Heur(x, y, z)
            local ax, ay, az = x - gx, y - gy, z - gz
            return _vxSqrt(ax * ax + ay * ay + az * az)
        end

        local pops = 0
        while #heap > 0 do
            local curKey = _vxPop(heap)
            if closed[curKey] then continue end
            closed[curKey] = true
            pops += 1
            if pops > 300000 then break end

            local cur = nodes[curKey]
            if curKey == goalKey then
                local path = {}
                local n = cur
                while n do
                    path[#path + 1] = _vxWorld(sz, n.x, n.y, n.z)
                    n = n.parent and nodes[n.parent]
                end
                local rev = {}
                for i = #path, 1, -1 do rev[#rev + 1] = path[i] end
                return rev
            end

            local cx, cy, cz = cur.x, cur.y, cur.z
            local cg = cur.g
            for _, off in _vxNeigh do
                local nk = curKey + off[6]
                if closed[nk] then continue end
                local nx, ny, nz = cx + off[1], cy + off[2], cz + off[3]
                if _vxIsSolid(nx, ny, nz) then continue end
                if not _vxNoCorner(cx, cy, cz, off) then continue end
                local tg = cg + off[4]
                local ex = nodes[nk]
                if not ex or tg < ex.g then
                    if ex then
                        ex.g, ex.parent, ex.x, ex.y, ex.z = tg, curKey, nx, ny, nz
                    else
                        nodes[nk] = { x = nx, y = ny, z = nz, g = tg, parent = curKey }
                    end
                    _vxPush(heap, tg + _vxHeurW * Heur(nx, ny, nz), nk)
                end
            end
        end
        return nil
    end

    local function _vxSimplify(path, radius, height)
        if not path or #path < 3 then return path end
        local out = { path[1] }
        local anchor = 1
        local i = 2
        while i <= #path do
            if not _vxSegClear(path[anchor], path[i + 1] or path[i], radius, height, false) then
                out[#out + 1] = path[i]
                anchor = i
            end
            i += 1
        end
        out[#out + 1] = path[#path]
        return out
    end

    -- _vxTryRoute: one attempt at the given resolution. Returns route table or nil.
    local function _vxTryRoute(fromPos, toPos, sz, inflate, height, pad)
        _vxSz, _vxInflate, _vxHeight = sz, inflate, height
        table.clear(_vxSolid)
        -- Extra headroom above the box: without it the grid ceiling counts as
        -- solid and A* can only ever route around a tall base, never over it.
        local padUp = _vxMax(pad, 96)
        local mn = Vector3.new(_vxMin(fromPos.X, toPos.X), _vxMin(fromPos.Y, toPos.Y), _vxMin(fromPos.Z, toPos.Z)) - Vector3.new(pad, pad, pad)
        local mx2 = Vector3.new(_vxMax(fromPos.X, toPos.X), _vxMax(fromPos.Y, toPos.Y), _vxMax(fromPos.Z, toPos.Z)) + Vector3.new(pad, padUp, pad)
        _vxOrigin = mn
        local size = mx2 - mn
        _vxDimX = _vxFloor(size.X / sz) + 1
        _vxDimY = _vxFloor(size.Y / sz) + 1
        _vxDimZ = _vxFloor(size.Z / sz) + 1
        if _vxDimX * _vxDimY * _vxDimZ > 200000 then return nil end
        local startCell = {
            x = _vxFloor((fromPos.X - _vxOrigin.X) / sz),
            y = _vxFloor((fromPos.Y - _vxOrigin.Y) / sz),
            z = _vxFloor((fromPos.Z - _vxOrigin.Z) / sz),
        }
        local goalCell = {
            x = _vxFloor((toPos.X - _vxOrigin.X) / sz),
            y = _vxFloor((toPos.Y - _vxOrigin.Y) / sz),
            z = _vxFloor((toPos.Z - _vxOrigin.Z) / sz),
        }
        local path = _vxAStar(sz, startCell, goalCell, fromPos, toPos)
        if not path then return nil end
        path = _vxSimplify(path, inflate, height)
        if not path or #path == 0 then return nil end
        local route = {}
        for idx = 2, #path do route[#route + 1] = path[idx] end
        if #route == 0 or (route[#route] - toPos).Magnitude > 0.5 then
            route[#route + 1] = toPos
        end
        return route
    end

    -- _vxSafestApproach: when no full route exists, walk the direct line and return
    -- the furthest waypoint that has a clear unobstructed segment from the previous
    -- one. The result always ends at the last point we can actually reach, never
    -- at a destination we'd clip through walls to get to.
    local function _vxSafestApproach(fromPos, toPos)
        local dir = toPos - fromPos
        local dist = dir.Magnitude
        if dist < 0.1 then return { toPos } end
        local STEP = 8
        local steps = math.max(2, math.floor(dist / STEP))
        local pts = {}
        local prev = fromPos
        for i = 1, steps do
            local t = i / steps
            local pt = fromPos + dir * t
            if _clear(prev, pt) then
                pts[#pts + 1] = pt
                prev = pt
            else
                -- hit a wall; the last safe point is as far as we go
                break
            end
        end
        if #pts == 0 then
            -- even one step is blocked — return from directly above the destination
            -- so the carpet can glide down rather than teleport through a ceiling
            local elevated = Vector3.new(toPos.X, math.max(fromPos.Y, toPos.Y) + 16, toPos.Z)
            if _clear(fromPos, elevated) then return { elevated } end
            return { fromPos } -- nowhere safe; stay put
        end
        return pts
    end

    voxelRoute = function(fromPos, toPos)
        local char = player.Character
        local _flt = char and { char } or {}
        for _, cl in ipairs(_OTHER_CLONES) do _flt[#_flt + 1] = cl end
        _vxOverlap.FilterDescendantsInstances = _flt
        _vxCast.FilterDescendantsInstances = _flt

        local sz      = tonumber(_G.VanishPathCell)   or 4
        local inflate = tonumber(_G.VanishPathRadius) or 2.5
        local height  = tonumber(_G.VanishPathHeight) or 5
        local pad     = tonumber(_G.VanishPathPad)    or 40

        -- Attempt 0: crest straight over the obstacle. A* only knows distance, so
        -- on an empty base it happily walks the long way around; going over the
        -- roof is what we actually want, so try it before searching.
        local topY = _corridorTopY(fromPos, toPos)
        if topY then
            local cruiseY = _vxMax(_vxMax(fromPos.Y, toPos.Y), topY + _OVERFLY_CLEARANCE)
            local up = Vector3.new(fromPos.X, cruiseY, fromPos.Z)
            local over = Vector3.new(toPos.X, cruiseY, toPos.Z)
            if _clearWide(fromPos, up) and _clearWide(up, over) and _clearWide(over, toPos) then
                return { up, over, toPos }
            end
        end

        -- Attempt 1: user-configured resolution
        local route = _vxTryRoute(fromPos, toPos, sz, inflate, height, pad)
        if route then return route end

        -- Attempt 2: coarser cell (8) with tighter pad so the grid fits in budget
        route = _vxTryRoute(fromPos, toPos, 8, inflate, height, math.min(pad, 25))
        if route then return route end

        -- Attempt 3: coarsest cell (12), minimal pad — last voxel attempt
        route = _vxTryRoute(fromPos, toPos, 12, inflate, height, 16)
        if route then return route end

        -- All voxel attempts failed. Return the safest partial approach so the
        -- caller always gets a route that won't clip through geometry.
        return _vxSafestApproach(fromPos, toPos)
    end

    _safestApproach = _vxSafestApproach
    end
    -- Hand the follower the two things it needs but couldn't see at its own
    -- definition: a line-of-sight test for corner-cutting, and the planner itself
    -- so it can rebuild the route from wherever it got stuck.
    _pathClearHook = function(a, b) return _clearWide(a, b) or _clear(a, b) end
    _pathReplanHook = voxelRoute
    local function _routeClear(pts)
        local n = #pts
        for i = 1, n - 1 do
            local a, b = pts[i], pts[i + 1]
            if (a - b).Magnitude > 0.5 then
                local sA = (i == 1) and _ENDPOINT_SLACK or 0
                local sB = (i == n - 1) and _ENDPOINT_SLACK or 0
                if not _clearWide(a, b, sA, sB) then return false end
            end
        end
        return true
    end
    -- collapse zigzag almost-straight paths into 1 segment when possible
    local function _straightenRoute(fromPos, pts, toPos)
        if not pts or #pts == 0 then return { toPos } end
        local dest = toPos or pts[#pts]
        if _clearWide(fromPos, dest) or _clear(fromPos, dest) then
            return { dest }
        end
        -- elevated straight (souvent libre alors que le sol ne l'est pas)
        local cruiseY = math.max(fromPos.Y, dest.Y) + 10
        local elevHigh = Vector3.new(fromPos.X, cruiseY, fromPos.Z)
        local elevOver = Vector3.new(dest.X, cruiseY, dest.Z)
        if _clearWide(elevHigh, elevOver) or _clear(elevHigh, elevOver) then
            -- 1 segment vers la dest (pas up/over/down)
            return { dest }
        end
        if #pts <= 2 then return pts end
        local out = { pts[1] }
        for i = 2, #pts - 1 do
            local a, p, b = out[#out], pts[i], pts[i + 1]
            local d = b - a
            local len2 = d.X * d.X + d.Y * d.Y + d.Z * d.Z
            if len2 < 0.25 then
                -- skip
            else
                local t = math.clamp((p - a):Dot(d) / len2, 0, 1)
                local proj = a + d * t
                if (p - proj).Magnitude > 5 then
                    out[#out + 1] = p
                end
            end
        end
        out[#out + 1] = pts[#pts]
        if (out[#out] - dest).Magnitude > 0.5 then out[#out + 1] = dest end
        if #out > 1 and (_clearWide(fromPos, dest) or _clear(fromPos, dest)) then
            return { dest }
        end
        return out
    end
    local function computeRoute(fromPos, toPos, facingDir)
        -- 1) vraie ligne droite d'abord (wide puis ray fin comme Vanish)
        if _clearWide(fromPos, toPos) then return { toPos } end
        if _clear(fromPos, toPos) then return { toPos } end

        local entry = facingDir and (toPos - facingDir * 14) or toPos

        -- crest adaptativo: prueba varias alturas (la mas baja que sirva primero,
        -- asi el movimiento queda mas natural en vez de siempre saltar muy alto).
        -- La ultima altura sale de la altura real del obstaculo (techo de la base),
        -- para pasar POR ENCIMA en vez de rodearla.
        local baseY = math.max(fromPos.Y, toPos.Y, 26)
        local lifts = { 12, 20, 32, 48 }
        local topY = _corridorTopY(fromPos, toPos)
        if topY then
            local needed = topY + _OVERFLY_CLEARANCE - baseY
            if needed > lifts[#lifts] then lifts[#lifts + 1] = needed end
        end
        for _, lift in ipairs(lifts) do
            local cruiseY = baseY + lift
            local up = Vector3.new(fromPos.X, cruiseY, fromPos.Z)
            local over = Vector3.new(toPos.X, cruiseY, toPos.Z)
            if _routeClear({ fromPos, up, over, toPos }) then
                -- pasar por encima: subir, cruzar, bajar. El seguidor ya recorta
                -- waypoints cuando tiene linea libre, asi que en obstaculos bajos
                -- esto sigue quedando como una diagonal.
                return { up, over, toPos }
            end
        end

        local okV, vr = pcall(voxelRoute, fromPos, toPos)
        if okV and vr and #vr > 0 then
            return _straightenRoute(fromPos, vr, toPos)
        end

        local best, bestLen = nil, math.huge
        local function consider(pts)
            if not pts or #pts < 2 then return end
            if not _routeClear(pts) then return end
            local pulled = _pullWide(pts)
            local L = 0
            for i = 1, #pulled - 1 do L = L + (pulled[i + 1] - pulled[i]).Magnitude end
            if L < bestLen then best, bestLen = pulled, L end
        end
        local dirF = Vector3.new(entry.X - fromPos.X, 0, entry.Z - fromPos.Z)
        if dirF.Magnitude > 0.1 then
            dirF = dirF.Unit
            local perp = Vector3.new(-dirF.Z, 0, dirF.X)
            local midBase = (fromPos + entry) * 0.5
            -- mas opciones: huecos angostos (6/10) y obstaculos anchos (100/130),
            -- ademas de las que ya habia
            for _, off in ipairs({ 6, -6, 10, -10, 14, -14, 24, -24, 38, -38, 56, -56, 76, -76, 100, -100, 130, -130 }) do
                consider({ fromPos, midBase + perp * off, entry })
                consider({ fromPos, fromPos + perp * off, entry + perp * off, entry })
            end
            -- detour combinado: rodear por un lado Y subir a la vez (esquinas en "L")
            for _, off in ipairs({ 24, -24, 56, -56 }) do
                for _, lift in ipairs({ 14, 26 }) do
                    local elevMid = midBase + perp * off + Vector3.new(0, lift, 0)
                    consider({ fromPos, elevMid, entry })
                end
            end
        end
        if best then
            best[#best + 1] = toPos
            return _straightenRoute(fromPos, best, toPos)
        end

        -- dernier recours pathfinder, mais on rechute en droite si possible
        if _clear(fromPos, toPos) then return { toPos } end

        local groundTo = Vector3.new(entry.X, fromPos.Y, entry.Z)
        local path = PathfindingService:CreatePath({
            AgentRadius = 12, AgentHeight = 5, AgentCanJump = true, AgentCanClimb = true,
            AgentJumpHeight = 10, AgentMaxSlope = 89,
        })
        local FLOAT = 3
        local JUMP_FLOAT = 6
        local nav = { fromPos }
        local ok = pcall(function()
            path:ComputeAsync(Vector3.new(fromPos.X, fromPos.Y, fromPos.Z), groundTo)
        end)
        if ok and (path.Status == Enum.PathStatus.Success or path.Status == Enum.PathStatus.PartialSuccess) then
            local last = fromPos
            for _, wp in ipairs(path:GetWaypoints()) do
                local isJump = wp.Action == Enum.PathWaypointAction.Jump
                -- mas fiel al navmesh real: conserva mas waypoints (antes solo >=140),
                -- y siempre conserva los puntos de salto (huecos/desniveles reales)
                if isJump or (wp.Position - last).Magnitude >= 50 then
                    local f = isJump and JUMP_FLOAT or FLOAT
                    nav[#nav + 1] = wp.Position + Vector3.new(0, f, 0); last = wp.Position
                end
            end
        end
        nav[#nav + 1] = entry + Vector3.new(0, FLOAT, 0)
        nav = _pushOffWalls(nav)
        local route = _pullWide(nav)
        route = _pullWide(route)
        -- Only append toPos if the final hop clears; otherwise the Roblox path
        -- navmesh already got us as close as it can and adding toPos would clip.
        if #route > 0 and (_clear(route[#route], toPos) or _clearWide(route[#route], toPos)) then
            route[#route + 1] = toPos
        end
        return _straightenRoute(fromPos, route, toPos)
    end
    local function buildApproachWaypoints(fromPos, destPos, facingDir)
        local startY, destY = fromPos.Y, destPos.Y
        local upperApproach = destY > 10 and startY < destY - 3
        if not upperApproach and (_clearWide(fromPos, destPos) or _clear(fromPos, destPos)) then
            return { destPos }, true
        end
        local route = computeRoute(fromPos, destPos, facingDir)
        if not route or #route == 0 then
            -- computeRoute never returns nil now but if it somehow does,
            -- use the safest direct-line partial rather than raw destPos.
            local safe = _safestApproach and _safestApproach(fromPos, destPos) or { destPos }
            return safe, true
        end
        route = _straightenRoute(fromPos, route, destPos)
        -- ligne droite (1 wp) : pas de découpe montée, sinon 3+ waypoints "droits"
        if #route <= 1 then return { destPos }, true end
        local ASCEND_STEP = 10
        local stepped = {}
        local prev = fromPos
        for _, wp in ipairs(route) do
            local dy = wp.Y - prev.Y
            if dy > ASCEND_STEP * 1.5 then
                local n = math.ceil(dy / ASCEND_STEP)
                for st = 1, n - 1 do
                    local t = st / n
                    stepped[#stepped + 1] = Vector3.new(
                        prev.X + (wp.X - prev.X) * t,
                        prev.Y + dy * t,
                        prev.Z + (wp.Z - prev.Z) * t
                    )
                end
            end
            stepped[#stepped + 1] = wp
            prev = wp
        end
        if #stepped == 0 then stepped = { destPos } end
        return stepped, true
    end
    -- Vanish doClone + swap place avec le clone (UI TeleportToClone = chemin jeu)
    local function doClone()
        pcall(loadNet)
        local char = player.Character or player.CharacterAdded:Wait()
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum then return false end
        local cloner = (player:FindFirstChild("Backpack") and player.Backpack:FindFirstChild("Quantum Cloner"))
                    or char:FindFirstChild("Quantum Cloner")
        if not cloner then return false end
        if cloner.Parent ~= char then
            pcall(function() hum:EquipTool(cloner) end)
            task.wait(0.05)
        end

        local prePos
        do
            local h = char:FindFirstChild("HumanoidRootPart")
            prePos = h and h.Position
        end

        -- 1) spawn clone
        local useItem = remoteOf("UseItem", 0) or _G.__tpUseItemRemote or getRemote("RemoteEvent", "UseItem")
        if useItem then
            pcall(function() useItem:FireServer() end)
        else
            pcall(function() cloner:Activate() end)
        end

        local cloneName = tostring(player.UserId) .. "_Clone"
        local _t0 = os.clock()
        while not workspace:FindFirstChild(cloneName) and os.clock() - _t0 < 1.0 do
            RunService.Heartbeat:Wait()
        end
        if not workspace:FindFirstChild(cloneName) then
            if _G.SXE_Trace then _G.SXE_Trace("doClone:no clone model") end
            return false
        end
        task.wait(0.05)

        -- keep tool equipped for swap
        char = player.Character
        hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and cloner and cloner.Parent and cloner.Parent ~= char then
            pcall(function() hum:EquipTool(cloner) end)
            task.wait(0.03)
        end

        -- 2) SWAP via game UI (reliable) — comme instantClone OPTI
        local swapped = false
        local tpButton = PlayerGui:FindFirstChild("ToolsFrames")
            and PlayerGui.ToolsFrames:FindFirstChild("QuantumCloner")
            and PlayerGui.ToolsFrames.QuantumCloner:FindFirstChild("TeleportToClone")
        if not tpButton then
            -- show UI by activating tool
            pcall(function() cloner:Activate() end)
            task.wait(0.08)
            tpButton = PlayerGui:FindFirstChild("ToolsFrames")
                and PlayerGui.ToolsFrames:FindFirstChild("QuantumCloner")
                and PlayerGui.ToolsFrames.QuantumCloner:FindFirstChild("TeleportToClone")
        end
        if tpButton then
            pcall(function() tpButton.Visible = true end)
            if typeof(firesignal) == "function" then
                pcall(function() firesignal(tpButton.MouseButton1Up) end)
                pcall(function() firesignal(tpButton.MouseButton1Click) end)
                pcall(function() firesignal(tpButton.Activated) end)
                swapped = true
            elseif typeof(getconnections) == "function" then
                for _, sig in ipairs({tpButton.MouseButton1Click, tpButton.MouseButton1Up, tpButton.Activated}) do
                    local ok, conns = pcall(getconnections, sig)
                    if ok and type(conns) == "table" then
                        for _, c in ipairs(conns) do
                            pcall(function()
                                if c.Fire then c:Fire()
                                elseif c.Function then c.Function()
                                end
                            end)
                        end
                    end
                end
                swapped = true
            else
                local inset = GuiService:GetGuiInset()
                local pos = tpButton.AbsolutePosition + tpButton.AbsoluteSize / 2 + inset
                VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
                task.wait()
                VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
                swapped = true
            end
        end

        -- 3) fallback remote OnTeleport (exact cache only)
        if not swapped then
            local onTel = _G.__tpOnTelRemote or remoteOf("QuantumCloner/OnTeleport", 0.25)
            if onTel then
                swapped = pcall(function() onTel:FireServer() end)
            end
        end

        -- wait until position swapped / clone consumed
        local _t1 = os.clock()
        while os.clock() - _t1 < 1.0 do
            local h = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if h and prePos then
                local d = h.Position - prePos
                if (d.X * d.X + d.Z * d.Z) > 4 then
                    if _G.SXE_Trace then _G.SXE_Trace("doClone:swapped") end
                    return true
                end
            end
            if not workspace:FindFirstChild(cloneName) then
                return true
            end
            RunService.Heartbeat:Wait()
        end
        if _G.SXE_Trace then _G.SXE_Trace("doClone:swap timeout swappedFlag=" .. tostring(swapped)) end
        return swapped
    end
    -- Move go-to-brainrot (unused post-clone Vanish; keep for elsewhere)
    local function vanishVelMoveThrough(hrp, waypoints, speedOverride)
        if not hrp or not hrp.Parent or not waypoints or #waypoints == 0 then return end
        local _runSpeed = math.clamp(tonumber(speedOverride) or 400, 200, 600)
        local wpIdx = 1
        local done = false
        local conn
        local function finish()
            if done then return end
            done = true
            if hrp and hrp.Parent then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end
            if conn then conn:Disconnect() end
        end
        local lastDist, stall = math.huge, 0
        local ARRIVE_V = 3
        conn = RunService.Heartbeat:Connect(function()
            if not hrp or not hrp.Parent or done then
                if conn then conn:Disconnect() end
                return
            end
            if _G.VanishTPStop then finish() return end
            pcall(equipCarpet)
            local target = waypoints[wpIdx]
            if not target then finish() return end
            local diff = target - hrp.Position
            local mag = diff.Magnitude
            local _arr = math.max(ARRIVE_V, _runSpeed / 60 * 1.25)
            if mag < _arr then
                wpIdx = wpIdx + 1
                if wpIdx > #waypoints then finish() return end
                lastDist, stall = math.huge, 0
                target = waypoints[wpIdx]
                diff = target - hrp.Position
                mag = diff.Magnitude
            end
            if mag > lastDist - 0.05 then stall = stall + 1 else stall = 0 end
            lastDist = mag
            if stall >= 60 then finish() return end
            if mag >= 0.1 then
                local dir = diff.Unit
                if diff.Y > 5 then
                    local hum = hrp.Parent and hrp.Parent:FindFirstChildOfClass("Humanoid")
                    if hum then
                        local st = hum:GetState()
                        if st ~= Enum.HumanoidStateType.Jumping and st ~= Enum.HumanoidStateType.Freefall then
                            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
                            pcall(function() hum.Jump = true end)
                        end
                    end
                end
                -- pleine vitesse GoSpeed, pas de frein climb/corner
                pcall(function()
                    hrp.AssemblyLinearVelocity = Vector3.new(dir.X * _runSpeed, dir.Y * _runSpeed, dir.Z * _runSpeed)
                    hrp.AssemblyAngularVelocity = Vector3.zero
                end)
            end
        end)
        local totalDist = 0
        local prev = hrp.Position
        for _, wp in ipairs(waypoints) do
            totalDist = totalDist + (prev - wp).Magnitude
            prev = wp
        end
        local timeout = totalDist / math.max(_runSpeed, 1) + 2
        local elapsed = 0
        while not done and elapsed < timeout do
            task.wait(0.05)
            elapsed = elapsed + 0.05
        end
        finish()
        vZero(hrp)
    end
    -- Vanish goToBrainrot (route exacte) + move full-speed
    local function goToBrainrot(petPos, slot)
        if not petPos then return end
        local char, hrp
        local _t0 = os.clock()
        repeat
            char = player.Character
            hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then break end
            RunService.Heartbeat:Wait()
        until os.clock() - _t0 > 2
        if not hrp then return end
        pcall(function() hrp.Anchored = false end)
        equipCarpet()

        local h = petPos.Y
        local _slot = tonumber(slot) or _G._curStealSlot
        local _itemFloor = 0
        if _slot then
            if _slot >= 19 then _itemFloor = 3
            elseif _slot >= 11 then _itemFloor = 2
            elseif _slot >= 1 then _itemFloor = 1 end
        end
        local _startY = hrp.Position.Y
        local _myFloor = 0
        if _startY >= -6.9 and _startY <= 8.9 then _myFloor = 1
        elseif _startY >= 11 and _startY <= 23.15 then _myFloor = 2
        elseif _startY > 23.15 then _myFloor = 3 end
        local _approachBelow = (_itemFloor > 0 and _myFloor > 0 and _myFloor < _itemFloor)
        local targetY
        if _itemFloor == 3 then targetY = 23
        elseif _itemFloor == 2 then targetY = _approachBelow and (h - 8) or 17
        else targetY = -4 end
        local _to = Vector3.new(petPos.X, targetY, petPos.Z)
        do
            local _plat = Instance.new("Part")
            _plat.Name = "XenHubTempPlatform"
            _plat.Size = Vector3.new(8, 1, 8)
            _plat.Position = Vector3.new(petPos.X, _to.Y - 4.5, petPos.Z)
            _plat.Anchored = true
            _plat.CanCollide = (not _approachBelow)
            _plat.Transparency = 1
            _plat.Material = Enum.Material.SmoothPlastic
            _plat.Parent = workspace
            if _approachBelow then
                local _lastY
                local _owConn
                _owConn = RunService.Stepped:Connect(function()
                    if not _plat or not _plat.Parent then
                        if _owConn then _owConn:Disconnect() end
                        return
                    end
                    local _c = player.Character
                    local _h = _c and _c:FindFirstChild("HumanoidRootPart")
                    if _h then
                        local _cy = _h.Position.Y
                        if not _lastY then _lastY = _cy end
                        local _dy = _cy - _lastY
                        if (_h.AssemblyLinearVelocity.Y > 1) or (_dy > 0.01 and _dy < 5) then
                            _plat.CanCollide = false
                        else
                            _plat.CanCollide = (_cy > _plat.Position.Y + 0.1)
                        end
                        _lastY = _cy
                    end
                end)
            end
            task.spawn(function()
                local _s = tick()
                while tick() - _s < 20 do
                    if player:GetAttribute("Stealing") or _G.VanishTPStop then break end
                    task.wait(0.1)
                end
                if _plat and _plat.Parent then _plat:Destroy() end
            end)
        end
        local goal = _to
        local _route
        if h >= 11 and h <= 23.15 then
            local underY = math.min(hrp.Position.Y, 0)
            _route = { Vector3.new(petPos.X, underY, petPos.Z), goal }
        else
            _route = { goal }
        end
        -- comme Vanish: VanishGoSpeed ou 400
        local _goSpd = math.clamp(
            tonumber(_G.VanishGoSpeed)
                or tonumber(Config and Config.TpSettings and Config.TpSettings.WalkTPSpeed)
                or 400,
            200, 600
        )
        vanishVelMoveThrough(hrp, _route, _goSpd)

        -- settle court uniquement si pas encore dessus (pas de crawl lent long)
        do
            local flat = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(goal.X, 0, goal.Z)).Magnitude
            local dy = math.abs(hrp.Position.Y - goal.Y)
            if flat > 2.5 or dy > 3 then
                local t0 = os.clock()
                while os.clock() - t0 < 1.2 do
                    if not hrp or not hrp.Parent then break end
                    if player:GetAttribute("Stealing") then break end
                    equipCarpet()
                    local diff = goal - hrp.Position
                    flat = Vector3.new(diff.X, 0, diff.Z).Magnitude
                    dy = math.abs(diff.Y)
                    if flat <= 2.5 and dy <= 3 then
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        break
                    end
                    if diff.Magnitude > 0.1 then
                        pcall(function()
                            hrp.AssemblyLinearVelocity = diff.Unit * _goSpd
                        end)
                    end
                    hrp.AssemblyAngularVelocity = Vector3.zero
                    RunService.Heartbeat:Wait()
                end
            end
        end
        if hrp and hrp.Parent then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
    end
    local InternalStealCache = {}
    local STEAL_HOLD_DURATION = 1.3
    local _stealHoldStart = 0
    local _stealHoldActive = false
    local function buildStealCallbacks(prompt)
        if InternalStealCache[prompt] then return end
        if not prompt or not prompt.Parent then return end
        local data = { holdCallbacks = {}, triggerCallbacks = {}, holdEndCallbacks = {}, ready = true }
        local function grab(sig, into)
            local ok, conns = pcall(getconnections, sig)
            if ok and type(conns) == "table" then
                for _, c in ipairs(conns) do
                    if type(c.Function) == "function" then table.insert(into, c.Function) end
                end
            end
        end
        grab(prompt.PromptButtonHoldBegan, data.holdCallbacks)
        grab(prompt.Triggered, data.triggerCallbacks)
        grab(prompt.PromptButtonHoldEnded, data.holdEndCallbacks)
        if #data.holdCallbacks > 0 or #data.triggerCallbacks > 0 or #data.holdEndCallbacks > 0 then
            InternalStealCache[prompt] = data
        end
    end
    local function executeStealAsync(prompt, restoreMax)
        local data = InternalStealCache[prompt]
        if not data or not data.ready then return false end
        data.ready = false
        _stealHoldStart = tick()
        _stealHoldActive = true
        -- garder la range ouverte pendant tout le hold (sinon 100% client / fail serveur)
        pcall(function() prompt.MaxActivationDistance = math.huge end)
        local hold = STEAL_HOLD_DURATION
        pcall(function()
            local hd = prompt.HoldDuration
            if type(hd) == "number" and hd > 0 then
                hold = math.max(STEAL_HOLD_DURATION, hd + 0.05)
            end
        end)
        _G.SXE_StealStatus = _G.SXE_StealStatus or {}
        _G.SXE_StealStatus.active = true
        _G.SXE_StealStatus.fillStart = _stealHoldStart
        _G.SXE_StealStatus.start = _stealHoldStart
        _G.SXE_StealStatus.duration = hold
        if _stealTarget then _G.SXE_StealStatus.target = _stealTarget end
        task.spawn(function()
            for _, fn in ipairs(data.holdCallbacks) do task.spawn(fn) end
            pcall(function()
                local _st = prompt:GetAttribute("State")
                if _st ~= nil and _st ~= "Steal" then
                    if not _G._xenStealRemote then
                        _G._xenStealRemote = getRemote("RemoteEvent","f40f7d9e-2f0d-4167-b250-899273f46874")
                    end
                    local r = _G._xenStealRemote
                    if r then
                        local _t = workspace:GetServerTimeNow() + 124
                        r:FireServer(_t, "68c86eb7-eb7e-4b4d-96ae-cf7cd847c5b0")
                        r:FireServer(_t, "07b9cc25-2a1f-4a26-a0ec-f2fab578d8bd")
                    end
                end
            end)
            local remain = hold - (tick() - _stealHoldStart)
            if remain > 0 then task.wait(remain) end
            if prompt and prompt.Parent then
                for _, fn in ipairs(data.triggerCallbacks) do task.spawn(fn) end
            end
            for _, fn in ipairs(data.holdEndCallbacks) do task.spawn(fn) end
            _stealHoldActive = false
            if _G.SXE_StealStatus then _G.SXE_StealStatus.active = false end
            if restoreMax ~= nil then
                pcall(function() if prompt and prompt.Parent then prompt.MaxActivationDistance = restoreMax end end)
            end
            task.wait(0.05)
            data.ready = true
        end)
        return true
    end
    local _promptCache = {}
    local function findStealPrompt(pet)
        local ck = tostring(pet.plot) .. ":" .. tostring(pet.slot)
        local cached = _promptCache[ck]
        if cached and cached.Parent then return cached end
        if pet.plot and pet.slot then
            local plots = workspace:FindFirstChild("Plots")
            local plot = plots and plots:FindFirstChild(pet.plot)
            local podiums = plot and plot:FindFirstChild("AnimalPodiums")
            local podium = podiums and podiums:FindFirstChild(tostring(pet.slot))
            if podium then
                local base = podium:FindFirstChild("Base")
                local spawn = base and base:FindFirstChild("Spawn")
                local attach = spawn and spawn:FindFirstChild("PromptAttachment")
                if attach then
                    for _, p in ipairs(attach:GetChildren()) do
                        if p:IsA("ProximityPrompt") then _promptCache[ck] = p; return p end
                    end
                end
                for _, d in ipairs(podium:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then _promptCache[ck] = d; return d end
                end
            end
        end
        if pet.model and pet.model.Parent then
            for _, d in ipairs(pet.model:GetDescendants()) do
                if d:IsA("ProximityPrompt") then return d end
            end
        end
        return nil
    end
    local STEAL_PROXIMITY = 60
    local STEAL_ARM_TIMEOUT = 25
    local _stealTarget = nil
    local _stealArmedAt = 0
    local function timeUntilCanSteal()
        if player:GetAttribute("Stealing") or player:GetAttribute("IsTrading")
            or player:GetAttribute("IsDuelSelecting") or player:GetAttribute("Web") then
            return -1
        end
        return 0
    end
    local function _normName2(s)
        return tostring(s):lower():gsub("[%s%-_'%.]","")
    end
    local function _pickByMode(pets)
        if not pets or #pets == 0 then return nil end
        local C = Config or {}
        local mode = C.StealMode or "Priority"

        -- Helper: pick highest MPS
        local function _highestMPS()
            local best, bv
            for _, p in ipairs(pets) do
                local v = p.mps or 0
                if not bv or v > bv then bv, best = v, p end
            end
            return best
        end

        if mode == "Highest" then
            return _highestMPS()
        end

        if mode == "Priority" then
            -- Search priority list in order (normalized compare)
            if priorityList and #priorityList > 0 then
                for _, pName in ipairs(priorityList) do
                    local sn = _normName2(pName)
                    for _, p in ipairs(pets) do
                        if _normName2(p.name or "") == sn or _normName2(p.index or "") == sn then
                            return p
                        end
                    end
                end
            end
            -- No priority list match — fall back to highest MPS
            return _highestMPS() or pets[1]
        end

        -- Default (Nearest is handled upstream, this handles any other mode)
        return _highestMPS() or pets[1]
    end
    local function _samePet(a, b)
        if not a or not b then return false end
        return a.plot == b.plot and tostring(a.slot) == tostring(b.slot)
    end
    local function pickStealPet(allPets, hrp, fallbackFirst, allowConveyorManual)
        local pet
        if manuallySelectedUID then
            for _, p in ipairs(allPets) do
                if p.plot and p.slot and (p.plot .. "_" .. tostring(p.slot)) == manuallySelectedUID then
                    if allowConveyorManual or not p.conveyor then pet = p; break end
                end
            end
        end
        if not pet then pet = findPetByUID(allPets, getStealTargetUID()) end
        if pet then return fallbackFirst and (pet or allPets[1]) or pet end
        local mode = (Config and Config.StealMode) or "Priority"
        local nc = {}
        for _, p in ipairs(allPets) do if not p.conveyor then nc[#nc + 1] = p end end

        if mode == "Nearest" and hrp then
            -- Pick nearest pet by prompt distance
            local bd
            for _, p in ipairs(nc) do
                local prompt = findStealPrompt(p)
                if prompt and prompt.Parent then
                    local pp = prompt.Parent
                    local ppPos = (pp:IsA("BasePart") and pp.Position)
                        or (pp.Parent and pp.Parent:IsA("BasePart") and pp.Parent.Position)
                    if ppPos then
                        local d = (hrp.Position - ppPos).Magnitude
                        if not bd or d < bd then bd, pet = d, p end
                    end
                end
            end
            -- fallback if no prompt found: closest by position
            if not pet then
                local bd2
                for _, p in ipairs(nc) do
                    if p.position then
                        local d = (hrp.Position - p.position).Magnitude
                        if not bd2 or d < bd2 then bd2, pet = d, p end
                    end
                end
            end
        else
            pet = _pickByMode(nc)
        end
        return fallbackFirst and (pet or allPets[1]) or pet
    end
    local function armSteal(pet)
        if not pet then return end
        _stealTarget = pet; _stealArmedAt = os.clock()
        _G.SXE_StealStatus = _G.SXE_StealStatus or {}
        _G.SXE_StealStatus.target = pet
        -- ne lance PAS la barre ici : seulement quand executeStealAsync arme le hold
    end
    local function disarmSteal()
        _stealTarget = nil
        _G.SXE_StealStatus = _G.SXE_StealStatus or {}
        _G.SXE_StealStatus.target = nil
        _G.SXE_StealStatus.visualTarget = nil
        _G.SXE_StealStatus.active = false
        _G.SXE_StealStatus.fillStart = nil
        _G.SXE_StealStatus.start = nil
    end
    local AUTO_STEAL = (Config and Config.AutoStealEnabled) and true or false
    _G.SXEAutoSteal = function(on) AUTO_STEAL = on ~= false end
    local _stealLastScan = 0
    local _autoLastScan = 0
    local isTeleporting = false
    local _tpStartedAt = 0
    local _cloneTP = false
    local _cloneFired = false
    local _started = false
    local _lastTPOk = false
    local _tpGoalPos = nil
    local function endTP()
        isTeleporting = false
        if _G.SXE_StealStatus then _G.SXE_StealStatus.visualTarget = nil; _G.SXE_StealStatus.fillStart = nil end
        _G.SXEIsTeleporting = false
    end
    RunService.Heartbeat:Connect(function()
        if not AUTO_STEAL then return end
        if not (_started or loadModules()) then return end
        local now = os.clock()
        if AUTO_STEAL and not player:GetAttribute("Stealing")
            and not isTeleporting
            and (now - _autoLastScan) >= 0.25 then
            _autoLastScan = now
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local ok, pets = pcall(scanAllPets, false)
                if ok and pets then
                    local best = pickStealPet(pets, hrp, false, false)
                    if best then
                        if not _samePet(best, _stealTarget) then armSteal(best) end
                    elseif _stealTarget and not _stealHoldActive then
                        disarmSteal()
                    end
                end
            end
        end
        local pet = _stealTarget
        if not pet then return end
        local STEAL_MODE = (Config and Config.StealMode) or "Priority"
        if STEAL_MODE == "Nearest" and now - _stealArmedAt > STEAL_ARM_TIMEOUT then
            disarmSteal(); return
        end
        if now - _stealLastScan < 0.067 then return end
        _stealLastScan = now
        local t = timeUntilCanSteal()
        if t == -1 then
            if player:GetAttribute("Stealing") then disarmSteal() end
            return
        end
        if t > 0 and t > STEAL_HOLD_DURATION then return end
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local prompt = findStealPrompt(pet)
        if not prompt or not prompt.Parent then return end
        local pp = prompt.Parent
        local ppPos = (pp and pp:IsA("BasePart") and pp.Position)
            or (pp and pp.Parent and pp.Parent:IsA("BasePart") and pp.Parent.Position)
        local _inCloneTP = isTeleporting and _cloneTP and _cloneFired
        if not _inCloneTP and ppPos and (hrp.Position - ppPos).Magnitude > STEAL_PROXIMITY then return end
        local oldMax
        pcall(function() oldMax = prompt.MaxActivationDistance end)
        pcall(function() prompt.MaxActivationDistance = math.huge end)
        buildStealCallbacks(prompt)
        if InternalStealCache[prompt] then
            -- ne PAS restore MaxActivationDistance ici: executeStealAsync le fait en fin de hold
            if not executeStealAsync(prompt, oldMax) and oldMax ~= nil then
                pcall(function() prompt.MaxActivationDistance = oldMax end)
            end
        elseif oldMax ~= nil then
            pcall(function() prompt.MaxActivationDistance = oldMax end)
        end
    end)
    -- Arriving on a brainrot ended in a visible hop: the Humanoid was still free
    -- to enter Jumping while we pinned it in place with CFrame. Mute the state for
    -- the arrival and restore it after.
    local function muteJump(seconds)
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        pcall(function()
            hum.Jump = false
            hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
        end)
        task.delay(seconds or 3, function()
            local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end) end
        end)
    end
    local function healLock(hum)
        local maxHP = hum.MaxHealth; hum.Health = maxHP
        local conn; conn = RunService.Heartbeat:Connect(function()
            if not hum or not hum.Parent or hum.Health <= 0 then conn:Disconnect(); return end
            hum.Health = maxHP
        end); return conn
    end
    -- Vanish TP death guard: pendant TP + grace apres clone/snap (fall damage / void)
    do
        local _grace = 0
        local _armedChar = nil
        RunService.Heartbeat:Connect(function()
            if _G.VanishTPNoDeath == false then return end
            if isTeleporting or os.clock() < (_G.VanishTPGuardUntil or 0) then
                _grace = os.clock() + 1.5
            end
            local guard = (os.clock() <= _grace)
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if guard and hum then
                if _armedChar ~= char then
                    _armedChar = char
                    pcall(function()
                        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
                        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                        hum.BreakJointsOnDeath = false
                    end)
                end
                if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
            elseif _armedChar then
                local _c = _armedChar
                _armedChar = nil
                if hum and char == _c then
                    pcall(function()
                        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
                        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
                    end)
                end
            end
        end)
    end
    -- One teleport attempt. Never call directly: doVelocityTP below owns the
    -- re-entrancy lock, the arrival check and the retries.
    local function _tpAttempt(_useCache)
        _lastTPOk = false
        isTeleporting = true
        _G.SXEIsTeleporting = true
        _G._SXEScanFrozenUntil = os.clock() + 10
        _tpStartedAt = os.clock()
        _cloneTP = false
        _cloneFired = false
        if not NetModule then pcall(loadNet) end
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then endTP(); return false, "nochar" end
        local allPets = scanAllPets(not _useCache)
        if #allPets == 0 then allPets = scanAllPets(true) end
        if #allPets == 0 then
            local _t0 = os.clock()
            while #allPets == 0 and os.clock() - _t0 < 4 do
                task.wait(0.15)
                allPets = scanAllPets(true)
            end
        end
        if #allPets == 0 then endTP(); return false, "nopets" end
        local pet = pickStealPet(allPets, hrp, true, true)
        if not pet or not pet.position then endTP(); return false, "notarget" end
        if pet then pcall(armSteal, pet) end
        local _tpSpd = (Config and Config.TpSettings and Config.TpSettings.GrabbleTPSpeed) or 400
        local _cloneDelay = (Config and Config.TpSettings and Config.TpSettings.CloneDelayVal) or 0.35
        local petPos = pet.position
        local petName = pet.name
        _tpGoalPos = petPos
        local adjY = petPos.Y
        if TALL_PETS[petName] then adjY = petPos.Y - TALL_OFFSET end
        local coordTable = adjY > UPPER_Y_THRESHOLD and UPPER or LOWER
        if pet.conveyor then
            local model = pet.model
            local healConn = healLock(hum)
            carpetEngage()
            vZero(hrp)
            local function livePos()
                if not model or not model.Parent then return nil end
                local part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
                return part and part.Position or nil
            end
            local _t0 = os.clock()
            local lastDist, stall = math.huge, 0
            while os.clock() - _t0 < 8 do
                if not hrp or not hrp.Parent then break end
                local lp = livePos()
                if not lp then break end
                local diff = lp - hrp.Position
                if diff.Magnitude <= 6 then break end
                equipCarpet()
                if diff.Magnitude > lastDist - 0.05 then stall = stall + 1 else stall = 0 end
                lastDist = diff.Magnitude
                if stall >= 30 then break end
                setDirectVelocity(hrp, diff, _tpSpd)
                RunService.Heartbeat:Wait()
            end
            vZero(hrp)
            healConn:Disconnect()
            _lastTPOk = true
            endTP()
            return true
        end
        if petPos.Y <= 8.9 and isPlotUnlocked(pet.plot) then
            local healConn = healLock(hum)
            carpetEngage()
            vZero(hrp)
            local _to = Vector3.new(petPos.X, -4, petPos.Z)
            local _faceDir
            do
                local idx = getClosestBaseIdx(petPos)
                local _, frontFace = buildFrontCandidate(idx, false, hrp.Position.Z)
                _faceDir = frontFace
            end
            local route = computeRoute(hrp.Position, _to, _faceDir)
            if not route or #route == 0 then route = { _to } end
            muteJump(6)
            if #route == 1 and _clearWide(hrp.Position, _to) then
                velGlideTo(hrp, _to, _tpSpd, _faceDir)
            else
                velMoveThrough(hrp, route, _tpSpd, true, #route > 3, false)
            end
            if hrp and hrp.Parent then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end
            healConn:Disconnect()
            _lastTPOk = true
            endTP()
            return true
        end
        _cloneTP = true
        _G.SXE_StealStatus = _G.SXE_StealStatus or {}
        _G.SXE_StealStatus.visualTarget = pet
        _stealTarget = pet
        _G.SXE_StealStatus.target = pet
        -- pas de fillStart ici : barre seulement au vrai hold (executeStealAsync)
        local closestData, skyKey = findClosest(petPos, coordTable)
        if not closestData or not skyKey then endTP(); return false, "nocoord" end
        local destPos = closestData.coord
        local healConn = healLock(hum)
        carpetEngage()
        vZero(hrp)
        local facingDir = closestData.facing == "NORTH" and Vector3.new(0, 0, -1) or Vector3.new(0, 0, 1)
        do
            local isUpper = (coordTable == UPPER)
            local idx = getClosestBaseIdx(petPos)
            local frontCoord, frontFace = buildFrontCandidate(idx, isUpper, hrp.Position.Z)
            local bestCoord, bestFace = frontCoord, frontFace
            local bestDist = (hrp.Position - frontCoord).Magnitude
            for _, d in ipairs(plotSides(coordTable, idx)) do
                local dd = (hrp.Position - d.coord).Magnitude
                if dd < bestDist then
                    bestDist = dd
                    bestCoord = d.coord
                    bestFace = d.facing == "NORTH" and Vector3.new(0, 0, -1) or Vector3.new(0, 0, 1)
                end
            end
            destPos = bestCoord
            facingDir = bestFace
        end
        if hrp and hrp.Parent then
            hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + facingDir)
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
        local _stepped, _useRamp = buildApproachWaypoints(hrp.Position, destPos, facingDir)
        muteJump(10)
        task.wait(0.25)
        if _useRamp and #_stepped == 1 and destPos.Y <= 10 then
            velGlideTo(hrp, destPos, _tpSpd, facingDir)
        elseif #_stepped <= 2 and _clearWide(hrp.Position, destPos) and destPos.Y <= 10 then
            velGlideTo(hrp, destPos, _tpSpd, facingDir)
        elseif _useRamp then
            velMoveThrough(hrp, _stepped, _tpSpd, true, #_stepped > 4, true)
        else
            velMoveThrough(hrp, _stepped, _tpSpd, true, #_stepped > 3, false)
        end
        -- ===== Exact Vanish: pre-clone → clone → post-clone → brainrot snap =====
        if hrp and hrp.Parent then
            hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + facingDir)
        end
        vZero(hrp)

        local syncFrames = 5
        local syncConn
        syncConn = RunService.Heartbeat:Connect(function()
            if not hrp or not hrp.Parent then syncConn:Disconnect(); return end
            syncFrames = syncFrames - 1
            hrp.CFrame = CFrame.new(destPos, destPos + facingDir)
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            if syncFrames <= 0 then syncConn:Disconnect() end
        end)

        for _ = 1, 20 do
            task.wait(0.05)
            if hum and hum.Parent and hum.FloorMaterial ~= Enum.Material.Air then break end
        end

        isTeleporting = false
        _G.VanishTPGuardUntil = os.clock() + 12
        _cloneFired = true

        do
            local char = player.Character
            local stable = 0
            for _ = 1, 30 do
                local _hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not _hrp or not _hrp.Parent then break end
                local flat = (Vector3.new(_hrp.Position.X, 0, _hrp.Position.Z) - Vector3.new(destPos.X, 0, destPos.Z)).Magnitude
                if flat <= 3.5 and math.abs(_hrp.Position.Y - destPos.Y) <= 4 then
                    stable = stable + 1
                    if stable >= 3 then break end
                else
                    stable = 0
                    pcall(function() _hrp.CFrame = CFrame.new(destPos, destPos + facingDir) end)
                    _hrp.AssemblyLinearVelocity = Vector3.zero
                    _hrp.AssemblyAngularVelocity = Vector3.zero
                end
                RunService.Heartbeat:Wait()
            end
        end

        local _ahrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local _clonePos = (_ahrp and _ahrp.Parent and _ahrp.Position) or destPos

        local _clonePlat = Instance.new("Part")
        _clonePlat.Name = "XenHubClonePlatform"
        _clonePlat.Size = Vector3.new(12, 1, 12)
        _clonePlat.Position = Vector3.new(_clonePos.X, _clonePos.Y - 3, _clonePos.Z)
        _clonePlat.Anchored = true
        _clonePlat.CanCollide = true
        _clonePlat.Transparency = 1
        _clonePlat.Material = Enum.Material.SmoothPlastic
        _clonePlat.Parent = workspace

        if _ahrp and _ahrp.Parent then
            _ahrp.AssemblyLinearVelocity = Vector3.zero
            _ahrp.AssemblyAngularVelocity = Vector3.zero
        end

        local _preClonePos, _preCloneChar
        do
            _preCloneChar = player.Character
            local _h = _preCloneChar and _preCloneChar:FindFirstChild("HumanoidRootPart")
            _preClonePos = _h and _h.Position or destPos
        end
        local _charAdded = false
        local _caConn = player.CharacterAdded:Connect(function() _charAdded = true end)

        _G.VanishStealHold = false

        task.wait(tonumber(_cloneDelay) or tonumber(_G.TPCloneDelay) or tonumber(_G.LandingDelay) or 0.05)

        if facingDir and facingDir.Magnitude > 0.1 then
            local _pinHum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if _pinHum then pcall(function() _pinHum.AutoRotate = false end) end
            for _ = 1, 4 do
                local _h = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                if not _h or not _h.Parent then break end
                pcall(function()
                    _h.CFrame = CFrame.new(_h.Position, _h.Position + facingDir)
                    _h.AssemblyLinearVelocity = Vector3.zero
                    _h.AssemblyAngularVelocity = Vector3.zero
                end)
                RunService.Heartbeat:Wait()
            end
        end

        local _cloneOk = doClone()
        if _clonePlat then pcall(function() _clonePlat:Destroy() end); _clonePlat = nil end
        do
            local _t0 = os.clock()
            repeat
                if _charAdded then break end
                if player.Character ~= _preCloneChar then break end
                local _h = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                if _h then
                    local _dx = _h.Position.X - _preClonePos.X
                    local _dz = _h.Position.Z - _preClonePos.Z
                    if (_dx * _dx + _dz * _dz) > 4 then break end
                end
                RunService.Heartbeat:Wait()
            until os.clock() - _t0 > 1.2
        end
        if _caConn then _caConn:Disconnect() end

        pcall(function()
            local _rh = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if _rh then _rh.AutoRotate = true end
        end)

        pcall(function() if healConn then healConn:Disconnect() end end)
        do
            local _nh = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if _nh then healConn = healLock(_nh) end
        end

        local _insidePlot = false
        do
            task.wait(0.05)
            local _c = player.Character
            local _h = _c and _c:FindFirstChild("HumanoidRootPart")
            local plotsFolder = workspace:FindFirstChild("Plots")
            if _h and plotsFolder then
                local _rad = (petPos.Y <= 8.9) and 26 or 25
                local p = _h.Position
                for _, plot in ipairs(plotsFolder:GetChildren()) do
                    pcall(function()
                        local pp = plot:GetPivot().Position
                        if math.abs(p.X - pp.X) < _rad and math.abs(p.Z - pp.Z) < _rad then
                            _insidePlot = true
                        end
                    end)
                    if _insidePlot then break end
                end
            end
        end

        if _cloneOk and _insidePlot then
            _G._curStealSlot = tonumber(pet and pet.slot) or _G._curStealSlot
            -- snap instant + hold; floor3 = pin depuis le 2e (Y21) jusqu'a fin du steal
            local _SNAP_HOLD = 1.15
            do
                local h = petPos.Y
                local function _isCarrying()
                    local st = _G.SXE_StealStatus
                    return (st and (st.carrying or st.hasPet)) or player:GetAttribute("HasBrainrot") == true
                end
                if h > 8.9 and h <= 23.15 then
                    local function snapToSpot()
                        local _c = player.Character
                        local _h = _c and _c:FindFirstChild("HumanoidRootPart")
                        if _h and _h.Parent then
                            pcall(function()
                                _h.CFrame = CFrame.new(petPos.X, petPos.Y + 6, petPos.Z)
                                _h.AssemblyLinearVelocity = Vector3.zero
                                _h.AssemblyAngularVelocity = Vector3.zero
                            end)
                        end
                    end
                    snapToSpot()
                    pcall(armSteal, pet)
                    local _s = tick()
                    while tick() - _s < _SNAP_HOLD do
                        if player:GetAttribute("Stealing") then break end
                        if _G.SXE_StealStatus and _G.SXE_StealStatus.active then break end
                        if _isCarrying() then break end
                        snapToSpot()
                        RunService.Heartbeat:Wait()
                    end
                elseif h > 23.15 then
                    -- 3e etage: tenir sous le pet (niveau 2e) + plateforme pour pas tomber
                    local ty = 21
                    local _plat
                    pcall(function()
                        _plat = Instance.new("Part")
                        _plat.Name = "XenHubFloor3Hold"
                        _plat.Size = Vector3.new(10, 1, 10)
                        _plat.Position = Vector3.new(petPos.X, ty - 4.5, petPos.Z)
                        _plat.Anchored = true
                        _plat.CanCollide = true
                        _plat.Transparency = 1
                        _plat.Material = Enum.Material.SmoothPlastic
                        _plat.Parent = workspace
                    end)
                    local function snapToSpot()
                        local _c = player.Character
                        local _h = _c and _c:FindFirstChild("HumanoidRootPart")
                        if _h and _h.Parent then
                            pcall(function()
                                _h.CFrame = CFrame.new(petPos.X, ty, petPos.Z)
                                _h.AssemblyLinearVelocity = Vector3.zero
                                _h.AssemblyAngularVelocity = Vector3.zero
                            end)
                        end
                    end
                    snapToSpot()
                    pcall(armSteal, pet)
                    -- Float bajo el brainrot (piso 3): se desactiva solo a los 6s,
                    -- o de inmediato al entrar en modo Stealing.
                    local _FLOAT_MAX = 6
                    local _s = tick()
                    while tick() - _s < _FLOAT_MAX do
                        if _isCarrying() then break end
                        if player:GetAttribute("Stealing") then break end
                        if _G.SXE_StealStatus and _G.SXE_StealStatus.active then break end
                        snapToSpot()
                        RunService.Heartbeat:Wait()
                    end
                    if _plat and _plat.Parent then
                        task.delay(2, function()
                            if _plat and _plat.Parent then pcall(function() _plat:Destroy() end) end
                        end)
                    end
                else
                    local ty
                    if h >= -6.9 and h <= 8.9 then ty = -4
                    else ty = petPos.Y end
                    local function snapToSpot()
                        local _c = player.Character
                        local _h = _c and _c:FindFirstChild("HumanoidRootPart")
                        local _hum = _c and _c:FindFirstChildOfClass("Humanoid")
                        if _h and _h.Parent then
                            local off = 3
                            if _hum then off = _hum.HipHeight + _h.Size.Y * 0.5 end
                            pcall(function()
                                _h.CFrame = CFrame.new(petPos.X, ty + off, petPos.Z)
                                _h.AssemblyLinearVelocity = Vector3.zero
                                _h.AssemblyAngularVelocity = Vector3.zero
                            end)
                        end
                    end
                    snapToSpot()
                    pcall(armSteal, pet)
                    local _s = tick()
                    while tick() - _s < _SNAP_HOLD do
                        if player:GetAttribute("Stealing") then break end
                        if _G.SXE_StealStatus and _G.SXE_StealStatus.active then break end
                        if _isCarrying() then break end
                        snapToSpot()
                        RunService.Heartbeat:Wait()
                    end
                end
            end
        end

        pcall(function() if healConn then healConn:Disconnect() end end)
        _lastTPOk = true
        endTP()
        return true
    end
    -- Did we actually end up at the brainrot we went for? A teleport that runs to
    -- completion but leaves us across the map is a failure, and used to be
    -- reported as a success.
    local TP_ARRIVE_RADIUS = 70
    local function _tpArrived()
        if not _tpGoalPos then return _lastTPOk end
        local st = _G.SXE_StealStatus
        if (st and (st.carrying or st.hasPet)) or player:GetAttribute("HasBrainrot") == true then return true end
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not hrp or not hrp.Parent then return false end
        return (hrp.Position - _tpGoalPos).Magnitude <= TP_ARRIVE_RADIUS
    end
    -- Public entry point. Retries the whole run instead of leaving the player
    -- stranded, and always releases the lock -- an attempt that errored out used
    -- to keep isTeleporting set, which silently ate every keypress for 30s.
    local TP_MAX_ATTEMPTS = 3
    local function doVelocityTP(_useCache)
        if isTeleporting then
            -- Stale lock from an attempt that errored: reclaim it instead of
            -- refusing to teleport for the rest of the window.
            if (os.clock() - _tpStartedAt) < 12 then return false end
            endTP()
        end
        for attempt = 1, TP_MAX_ATTEMPTS do
            _tpGoalPos = nil
            -- A retry usually follows a death or a lagback: wait for the character
            -- to come back instead of burning the attempt on a missing HRP.
            if not (player.Character and player.Character:FindFirstChild("HumanoidRootPart")) then
                local _w = os.clock()
                repeat task.wait(0.1)
                until (player.Character and player.Character:FindFirstChild("HumanoidRootPart"))
                    or os.clock() - _w > 6
                task.wait(0.3)
                pcall(carpetEngage)
            end
            local ok, res, reason = pcall(_tpAttempt, _useCache and attempt == 1)
            endTP()
            if not ok then warn("[XiHub] TP attempt " .. attempt .. " errored: " .. tostring(res)) end
            if ok and res ~= false and _tpArrived() then
                _lastTPOk = true
                return true
            end
            _lastTPOk = false
            -- Nothing to teleport to: retrying the same scan won't conjure a target.
            if ok and (reason == "nopets" or reason == "notarget" or reason == "nocoord") then
                pcall(ShowNotification, "TELEPORT", "no brainrot available")
                return false
            end
            if attempt < TP_MAX_ATTEMPTS then
                -- fresh scan on every retry: the pet we aimed at may be gone
                task.wait(0.35)
            end
        end
        pcall(ShowNotification, "TELEPORT", "failed " .. TP_MAX_ATTEMPTS .. "x - retry manually")
        return false
    end
    _G.SXE_ExecuteManualTP = function()
        task.spawn(function() pcall(doVelocityTP) end)
    end
    task.spawn(function() pcall(loadModules) pcall(loadNet) end)
    task.spawn(function()
        local _w0 = os.clock()
        repeat task.wait(0.05) until _G.__tpRemotesReady or (os.clock() - _w0 > 8)
        local ch = player.Character or player.CharacterAdded:Wait()
        ch:WaitForChild("HumanoidRootPart", 15)
        pcall(carpetEngage)
        _G.__tpCarpetReady = true
    end)
    -- Auto TP au spawn (ne bloque plus sur carpetReady seul)
    task.spawn(function()
        if Config.TpSettings.TpOnLoad == false then
            local _t0 = os.clock()
            while os.clock() - _t0 < 20 do
                local ok, p = pcall(scanAllPets, true)
                if ok and p and #p > 0 then break end
                task.wait(0.2)
            end
            _started = true
            return
        end
        -- Wait TP Delay before first auto-TP
        local _tpDelay = tonumber(Config.TpSettings and Config.TpSettings.TpDelay) or 1.5
        if _tpDelay > 0 then
            task.wait(_tpDelay)
        end
        local _t0 = os.clock()
        local _gotOnce = false
        while os.clock() - _t0 < 45 do
            if not isTeleporting and not _scansFrozen() then
                local ok, pets = pcall(scanAllPets, not _gotOnce)
                if ok and pets and #pets > 0 then
                    _gotOnce = true
                    local _c = player.Character
                    if _c and _c:FindFirstChild("HumanoidRootPart") then
                        -- carpet en parallele; TP peut demarrer meme si carpetReady pas encore set
                        if not _G.__tpCarpetReady then pcall(carpetEngage); _G.__tpCarpetReady = true end
                        local okRun, res = pcall(doVelocityTP, true)
                        if okRun and (res == true or _lastTPOk) then
                            _started = true
                            return
                        end
                    end
                end
            end
            task.wait(0.15)
        end
        _started = true
    end)
end
task.defer(function()
    local function applyUnwalkAlways(char)
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        local animate = char:FindFirstChild("Animate")
        if animate then animate.Disabled = true end
        if animator then
            local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
            if ok and tracks then for _, t in ipairs(tracks) do pcall(function() t:Stop(0) end) end end
        end
    end
    local function hook(char)
        task.spawn(function()
            char:WaitForChild("Humanoid", 10); task.wait(0.05)
            for i = 1, 8 do
                if player.Character ~= char then break end
                applyUnwalkAlways(char); task.wait(0.25)
            end
        end)
    end
    if player.Character then hook(player.Character) end
    player.CharacterAdded:Connect(hook)
    local _unwalkLast = 0
    RunService.Heartbeat:Connect(function()
        local now = os.clock()
        if now - _unwalkLast < 1.5 then return end
        _unwalkLast = now
        local char = player.Character
        if char then applyUnwalkAlways(char) end
    end)
end)
local tpSpeedSettingsPanel, tpSpeedSettingsBody
local priorityPanel, priorityBody
local keybindsPanel, keybindsBody


-- ============================================================
-- DROP BRAINROT (keybind)
-- ============================================================
local function dropBrainrot()
    -- disabled UI feature; still used silently by reset
    local lp = LocalPlayer
    local char = lp.Character
    if not char then return end
    pcall(function()
        if lp:GetAttribute("Stealing") ~= nil then lp:SetAttribute("Stealing", false) end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum:UnequipTools() end
    end)
end
_G.dropBrainrot = dropBrainrot


-- ============================================================
-- INSTANT RESET (void CFrame method -- no remotes, no hooks)
-- ============================================================
-- The character is shoved far outside the map so the server's own out-of-bounds
-- check kills and respawns it. A Heartbeat re-applies the CFrame until the
-- respawn lands, otherwise the server's position correction pulls the character
-- back before the check fires. Bound to Config.ResetKey and to the native
-- Esc -> Reset button.
instaResetCooldown = false
local _voidResetCFrame = CFrame.new(1000003.56, 999999.69, 8.17)
function instantReset()
    if instaResetCooldown then return end
    instaResetCooldown = true
    task.spawn(function()
        pcall(function()
            local lp = LocalPlayer
            local Character = lp.Character
            if not Character then return end
            local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
            local Humanoid = Character:FindFirstChildOfClass("Humanoid")
            if not HumanoidRootPart or not Humanoid then return end

            -- Hold the carpet through the reset so the respawn keeps it equipped
            local backpack = lp:FindFirstChildOfClass("Backpack")
            local carpet = (backpack and (backpack:FindFirstChild("Flying Carpet") or backpack:FindFirstChild("FlyingCarpet")))
                or Character:FindFirstChild("Flying Carpet")
                or Character:FindFirstChild("FlyingCarpet")
            if carpet then carpet.Parent = Character end

            -- Freeze the camera briefly so the void TP doesn't disorient
            local cam = Workspace.CurrentCamera
            if cam then
                cam.CameraType = Enum.CameraType.Scriptable
                task.delay(0.6, function()
                    pcall(function()
                        local c = Workspace.CurrentCamera
                        if not c then return end
                        c.CameraType = Enum.CameraType.Custom
                        local newChar = lp.Character
                        local newHum = newChar and newChar:FindFirstChildOfClass("Humanoid")
                        if newHum then c.CameraSubject = newHum end
                    end)
                end)
            end

            HumanoidRootPart.CFrame = _voidResetCFrame

            local heartbeatConn
            heartbeatConn = RunService.Heartbeat:Connect(function()
                if not Character.Parent or not Humanoid or Humanoid.Health <= 0 then
                    if heartbeatConn then heartbeatConn:Disconnect() end
                    return
                end
                pcall(function() HumanoidRootPart.CFrame = _voidResetCFrame end)
            end)
            task.delay(1.5, function()
                if heartbeatConn then pcall(function() heartbeatConn:Disconnect() end) end
            end)
        end)
        task.delay(1.5, function() instaResetCooldown = false end)
    end)
end
_G.InstantReset = instantReset

-- Route the native Esc -> Reset button through the same reset.
do
    local resetBindable = Instance.new("BindableEvent")
    resetBindable.Event:Connect(function() pcall(instantReset) end)
    task.spawn(function()
        for _ = 1, 12 do
            local ok = pcall(function()
                game:GetService("StarterGui"):SetCore("ResetButtonCallback", resetBindable)
            end)
            if ok then break end
            task.wait(1)
        end
    end)
end

-- Kept for callers that reset on a balloon hit: rate-limited to one per 20s.
local lastBalloonResetTime = 0
function executeReset(isBalloon)
    if isBalloon then
        if tick() - lastBalloonResetTime < 20 then return end
        lastBalloonResetTime = tick()
    end
    instantReset()
end
_G.executeReset = executeReset



-- ============================================================
-- ANTI BEE & DISCO (fix inverted controls via PlayerModule.moveFunction)
-- ============================================================
do
    local ab = { running = false, connections = {} }

    local BAD_LIGHT = {
        BeeBlur=true, ColorCorrection=true, DiscoEffect=true, Blur=true,
        Blue=true, Bloom=true, DepthOfField=true, BeeEffect=true,
        Disco=true, Boogie=true, BoogieBomb=true, DiscoBall=true,
    }

    local function nukeLighting(obj)
        if not obj or not obj.Parent then return end
        if BAD_LIGHT[obj.Name] then
            pcall(function() obj:Destroy() end)
            return
        end
        local nl = string.lower(tostring(obj.Name or ""))
        if nl:find("bee",1,true) or nl:find("disco",1,true) or nl:find("boogie",1,true) or nl:find("blur",1,true) then
            if obj:IsA("BlurEffect") or obj:IsA("ColorCorrectionEffect") or obj:IsA("BloomEffect")
                or obj:IsA("DepthOfFieldEffect") or obj:IsA("ParticleEmitter") or obj:IsA("Sound") then
                pcall(function()
                    if obj:IsA("Sound") then obj:Stop(); obj.Volume = 0 end
                    obj:Destroy()
                end)
            end
        end
    end

    -- THE real anti-invert: restore PlayerModule Controls.moveFunction
    local originalMoveFunction = nil
    local movementController = nil

    local function captureMoveFunction()
        local ok, err = pcall(function()
            local ps = LocalPlayer:WaitForChild("PlayerScripts", 10)
            if not ps then return end
            local pm = ps:FindFirstChild("PlayerModule") or ps:WaitForChild("PlayerModule", 5)
            if not pm then return end
            local mod = require(pm)
            if not mod or type(mod.GetControls) ~= "function" then return end
            local ctrl = mod:GetControls()
            if not ctrl then return end
            movementController = ctrl
            if ctrl.moveFunction then
                originalMoveFunction = ctrl.moveFunction
            end
        end)
        return originalMoveFunction ~= nil
    end

    local function restoreControls()
        if not movementController then
            captureMoveFunction()
        end
        if movementController and originalMoveFunction then
            if movementController.moveFunction ~= originalMoveFunction then
                movementController.moveFunction = originalMoveFunction
                return true
            end
        end
        return false
    end

    local function clearBeeVisuals()
        local Lighting = game:GetService("Lighting")
        for _, o in ipairs(Lighting:GetChildren()) do nukeLighting(o) end
        local cam = Workspace.CurrentCamera
        if cam then
            local target = tonumber(Config.FOV) or 70
            if math.abs(cam.FieldOfView - target) > 0.2 then
                cam.FieldOfView = target
            end
            for _, fx in ipairs(cam:GetChildren()) do
                if fx:IsA("BlurEffect") or fx:IsA("DepthOfFieldEffect") or fx:IsA("ColorCorrectionEffect") then
                    pcall(function() fx:Destroy() end)
                end
            end
        end
        local char = LocalPlayer.Character
        if char then
            local head = char:FindFirstChild("Head")
            if head then
                for _, p in ipairs(head:GetChildren()) do
                    if p:IsA("ParticleEmitter") then pcall(function() p:Destroy() end) end
                end
            end
            for _, d in ipairs(char:GetDescendants()) do
                local nl = string.lower(d.Name or "")
                if (d:IsA("ParticleEmitter") or d:IsA("Sound")) and (nl:find("bee",1,true) or nl:find("buzz",1,true)) then
                    pcall(function()
                        if d:IsA("Sound") then d:Stop(); d.Volume = 0 end
                        d:Destroy()
                    end)
                end
            end
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function()
                    local anim = hum:FindFirstChildOfClass("Animator")
                    if not anim then return end
                    for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
                        local n = string.lower(tostring(tr.Name or ""))
                        local id = ""
                        pcall(function() id = tostring(tr.Animation and tr.Animation.AnimationId or "") end)
                        if n:find("boogie",1,true) or n:find("disco",1,true) or n:find("dance",1,true)
                            or id:find("109061983885712", 1, true) then
                            tr:Stop(0)
                        end
                    end
                end)
            end
        end
        pcall(function()
            local ps = LocalPlayer:FindFirstChild("PlayerScripts")
            local bee = ps and ps:FindFirstChild("Bee", true)
            local buzz = bee and bee:FindFirstChild("Buzzing")
            if buzz and buzz:IsA("Sound") then buzz:Stop(); buzz.Volume = 0 end
        end)
    end

    function ab.Enable()
        if ab.running then return end
        ab.running = true
        captureMoveFunction()
        task.spawn(function()
            -- retry capture if PlayerModule loads late
            for _ = 1, 20 do
                if originalMoveFunction then break end
                task.wait(0.5)
                captureMoveFunction()
            end
        end)

        local Lighting = game:GetService("Lighting")
        for _, o in ipairs(Lighting:GetChildren()) do nukeLighting(o) end
        table.insert(ab.connections, Lighting.ChildAdded:Connect(function(obj)
            if ab.running and Config.AntiBeeDisco then nukeLighting(obj) end
        end))

        -- FPS-friendly: restore controls ~10x/s, FOV on RenderStepped only when needed
        local _lastRestore = 0
        table.insert(ab.connections, RunService.Heartbeat:Connect(function()
            if not ab.running or not Config.AntiBeeDisco then return end
            local now = os.clock()
            if now - _lastRestore < 0.08 then return end
            _lastRestore = now
            restoreControls()
        end))
        table.insert(ab.connections, RunService.RenderStepped:Connect(function()
            if not ab.running or not Config.AntiBeeDisco then return end
            local cam = Workspace.CurrentCamera
            if cam then
                local target = tonumber(Config.FOV) or 70
                if math.abs(cam.FieldOfView - target) > 0.5 then
                    cam.FieldOfView = target
                end
            end
        end))

        task.spawn(function()
            while ab.running do
                if Config.AntiBeeDisco then
                    pcall(clearBeeVisuals)
                    pcall(restoreControls)
                end
                task.wait(0.15)
            end
        end)

        pcall(clearBeeVisuals)
        if ShowNotification then ShowNotification("ANTI BEE & DISCO", "ON - controls locked") end
    end

    function ab.Disable()
        if not ab.running then return end
        ab.running = false
        for _, conn in ipairs(ab.connections) do
            if typeof(conn) == "RBXScriptConnection" then conn:Disconnect() end
        end
        ab.connections = {}
        if ShowNotification then ShowNotification("ANTI BEE & DISCO", "Disabled") end
    end

    _G.ANTI_BEE_DISCO = ab
    if Config.AntiBeeDisco then
        task.delay(1.0, function()
            if Config.AntiBeeDisco and ab.Enable then ab.Enable() end
        end)
    end
end


-- ── Panel de Keybinds ────────────────────────────────────────────────
pcall(function()
    keybindsPanel, keybindsBody = makeQuickPanel(
        "Keybinds",
        UDim2.fromOffset(260, 320),
        UDim2.fromOffset(160, 160)
    )
    keybindsPanel.Visible = false
    applySavedPosition("Keybinds", keybindsPanel)

    -- Funcion helper para crear una fila de rebind
    local function makeKbRow(label, configKey, default)
        local row = Instance.new("Frame", keybindsBody)
        row.Size = UDim2.new(1, -4, 0, 36)
        row.BackgroundTransparency = 1

        local lbl = Instance.new("TextLabel", row)
        lbl.Size = UDim2.new(1, -130, 1, 0)
        lbl.Position = UDim2.new(0, 6, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = label
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 12
        lbl.TextColor3 = Theme.TextPrimary
        lbl.TextXAlignment = Enum.TextXAlignment.Left

        -- Botón X (limpiar keybind)
        local clearBtn = Instance.new("TextButton", row)
        clearBtn.Size = UDim2.new(0, 24, 0, 24)
        clearBtn.Position = UDim2.new(1, -126, 0.5, -12)
        clearBtn.Font = Enum.Font.GothamBold
        clearBtn.TextSize = 14
        clearBtn.AutoButtonColor = false
        clearBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
        clearBtn.TextColor3 = Color3.new(1, 1, 1)
        clearBtn.BorderSizePixel = 0
        clearBtn.Text = "✕"
        clearBtn.ZIndex = 5
        Instance.new("UICorner", clearBtn).CornerRadius = UDim.new(0, 5)

        local btn = Instance.new("TextButton", row)
        btn.Size = UDim2.new(0, 88, 0, 24)
        btn.Position = UDim2.new(1, -92, 0.5, -12)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 11
        btn.AutoButtonColor = false
        btn.BackgroundColor3 = Theme.SoftButton
        btn.TextColor3 = Theme.Accent1
        btn.BorderSizePixel = 0
        local currentKey = tostring(Config[configKey] or default)
        btn.Text = currentKey == "NONE" and "[NONE]" or ("[" .. currentKey .. "]")
        btn.TextColor3 = currentKey == "NONE" and Theme.TextSecondary or Theme.Accent1
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

        local listening = false
        local conn

        -- Botón principal: capturar nueva tecla
        btn.MouseButton1Click:Connect(function()
            if listening then return end
            listening = true
            btn.Text = "..."
            btn.TextColor3 = Theme.Accent
            conn = UIS.InputBegan:Connect(function(inp, gp)
                if gp then return end
                if inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
                local kn = inp.KeyCode.Name
                if kn == "Unknown" then return end
                Config[configKey] = kn
                SaveConfig()
                if configKey == "MenuKey" and _G.SXE_SetMenuKey then
                    pcall(_G.SXE_SetMenuKey, kn)
                end
                btn.Text = "[" .. kn .. "]"
                btn.TextColor3 = Theme.Accent1
                listening = false
                if conn then conn:Disconnect(); conn = nil end
                ShowNotification("KEYBIND", label .. ": " .. kn)
            end)
        end)

        -- Botón X: limpiar keybind
        clearBtn.MouseButton1Click:Connect(function()
            if listening and conn then conn:Disconnect(); conn = nil end
            listening = false
            Config[configKey] = "NONE"
            SaveConfig()
            btn.Text = "[NONE]"
            btn.TextColor3 = Theme.TextSecondary
            ShowNotification("KEYBIND", label .. ": disabled")
        end)
        clearBtn.MouseEnter:Connect(function()
            clearBtn.BackgroundColor3 = Color3.fromRGB(220, 55, 55)
        end)
        clearBtn.MouseLeave:Connect(function()
            clearBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
        end)
    end

    makeKbRow("Menu",          "MenuKey",        "LeftControl")
    makeKbRow("Teleport",      "TeleportKey",     "T")
    makeKbRow("Carpet Speed",  "CarpetSpeedKey", "Q")
    makeKbRow("Proximity AP",  "ProximityAPKey", "P")
    makeKbRow("Auto Buy",      "AutoBuyKey",      "K")
    makeKbRow("Click to AP",   "ClickToAPKey",    "NONE")
    makeKbRow("Kick",          "KickKey",         "NONE")
    makeKbRow("Invis Steal",   "InvisStealKey",   "NONE")
    makeKbRow("Walk Speed",    "WalkSpeedKey",    "NONE")
    makeKbRow("Instant Clone", "InstantCloneKey", "V")
    makeKbRow("Reset",         "ResetKey",        "X")
end)

-- ── Crear paneles de Steal, TP Settings y Priority List ──────────────
-- Steal Target first (no long delay) then other panels
task.spawn(function()
    task.wait(0.35)
pcall(function()
    -- Panel principal de Steal (nuevo diseno tipo imagen)
    local stealPanelFrame, stealBody = makeQuickPanel("Teleport",
        UDim2.fromOffset(236, 232),
        UDim2.fromOffset(420, 160),
        "Steal Panel"
    )

    compactPanelChrome(stealPanelFrame, stealBody)
    panels["Steal Panel"] = stealPanelFrame
    panels["StealBody"]   = stealBody
    stealPanelFrame.Visible = Config.Visibilities["Steal Panel"] ~= false
    -- Position: whatever you dragged it to last (makeQuickPanel already restored
    -- it under the panel key), otherwise the default spot. This used to overwrite
    -- the saved entry with the default on every join, so a drag never survived.
    do
        local FIXED_X, FIXED_Y = 420, 160
        local d = Config.SXEPositions and (Config.SXEPositions[posKey("Steal Panel")] or Config.SXEPositions["Steal Panel"])
        if not (type(d) == "table" and (d.xo or d.yo)) then
            stealPanelFrame.Position = UDim2.fromOffset(FIXED_X, FIXED_Y)
        end
    end

    -- ── Row helpers ─────────────────────────────────────────────────
    -- Every row is the same height with the same gap, and a row is either a
    -- full-width button or a button plus a fixed-width badge on the right. That
    -- one rule is what makes the column of buttons line up.
    local BTN_H_SP  = 30
    local BADGE_W   = 32
    local C_ON_SP   = Color3.fromRGB(34, 160, 100)
    local C_OFF_SP  = Color3.fromRGB(38, 38, 38)
    local C_BADGE   = Color3.fromRGB(28, 28, 28)

    local function newRow(parent)
        local r = Instance.new("Frame", parent)
        r.Size = UDim2.new(1, -4, 0, BTN_H_SP)
        r.BackgroundTransparency = 1
        return r
    end

    local function skin(b, bg)
        b.BackgroundColor3 = bg
        b.BackgroundTransparency = 0.05
        b.TextColor3 = Theme.Text
        b.Font = Enum.Font.GothamBlack
        b.TextSize = 12
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        corner(b, 6)
        b.MouseEnter:Connect(function() tw(b, {BackgroundTransparency = 0}, 0.1) end)
        b.MouseLeave:Connect(function() tw(b, {BackgroundTransparency = 0.05}, 0.1) end)
    end

    -- badge sitting to the right of a row's main button
    local function makeBadge(row, text, callback)
        local g = Instance.new("TextButton", row)
        g.Size = UDim2.new(0, BADGE_W, 1, 0)
        g.Position = UDim2.new(1, -BADGE_W, 0, 0)
        g.Text = text
        skin(g, C_BADGE)
        g.TextSize = 10
        g.TextColor3 = Theme.Dim
        if callback then g.MouseButton1Click:Connect(callback) end
        return g
    end

    -- badge that displays a keybind and rebinds itself when clicked
    local function makeKeyBadge(row, configKey, default)
        local function shown()
            local k = tostring(Config[configKey] or default)
            return (k == "NONE" or k == "") and "--" or k
        end
        local g, listening, conn = nil, false, nil
        g = makeBadge(row, shown(), function()
            if listening then return end
            listening = true
            g.Text = ".."
            conn = UIS.InputBegan:Connect(function(inp, gp)
                if gp then return end
                local name
                if inp.UserInputType == Enum.UserInputType.Keyboard then
                    name = inp.KeyCode.Name
                    if name == "Unknown" then return end
                    if name == "Escape" then name = "NONE" end
                elseif inp.UserInputType == Enum.UserInputType.MouseButton2
                    or inp.UserInputType == Enum.UserInputType.MouseButton3 then
                    name = (inp.UserInputType == Enum.UserInputType.MouseButton2) and "MB2" or "MB3"
                else
                    return
                end
                Config[configKey] = name
                SaveConfig()
                listening = false
                if conn then conn:Disconnect(); conn = nil end
                g.Text = shown()
            end)
        end)
        return g
    end

    local function makeBigBtn(parent, text, bgColor, callback, badged)
        local row = newRow(parent)
        local b = Instance.new("TextButton", row)
        b.Size = badged and UDim2.new(1, -(BADGE_W + 4), 1, 0) or UDim2.new(1, 0, 1, 0)
        b.Text = text
        skin(b, bgColor or C_OFF_SP)
        b.MouseButton1Click:Connect(function() if callback then callback() end end)
        return b, row
    end

    -- Helper: boton toggle (LABEL: ON / OFF)
    local function makeBigToggle(parent, label, getState, onToggle, badged)
        local function sColor(on) return on and C_ON_SP or C_OFF_SP end
        local function sText(on)  return label .. ": " .. (on and "ON" or "OFF") end
        local row = newRow(parent)
        local b = Instance.new("TextButton", row)
        b.Size = badged and UDim2.new(1, -(BADGE_W + 4), 1, 0) or UDim2.new(1, 0, 1, 0)
        b.Text = sText(getState())
        skin(b, sColor(getState()))
        b.MouseButton1Click:Connect(function()
            local ns = onToggle()
            tw(b, {BackgroundColor3 = sColor(ns)}, 0.15)
            b.Text = sText(ns)
        end)
        return b, row
    end

    -- Boton 1: SCAN DIAG
    makeBigBtn(stealBody, "SCAN DIAG", C_OFF_SP, function()
        if _G.SXE_ScanDiag then pcall(_G.SXE_ScanDiag)
        else ShowNotification("SCAN DIAG", "Scanning...") end
    end)

    -- Boton 2: MANUAL TP  (+ keybind badge)
    do
        local _, row = makeBigBtn(stealBody, "MANUAL TP", C_OFF_SP, function()
            if _G.SXE_ExecuteManualTP then task.spawn(function() pcall(_G.SXE_ExecuteManualTP) end)
            else ShowNotification("MANUAL TP", "Executed") end
        end, true)
        makeKeyBadge(row, "ManualTPKey", "C")
    end

    -- Sincronizar estado de modo al inicio
    Config.StealPriority = (Config.StealMode == "Priority")
    Config.StealNearest  = (Config.StealMode == "Nearest")
    Config.StealHighest  = (Config.StealMode == "Highest")

    -- [FIX] makeBigToggle solo actualiza el color/texto de SU PROPIO boton
    -- despues de un click -- no tenia forma de avisarle al OTRO boton que
    -- su estado cambio. Antes, activar Priority apagaba Config.StealNearest
    -- por dentro correctamente, pero el boton "NEAREST" seguia mostrando
    -- "ON" visualmente hasta que lo tocaras vos mismo. Con este refresh
    -- compartido, tocar cualquiera de los dos actualiza la vista de ambos.
    local priorityBtn, nearestBtn
    local function refreshStealModeButtons()
        if priorityBtn then
            local on = Config.StealPriority == true
            priorityBtn.BackgroundColor3 = on and C_ON_SP or C_OFF_SP
            priorityBtn.Text = "PRIORITY: " .. (on and "ON" or "OFF")
        end
        if nearestBtn then
            local on = Config.StealNearest == true
            nearestBtn.BackgroundColor3 = on and C_ON_SP or C_OFF_SP
            nearestBtn.Text = "NEAREST: " .. (on and "ON" or "OFF")
        end
    end

    -- Boton 3: PRIORITY toggle (+ gear badge -> Priority Menu)
    do
        local row
        priorityBtn, row = makeBigToggle(stealBody, "PRIORITY",
            function() return Config.StealPriority == true end,
            function()
                Config.StealPriority = not Config.StealPriority
                if Config.StealPriority then
                    Config.StealMode = "Priority"; Config.StealNearest = false; Config.StealHighest = false
                end
                setStealMode(Config.StealMode); SaveConfig()
                refreshStealModeButtons()
                return Config.StealPriority
            end,
            true
        )
        -- the old standalone "Priority Menu" row lives here now: the list only
        -- means anything in Priority mode, so it belongs on the Priority row
        makeBadge(row, "\u{2699}", function()
            if priorityPanel then
                priorityPanel.Visible = not priorityPanel.Visible
                if priorityPanel.Visible and refreshPriorityPanel then refreshPriorityPanel() end
            end
        end)
    end

    -- Boton 4: NEAREST toggle (+ keybind badge)
    do
        local row
        nearestBtn, row = makeBigToggle(stealBody, "NEAREST",
            function() return Config.StealNearest == true end,
            function()
                Config.StealNearest = not Config.StealNearest
                if Config.StealNearest then
                    Config.StealMode = "Nearest"; Config.StealPriority = false; Config.StealHighest = false
                end
                setStealMode(Config.StealMode); SaveConfig()
                refreshStealModeButtons()
                return Config.StealNearest
            end,
            true
        )
        makeKeyBadge(row, "NearestKey", "MB5")
    end

    -- Boton 5: TP SETTINGS (full width, closes out the column)
    makeBigBtn(stealBody, "TP SETTINGS", C_OFF_SP, function()
        if tpSpeedSettingsPanel then
            rebuildTpSpeedSettings()
            tpSpeedSettingsPanel.Visible = not tpSpeedSettingsPanel.Visible
        end
    end)

    -- Keybinds for the two badges above
    UIS.InputBegan:Connect(function(inp, gp)
        if gp then return end
        local name
        if inp.UserInputType == Enum.UserInputType.Keyboard then
            name = inp.KeyCode.Name
        elseif inp.UserInputType == Enum.UserInputType.MouseButton2 then
            name = "MB2"
        elseif inp.UserInputType == Enum.UserInputType.MouseButton3 then
            name = "MB3"
        else
            return
        end
        if name == tostring(Config.ManualTPKey or "C") then
            if _G.SXE_ExecuteManualTP then task.spawn(function() pcall(_G.SXE_ExecuteManualTP) end) end
        elseif name == tostring(Config.NearestKey or "MB5") then
            Config.StealNearest = not Config.StealNearest
            if Config.StealNearest then
                Config.StealMode = "Nearest"; Config.StealPriority = false; Config.StealHighest = false
            end
            setStealMode(Config.StealMode); SaveConfig()
            refreshStealModeButtons()
        end
    end)

    -- Referencias viejas de modeButtons (compatibilidad)
    local modeButtons = {}
    local function setModeHighlight(_) end
    onToggleChanged("Steal Priority", function() end)
    onToggleChanged("Steal Highest",  function() end)
    onToggleChanged("Steal Nearest",  function() end)

    -- Panel Steal Target
    local targetFrame, targetBody = makeQuickPanel("STEAL TARGET",
        UDim2.fromOffset(212, 330),
        UDim2.fromOffset(630, 160)
    )
    compactPanelChrome(targetFrame, targetBody)
    panels["Steal Target"] = targetFrame
    panels["TargetBody"]   = targetBody
    Config.Visibilities["Steal Target"] = true
    targetFrame.Visible = true
    applySavedPosition("Steal Target", targetFrame)
    pcall(function() targetFrame.ZIndex = 50 end)
    if targetFrame.Parent and targetFrame.Parent:IsA("ScreenGui") then
        targetFrame.Parent.DisplayOrder = 100
    end
    task.defer(function()
        pcall(function()
            if refreshTargetPanel then refreshTargetPanel() end
        end)
    end)

    -- Sub-paneles flotantes TP Settings y Priority List
    tpSpeedSettingsPanel, tpSpeedSettingsBody = makeQuickPanel("TP Settings",
        UDim2.fromOffset(210, 220),
        UDim2.fromOffset(640, 440)
    )
    tpSpeedSettingsPanel.Visible = false
    applySavedPosition("TP Settings", tpSpeedSettingsPanel)

    priorityPanel, priorityBody = makeQuickPanel("Priority List",
        UDim2.fromOffset(210, 300),
        UDim2.fromOffset(640, 160)
    )
    priorityPanel.Visible = false
    applySavedPosition("Priority List", priorityPanel)
end)
end) -- fin task.spawn delay Steal Target

function rebuildTpSpeedSettings()
    if not tpSpeedSettingsBody then return end
    clearBody(tpSpeedSettingsBody)
    Config.TpSettings = Config.TpSettings or {}
    makeQuickSlider(tpSpeedSettingsBody, "Grabble TP Speed", 50, 600, Config.TpSettings.GrabbleTPSpeed or 230, function(v)
        Config.TpSettings.GrabbleTPSpeed = v; SaveConfig()
        if _G.SXESetCarpetSpeed then pcall(_G.SXESetCarpetSpeed, v) end
    end)
    makeQuickSlider(tpSpeedSettingsBody, "Walk To Brainrot Speed", 50, 300, Config.TpSettings.WalkTPSpeed or 190, function(v)
        Config.TpSettings.WalkTPSpeed = v; SaveConfig()
    end)
    makeQuickSlider(tpSpeedSettingsBody, "TP Delay (spawn)", 0, 10, Config.TpSettings.TpDelay or 1.5, function(v)
        Config.TpSettings.TpDelay = v; SaveConfig()
    end, "s", 0.1)
    makeQuickSlider(tpSpeedSettingsBody, "Clone Delay", 0.05, 2.0, Config.TpSettings.CloneDelayVal or 0.05, function(v)
        Config.TpSettings.CloneDelayVal = v; SaveConfig()
    end, "s", 0.05)
end
function refreshPriorityPanel()
    if not priorityBody then return end
    clearBody(priorityBody)
    makePriorityAddRow()
    for i = 1, #priorityList do makePriorityRow(i) end
end
task.defer(function()
    -- Esperar a que StealBody exista (se crea con delay de 6s)
    local _waited = 0
    while not panels["StealBody"] and _waited < 15 do
        task.wait(0.2); _waited = _waited + 0.2
    end
    if not panels["StealBody"] then return end

-- (Priority Menu and TP Settings are rows inside the panel itself now -- the
-- gear badge on PRIORITY, and the TP SETTINGS row at the bottom.)
makePriorityRow = function(index)
    local row = Instance.new("Frame"); row.Size = UDim2.new(1,-4,0,31); row.BackgroundColor3 = Theme.Panel
    row.BackgroundTransparency = 0.18; row.Parent = priorityBody; corner(row,6); row.LayoutOrder = index
    local num = Instance.new("TextLabel"); num.Size = UDim2.new(0,24,1,0); num.Position = UDim2.new(0,4,0,0)
    num.BackgroundTransparency = 1; num.Text = tostring(index).."."; num.TextColor3 = Theme.Dim
    num.Font = Enum.Font.GothamBold; num.TextSize = 10; num.TextXAlignment = Enum.TextXAlignment.Left; num.Parent = row
    local l = Instance.new("TextLabel"); l.Size = UDim2.new(1,-120,1,0); l.Position = UDim2.new(0,28,0,0)
    l.BackgroundTransparency = 1; l.Text = priorityList[index]; l.TextColor3 = Theme.Text
    l.Font = Enum.Font.GothamMedium; l.TextSize = 10; l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = row
    local up = Instance.new("TextButton"); up.Size = UDim2.new(0,26,0,22); up.Position = UDim2.new(1,-86,0.5,-11)
    up.BackgroundColor3 = Theme.Accent; up.Text = "^"; up.TextColor3 = Color3.new(1,1,1); up.Font = Enum.Font.GothamBold; up.TextSize = 10; up.Parent = row; corner(up,5)
    local dn = Instance.new("TextButton"); dn.Size = UDim2.new(0,26,0,22); dn.Position = UDim2.new(1,-56,0.5,-11)
    dn.BackgroundColor3 = Theme.Accent; dn.Text = "v"; dn.TextColor3 = Color3.new(1,1,1); dn.Font = Enum.Font.GothamBold; dn.TextSize = 10; dn.Parent = row; corner(dn,5)
    local del = Instance.new("TextButton"); del.Size = UDim2.new(0,26,0,22); del.Position = UDim2.new(1,-26,0.5,-11)
    del.BackgroundColor3 = Theme.Red; del.Text = "X"; del.TextColor3 = Color3.new(1,1,1); del.Font = Enum.Font.GothamBold; del.TextSize = 10; del.Parent = row; corner(del,5)
    up.MouseButton1Click:Connect(function()
        if index > 1 then priorityList[index], priorityList[index-1] = priorityList[index-1], priorityList[index]
            Config.PriorityList = priorityList; SaveConfig(); refreshPriorityPanel() end
    end)
    dn.MouseButton1Click:Connect(function()
        if index < #priorityList then priorityList[index], priorityList[index+1] = priorityList[index+1], priorityList[index]
            Config.PriorityList = priorityList; SaveConfig(); refreshPriorityPanel() end
    end)
    del.MouseButton1Click:Connect(function()
        table.remove(priorityList, index); Config.PriorityList = priorityList; SaveConfig(); refreshPriorityPanel()
    end)
end
makePriorityAddRow = function()
    local holder = Instance.new("Frame"); holder.Size = UDim2.new(1,-4,0,31); holder.BackgroundColor3 = Theme.SoftAccent
    holder.BackgroundTransparency = 0.1; holder.Parent = priorityBody; corner(holder,6); holder.LayoutOrder = -2
    local box = Instance.new("TextBox"); box.Size = UDim2.new(1,-60,1,-6); box.Position = UDim2.new(0,6,0,3)
    box.BackgroundColor3 = Theme.InputBg; box.Text = ""; box.PlaceholderText = "Enter pet name..."
    box.TextColor3 = Theme.Text; box.Font = Enum.Font.GothamMedium; box.TextSize = 10; box.Parent = holder; corner(box,4)
    local addBtn = Instance.new("TextButton"); addBtn.Size = UDim2.new(0,44,0,25); addBtn.Position = UDim2.new(1,-50,0.5,-12.5)
    addBtn.BackgroundColor3 = Theme.Accent; addBtn.Text = "ADD"; addBtn.TextColor3 = Color3.new(1,1,1)
    addBtn.Font = Enum.Font.GothamBlack; addBtn.TextSize = 10; addBtn.Parent = holder; corner(addBtn,5)
    addBtn.MouseButton1Click:Connect(function()
        local trimmed = box.Text:match("^%s*(.-)%s*$")
        if trimmed and trimmed ~= "" then
            table.insert(priorityList, trimmed); Config.PriorityList = priorityList; SaveConfig()
            box.Text = ""; refreshPriorityPanel()
        end
    end)
end
_G.MiniHubSetPanelVis = function(name, on)
    Config.Visibilities[name] = on; SaveConfig()
    if name == "TP Settings" and tpSpeedSettingsPanel then tpSpeedSettingsPanel.Visible = on; return end
    if panels[name] then panels[name].Visible = on end
    if name == "Priority List" and priorityPanel then priorityPanel.Visible = on end
end
do
function refreshTargetPanel()
    if not panels["TargetBody"] then return end
    if panels["Steal Target"] and not panels["Steal Target"].Visible then return end
    clearBody(panels["TargetBody"])
    local cache = get_all_pets()
    if #cache == 0 then
        local l=Instance.new("TextLabel",panels["TargetBody"])
        l.Size=UDim2.new(1,-4,0,22); l.BackgroundTransparency=1
        l.Text="Scanning..."; l.TextColor3=Color3.fromRGB(150,150,160); l.TextTransparency=0
        l.Font=Enum.Font.GothamBold; l.TextSize=12
        return
    end
    local prioSet,prioRank,prioPets,otherPets={},{},{},{}
    for i,n in ipairs(priorityList or {}) do
        local low=tostring(n):lower(); prioSet[low]=true
        if prioRank[low]==nil then prioRank[low]=i end
    end
    for _,pet in ipairs(cache) do
        local nm=pet.petName or pet.name
        if (pet.mpsValue or 0)>=1e7 or (nm and prioSet[tostring(nm):lower()]) then
            prioPets[#prioPets+1]=pet
        else
            otherPets[#otherPets+1]=pet
        end
    end
    local _rank={}
    for _,pet in ipairs(prioPets) do
        local nm=pet.petName or pet.name
        _rank[pet]=(nm and prioRank[tostring(nm):lower()]) or 999
    end
    table.sort(prioPets,function(a,b)
        local ai,bi=_rank[a],_rank[b]
        if ai==bi then return (a.mpsValue or 0)>(b.mpsValue or 0) end
        return ai<bi
    end)
    -- Card layout: rank chip on the left, name on top, income underneath in a
    -- dimmer weight. The rank moved out of the name string and into its own chip
    -- so the names all start at the same x regardless of "#1" vs "#12".
    local RANK_W = 26
    local function row(pet,i)
        local sel,man=selectedTargetUID==pet.uid,manuallySelectedUID==pet.uid
        local on = sel or man
        local _pMut0=(pet.mutation and pet.mutation~="None" and pet.mutation~="") and pet.mutation or nil
        local f=Instance.new("Frame",panels["TargetBody"])
        f.Size=UDim2.new(1,-4,0,44)
        f.BackgroundColor3 = on and Color3.fromRGB(46, 52, 40) or Color3.fromRGB(28, 28, 32)
        f.BackgroundTransparency = 0
        f.BorderSizePixel = 0
        f.ZIndex = 10
        corner(f, 7)
        if on then
            -- selection is a clean accent border instead of the old lime fill +
            -- glow frame, so the card still reads as a card
            local s = Instance.new("UIStroke", f)
            s.Color = Color3.fromRGB(200, 255, 0)
            s.Thickness = 1.6
            s.Transparency = 0
        end
        local b=Instance.new("TextButton",f)
        b.Size=UDim2.new(1,0,1,0)
        b.BackgroundTransparency=1
        b.Text=""
        b.ZIndex=11
        b.AutoButtonColor=false
        b.MouseButton1Click:Connect(function()
            if manuallySelectedUID==pet.uid then clearStealTarget()
            else SharedState.SelectedPetData=pet; saveStealTarget(pet.uid) end
            refreshTargetPanel()
        end)

        -- rank chip
        local chip=Instance.new("Frame",f)
        chip.Size=UDim2.new(0,RANK_W,0,16)
        chip.Position=UDim2.new(0,6,0,7)
        chip.BackgroundColor3=on and Color3.fromRGB(200,255,0) or Color3.fromRGB(44,44,50)
        chip.BorderSizePixel=0
        chip.ZIndex=99
        corner(chip,4)
        local rk=Instance.new("TextLabel",chip)
        rk.Size=UDim2.new(1,0,1,0)
        rk.BackgroundTransparency=1
        rk.Text="#"..i
        rk.TextColor3=on and Color3.fromRGB(20,22,16) or Color3.fromRGB(175,175,185)
        rk.Font=Enum.Font.GothamBold; rk.TextSize=10
        rk.ZIndex=100; rk.Active=false

        local TX = RANK_W + 12
        local t1=Instance.new("TextLabel",f)
        t1.Size=UDim2.new(1,-TX-8,0,18); t1.Position=UDim2.new(0,TX,0,5)
        t1.BackgroundTransparency=1
        t1.Text=pet.petName or pet.name or "?"
        t1.TextColor3=Color3.fromRGB(255,255,255)
        t1.Font=Enum.Font.GothamBold; t1.TextSize=14
        t1.TextXAlignment=Enum.TextXAlignment.Left
        t1.TextTruncate=Enum.TextTruncate.AtEnd
        t1.ZIndex=100
        t1.Active=false
        if _pMut0 then
            -- Inline, right-aligned on the name line. On its own line it made these
            -- cards taller than the plain ones, so a list with a mix of the two
            -- looked ragged.
            local mutLbl=Instance.new("TextLabel",f)
            mutLbl.Size=UDim2.new(0,90,0,14); mutLbl.Position=UDim2.new(1,-96,0,7)
            mutLbl.BackgroundTransparency=1
            mutLbl.Text=tostring(_pMut0):upper()
            mutLbl.TextColor3=Color3.fromRGB(225,205,120)
            mutLbl.Font=Enum.Font.GothamBold; mutLbl.TextSize=10
            mutLbl.TextXAlignment=Enum.TextXAlignment.Right
            mutLbl.TextTruncate=Enum.TextTruncate.AtEnd
            mutLbl.ZIndex=100
            mutLbl.Active=false
            -- keep the name from running under it
            t1.Size=UDim2.new(1,-TX-102,0,18)
        end
        local t2=Instance.new("TextLabel",f)
        t2.Size=UDim2.new(1,-TX-8,0,14)
        t2.Position=UDim2.new(0,TX,0,24)
        t2.BackgroundTransparency=1
        local v=tonumber(pet.mpsValue) or 0
        if v<=0 and pet.genText then
            -- no numeric value cached; recover one from the game's string so the
            -- card shows a real rate instead of "0/s"
            local n,suf=tostring(pet.genText):match("([%d%.]+)%s*([KMBTkmbt]?)")
            n=tonumber(n)
            if n then
                local mulOf={k=1e3,m=1e6,b=1e9,t=1e12}
                v=n*(mulOf[tostring(suf):lower()] or 1)
            end
        end
        local mps
        -- Always format here rather than reusing pet.genText. genText comes from
        -- the game's NumberUtils (or a 2dp fallback), so it renders as "39.00M/s"
        -- with a leading "$" -- longer and heavier than the card is designed for.
        if v>=1e12 then mps=string.format("%.1fT/s",v/1e12)
        elseif v>=1e9 then mps=string.format("%.1fB/s",v/1e9)
        elseif v>=1e6 then mps=string.format("%.1fM/s",v/1e6)
        elseif v>=1e3 then mps=string.format("%.1fK/s",v/1e3)
        elseif v>0 then mps=string.format("%.0f/s",v)
        else mps="0/s" end
        t2.Text=(tostring(mps):gsub("^%$",""))
        t2.TextColor3=Color3.fromRGB(168,168,178)
        t2.Font=Enum.Font.GothamMedium; t2.TextSize=11
        t2.TextXAlignment=Enum.TextXAlignment.Left
        t2.ZIndex=100
        t2.Active=false
    end
    table.sort(otherPets,function(a,b) return (a.mpsValue or 0)>(b.mpsValue or 0) end)
    local i=0
    for _,pet in ipairs(prioPets) do i=i+1; pcall(row,pet,i) end
    for _,pet in ipairs(otherPets) do i=i+1; pcall(row,pet,i) end
end

if panels["Steal Target"] then
    panels["Steal Target"]:GetPropertyChangedSignal("Visible"):Connect(function()
        if panels["Steal Target"].Visible then refreshTargetPanel() end
    end)
end
task.spawn(function() while true do task.wait(1.2); if panels["Steal Target"] and panels["Steal Target"].Visible then refreshTargetPanel() end end end)
task.spawn(function()
    local _lastSig = nil
    while task.wait(0.5) do
        if not Config.AutoStealEnabled then SharedState.SelectedPetData=nil; _lastSig=nil; continue end
        local _cache = SharedState.AllAnimalsCache or {}
        local _sig = #_cache .. "|" .. tostring(_cache[1] and _cache[1].uid) .. "|" .. tostring(Config.StealTargetUID or manuallySelectedUID) .. "|" .. tostring(Config.StealMode)
        -- [FIX] "Nearest" depende de la posicion del jugador, que NO forma
        -- parte de _sig -- una vez que la firma se estabilizaba (mismo
        -- cache, mismo modo, sin UID manual), el chequeo de abajo saltaba
        -- la reevaluacion con "continue" y el objetivo quedaba pegado al
        -- que estaba mas cerca la PRIMERA vez, sin importar que te movieras.
        -- Ahora, en modo Nearest, siempre se recalcula (es un loop barato:
        -- solo distancia contra la lista de pets ya cacheada).
        if _sig == _lastSig and SharedState.SelectedPetData and Config.StealMode ~= "Nearest" then continue end
        _lastSig = _sig
        local pets = get_all_pets()
        if #pets == 0 then SharedState.SelectedPetData=nil; _lastSig=nil; continue end
        local uid = Config.StealTargetUID or manuallySelectedUID
        if uid then
            local found
            for _, p in ipairs(pets) do if p.uid == uid then found = p; break end end
            if found then selectedTargetUID=uid; manuallySelectedUID=uid; SharedState.SelectedPetData=found end
        else
            local pick, mode = nil, Config.StealMode or "Priority"
            if mode == "Nearest" then
                local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local bd
                for _, p in ipairs(pets) do
                    local ad = p.animalData and findAdorneeGlobal(p.animalData)
                    if ad and hrp then local d=(hrp.Position-ad.Position).Magnitude; if not bd or d<bd then bd,pick=d,p end end
                end
            elseif mode == "Highest" then
                local bv
                for _, p in ipairs(pets) do local v=p.mpsValue or 0; if not bv or v>bv then bv,pick=v,p end end
            else
                local _pr = {}
                for i, name in ipairs(priorityList) do local l=name:lower(); if _pr[l]==nil then _pr[l]=i end end
                local bestRank
                for _, p in ipairs(pets) do
                    local r = p.petName and _pr[p.petName:lower()]
                    if r and (not bestRank or r < bestRank) then bestRank, pick = r, p end
                end
                pick = pick or pets[1]
            end
            if pick then selectedTargetUID=pick.uid; SharedState.SelectedPetData=pick end
        end
    end
end)
end
end)
if _G.SXEAutoSteal then pcall(_G.SXEAutoSteal, Config.AutoStealEnabled) end
local CARPET_TICK, ANTI_RAG_TICK = 0.066, 0.066
local antiRagdollConn
function isRagdolled()
    local c = LocalPlayer.Character; if not c then return false end
    local hum = c:FindFirstChildOfClass("Humanoid"); if not hum then return false end
    local st = hum:GetState()
    if st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown then return true end
    local endTime = LocalPlayer:GetAttribute("RagdollEndTime")
    return endTime and (endTime - Workspace:GetServerTimeNow()) > 0
end
function stopAntiRagdoll() if antiRagdollConn then antiRagdollConn:Disconnect(); antiRagdollConn = nil end end
function startAntiRagdoll(enabled)
    stopAntiRagdoll(); if not enabled then return end
    local lastTick = 0
    antiRagdollConn = RunService.Heartbeat:Connect(function()
        local now = tick(); if now - lastTick < ANTI_RAG_TICK then return end; lastTick = now
        if not isRagdolled() then return end
        local c = LocalPlayer.Character; if not c then return end
        local hum, hrp = c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then return end
        pcall(function() LocalPlayer:SetAttribute("RagdollEndTime", Workspace:GetServerTimeNow()) end)
        hum:ChangeState(Enum.HumanoidStateType.Running); hrp.AssemblyLinearVelocity = Vector3.zero
        if Workspace.CurrentCamera.CameraSubject ~= hum then Workspace.CurrentCamera.CameraSubject = hum end
        for _, obj in ipairs(c:GetDescendants()) do
            if obj:IsA("BallSocketConstraint") or obj.Name:find("RagdollAttachment") then pcall(function() obj:Destroy() end) end
        end
    end)
end
_G.isCloning = false
function instantClone()
    if _G.isCloning then return end; _G.isCloning = true
    local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        local cloner = LocalPlayer.Backpack:FindFirstChild("Quantum Cloner") or character:FindFirstChild("Quantum Cloner")
        if cloner then
            if cloner.Parent ~= character then humanoid:EquipTool(cloner); task.wait() end
            local tpButton = PlayerGui:FindFirstChild("ToolsFrames") and PlayerGui.ToolsFrames:FindFirstChild("QuantumCloner") and PlayerGui.ToolsFrames.QuantumCloner:FindFirstChild("TeleportToClone")
            if tpButton then
                cloner:Activate(); task.wait(0.05); tpButton.Visible = true
                if typeof(firesignal) == "function" then firesignal(tpButton.MouseButton1Up)
                else
                    local inset = GuiService:GetGuiInset(); local pos = tpButton.AbsolutePosition + tpButton.AbsoluteSize / 2 + inset
                    VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1); task.wait()
                    VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
                end
            end
        end
    end
    _G.isCloning = false
end
local PS_PLACE_ID, PS_LINK_CODE, KICK_MSG = 109983668079237, "85781667033108162011177105658744", "\nBIR PRO"
local autoKickFired, autoKickConns = false, {}
function extractPrivateServerCode(link)
    link = tostring(link or ""):match("^%s*(.-)%s*$")
    if link == "" then return nil end
    if not string.find(link, "://", 1, true) then return link end
    return link:match("[?&]privateServerLinkCode=([^&]+)")
        or link:match("[?&]linkCode=([^&]+)")
        or link:match("[?&]code=([^&]+)")
end
-- Leaves the server outright. Shutdown first because it drops you to the game's
-- own "Leave" path; Kick is the fallback for when that's unavailable.
local function leaveServerNow()
    pcall(function() game:Shutdown() end)
    pcall(function() LocalPlayer:Kick("") end)
end
local function doAutoKick()
    if autoKickFired then return end; autoKickFired = true
    if tostring(Config.AutoKickMode or "PS") ~= "PS" then
        ShowNotification("AUTO KICK", "Leaving server")
        leaveServerNow()
        return
    end
    local configuredLink = tostring(Config.PrivateServerLink or ""):match("^%s*(.-)%s*$")
    local configuredCode = extractPrivateServerCode(configuredLink)
    if configuredLink ~= "" and not configuredCode then
        ShowNotification("AUTO KICK", "Invalid private server link")
        pcall(function() LocalPlayer:Kick(KICK_MSG) end)
        return
    end
    local targetCode = configuredCode or PS_LINK_CODE
    if not pcall(function() game:GetService("ExperienceService"):LaunchExperience({placeId=PS_PLACE_ID,linkCode=targetCode}) end) then
        pcall(function() LocalPlayer:Kick(KICK_MSG) end)
    end
end
local function startAutoKick()
    for _, c in ipairs(autoKickConns) do pcall(function() c:Disconnect() end) end; autoKickConns = {}
    table.insert(autoKickConns, PlayerGui.DescendantAdded:Connect(function(gui)
        if not Config.AutoKickEnabled or autoKickFired then return end
        local txt = (gui:IsA("TextLabel") or gui:IsA("TextButton")) and gui.Text
        if txt and string.find(txt, "You stole") then doAutoKick() end
    end))
end
local function stopAutoKick() for _, c in ipairs(autoKickConns) do pcall(function() c:Disconnect() end) end; autoKickConns = {} end
-- Exposed for the "Kick" keybind: same action as Auto Kick, but manual. Reset the
-- one-shot guard first so it fires on every press (Auto Kick sets it once per steal).
_G.SXE_DoKick = function()
    -- Keybind kick: just leave the game directly, no private server
    task.spawn(leaveServerNow)
end
local ProximityAPActive = Config.ProximityAPEnabled == true
local proxViz, highlight = nil, nil
local ALL_COMMANDS = {"jail","inverse","tiny","morph","rocket","jumpscare","balloon","nightvision","ragdoll"}
local COOLDOWNS = {rocket=120,ragdoll=30,balloon=30,inverse=60,nightvision=60,jail=60,tiny=60,jumpscare=60,morph=60}
local activeCooldowns, clickToAPBusy, clickToAPCommandIndex = {}, false, 0
function getClickHighlight()
    if highlight then return highlight end
    local holder = Instance.new("ScreenGui"); holder.Name = "UtilitiesMiniHighlight"; holder.ResetOnSpawn = false; holder.Parent = PlayerGui
    highlight = Instance.new("Highlight", holder); highlight.FillColor = Theme.Accent1; highlight.FillTransparency = 0.7
    highlight.OutlineColor = Theme.Accent1; highlight.OutlineTransparency = 0.3; highlight.Adornee = nil
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; return highlight
end
function findNearestBaseOwner()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"); if not hrp then return nil end
    local plots = Workspace:FindFirstChild("Plots"); if not plots then return nil end
    local nearestPlot, nearestDist = nil, math.huge
    for _, plot in ipairs(plots:GetChildren()) do
        local sign = plot:FindFirstChild("PlotSign")
        if sign then
            local yourBase = sign:FindFirstChild("YourBase")
            if yourBase and yourBase.Enabled then continue end
            local signPart = sign:IsA("BasePart") and sign or sign:FindFirstChildWhichIsA("BasePart", true)
            if signPart then local dist = (hrp.Position - signPart.Position).Magnitude; if dist < nearestDist then nearestDist, nearestPlot = dist, plot end end
        end
    end
    if not nearestPlot then return nil end
    local sign = nearestPlot:FindFirstChild("PlotSign")
    local lbl = sign and sign:FindFirstChild("SurfaceGui") and sign.SurfaceGui:FindFirstChild("Frame") and sign.SurfaceGui.Frame:FindFirstChild("TextLabel")
    if not lbl then return nil end
    local nick = lbl.Text:match("^(.-)'") or lbl.Text
    for _, p in ipairs(Players:GetPlayers()) do if p.DisplayName == nick or p.Name == nick then return p end end
end
local cachedNearestOwner
-- (owner recalcule dans la boucle refresh du hub)
function rayToCubeIntersect(ro, rd, cc, cs)
    local hs = cs / 2; local mn, mx = cc - Vector3.new(hs,hs,hs), cc + Vector3.new(hs,hs,hs)
    if rd.X == 0 then rd = Vector3.new(0.0001, rd.Y, rd.Z) end
    if rd.Y == 0 then rd = Vector3.new(rd.X, 0.0001, rd.Z) end
    if rd.Z == 0 then rd = Vector3.new(rd.X, rd.Y, 0.0001) end
    local tmin, tmax = (mn.X-ro.X)/rd.X, (mx.X-ro.X)/rd.X; if tmin > tmax then tmin, tmax = tmax, tmin end
    local tymin, tymax = (mn.Y-ro.Y)/rd.Y, (mx.Y-ro.Y)/rd.Y; if tymin > tymax then tymin, tymax = tymax, tymin end
    if tmin > tymax or tymin > tmax then return false end
    if tymin > tmin then tmin = tymin end; if tymax < tmax then tmax = tymax end
    local tzmin, tzmax = (mn.Z-ro.Z)/rd.Z, (mx.Z-ro.Z)/rd.Z; if tzmin > tzmax then tzmin, tzmax = tzmax, tzmin end
    return not (tmin > tzmax or tzmin > tmax)
end
local function isOnCooldown(cmd)
    local ag = PlayerGui:FindFirstChild("AdminPanel")
    if ag then
        local sf = ag:FindFirstChild("AdminPanel") and ag.AdminPanel:FindFirstChild("Content") and ag.AdminPanel.Content:FindFirstChild("ScrollingFrame")
        if sf then local b = sf:FindFirstChild(cmd); local tl = b and b:FindFirstChild("Timer"); if tl and tl.Visible then return true end end
    end
    return activeCooldowns[cmd] and (tick() - activeCooldowns[cmd]) < (COOLDOWNS[cmd] or 0)
end
local function getNextAvailableCommand()
    for _ = 1, #ALL_COMMANDS do
        clickToAPCommandIndex = (clickToAPCommandIndex % #ALL_COMMANDS) + 1
        local cmd = ALL_COMMANDS[clickToAPCommandIndex]; if cmd and not isOnCooldown(cmd) then return cmd end
    end
end
local function getBestPlayerUnderMouse()
    local cam, m = Workspace.CurrentCamera, UIS:GetMouseLocation()
    local ray = cam:ViewportPointToRay(m.X, m.Y); local best, bestDist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Parent then
            local hrp = p.Character.HumanoidRootPart
            if rayToCubeIntersect(ray.Origin, ray.Direction, hrp.Position, 20) then
                local dist = (ray.Origin - hrp.Position).Magnitude; if dist < bestDist then best, bestDist = p, dist end
            end
        end
    end
    return best
end
local function fireClick(button)
    if not button then return end
    if firesignal then
        pcall(firesignal, button.MouseButton1Click)
        pcall(firesignal, button.MouseButton1Down)
        pcall(firesignal, button.Activated)
    else
        local x = button.AbsolutePosition.X + button.AbsoluteSize.X/2
        local y = button.AbsolutePosition.Y + button.AbsoluteSize.Y/2 + 58
        VirtualInputManager:SendMouseButtonEvent(x,y,0,true,game,0)
        VirtualInputManager:SendMouseButtonEvent(x,y,0,false,game,0)
    end
end

-- ── Admin command cooldown system (ported from JewskiHub) ─────────────
ACTION_COOLDOWNS = {ragdoll=30,jail=60,rocket=120,balloon=30,inverse=30,jumpscare=30,tiny=30,morph=30,nightvision=30}
lastActionUse    = {}

local function _readRealAdminTimer(cmd)
    local g = PlayerGui:FindFirstChild("AdminPanel"); if not g then return nil end
    local ok, cs = pcall(function() return g.AdminPanel.Content.ScrollingFrame end)
    if not ok or not cs then return nil end
    local btn = cs:FindFirstChild(cmd); if not btn then return nil end
    local tl  = btn:FindFirstChild("Timer")
    if not tl or not tl.Visible then return 0 end
    return tonumber(tl.Text:match("%d+")) or 0
end
local function apIsOnCooldown(cmd)
    local rt = _readRealAdminTimer(cmd)
    if rt ~= nil then return rt > 0 end
    local l = lastActionUse[cmd]; local cd = ACTION_COOLDOWNS[cmd] or 0
    return l and cd > 0 and (tick()-l) < cd
end
local function apGetRemaining(cmd)
    local rt = _readRealAdminTimer(cmd); if rt ~= nil then return rt end
    local l = lastActionUse[cmd]; local cd = ACTION_COOLDOWNS[cmd] or 0
    if not l then return 0 end; return math.max(0, cd-(tick()-l))
end
local function apStartCooldown(cmd) lastActionUse[cmd] = tick() end
_G.apIsOnCooldown  = apIsOnCooldown
_G.apGetRemaining  = apGetRemaining
_G.apStartCooldown = apStartCooldown

AP_ALL_COMMANDS    = {"balloon","inverse","jail","jumpscare","morph","nightvision","ragdoll","rocket","tiny"}
AP_COMMAND_EMOJIS  = {balloon="🎈",inverse="🔄",jail="🔒",jumpscare="👻",morph="🎭",nightvision="🌙",ragdoll="🤸",rocket="🚀",tiny="🐜"}

if not Config.ClickToAPCommands then
    Config.ClickToAPCommands = {}
    for _, cmd in ipairs(AP_ALL_COMMANDS) do Config.ClickToAPCommands[cmd] = true end
end
if not Config.APCommandOrder or type(Config.APCommandOrder) ~= "table" or #Config.APCommandOrder == 0 then
    Config.APCommandOrder = {"ragdoll","balloon","rocket","jail","tiny","inverse","jumpscare","morph","nightvision"}
end
-- sync: any missing cmds appended
do
    local have = {}
    for _, c in ipairs(Config.APCommandOrder) do have[c] = true end
    for _, c in ipairs(AP_ALL_COMMANDS) do
        if not have[c] then
            Config.APCommandOrder[#Config.APCommandOrder+1] = c
            if Config.ClickToAPCommands[c] == nil then Config.ClickToAPCommands[c] = true end
        end
    end
end
if not Config.AdminPanelButtons then
    Config.AdminPanelButtons = {ragdoll=true, jail=true, rocket=true, balloon=true}
end

-- ── Full runAdminCommand (ported from JewskiHub) ──────────────────────
local function runAdminCommand(targetPlayer, commandName)
    pcall(function() if targetPlayer==LocalPlayer then _G.__SelfCmdT=os.clock() end end)
    if not targetPlayer or not commandName or commandName=="" then return false end
    if isPlayerBlacklisted and isPlayerBlacklisted(targetPlayer) then
        ShowNotification("BLOCKED", targetPlayer.DisplayName.." is blacklisted"); return false
    end
    -- Hub user protection
    do
        local hubBadge, _, _, hubList = getHubUserBadge and getHubUserBadge(targetPlayer)
        if hubList then
            local badBoy, btOrW, fmlyOnly = false, false, true
            for _, def in ipairs(hubList) do
                if def.allowAP then badBoy = true end
                if def.badge=="[ BT User ]" or def.badge=="[ W User ]" then btOrW=true end
                if def.badge ~= "[ FMLY User ]" then fmlyOnly = false end
            end
            if not fmlyOnly then
                if not badBoy or btOrW then
                    ShowNotification("PROTECTED", targetPlayer.DisplayName.." "..(hubBadge or ""))
                    return false
                end
            end
        end
    end
    local realAdminGui = PlayerGui:FindFirstChild("AdminPanel")
    if not realAdminGui then realAdminGui = PlayerGui:WaitForChild("AdminPanel", 3) end
    if not realAdminGui then return false end
    local wasEnabled = realAdminGui.Enabled
    realAdminGui.Enabled = true
    local okC, contentScroll = pcall(function() return realAdminGui.AdminPanel.Content.ScrollingFrame end)
    if not okC or not contentScroll then realAdminGui.Enabled=wasEnabled; return false end
    local cmdBtn = contentScroll:FindFirstChild(commandName)
    if not cmdBtn then realAdminGui.Enabled=wasEnabled; return false end
    fireClick(cmdBtn); task.wait(0.01)
    local okP, profilesScroll = pcall(function() return realAdminGui.AdminPanel.Profiles.ScrollingFrame end)
    if not okP or not profilesScroll then realAdminGui.Enabled=wasEnabled; return false end
    -- Search player button: by Name, DisplayName, or child TextLabel
    local playerBtn = profilesScroll:FindFirstChild(targetPlayer.Name)
    if not playerBtn then
        task.wait(0.01)
        playerBtn = profilesScroll:FindFirstChild(targetPlayer.Name)
    end
    if not playerBtn then
        for _, child in ipairs(profilesScroll:GetChildren()) do
            if child:IsA("GuiButton") then
                local nl = child:FindFirstChildWhichIsA("TextLabel")
                if nl and (nl.Text==targetPlayer.Name or nl.Text==targetPlayer.DisplayName) then
                    playerBtn = child; break
                end
            end
        end
    end
    if not playerBtn then realAdminGui.Enabled=wasEnabled; return false end
    fireClick(playerBtn)
    apStartCooldown(commandName)
    task.delay(0.05, function()
        if realAdminGui and realAdminGui.Parent then realAdminGui.Enabled = wasEnabled end
    end)
    return true
end
_G.runAdminCommand = runAdminCommand

local function getNextAvailableCommand()
    local order = Config.APCommandOrder or AP_ALL_COMMANDS
    local enabled = Config.ClickToAPCommands or {}
    for _, cmd in ipairs(order) do
        if enabled[cmd] ~= false and not apIsOnCooldown(cmd) then
            return cmd
        end
    end
    for _, cmd in ipairs(AP_ALL_COMMANDS) do
        if enabled[cmd] ~= false and not apIsOnCooldown(cmd) then
            return cmd
        end
    end
    return nil
end
_G.getNextAvailableCommand = getNextAvailableCommand

-- ============================================================
-- ADMIN PANEL SUPPORT (blacklist + plot/steal detection)
-- ============================================================
_G.apBlacklist = Config.apBlacklist or {}
Config.apBlacklist = _G.apBlacklist

-- Blacklisted players are skipped by every admin command (panel rows, Click to
-- AP and Proximity AP all go through runAdminCommand). FMLY good boys, when the
-- list is present, are protected the same way.
function isPlayerBlacklisted(plr)
    if not plr then return false end
    if _G.SXEGoodBoys and _G.SXEGoodBoys[tostring(plr.Name):lower()] then return true end
    local uid = plr.UserId
    return _G.apBlacklist[uid] == true or _G.apBlacklist[tostring(uid)] == true
end

-- Cached Synchronizer module: re-requiring it inside the per-player row loops is
-- the single biggest source of admin-panel lag.
do
    local cached
    function _G.__getSync()
        if cached then return cached end
        local ok, mod = pcall(function()
            local pkgs = ReplicatedStorage:FindFirstChild("Packages")
            return pkgs and require(pkgs:WaitForChild("Synchronizer", 5))
        end)
        if ok then cached = mod end
        return cached
    end
end

local function apGetPlotOwner(plot)
    if not plot then return nil end
    if _G.__getSync() then
        local ch = _G.SXE_GetPlotChannel and _G.SXE_GetPlotChannel(plot.Name)
        if ch then
            local owner = _G.sProp and _G.sProp(ch, "Owner")
            if owner then
                if typeof(owner) == "Instance" and owner:IsA("Player") then
                    return owner
                elseif type(owner) == "table" and owner.Name then
                    return Players:FindFirstChild(owner.Name)
                elseif type(owner) == "number" then
                    return Players:GetPlayerByUserId(owner)
                end
            end
        end
    end
    local sign = plot:FindFirstChild("PlotSign")
    local textLabel = sign
        and sign:FindFirstChild("SurfaceGui")
        and sign.SurfaceGui:FindFirstChild("Frame")
        and sign.SurfaceGui.Frame:FindFirstChild("TextLabel")
    if textLabel then
        local nickname = textLabel.Text:match("^(.-)'") or textLabel.Text
        if nickname then
            for _, p in ipairs(Players:GetPlayers()) do
                if p.DisplayName == nickname or p.Name == nickname then return p end
            end
        end
    end
    return nil
end

local function apGetPlotAtPosition(pos)
    local plots = Workspace:FindFirstChild("Plots")
    if not plots then return nil end
    local closestPlot, minDistance = nil, math.huge
    for _, plot in ipairs(plots:GetChildren()) do
        local plotPos
        if plot:IsA("Model") then
            plotPos = plot.PrimaryPart and plot.PrimaryPart.Position or plot:GetPivot().Position
        else
            plotPos = plot.Position
        end
        if plotPos then
            local distH = math.sqrt((pos.X - plotPos.X)^2 + (pos.Z - plotPos.Z)^2)
            if distH < minDistance then minDistance, closestPlot = distH, plot end
        end
    end
    if closestPlot and minDistance < 72 then return closestPlot end
    return nil
end

-- userId of the owner of the base the LOCAL player is standing in, memoized
-- ~0.4s so every row shares one lookup and only that owner's row is tagged.
do
    local cachedId, lastT = nil, 0
    function _G.__getCurrentBaseOwnerId()
        local now = os.clock()
        if (now - lastT) < 0.4 then return cachedId end
        lastT = now
        cachedId = nil
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local plot = hrp and apGetPlotAtPosition(hrp.Position)
        local owner = plot and apGetPlotOwner(plot)
        if owner then cachedId = owner.UserId end
        return cachedId
    end
end

-- Returns the plot owner being stolen from and the brainrot's display name, or
-- nil when the player isn't stealing.
local function apGetStealingInfo(plr)
    if not plr or not plr.Character then return nil, nil end
    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, nil end

    local isPlayingAnim = false
    local hum = plr.Character:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if animator then
        pcall(function()
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                local id = track.Animation and track.Animation.AnimationId
                if id and (id:find("18537363391") or id:find("steal") or id:find("grab")) then
                    isPlayingAnim = true
                    break
                end
            end
        end)
    end

    local plots = Workspace:FindFirstChild("Plots")
    if plots then
        for _, plot in ipairs(plots:GetChildren()) do
            local owner = apGetPlotOwner(plot)
            if owner ~= plr then
                local podiums = plot:FindFirstChild("AnimalPodiums")
                if podiums then
                    for _, pod in ipairs(podiums:GetChildren()) do
                        local base = pod:FindFirstChild("Base")
                        local spawn = base and base:FindFirstChild("Spawn")
                        if spawn then
                            local dist = (hrp.Position - spawn.Position).Magnitude
                            if (isPlayingAnim and dist < 12) or (dist < 4.5) then
                                local animalName = "Brainrot"
                                pcall(function()
                                    local ch = _G.SXE_GetPlotChannel and _G.SXE_GetPlotChannel(plot.Name)
                                    local al = ch and _G.sProp and _G.sProp(ch, "AnimalList")
                                    local ad = al and (al[pod.Name] or al[tonumber(pod.Name)])
                                    if type(ad) == "table" then
                                        local Datas = ReplicatedStorage:FindFirstChild("Datas")
                                        local okA, AnimalsData = pcall(function() return require(Datas:FindFirstChild("Animals")) end)
                                        if okA and AnimalsData and AnimalsData[ad.Index] then
                                            animalName = AnimalsData[ad.Index].DisplayName or ad.Index
                                        else
                                            animalName = ad.Index
                                        end
                                    end
                                end)
                                return owner, animalName
                            end
                        end
                    end
                end
            end
        end
    end

    if plr:GetAttribute("Stealing") then
        return nil, plr:GetAttribute("StealingIndex") or "Brainrot"
    end
    return nil, nil
end

AP_DANGER_TOOLS = {["Boogie Bomb"]=true,["Medusa's Head"]=true,["Body Swap Potion"]=true,["Laser Cape"]=true,["Rainbowrath Sword"]=true,["Gummy Bear"]=true}
local function apGetHeldTool(p)
    local c = p.Character
    if not c then return nil end
    for _, o in ipairs(c:GetChildren()) do
        if o:IsA("Tool") then return o.Name end
    end
    return nil
end

-- ============================================================
-- ADMIN PANEL UI
-- ============================================================
-- One draggable row per player: the enabled admin commands as buttons, a
-- blacklist toggle, and a live "Stealing X from Y" / "Base Owner" status line.
-- Clicking the row body (not a button) fires every off-cooldown command at once.
do
    local apGui, apOuter, apList
    local apRows, apStealLabels = {}, {}
    local apRowCount = 0
    local AP_BUTTONS = {}

    local function buildAPButtons()
        local btns = {}
        local order = Config.AdminPanelOrder or Config.APCommandOrder or AP_ALL_COMMANDS
        for _, cmd in ipairs(order) do
            if Config.AdminPanelButtons and Config.AdminPanelButtons[cmd] then
                table.insert(btns, {AP_COMMAND_EMOJIS[cmd] or "⚡", cmd})
            end
        end
        if #btns == 0 then btns = {{"🤸","ragdoll"},{"🔒","jail"},{"🚀","rocket"},{"🎈","balloon"}} end
        return btns
    end

    local function createAPRow(plr)
        if not plr or plr == LocalPlayer then return end
        if apRows[plr.UserId] and apRows[plr.UserId].Parent then return end
        apRowCount = apRowCount + 1
        local isAlt = (apRowCount % 2 == 0)
        local actW = (#AP_BUTTONS + 1) * 32
        local rowW = math.max(460, actW + 180)

        local row = Instance.new("Frame")
        row.Name = "Row_" .. plr.UserId
        row.BackgroundColor3 = isAlt and Theme.Row or Theme.Panel
        row.BackgroundTransparency = 0.40
        row.BorderSizePixel = 0
        row.Size = UDim2.new(0, rowW, 0, 54)
        row.ZIndex = 5
        row.ClipsDescendants = true
        row.Parent = apList
        corner(row, 3)
        apRows[plr.UserId] = row
        row.MouseEnter:Connect(function()
            row.BackgroundColor3 = isPlayerBlacklisted(plr) and Theme.BlacklistHover or Theme.RowHover
        end)
        row.MouseLeave:Connect(function()
            row.BackgroundColor3 = isAlt and Theme.Row or Theme.Panel
        end)

        local txtW = -(actW + 60)
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, txtW, 0, 20); nameLabel.Position = UDim2.fromOffset(8, 6)
        nameLabel.BackgroundTransparency = 1; nameLabel.RichText = true; nameLabel.Text = plr.DisplayName
        nameLabel.Font = Enum.Font.GothamBold; nameLabel.TextSize = 14; nameLabel.TextColor3 = Theme.Text
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left; nameLabel.ZIndex = 10; nameLabel.Parent = row
        if _G.SXEIsBadBoy and _G.SXEIsBadBoy(plr) then
            nameLabel.Text = plr.DisplayName .. '  <font color="#ff5555">[BAD BOY]</font>'
        elseif _G.SXEIsGoodBoy and _G.SXEIsGoodBoy(plr) then
            nameLabel.Text = plr.DisplayName .. '  <font color="#5aff8c">[PROTECTED]</font>'
        end

        local userL = Instance.new("TextLabel")
        userL.BackgroundTransparency = 1; userL.Position = UDim2.fromOffset(8, 23)
        userL.Size = UDim2.new(1, txtW, 0, 16); userL.TextXAlignment = Enum.TextXAlignment.Left
        userL.Text = "@" .. plr.Name; userL.Font = Enum.Font.GothamMedium; userL.TextSize = 10
        userL.TextColor3 = Theme.Dim; userL.ZIndex = 10; userL.Parent = row

        local statusL = Instance.new("TextLabel")
        statusL.BackgroundTransparency = 1; statusL.Position = UDim2.fromOffset(8, 37)
        statusL.Size = UDim2.new(1, txtW, 0, 14); statusL.TextXAlignment = Enum.TextXAlignment.Left
        statusL.Text = ""; statusL.Font = Enum.Font.GothamBold; statusL.TextSize = 11
        statusL.TextColor3 = Theme.AccentLight; statusL.ZIndex = 10; statusL.Parent = row
        apStealLabels[plr.UserId] = statusL

        local actions = Instance.new("Frame")
        actions.BackgroundTransparency = 1; actions.AnchorPoint = Vector2.new(1, 0.5)
        actions.Position = UDim2.new(1, -8, 0.5, 0); actions.Size = UDim2.fromOffset(actW + 10, 38)
        actions.ZIndex = 12; actions.Parent = row
        local al = Instance.new("UIListLayout", actions)
        al.FillDirection = Enum.FillDirection.Horizontal; al.SortOrder = Enum.SortOrder.LayoutOrder
        al.Padding = UDim.new(0, 2)

        for i, b in ipairs(AP_BUTTONS) do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.fromOffset(30, 30); btn.AutoButtonColor = false
            btn.Text = b[1]; btn.TextSize = 12; btn.LayoutOrder = i
            btn.BackgroundColor3 = Theme.SoftButton; btn.Font = Enum.Font.GothamBold; btn.ZIndex = 13
            btn.Parent = actions
            corner(btn, 6)
            btn.MouseEnter:Connect(function() btn.BackgroundColor3 = Theme.SoftButtonHover end)
            btn.MouseLeave:Connect(function() btn.BackgroundColor3 = Theme.SoftButton end)
            btn.MouseButton1Click:Connect(function()
                if isPlayerBlacklisted(plr) then
                    ShowNotification("BLOCKED", plr.DisplayName .. " is blacklisted")
                    return
                end
                if apIsOnCooldown(b[2]) then return end
                task.spawn(function() pcall(runAdminCommand, plr, b[2]) end)
            end)
        end

        local blacklistBtn = Instance.new("TextButton")
        blacklistBtn.Name = "BlacklistBtn"
        blacklistBtn.Size = UDim2.fromOffset(30, 30); blacklistBtn.AutoButtonColor = false
        blacklistBtn.Text = "✖"; blacklistBtn.TextSize = 12; blacklistBtn.LayoutOrder = #AP_BUTTONS + 1
        blacklistBtn.Font = Enum.Font.GothamBold; blacklistBtn.ZIndex = 13; blacklistBtn.Parent = actions
        corner(blacklistBtn, 6)

        local function updateBlacklistVisuals()
            local isBlacklisted = isPlayerBlacklisted(plr)
            if isBlacklisted then
                blacklistBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
                blacklistBtn.TextColor3 = Color3.new(1, 1, 1)
                row.BackgroundTransparency = 0.85
                nameLabel.TextTransparency = 0.6
                userL.TextTransparency = 0.6
                statusL.TextTransparency = 0.6
                for _, child in ipairs(actions:GetChildren()) do
                    if child:IsA("TextButton") and child ~= blacklistBtn then
                        child.BackgroundTransparency = 0.8
                        child.TextTransparency = 0.8
                    end
                end
            else
                blacklistBtn.BackgroundColor3 = Theme.BlacklistLeave
                blacklistBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
                row.BackgroundTransparency = 0.40
                nameLabel.TextTransparency = 0
                userL.TextTransparency = 0
                statusL.TextTransparency = 0
                for _, child in ipairs(actions:GetChildren()) do
                    if child:IsA("TextButton") then
                        child.BackgroundTransparency = 0
                        child.TextTransparency = 0
                    end
                end
            end
        end

        blacklistBtn.MouseEnter:Connect(function()
            if not isPlayerBlacklisted(plr) then blacklistBtn.BackgroundColor3 = Theme.BlacklistHover end
        end)
        blacklistBtn.MouseLeave:Connect(function()
            if not isPlayerBlacklisted(plr) then blacklistBtn.BackgroundColor3 = Theme.BlacklistLeave end
        end)
        blacklistBtn.MouseButton1Click:Connect(function()
            local wasBlacklisted = isPlayerBlacklisted(plr)
            _G.apBlacklist[tostring(plr.UserId)] = not wasBlacklisted
            Config.apBlacklist = _G.apBlacklist
            SaveConfig()
            updateBlacklistVisuals()
            ShowNotification("BLACKLIST", plr.DisplayName .. (wasBlacklisted and " whitelisted" or " blacklisted"))
        end)
        updateBlacklistVisuals()

        -- Row body click = fire every off-cooldown command on this player
        row.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            local mousePos = UIS:GetMouseLocation()
            local ax, ay = actions.AbsolutePosition.X, actions.AbsolutePosition.Y
            local aw, ah = actions.AbsoluteSize.X, actions.AbsoluteSize.Y
            if mousePos.X >= ax and mousePos.X <= ax + aw and mousePos.Y >= ay and mousePos.Y <= ay + ah then
                return
            end
            if isPlayerBlacklisted(plr) then
                ShowNotification("BLOCKED", plr.DisplayName .. " is blacklisted")
                return
            end
            task.spawn(function()
                local activeCmds = {}
                for _, cmd in ipairs(AP_ALL_COMMANDS) do
                    if not apIsOnCooldown(cmd) then table.insert(activeCmds, cmd) end
                end
                if #activeCmds == 0 then
                    ShowNotification("ADMIN PANEL", "All commands on cooldown")
                    return
                end
                for i, cmd in ipairs(activeCmds) do
                    task.spawn(function()
                        task.wait((i - 1) * 0.01)
                        runAdminCommand(plr, cmd)
                    end)
                end
                ShowNotification("ADMIN PANEL", "Fired " .. #activeCmds .. " cmds on " .. plr.DisplayName)
            end)
        end)

        -- Status line: shares the cached Synchronizer + memoized base owner, and
        -- goes idle while the panel is hidden.
        task.spawn(function()
            while row.Parent do
                task.wait(0.5)
                if not plr or not plr.Parent then break end
                local st = apStealLabels[plr.UserId]
                if not st then break end
                if apGui and apGui.Enabled then
                    local stealOwner, stealPet = apGetStealingInfo(plr)
                    local curBaseOwnerId = _G.__getCurrentBaseOwnerId()
                    if stealPet then
                        local fromTxt = stealOwner and (" from " .. (stealOwner.DisplayName or stealOwner.Name)) or ""
                        st.Text = "● Stealing " .. tostring(stealPet) .. fromTxt
                        st.TextColor3 = Color3.fromRGB(255, 90, 90)
                    elseif curBaseOwnerId and curBaseOwnerId == plr.UserId then
                        st.Text = "● Base Owner"
                        st.TextColor3 = Color3.fromRGB(90, 230, 120)
                    else
                        st.Text = ""
                    end
                    local ht = apGetHeldTool(plr)
                    nameLabel.TextColor3 = (ht and AP_DANGER_TOOLS[ht]) and Color3.fromRGB(255, 60, 60) or Theme.Text
                end
            end
        end)
    end

    _G.refreshAdminPanelRows = function()
        if not apList then return end
        for _, row in pairs(apRows) do
            if row then row:Destroy() end
        end
        table.clear(apRows)
        table.clear(apStealLabels)
        apRowCount = 0
        AP_BUTTONS = buildAPButtons()
        for _, plr in ipairs(Players:GetPlayers()) do createAPRow(plr) end
    end

    local function buildAdminPanel()
        if apGui and apGui.Parent then return end
        pcall(function()
            local e = PlayerGui:FindFirstChild("XiAdminPanel")
            if e then e:Destroy() end
        end)
        apGui = Instance.new("ScreenGui")
        apGui.Name = "XiAdminPanel"; apGui.ResetOnSpawn = false; apGui.IgnoreGuiInset = true
        apGui.DisplayOrder = 9999998; apGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        apGui.AutoLocalize = false
        apGui.Parent = PlayerGui
        apGui.Enabled = Config.AdminPanelEnabled == true

        apOuter = Instance.new("Frame")
        apOuter.Name = "Frame"; apOuter.BackgroundTransparency = 1; apOuter.BorderSizePixel = 0
        apOuter.Size = UDim2.fromOffset(480, 0); apOuter.AutomaticSize = Enum.AutomaticSize.Y
        apOuter.Position = UDim2.new(0.18, 0, 0.57, 0); apOuter.ZIndex = 10
        apOuter.ClipsDescendants = true; apOuter.Parent = apGui

        local apBG = Instance.new("Frame")
        apBG.BackgroundColor3 = Theme.Background; apBG.BackgroundTransparency = 0.50
        apBG.BorderSizePixel = 0; apBG.Position = UDim2.fromOffset(-3, -2)
        apBG.Size = UDim2.new(1, 6, 1, 4); apBG.ZIndex = 0; apBG.Parent = apOuter
        corner(apBG, 8)

        local apTop = Instance.new("Frame")
        apTop.BackgroundTransparency = 1; apTop.BorderSizePixel = 0
        apTop.Size = UDim2.new(1, 0, 0, 16); apTop.Active = true; apTop.Parent = apOuter
        corner(apTop, 3)
        makeDraggable(apOuter, apTop, "AdminPanel")
        applySavedPosition("AdminPanel", apOuter)

        apList = Instance.new("Frame")
        apList.BackgroundTransparency = 1; apList.BorderSizePixel = 0
        apList.Position = UDim2.new(0, 0, 0, 20); apList.Size = UDim2.new(1, 0, 0, 0)
        apList.AutomaticSize = Enum.AutomaticSize.Y; apList.Parent = apOuter
        corner(apList, 3)
        local apPad = Instance.new("UIPadding", apList)
        apPad.PaddingTop = UDim.new(0, 2); apPad.PaddingBottom = UDim.new(0, 2)
        apPad.PaddingLeft = UDim.new(0, 4); apPad.PaddingRight = UDim.new(0, 4)
        local apLayout = Instance.new("UIListLayout", apList)
        apLayout.SortOrder = Enum.SortOrder.LayoutOrder; apLayout.Padding = UDim.new(0, 2)

        AP_BUTTONS = buildAPButtons()
        for _, plr in ipairs(Players:GetPlayers()) do createAPRow(plr) end
        Players.PlayerAdded:Connect(function(plr) task.defer(function() createAPRow(plr) end) end)
        Players.PlayerRemoving:Connect(function(plr)
            local row = apRows[plr.UserId]
            if row then row:Destroy(); apRows[plr.UserId] = nil end
            apStealLabels[plr.UserId] = nil
        end)
    end

    -- Built on first enable so a hub run with the panel off pays nothing for it.
    _G.SXE_SetAdminPanel = function(on)
        Config.AdminPanelEnabled = on and true or false
        SaveConfig()
        if Config.AdminPanelEnabled then
            buildAdminPanel()
            _G.refreshAdminPanelRows()
        end
        if apGui then apGui.Enabled = Config.AdminPanelEnabled end
        return Config.AdminPanelEnabled
    end
    if Config.AdminPanelEnabled then
        task.delay(1.0, function() pcall(_G.SXE_SetAdminPanel, true) end)
    end
end

local carpetSpeedEnabled, carpetConn = false, nil
local function setCarpetSpeed(enabled)
    carpetSpeedEnabled = enabled
    if carpetConn then carpetConn:Disconnect(); carpetConn = nil end; if not enabled then return end
    local lastTick = 0
    carpetConn = RunService.Heartbeat:Connect(function()
        local now = tick(); if now - lastTick < CARPET_TICK then return end; lastTick = now
        local c = LocalPlayer.Character; if not c then return end
        local hum, hrp = c:FindFirstChild("Humanoid"), c:FindFirstChild("HumanoidRootPart"); if not hum or not hrp then return end
        local toolName = Config.CarpetTool
        if not c:FindFirstChild(toolName) then local tb = LocalPlayer.Backpack:FindFirstChild(toolName); if tb then hum:EquipTool(tb) end end
        if c:FindFirstChild(toolName) then
            local md = hum.MoveDirection
            if md.Magnitude > 0 then hrp.AssemblyLinearVelocity = Vector3.new(md.X*Config.CarpetSpeed, hrp.AssemblyLinearVelocity.Y, md.Z*Config.CarpetSpeed)
            else hrp.AssemblyLinearVelocity = Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0) end
        end
    end)
end
local infJumpConn, lastJump = nil, 0
function setInfiniteJump(enabled)
    Config.InfiniteJump = enabled
    if infJumpConn then infJumpConn:Disconnect(); infJumpConn = nil end; if not enabled then return end
    infJumpConn = RunService.Heartbeat:Connect(function()
        if not UIS:IsKeyDown(Enum.KeyCode.Space) then return end
        local now = tick(); if now - lastJump < 0.1 then return end
        local c = LocalPlayer.Character; if not c then return end
        local hrp, hum = c:FindFirstChild("HumanoidRootPart"), c:FindFirstChild("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return end; lastJump = now
        hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 55, hrp.AssemblyLinearVelocity.Z)
    end)
end
-- ===== X-RAY : copie exacte du systeme SXE =====
local xrayOriginalTransparencies = setmetatable({}, {__mode = "k"})
local xrayConnections = {}
local xrayLoopId = 0
function setXRayTargetTransparency(instance, alphaPercent, loopId)
    if not instance then return end
    if loopId and loopId ~= xrayLoopId then return end
    local function apply(obj)
        if obj:IsA("BasePart") then
            if xrayOriginalTransparencies[obj] == nil then
                if obj.Transparency == alphaPercent then xrayOriginalTransparencies[obj] = 0
                else xrayOriginalTransparencies[obj] = obj.Transparency end
            end
            local orig = xrayOriginalTransparencies[obj]
            if orig < 1 then
                local target = orig + (1 - orig) * alphaPercent
                if math.abs(obj.Transparency - target) > 0.01 then obj.Transparency = target end
            end
        end
    end
    apply(instance)
    local descendants = instance:GetDescendants()
    for i, child in ipairs(descendants) do
        apply(child)
        if i % 300 == 0 then task.wait(); if loopId and loopId ~= xrayLoopId then return end end
    end
end
local XRAY_FOLDERS = {"Base","PlotSign","FriendPanel","Cash","Laser","Decorations","Skin","Unlock","Purchases"}
function trackXRaySubtree(root, alphaPercent, loopId)
    if not root then return end
    if loopId ~= xrayLoopId then return end
    setXRayTargetTransparency(root, alphaPercent, loopId)
    if loopId ~= xrayLoopId then return end
    xrayConnections[#xrayConnections+1] = root.DescendantAdded:Connect(function(obj)
        if loopId ~= xrayLoopId then return end
        setXRayTargetTransparency(obj, alphaPercent, loopId)
    end)
end
function processPlotXRay(plot, alphaPercent, loopId)
    if not plot then return end
    if loopId ~= xrayLoopId then return end
    for _, fname in ipairs(XRAY_FOLDERS) do
        if loopId ~= xrayLoopId then return end
        trackXRaySubtree(plot:FindFirstChild(fname), alphaPercent, loopId)
    end
    if loopId ~= xrayLoopId then return end
    xrayConnections[#xrayConnections+1] = plot.ChildAdded:Connect(function(child)
        if loopId ~= xrayLoopId then return end
        for _, fname in ipairs(XRAY_FOLDERS) do
            if child.Name == fname then trackXRaySubtree(child, alphaPercent, loopId); break end
        end
    end)
    local animalPodiums = plot:FindFirstChild("AnimalPodiums")
    if animalPodiums then
        local function processPodium(podium)
            for _, child in ipairs(podium:GetChildren()) do
                if child.Name == "Claim" then
                    trackXRaySubtree(child, alphaPercent, loopId)
                elseif child.Name == "Base" then
                    trackXRaySubtree(child:FindFirstChild("Decorations"), alphaPercent, loopId)
                elseif child:IsA("Model") and child.Name ~= "Decorations" then
                    trackXRaySubtree(child, alphaPercent, loopId)
                end
            end
        end
        for _, podium in ipairs(animalPodiums:GetChildren()) do processPodium(podium) end
        xrayConnections[#xrayConnections+1] = animalPodiums.ChildAdded:Connect(function(podium)
            if loopId ~= xrayLoopId then return end
            task.wait(0.1)
            if loopId ~= xrayLoopId then return end
            processPodium(podium)
        end)
    end
end
function applyTransparencyToAllPlotsXRay(alphaPercent, loopId)
    local plotsFolder = Workspace:FindFirstChild("Plots")
    if not plotsFolder then return end
    for _, plot in ipairs(plotsFolder:GetChildren()) do
        if loopId ~= xrayLoopId then return end
        processPlotXRay(plot, alphaPercent, loopId)
        task.wait()
    end
    xrayConnections[#xrayConnections+1] = plotsFolder.ChildAdded:Connect(function(plot)
        if loopId ~= xrayLoopId then return end
        task.wait(0.2)
        processPlotXRay(plot, alphaPercent, loopId)
    end)
end
function enableXray()
    for _, conn in ipairs(xrayConnections) do if typeof(conn) == "RBXScriptConnection" then conn:Disconnect() end end
    xrayConnections = {}
    xrayLoopId = xrayLoopId + 1
    local currentLoopId = xrayLoopId
    local alphaPercent = 0.5
    task.spawn(function()
        while currentLoopId == xrayLoopId and not Workspace:FindFirstChild("Plots") do task.wait(0.5) end
        if currentLoopId ~= xrayLoopId then return end
        pcall(applyTransparencyToAllPlotsXRay, alphaPercent, currentLoopId)
    end)
end
function disableXray()
    for _, conn in ipairs(xrayConnections) do if typeof(conn) == "RBXScriptConnection" then conn:Disconnect() end end
    xrayConnections = {}
    xrayLoopId = xrayLoopId + 1
    local snapshot = xrayOriginalTransparencies
    xrayOriginalTransparencies = setmetatable({}, {__mode = "k"})
    for obj, orig in pairs(snapshot) do
        pcall(function() if obj:IsA("BasePart") then obj.Transparency = orig end end)
    end
end
-- =====================================================================
-- ESP PLAYER (BillboardGui sobre cada jugador)
-- =====================================================================
local espPlayerEnabled = false
local espPlayerConnections = {}
local espPlayerHighlights = {}

local function _espMakeBillboard(plr)
    if not plr.Character then return end
    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    -- Limpiar billboard previo de este player
    if espPlayerHighlights[plr] then
        pcall(function() espPlayerHighlights[plr].billboard:Destroy() end)
        pcall(function() espPlayerHighlights[plr].highlight:Destroy() end)
        espPlayerHighlights[plr] = nil
    end

    -- Highlight (cuerpo)
    local hlHolder = Instance.new("ScreenGui")
    hlHolder.Name = "SXEEspHL_" .. plr.Name
    hlHolder.ResetOnSpawn = false
    hlHolder.Parent = PlayerGui

    local hl = Instance.new("Highlight", hlHolder)
    hl.Adornee = plr.Character
    hl.FillColor = Color3.fromRGB(255, 80, 80)
    hl.FillTransparency = 0.6
    hl.OutlineColor = Color3.fromRGB(255, 180, 180)
    hl.OutlineTransparency = 0.0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

    -- BillboardGui (solo el nombre)
    local bb = Instance.new("BillboardGui")
    bb.Name = "SXEEspBB_" .. plr.Name
    bb.Adornee = hrp
    bb.AlwaysOnTop = true
    bb.Size = UDim2.new(0, 180, 0, 22)
    bb.StudsOffset = Vector3.new(0, 3.2, 0)
    bb.ResetOnSpawn = false
    bb.Parent = hlHolder

    local nameLbl = Instance.new("TextLabel", bb)
    nameLbl.Size = UDim2.new(1, 0, 1, 0)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = plr.Name
    nameLbl.Font = Enum.Font.GothamBlack
    nameLbl.TextSize = 14
    nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLbl.TextStrokeTransparency = 0.3
    nameLbl.TextXAlignment = Enum.TextXAlignment.Center

    espPlayerHighlights[plr] = { billboard = hlHolder, highlight = hl }

    -- Re-adjuntar el billboard si el player respawnea
    local conn = RunService.Heartbeat:Connect(function()
        if not espPlayerEnabled then return end
        if not plr.Parent then return end
        if plr.Character then
            local newHrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if newHrp and bb.Adornee ~= newHrp then
                bb.Adornee = newHrp
                hl.Adornee = plr.Character
            end
        end
    end)
    table.insert(espPlayerConnections, conn)
end

local function enableESPPlayer()
    espPlayerEnabled = true
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            pcall(_espMakeBillboard, plr)
        end
    end
    local conn = Players.PlayerAdded:Connect(function(plr)
        if not espPlayerEnabled then return end
        task.wait(1)
        pcall(_espMakeBillboard, plr)
    end)
    table.insert(espPlayerConnections, conn)
    local conn2 = Players.PlayerRemoving:Connect(function(plr)
        if espPlayerHighlights[plr] then
            pcall(function() espPlayerHighlights[plr].billboard:Destroy() end)
            espPlayerHighlights[plr] = nil
        end
    end)
    table.insert(espPlayerConnections, conn2)
end

local function disableESPPlayer()
    espPlayerEnabled = false
    for _, conn in ipairs(espPlayerConnections) do
        if typeof(conn) == "RBXScriptConnection" then conn:Disconnect() end
    end
    espPlayerConnections = {}
    for plr, data in pairs(espPlayerHighlights) do
        pcall(function() data.billboard:Destroy() end)
    end
    espPlayerHighlights = {}
end

-- =====================================================================
-- ESP BASE OWNER (ESP + label "BASE OWNER" sobre el personaje del owner
--                 del plot en el que está parado el jugador local)
-- =====================================================================
local espBaseOwnerEnabled = false
local espBaseOwnerConn = nil
local espBaseOwnerHolder = nil  -- ScreenGui activo

-- Devuelve el plot (Model) más cercano al jugador local por posición XZ
local function _espGetPlotUnderPlayer()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local plots = Workspace:FindFirstChild("Plots")
    if not plots then return nil end
    local nearest, nearestDist = nil, math.huge
    for _, plot in ipairs(plots:GetChildren()) do
        local ok, cf = pcall(function() return plot:GetPivot() end)
        if ok and cf then
            local d = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(cf.Position.X, 0, cf.Position.Z)).Magnitude
            if d < nearestDist then nearestDist = d; nearest = plot end
        else
            -- fallback: usar PlotSign si no hay pivot
            local sign = plot:FindFirstChild("PlotSign")
            local sp = sign and (sign:IsA("BasePart") and sign or sign:FindFirstChildWhichIsA("BasePart", true))
            if sp then
                local d = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(sp.Position.X, 0, sp.Position.Z)).Magnitude
                if d < nearestDist then nearestDist = d; nearest = plot end
            end
        end
    end
    return nearest
end

-- Obtiene el nombre del owner de un plot usando el canal SXE o el PlotSign
local function _espGetPlotOwnerName(plot)
    if not plot then return nil end
    -- Intentar via canal SXE
    local ch = _G.SXE_GetPlotChannel and _G.SXE_GetPlotChannel(plot.Name)
    if ch then
        local o = _G.SXE_ChannelGet and _G.SXE_ChannelGet(ch, "Owner")
        if typeof(o) == "Instance" and o:IsA("Player") then return o.Name end
        if type(o) == "table" and o.Name then return tostring(o.Name) end
        if type(o) == "string" and o ~= "" then return o end
        if type(o) == "number" then
            local p = Players:GetPlayerByUserId(o)
            if p then return p.Name end
        end
    end
    -- Fallback: leer el texto del PlotSign (igual que findNearestBaseOwner)
    local sign = plot:FindFirstChild("PlotSign")
    local lbl = sign and sign:FindFirstChild("SurfaceGui") and sign.SurfaceGui:FindFirstChild("Frame") and sign.SurfaceGui.Frame:FindFirstChild("TextLabel")
    if lbl then
        local nick = lbl.Text:match("^(.-)'") or lbl.Text
        if nick and nick ~= "" then
            for _, p in ipairs(Players:GetPlayers()) do
                if p.DisplayName == nick or p.Name == nick then return p.Name end
            end
        end
    end
    return nil
end

-- Limpia el ESP de base owner anterior
local function _espBaseOwnerClear()
    if espBaseOwnerHolder then
        pcall(function() espBaseOwnerHolder:Destroy() end)
        espBaseOwnerHolder = nil
    end
    -- Limpiar cualquier vestigio por nombre
    for _, sg in ipairs(PlayerGui:GetChildren()) do
        if sg.Name == "SXEEspBaseOwner" then pcall(function() sg:Destroy() end) end
    end
end

-- Aplica ESP + BillboardGui al personaje del owner
local function _espApplyBaseOwner(ownerName)
    _espBaseOwnerClear()
    if not ownerName then return end

    local ownerPlayer = nil
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name == ownerName then ownerPlayer = p; break end
    end
    if not ownerPlayer or not ownerPlayer.Character then return end

    local char = ownerPlayer.Character
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local holder = Instance.new("ScreenGui")
    holder.Name = "SXEEspBaseOwner"
    holder.ResetOnSpawn = false
    holder.Parent = PlayerGui
    espBaseOwnerHolder = holder

    -- Highlight sobre el personaje del owner
    local hl = Instance.new("Highlight", holder)
    hl.Adornee = char
    hl.FillColor = Color3.fromRGB(255, 40, 40)
    hl.FillTransparency = 0.5
    hl.OutlineColor = Color3.fromRGB(255, 0, 0)
    hl.OutlineTransparency = 0.0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

    -- BillboardGui con label "BASE OWNER" sobre la cabeza
    local bb = Instance.new("BillboardGui", holder)
    bb.Adornee = hrp
    bb.AlwaysOnTop = true
    bb.Size = UDim2.new(0, 200, 0, 44)
    bb.StudsOffset = Vector3.new(0, 3.5, 0)

    local nameLbl = Instance.new("TextLabel", bb)
    nameLbl.Size = UDim2.new(1, 0, 0.5, 0)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = ownerName
    nameLbl.Font = Enum.Font.GothamBlack
    nameLbl.TextSize = 14
    nameLbl.TextColor3 = Color3.fromRGB(255, 60, 60)
    nameLbl.TextStrokeTransparency = 0.3
    nameLbl.TextXAlignment = Enum.TextXAlignment.Center

    local tagLbl = Instance.new("TextLabel", bb)
    tagLbl.Size = UDim2.new(1, 0, 0.5, 0)
    tagLbl.Position = UDim2.new(0, 0, 0.5, 0)
    tagLbl.BackgroundTransparency = 1
    tagLbl.Text = "BASE OWNER"
    tagLbl.Font = Enum.Font.GothamBlack
    tagLbl.TextSize = 12
    tagLbl.TextColor3 = Color3.fromRGB(255, 40, 40)
    tagLbl.TextStrokeTransparency = 0.2
    tagLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    tagLbl.TextXAlignment = Enum.TextXAlignment.Center
end

local function enableESPBaseOwner()
    espBaseOwnerEnabled = true
    local lastOwnerName = nil
    local tickCount = 0
    espBaseOwnerConn = RunService.Heartbeat:Connect(function()
        if not espBaseOwnerEnabled then return end
        tickCount = tickCount + 1
        if tickCount < 60 then return end  -- actualizar ~cada 1s (60 Heartbeats)
        tickCount = 0

        local plot = _espGetPlotUnderPlayer()
        local ownerName = _espGetPlotOwnerName(plot)
        -- no marcar al jugador local cuando está en su propia base
        if ownerName == LocalPlayer.Name then ownerName = nil end

        if ownerName == lastOwnerName then
            -- Si el owner no cambió pero el holder fue destruido (respawn/teleport), re-aplicar
            if ownerName and (not espBaseOwnerHolder or not espBaseOwnerHolder.Parent) then
                pcall(_espApplyBaseOwner, ownerName)
            end
            return
        end
        lastOwnerName = ownerName
        pcall(_espApplyBaseOwner, ownerName)
    end)
end

local function disableESPBaseOwner()
    espBaseOwnerEnabled = false
    if espBaseOwnerConn then espBaseOwnerConn:Disconnect(); espBaseOwnerConn = nil end
    _espBaseOwnerClear()
end

local function applySavedUtilities()
    if Config.InfiniteJump then setInfiniteJump(true) end
    -- X-Ray carga con delay de 6s para evitar detección al entrar
    if Config.XrayEnabled then
        task.spawn(function() task.wait(6); if Config.XrayEnabled then enableXray() end end)
    end
    -- never auto-enable carpet boost on join
    Config.CarpetSpeedEnabled = false
    pcall(function() setCarpetSpeed(false) end)
    if Config.AntiRagdoll then startAntiRagdoll(true) end
    -- Auto Kick: la lógica interna se activa con delay; la GUI la maneja su propio bloque
    if Config.AutoKickEnabled then
        task.spawn(function() task.wait(6); if Config.AutoKickEnabled then startAutoKick() end end)
    end
    ProximityAPActive = Config.ProximityAPEnabled == true
    if Config.ESPPlayerEnabled then enableESPPlayer() end
    if Config.ESPBaseOwnerEnabled then enableESPBaseOwner() end
end
applySavedUtilities()

-- =====================================================================
-- RESET ESP AL CAMBIAR DE SERVIDOR
-- Cuando el jugador hace teleport/rejoin, los Highlights quedan basura
-- en el PlayerGui del nuevo servidor. Detectamos el teleport y
-- re-inicializamos el ESP limpiamente.
-- =====================================================================
do
    local function _onTeleportInitiated()
        -- Desactivar ESP en el cliente actual antes de salir
        -- (evita que los Highlights del PlayerGui viejo persistan)
        if espPlayerEnabled then
            pcall(disableESPPlayer)
        end
        if espBaseOwnerEnabled then
            pcall(disableESPBaseOwner)
        end
    end

    -- TeleportService.LocalPlayerArrivedFromTeleport se dispara al llegar
    -- al nuevo servidor. Re-aplicamos el ESP según Config.
    local ok1 = pcall(function()
        game:GetService("TeleportService").LocalPlayerArrivedFromTeleport:Connect(function()
            task.wait(2) -- esperar a que el mundo cargue
            -- Limpiar cualquier GUI de ESP que haya sobrevivido
            for _, sg in ipairs(PlayerGui:GetChildren()) do
                if sg.Name:find("SXEEsp") then pcall(function() sg:Destroy() end) end
            end
            espPlayerEnabled = false
            espBaseOwnerEnabled = false
            espBaseOwnerHolder = nil
            espPlayerHighlights = {}
            espPlayerConnections = {}
            -- Re-aplicar según config guardado
            if Config.ESPPlayerEnabled then pcall(enableESPPlayer) end
            if Config.ESPBaseOwnerEnabled then pcall(enableESPBaseOwner) end
        end)
    end)

    -- Fallback: detectar via LocalPlayer.OnTeleport (método más viejo)
    if not ok1 then
        pcall(function()
            game:GetService("TeleportService").OnTeleportInitiated:Connect(_onTeleportInitiated)
        end)
    end

    -- Fallback adicional: detectar cuando el LocalPlayer carga en nuevo lugar
    -- vía Players.LocalPlayer.CharacterAdded después de un teleport de servidor
    local _lastGameId = game.JobId
    RunService.Heartbeat:Connect(function()
        local currentJobId = game.JobId
        if currentJobId ~= "" and currentJobId ~= _lastGameId then
            _lastGameId = currentJobId
            task.spawn(function()
                task.wait(2)
                for _, sg in ipairs(PlayerGui:GetChildren()) do
                    if sg.Name:find("SXEEsp") then pcall(function() sg:Destroy() end) end
                end
                espPlayerEnabled = false
                espBaseOwnerEnabled = false
                espBaseOwnerHolder = nil
                espPlayerHighlights = {}
                espPlayerConnections = {}
                if Config.ESPPlayerEnabled then pcall(enableESPPlayer) end
                if Config.ESPBaseOwnerEnabled then pcall(enableESPBaseOwner) end
            end)
        end
    end)
end

local rfCarpet, rfProxAP, rfClickAP, rfSteal, rfInvis, rfTarget
local hubRowRefresh = {}
local hubRefreshStarted = false
local function startHubRefreshLoop()
    if hubRefreshStarted then return end
    hubRefreshStarted = true
    task.spawn(function()
        while true do
            task.wait(1)
            if next(hubRowRefresh) == nil then --[[panneau vide: rien a faire]] else
            pcall(function() cachedNearestOwner = findNearestBaseOwner() end)
            for plr, data in pairs(hubRowRefresh) do
                if data.row and data.row.Parent then
                    data.ownerLabel.Text = (cachedNearestOwner == plr) and "OWNER" or ""
                    for _, bd in ipairs(data.buttons) do
                        if bd.btn and bd.btn.Parent then
                            bd.btn.BackgroundColor3 = isOnCooldown(bd.cmd) and Theme.Error or Theme.SoftButton
                        end
                    end
                else
                    hubRowRefresh[plr] = nil
                end
            end
            end
        end
    end)
end

-- ============================================================
-- AUTO BUY CARPET (extracted from AutoBuy script)
-- ============================================================
local autoBuyActive = false
local abLockedTarget, abLockedPart, abLockedModel = nil, nil, nil
local abBodyPos, abCarpetLockConn, abPurchaseRemote = nil, nil, nil
local AB_HOVER_HEIGHT = 5
local fireproximityprompt = fireproximityprompt or (getfenv and getfenv().fireproximityprompt) or nil

local function abResolvePurchaseRemote()
    if abPurchaseRemote and abPurchaseRemote.Parent then return abPurchaseRemote end
    pcall(function()
        local net = ReplicatedStorage:FindFirstChild("Packages")
                 and ReplicatedStorage.Packages:FindFirstChild("Net")
        if not net then return end
        for _, v in ipairs(net:GetChildren()) do
            local nl = (v.Name or ""):lower()
            for _, kw in ipairs({"buy","purchase","animal","shop","acquire","conveyor"}) do
                if nl:find(kw) then abPurchaseRemote = v; return end
            end
        end
    end)
    return abPurchaseRemote
end
task.defer(abResolvePurchaseRemote)

local function abFirePurchase(prompt)
    if not prompt or not prompt.Parent or not prompt.Enabled then return end
    pcall(function() prompt.HoldDuration = 0 end)
    pcall(function() if fireproximityprompt then fireproximityprompt(prompt) end end)
    local remote = abResolvePurchaseRemote()
    if remote then
        pcall(function()
            if remote:IsA("RemoteFunction") then remote:InvokeServer(prompt.Parent)
            elseif remote:IsA("RemoteEvent") then remote:FireServer(prompt.Parent) end
        end)
    end
end

local function abPartAlive()
    return abLockedPart and abLockedPart.Parent and abLockedModel and abLockedModel.Parent
end
local function abPromptAlive()
    return abLockedTarget and abLockedTarget.prompt
        and abLockedTarget.prompt.Parent and abLockedTarget.prompt.Enabled
end

local function abEnsureBodyPos(hrp)
    if abBodyPos and abBodyPos.Parent == hrp then return abBodyPos end
    if abBodyPos then abBodyPos:Destroy() end
    local bp = Instance.new("BodyPosition", hrp)
    bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bp.P = 20000; bp.D = 1000; bp.Position = hrp.Position
    abBodyPos = bp; return bp
end
local function abDestroyBodyPos()
    if abBodyPos then abBodyPos:Destroy(); abBodyPos = nil end
end

local function abEnsureCarpet()
    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        local tn = "Flying Carpet"
        if not char:FindFirstChild(tn) then
            local tool = LocalPlayer.Backpack:FindFirstChild(tn)
            if tool then hum:EquipTool(tool) end
        end
    end)
end

local function abStartCarpetLock()
    if abCarpetLockConn then abCarpetLockConn:Disconnect(); abCarpetLockConn = nil end
    task.spawn(function()
        for _ = 1, 15 do
            if not autoBuyActive then break end
            abEnsureCarpet(); task.wait(0.3)
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Flying Carpet") then break end
        end
    end)
    local _cl = 0
    abCarpetLockConn = RunService.Heartbeat:Connect(function()
        local now = os.clock()
        if now - _cl < 0.5 then return end; _cl = now
        if autoBuyActive then abEnsureCarpet() end
    end)
end
local function abStopCarpetLock()
    if abCarpetLockConn then abCarpetLockConn:Disconnect(); abCarpetLockConn = nil end
end

-- Hover loop
RunService.Heartbeat:Connect(function()
    if not autoBuyActive or not abPartAlive() then abDestroyBodyPos(); return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then abDestroyBodyPos(); return end
    abEnsureBodyPos(hrp).Position = abLockedPart.Position + Vector3.new(0, AB_HOVER_HEIGHT, 0)
end)

-- Buy loop
RunService.Heartbeat:Connect(function()
    if not autoBuyActive or not abPartAlive() or not abPromptAlive() then return end
    abFirePurchase(abLockedTarget.prompt)
end)

local function abScanConveyor()
    local results = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if not (obj:IsA("ProximityPrompt") and obj.Enabled) then continue end
        local tx = (obj.ActionText or ""):lower()
        if not (tx:find("purchase") or tx:find("comprar") or tx:find("buy")) then continue end
        local part = obj.Parent
        if not part then continue end
        local realPart = part:IsA("Attachment") and part.Parent or part
        if not (realPart and realPart:IsA("BasePart")) then continue end
        local model, cur = nil, realPart
        for _ = 1, 8 do
            if cur and cur:IsA("Model") then model = cur; break end
            cur = cur and cur.Parent
        end
        table.insert(results, {prompt=obj, part=realPart, model=model})
    end
    return results
end

task.spawn(function()
    while true do
        task.wait(0.1)
        if not autoBuyActive then
            abLockedTarget=nil; abLockedPart=nil; abLockedModel=nil
            abStopCarpetLock(); abDestroyBodyPos(); continue
        end
        if abLockedPart or abLockedModel then
            if not abPartAlive() then
                abLockedTarget=nil; abLockedPart=nil; abLockedModel=nil
                ShowNotification("AUTO BUY", "Rescanning...")
            end
            continue
        end
        local ok, found = pcall(abScanConveyor)
        local animals = (ok and found) or {}
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end
        local best, bestDist = nil, math.huge
        local radius = Config.AutoBuyRange or 17
        for _, e in ipairs(animals) do
            if e.prompt and e.prompt.Parent and e.prompt.Enabled
            and e.part and e.part.Parent then
                local d = (hrp.Position - e.part.Position).Magnitude
                if d < radius and d < bestDist then bestDist=d; best=e end
            end
        end
        if best then
            abLockedTarget=best; abLockedPart=best.part
            abLockedModel=best.model or best.part.Parent
            pcall(function() best.prompt.HoldDuration = 0 end)
            abResolvePurchaseRemote(); abStartCarpetLock()
            abFirePurchase(best.prompt)
            best.prompt:GetPropertyChangedSignal("Enabled"):Connect(function()
                if best.prompt.Enabled and autoBuyActive then abFirePurchase(best.prompt) end
            end)
            ShowNotification("AUTO BUY", "Locked: " .. (best.name or "target"))
        end
    end
end)

local rfAutoBuy
local function toggleAutoBuy()
    autoBuyActive = not autoBuyActive
    Config.AutoBuyEnabled = autoBuyActive; SaveConfig()
    if not autoBuyActive then
        abLockedTarget=nil; abLockedPart=nil; abLockedModel=nil
        abStopCarpetLock(); abDestroyBodyPos()
    else
        abStartCarpetLock()
    end
    ShowNotification("AUTO BUY", autoBuyActive and "ON" or "OFF")
    if rfAutoBuy then rfAutoBuy(autoBuyActive) end
end

local function initHub()
    if _G.__NiggaHubMiniLoaded then return end
    _G.__NiggaHubMiniLoaded = true
    table.clear(hubRowRefresh)
    pcall(function() cachedNearestOwner = findNearestBaseOwner() end)
    if not Config.Positions then Config.Positions = {} end
    if not Config.Positions.Main then Config.Positions.Main = {X = 0.72, Y = 0.3} end
    local adminButtonCache, balloonedPlayers, playerRows = {}, {}, {}
    local adminPanel
    local adminPanelGui
    local hubGui = PlayerGui:FindFirstChild("NiggaHubMini")
    if hubGui then hubGui:Destroy() end
    hubGui = Instance.new("ScreenGui")
    hubGui.Name = "NiggaHubMini"; hubGui.ResetOnSpawn = false; hubGui.IgnoreGuiInset = true
    hubGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; hubGui.DisplayOrder = 99999999
    hubGui.Enabled = false; hubGui.Parent = PlayerGui  -- hidden by default, press MenuKey to show
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 320, 0, 640)
    do
        local d = Config.SXEPositions and (Config.SXEPositions[posKey("Main")] or Config.SXEPositions["Main"])
        if d and (d.xo or d.yo) then
            frame.Position = UDim2.fromOffset(d.xo or 0, d.yo or 0)
        else
            local mx = tonumber(Config.Positions and Config.Positions.Main and Config.Positions.Main.X) or 0.72
            local my = tonumber(Config.Positions and Config.Positions.Main and Config.Positions.Main.Y) or 0.3
            frame.Position = UDim2.new(mx, 0, my, 0)
        end
    end
    frame.BackgroundColor3 = Theme.Background; frame.BackgroundTransparency = 0.05
    frame.BorderSizePixel = 0; frame.Parent = hubGui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)
    local header = Instance.new("Frame", frame)
    header.Size = UDim2.new(1, 0, 0, 40); header.BackgroundTransparency = 1
    MakeDraggable(header, frame, "Main")
    local title = Instance.new("TextLabel", header)
    title.Size = UDim2.new(1, -50, 1, 0); title.Position = UDim2.new(0, 15, 0, 0)
    title.BackgroundTransparency = 1; title.Text = "suck me nga"
    title.Font = Enum.Font.GothamBlack; title.TextSize = 16; title.TextColor3 = Theme.TextPrimary
    title.TextXAlignment = Enum.TextXAlignment.Left
    -- collapse button for main hub
    local hubCollapseBtn = Instance.new("TextButton", header)
    hubCollapseBtn.Size = UDim2.new(0, 26, 0, 26)
    hubCollapseBtn.Position = UDim2.new(1, -32, 0.5, -13)
    hubCollapseBtn.BackgroundColor3 = Theme.SoftButton
    hubCollapseBtn.BackgroundTransparency = 0.2
    hubCollapseBtn.Text = "▼"
    hubCollapseBtn.TextColor3 = Theme.AccentLight
    hubCollapseBtn.Font = Enum.Font.GothamBold
    hubCollapseBtn.TextSize = 11
    hubCollapseBtn.AutoButtonColor = false
    hubCollapseBtn.ZIndex = 60
    Instance.new("UICorner", hubCollapseBtn).CornerRadius = UDim.new(0, 6)
    local toggleFrame = Instance.new("ScrollingFrame", frame)
    toggleFrame.Size = UDim2.new(1, -20, 0, 580); toggleFrame.Position = UDim2.new(0, 10, 0, 44)
    toggleFrame.BackgroundColor3 = Theme.Surface; toggleFrame.BorderSizePixel = 0
    toggleFrame.ScrollBarThickness = 4
    toggleFrame.ScrollBarImageColor3 = Theme.Accent1 or Theme.Accent
    toggleFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    toggleFrame.Active = true
    Instance.new("UICorner", toggleFrame).CornerRadius = UDim.new(0, 8)
    local bottomDragHandle = MakeBottomDragHandle(frame, "Main")
    local _hubCollapsed = false
    local _hubFullSize = frame.Size
    hubCollapseBtn.MouseButton1Click:Connect(function()
        _hubCollapsed = not _hubCollapsed
        if _hubCollapsed then
            _hubFullSize = frame.Size
            toggleFrame.Visible = false
            if bottomDragHandle then bottomDragHandle.Visible = false end
            frame.Size = UDim2.new(_hubFullSize.X.Scale, _hubFullSize.X.Offset, 0, 40)
            hubCollapseBtn.Text = "▶"
        else
            frame.Size = _hubFullSize
            toggleFrame.Visible = true
            if bottomDragHandle then bottomDragHandle.Visible = true end
            hubCollapseBtn.Text = "▼"
        end
    end)
    local togLayout = Instance.new("UIListLayout", toggleFrame)
    togLayout.SortOrder = Enum.SortOrder.LayoutOrder
    togLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        toggleFrame.CanvasSize = UDim2.new(0, 0, 0, togLayout.AbsoluteContentSize.Y + 10)
    end)
    local ON_BG, ON_TX = Theme.Green, Color3.fromRGB(7, 25, 25)
    local OFF_BG, OFF_TX = Theme.ToggleOff2, Theme.TextSecondary
    local function makeToggleRow(label, isOn, order, callback)
        local row = Instance.new("Frame", toggleFrame)
        row.Size = UDim2.new(1, 0, 0, 32); row.BackgroundTransparency = 1; row.LayoutOrder = order
        local lbl = Instance.new("TextLabel", row)
        lbl.Size = UDim2.new(1, -60, 1, 0); lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1; lbl.Text = label
        lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 12; lbl.TextColor3 = Theme.TextPrimary
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        local btn = Instance.new("TextButton", row)
        btn.Size = UDim2.new(0, 44, 0, 22); btn.Position = UDim2.new(1, -52, 0.5, -11)
        btn.Font = Enum.Font.GothamBold; btn.TextSize = 11; btn.AutoButtonColor = false
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
        local function refresh(on)
            btn.Text = on and "ON" or "OFF"
            btn.BackgroundColor3 = on and ON_BG or OFF_BG
            btn.TextColor3 = on and ON_TX or OFF_TX
        end
        refresh(isOn)
        btn.MouseButton1Click:Connect(function() refresh(callback()) end)
        return refresh
    end
    makeToggleRow("Lock UI", Config.UILocked == true, 0, function()
        Config.UILocked = not Config.UILocked
        SaveConfig()
        ShowNotification("LOCK UI", Config.UILocked and "ON - panels locked" or "OFF - can drag")
        return Config.UILocked
    end)
    makeToggleRow("Infinite Jump", Config.InfiniteJump == true, 7, function()
        Config.InfiniteJump = not Config.InfiniteJump; setInfiniteJump(Config.InfiniteJump); SaveConfig()
        ShowNotification("INF JUMP", Config.InfiniteJump and "ON" or "OFF"); return Config.InfiniteJump
    end)
    makeToggleRow("Anti Ragdoll", Config.AntiRagdoll == true, 8, function()
        Config.AntiRagdoll = not Config.AntiRagdoll
        startAntiRagdoll(Config.AntiRagdoll); SaveConfig()
        ShowNotification("ANTI RAGDOLL", Config.AntiRagdoll and "ON" or "OFF"); return Config.AntiRagdoll
    end)
    makeToggleRow("Anti Bee & Disco", Config.AntiBeeDisco == true, 18, function()
        Config.AntiBeeDisco = not Config.AntiBeeDisco
        if Config.AntiBeeDisco then
            if _G.ANTI_BEE_DISCO and _G.ANTI_BEE_DISCO.Enable then _G.ANTI_BEE_DISCO.Enable() end
        else
            if _G.ANTI_BEE_DISCO and _G.ANTI_BEE_DISCO.Disable then _G.ANTI_BEE_DISCO.Disable() end
        end
        SaveConfig()
        ShowNotification("ANTI BEE & DISCO", Config.AntiBeeDisco and "ON - no zoom" or "OFF")
        return Config.AntiBeeDisco
    end)
    rfCarpet = makeToggleRow("Carpet Speed", Config.CarpetSpeedEnabled == true, 9, function()
        Config.CarpetSpeedEnabled = not Config.CarpetSpeedEnabled
        setCarpetSpeed(Config.CarpetSpeedEnabled); SaveConfig()
        ShowNotification("CARPET", Config.CarpetSpeedEnabled and "ON" or "OFF"); return Config.CarpetSpeedEnabled
    end)
    makeToggleRow("X-Ray Base", Config.XrayEnabled == true, 10, function()
        Config.XrayEnabled = not Config.XrayEnabled
        if Config.XrayEnabled then enableXray() else disableXray() end
        SaveConfig(); ShowNotification("X-RAY", Config.XrayEnabled and "ON" or "OFF"); return Config.XrayEnabled
    end)
    makeToggleRow("ESP Players", Config.ESPPlayerEnabled == true, 11, function()
        Config.ESPPlayerEnabled = not Config.ESPPlayerEnabled
        if Config.ESPPlayerEnabled then enableESPPlayer() else disableESPPlayer() end
        SaveConfig(); ShowNotification("ESP PLAYERS", Config.ESPPlayerEnabled and "ON" or "OFF"); return Config.ESPPlayerEnabled
    end)
    makeToggleRow("ESP Base Owner MVP", Config.ESPBaseOwnerEnabled == true, 12, function()
        Config.ESPBaseOwnerEnabled = not Config.ESPBaseOwnerEnabled
        if Config.ESPBaseOwnerEnabled then enableESPBaseOwner() else disableESPBaseOwner() end
        SaveConfig(); ShowNotification("ESP BASE OWNER", Config.ESPBaseOwnerEnabled and "ON" or "OFF"); return Config.ESPBaseOwnerEnabled
    end)
    rfProxAP = makeToggleRow("Proximity AP", ProximityAPActive, 13, function()
        ProximityAPActive = not ProximityAPActive
        Config.ProximityAPEnabled = ProximityAPActive; SaveConfig()
        ShowNotification("AP PROXIMITY", ProximityAPActive and ("ENABLED (" .. Config.ProximityAPRange .. " studs)") or "DISABLED")
        return ProximityAPActive
    end)
    rfClickAP = makeToggleRow("Click to AP", Config.ClickToAPEnabled == true, 14, function()
        Config.ClickToAPEnabled = not Config.ClickToAPEnabled; SaveConfig()
        ShowNotification("CLICK TO AP", Config.ClickToAPEnabled and "ENABLED" or "DISABLED")
        return Config.ClickToAPEnabled
    end)
    makeToggleRow("Auto Kick", Config.AutoKickEnabled == true, 15, function()
        Config.AutoKickEnabled = not Config.AutoKickEnabled
        if Config.AutoKickEnabled then autoKickFired = false; startAutoKick() else stopAutoKick() end
        SaveConfig()
        ShowNotification("AUTO KICK", Config.AutoKickEnabled and "ON" or "OFF"); return Config.AutoKickEnabled
    end)
    -- What Auto Kick actually does once it fires. ON = plain leave, OFF = the
    -- original teleport into the private server.
    makeToggleRow("  ↳ Leave Server (not PS)", tostring(Config.AutoKickMode or "PS") ~= "PS", 15, function()
        local leaving = tostring(Config.AutoKickMode or "PS") == "PS"
        Config.AutoKickMode = leaving and "Leave" or "PS"
        SaveConfig()
        ShowNotification("AUTO KICK", leaving and "Mode: leave server" or "Mode: private server")
        return leaving
    end)
    makeToggleRow("Placebo Screen", Config.PlaceboScreenEnabled ~= false, 16, function()
        Config.PlaceboScreenEnabled = not (Config.PlaceboScreenEnabled ~= false)
        _G.SXE_PlaceboEnabled = Config.PlaceboScreenEnabled
        SaveConfig()
        ShowNotification("PLACEBO SCREEN", Config.PlaceboScreenEnabled and "ON" or "OFF"); return Config.PlaceboScreenEnabled
    end)
    do
        local placeboSecHolder = Instance.new("Frame", toggleFrame)
        placeboSecHolder.Size = UDim2.new(1, -4, 0, 50); placeboSecHolder.BackgroundTransparency = 1
        placeboSecHolder.LayoutOrder = 17
        makeQuickSlider(placeboSecHolder, "Placebo Seconds", 0, 10,
            tonumber(Config.PlaceboScreenSeconds) or 2.5, function(v)
                Config.PlaceboScreenSeconds = v; _G.SXE_PlaceboSeconds = v; SaveConfig()
            end, "s", 0.5)
    end
    rfAutoBuy = makeToggleRow("Auto Buy", Config.AutoBuyEnabled == true, 15, function()
        toggleAutoBuy(); return autoBuyActive
    end)

    -- KEYBINDS: opens a dedicated panel (built below) instead of listing rows here.
    do
        local kbRow = Instance.new("Frame", toggleFrame)
        kbRow.Size = UDim2.new(1, 0, 0, 36); kbRow.BackgroundTransparency = 1; kbRow.LayoutOrder = 16
        local kbBtn = Instance.new("TextButton", kbRow)
        kbBtn.Size = UDim2.new(1, -16, 0, 30); kbBtn.Position = UDim2.new(0, 8, 0.5, -15)
        kbBtn.BackgroundColor3 = Theme.SoftButton; kbBtn.BackgroundTransparency = 0.02
        kbBtn.Text = "⌨  Keybinds"; kbBtn.TextColor3 = Theme.Text
        kbBtn.Font = Enum.Font.GothamBold; kbBtn.TextSize = 13; kbBtn.AutoButtonColor = false
        Instance.new("UICorner", kbBtn).CornerRadius = UDim.new(0, 6)
        kbBtn.MouseButton1Click:Connect(function()
            if keybindsPanel then
                keybindsPanel.Visible = not keybindsPanel.Visible
            end
        end)
    end

    -- =====================================================================
    -- FOV SLIDER (ported from Cryvy) -- sets camera FieldOfView, persists in Config
    -- =====================================================================
    do
        Config.FOV = tonumber(Config.FOV) or 70
        local fovHolder = Instance.new("Frame", toggleFrame)
        fovHolder.Size = UDim2.new(1, -4, 0, 50); fovHolder.BackgroundTransparency = 1
        fovHolder.LayoutOrder = 21
        local fovLbl = Instance.new("TextLabel", fovHolder)
        fovLbl.Size = UDim2.new(1, -10, 0, 18); fovLbl.Position = UDim2.new(0, 10, 0, 0)
        fovLbl.BackgroundTransparency = 1
        fovLbl.Font = Enum.Font.GothamBold; fovLbl.TextSize = 12; fovLbl.TextColor3 = Theme.TextPrimary
        fovLbl.TextXAlignment = Enum.TextXAlignment.Left
        fovLbl.Text = "FOV: " .. tostring(Config.FOV)
        local barBg = Instance.new("Frame", fovHolder)
        barBg.Size = UDim2.new(1, -20, 0, 8); barBg.Position = UDim2.new(0, 10, 0, 28)
        barBg.BackgroundColor3 = Theme.InputBg or Theme.SoftButton; barBg.BorderSizePixel = 0
        barBg.Active = true
        Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)
        local fill = Instance.new("Frame", barBg)
        fill.BackgroundColor3 = Theme.Accent; fill.BorderSizePixel = 0
        Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
        local FOV_MIN, FOV_MAX = 50, 120
        local function applyFromScalar(s)
            s = math.clamp(s, 0, 1)
            local v = math.floor(FOV_MIN + (FOV_MAX - FOV_MIN) * s + 0.5)
            fill.Size = UDim2.new(s, 0, 1, 0)
            fovLbl.Text = "FOV: " .. v
            Config.FOV = v; SaveConfig()
            pcall(function() Workspace.CurrentCamera.FieldOfView = v end)
        end
        applyFromScalar((Config.FOV - FOV_MIN) / (FOV_MAX - FOV_MIN))
        local dragging = false
        local function setFromX(x)
            local rel = (x - barBg.AbsolutePosition.X) / math.max(1, barBg.AbsoluteSize.X)
            applyFromScalar(rel)
        end
        barBg.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true; setFromX(i.Position.X)
            end
        end)
        barBg.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end)
        UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                setFromX(i.Position.X)
            end
        end)
    end
    local privateLinkRow = Instance.new("Frame", toggleFrame)
    privateLinkRow.Size = UDim2.new(1, 0, 0, 48)
    privateLinkRow.BackgroundTransparency = 1
    privateLinkRow.LayoutOrder = 5
    local privateLinkLabel = Instance.new("TextLabel", privateLinkRow)
    privateLinkLabel.Size = UDim2.new(1, -20, 0, 15)
    privateLinkLabel.Position = UDim2.new(0, 10, 0, 0)
    privateLinkLabel.BackgroundTransparency = 1
    privateLinkLabel.Text = "Private Server Link"
    privateLinkLabel.TextColor3 = Theme.Accent1
    privateLinkLabel.Font = Enum.Font.GothamBold
    privateLinkLabel.TextSize = 10
    privateLinkLabel.TextXAlignment = Enum.TextXAlignment.Left
    local privateLinkBox = Instance.new("TextBox", privateLinkRow)
    privateLinkBox.Size = UDim2.new(1, -20, 0, 27)
    privateLinkBox.Position = UDim2.new(0, 10, 0, 18)
    privateLinkBox.BackgroundColor3 = Theme.InputBg
    privateLinkBox.TextColor3 = Theme.Text
    privateLinkBox.PlaceholderColor3 = Theme.Dim
    privateLinkBox.PlaceholderText = "Colle ton lien Roblox ici"
    privateLinkBox.Text = Config.PrivateServerLink or ""
    privateLinkBox.ClearTextOnFocus = false
    privateLinkBox.Font = Enum.Font.GothamMedium
    privateLinkBox.TextSize = 10
    privateLinkBox.TextXAlignment = Enum.TextXAlignment.Left
    privateLinkBox.Parent = privateLinkRow
    corner(privateLinkBox, 6)
    privateLinkBox.FocusLost:Connect(function()
        Config.PrivateServerLink = privateLinkBox.Text
        SaveConfig()
        ShowNotification("PRIVATE SERVER", privateLinkBox.Text == "" and "Link cleared" or "Link saved")
    end)
    rfSteal = makeToggleRow("Steal Panel", Config.Visibilities["Steal Panel"] ~= false, 6, function()
        local on = not (Config.Visibilities["Steal Panel"] ~= false)
        if _G.MiniHubSetPanelVis then _G.MiniHubSetPanelVis("Steal Panel", on) end
        ShowNotification("PANEL", "Steal Panel " .. (on and "ON" or "OFF")); return on
    end)
    rfInvis = makeToggleRow("Invisible Steal", Config.Visibilities["Invisible Steal Panel"] ~= false, 1, function()
        local on = not (Config.Visibilities["Invisible Steal Panel"] ~= false)
        if _G.MiniHubSetPanelVis then _G.MiniHubSetPanelVis("Invisible Steal Panel", on) end
        ShowNotification("PANEL", "Invisible Steal " .. (on and "ON" or "OFF")); return on
    end)
    rfTarget = makeToggleRow("Steal Target", Config.Visibilities["Steal Target"] ~= false, 2, function()
        local on = not (Config.Visibilities["Steal Target"] ~= false)
        if _G.MiniHubSetPanelVis then _G.MiniHubSetPanelVis("Steal Target", on) end
        ShowNotification("PANEL", "Steal Target " .. (on and "ON" or "OFF")); return on
    end)
    local proxRangeRow = Instance.new("Frame", toggleFrame)
    proxRangeRow.Size = UDim2.new(1, 0, 0, 60); proxRangeRow.BackgroundTransparency = 1; proxRangeRow.LayoutOrder = 3
    local proxRangeLbl = Instance.new("TextLabel", proxRangeRow)
    proxRangeLbl.Size = UDim2.new(1, -20, 0, 20); proxRangeLbl.Position = UDim2.new(0, 10, 0, 0)
    proxRangeLbl.BackgroundTransparency = 1; proxRangeLbl.Font = Enum.Font.GothamBold; proxRangeLbl.TextSize = 11
    proxRangeLbl.TextColor3 = Theme.Accent1; proxRangeLbl.TextXAlignment = Enum.TextXAlignment.Left
    local proxSliderBg = Instance.new("Frame", proxRangeRow)
    proxSliderBg.Size = UDim2.new(1, -20, 0, 6); proxSliderBg.Position = UDim2.new(0, 10, 0, 24)
    proxSliderBg.BackgroundColor3 = Theme.SliderBg; proxSliderBg.BorderSizePixel = 0
    Instance.new("UICorner", proxSliderBg).CornerRadius = UDim.new(1, 0)
    local proxFill = Instance.new("Frame", proxSliderBg)
    proxFill.BackgroundColor3 = Theme.Accent1; proxFill.BorderSizePixel = 0
    Instance.new("UICorner", proxFill).CornerRadius = UDim.new(1, 0)
    local proxKnob = Instance.new("Frame", proxSliderBg)
    proxKnob.Size = UDim2.new(0, 14, 0, 14); proxKnob.BackgroundColor3 = Theme.TextPrimary
    proxKnob.BorderSizePixel = 0; proxKnob.AnchorPoint = Vector2.new(0.5, 0.5)
    Instance.new("UICorner", proxKnob).CornerRadius = UDim.new(1, 0)
    local function updateProxSlider(val)
        val = math.clamp(val, 5, 50)
        Config.ProximityAPRange = val
        local pct = (val - 5) / 45
        proxFill.Size = UDim2.new(pct, 0, 1, 0)
        proxKnob.Position = UDim2.new(pct, 0, 0.5, 0)
        proxRangeLbl.Text = "Proximity Range: " .. math.floor(val + 0.5) .. " studs"
    end
    updateProxSlider(Config.ProximityAPRange or 15)
    local pDragging = false
    proxSliderBg.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then pDragging = true end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            pDragging = false; SaveConfig()
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if pDragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local r, w = proxSliderBg.AbsolutePosition.X, proxSliderBg.AbsoluteSize.X
            updateProxSlider(5 + ((i.Position.X - r) / w * 45))
        end
    end)
    makeToggleRow("Path Debug Lines", Config.PathDebugLines == true, 4, function()
        Config.PathDebugLines = not Config.PathDebugLines
        SaveConfig()
        if not Config.PathDebugLines and _G.SXE_ClearPathViz then pcall(_G.SXE_ClearPathViz) end
        ShowNotification("PATH DEBUG", Config.PathDebugLines and "ON" or "OFF")
        return Config.PathDebugLines
    end)
    makeToggleRow("Admin Panel", Config.AdminPanelEnabled == true, 5, function()
        local on = not (Config.AdminPanelEnabled == true)
        if _G.SXE_SetAdminPanel then on = _G.SXE_SetAdminPanel(on) end
        ShowNotification("ADMIN PANEL", on and "ON" or "OFF")
        return on
    end)
    pcall(function()
        local _apg2 = PlayerGui:FindFirstChild("AdminPanelMini")
        if _apg2 then _apg2:Destroy() end
    end)
    _G._hubTestApGui = nil
    startHubRefreshLoop()
end
local function toggleHub()
    local gui = PlayerGui:FindFirstChild("NiggaHubMini")
    if gui then gui.Enabled = not gui.Enabled; return end
    _G.__NiggaHubMiniLoaded = false
    initHub()
end
local menuKey = Enum.KeyCode[Config.MenuKey] or Enum.KeyCode.LeftControl
-- Aliases usados por el bloque de WalkSpeed
local LP = LocalPlayer
local RS = RunService
-- Persistir en getgenv para que re-ejecuciones recuperen el valor actualizado
if getgenv().__SXE_MenuKey then menuKey = getgenv().__SXE_MenuKey end
getgenv().__SXE_MenuKey = menuKey
-- exposed so the Keybinds rebind UI can update the live menu key without re-exec
_G.SXE_SetMenuKey = function(keyName)
    local kc = Enum.KeyCode[keyName]
    if kc then menuKey = kc; getgenv().__SXE_MenuKey = kc end
end
-- ── Walk Speed (CFrame bypass) ───────────────────────────────────────
local _wsState = { enabled = false, conn = nil }
local function _wsSetEnabled(on)
    _wsState.enabled = on
    if _wsState.conn then _wsState.conn:Disconnect(); _wsState.conn = nil end
    if not on then
        -- restore default walkspeed
        local char = LP.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
        return
    end
    _wsState.conn = RS.Heartbeat:Connect(function(dt)
        local char = LP.Character; if not char then return end
        local hum  = char:FindFirstChildOfClass("Humanoid")
        local hrp  = char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp or hum.Health <= 0 then return end
        local spd = Config.WalkSpeedValue or 28
        if hum.MoveDirection.Magnitude > 0 and spd > hum.WalkSpeed then
            hrp.CFrame = hrp.CFrame + (hum.MoveDirection * (spd - hum.WalkSpeed) * dt)
        end
    end)
end

-- Auto-enable WalkSpeed on steal if configured
local _wsOrigOnSteal = nil
local function _wsHandleStealState(stealing)
    if not Config.WalkSpeedOnSteal then return end
    if stealing then
        _wsOrigOnSteal = _wsState.enabled
        if not _wsState.enabled then _wsSetEnabled(true) end
    else
        if not _wsOrigOnSteal then _wsSetEnabled(false) end
        _wsOrigOnSteal = nil
    end
end
_G._wsHandleStealState = _wsHandleStealState

-- ══════════════════════════════════════════════════════════
-- ══════════════════════════════════════════════════════════

-- Guard: desconectar listeners anteriores si el script se re-ejecuta
if getgenv().__SXE_InputConn1 then pcall(function() getgenv().__SXE_InputConn1:Disconnect() end) end
if getgenv().__SXE_InputConn2 then pcall(function() getgenv().__SXE_InputConn2:Disconnect() end) end

getgenv().__SXE_InputConn1 = UIS.InputBegan:Connect(function(input, processed)
    if input.KeyCode == menuKey or input.KeyCode == Enum.KeyCode.RightControl then toggleHub(); return end
    if processed then return end
    if Config.InstantCloneKey and Config.InstantCloneKey ~= "NONE" and input.KeyCode == Enum.KeyCode[Config.InstantCloneKey] then task.spawn(function() pcall(instantClone) end)
    elseif Config.ResetKey and Config.ResetKey ~= "NONE" and input.KeyCode == Enum.KeyCode[Config.ResetKey] then
        task.spawn(function() pcall(instantReset) end)
    elseif Config.WalkSpeedKey and Config.WalkSpeedKey~="NONE"
        and input.KeyCode == (Enum.KeyCode[Config.WalkSpeedKey]) then
        -- Use invis steal walkspeed if available, else fallback to standalone
        if _G._SXE_InvWsSetEnabled then
            local newState = not (_G._SXE_InvWsGetEnabled and _G._SXE_InvWsGetEnabled())
            _G._SXE_InvWsSetEnabled(newState)
            ShowNotification("WALK SPEED", newState and "ON" or "OFF")
        else
            _wsSetEnabled(not _wsState.enabled)
            ShowNotification("WALK SPEED", _wsState.enabled and "ON" or "OFF")
        end
    elseif Config.CarpetSpeedKey and Config.CarpetSpeedKey~="NONE" and input.KeyCode == (Enum.KeyCode[Config.CarpetSpeedKey] or Enum.KeyCode.Q) then
        Config.CarpetSpeedEnabled = not Config.CarpetSpeedEnabled
        setCarpetSpeed(Config.CarpetSpeedEnabled); SaveConfig()
        if rfCarpet then rfCarpet(Config.CarpetSpeedEnabled) end
    elseif Config.ProximityAPKey and Config.ProximityAPKey~="NONE" and input.KeyCode == (Enum.KeyCode[Config.ProximityAPKey] or Enum.KeyCode.P) then
        ProximityAPActive = not ProximityAPActive
        Config.ProximityAPEnabled = ProximityAPActive; SaveConfig()
        if rfProxAP then rfProxAP(ProximityAPActive) end
        ShowNotification("AP PROX", ProximityAPActive and ("ON "..Config.ProximityAPRange.."st") or "OFF")
    elseif Config.ClickToAPKey and Config.ClickToAPKey ~= "NONE" and input.KeyCode == Enum.KeyCode[Config.ClickToAPKey] then
        Config.ClickToAPEnabled = not Config.ClickToAPEnabled; SaveConfig(); if rfClickAP then rfClickAP(Config.ClickToAPEnabled) end
        ShowNotification("CLICK AP", Config.ClickToAPEnabled and "ON" or "OFF")
    elseif Config.TeleportKey and Config.TeleportKey~="NONE" and input.KeyCode == (Enum.KeyCode[Config.TeleportKey] or Enum.KeyCode.T) and _G.SXE_ExecuteManualTP then task.spawn(function() pcall(_G.SXE_ExecuteManualTP) end)
    elseif Config.AutoBuyKey and Config.AutoBuyKey~="NONE" and input.KeyCode == (Enum.KeyCode[Config.AutoBuyKey or "K"] or Enum.KeyCode.K) then
        toggleAutoBuy()
    elseif Config.KickKey and Config.KickKey ~= "NONE" and input.KeyCode == Enum.KeyCode[Config.KickKey] then
        if _G.SXE_DoKick then task.spawn(function() pcall(_G.SXE_DoKick) end) end
    elseif Config.InvisStealKey and Config.InvisStealKey ~= "NONE" and input.KeyCode == Enum.KeyCode[Config.InvisStealKey] then
        if _G.toggleInvisibleSteal then
            task.spawn(function() pcall(_G.toggleInvisibleSteal) end)
            local state = _G.invisibleStealEnabled
            ShowNotification("INVIS STEAL", state and "ON" or "OFF")
        end
    end
end)
getgenv().__SXE_InputConn2 = UIS.InputBegan:Connect(function(inp, g)
    if not g and inp.UserInputType == Enum.UserInputType.MouseButton1 and Config.ClickToAPEnabled and not clickToAPBusy then
        local p = getBestPlayerUnderMouse()
        if p and _G.runAdminCommand then
            local cmd = getNextAvailableCommand()
            if not cmd then ShowNotification("CLICK AP", "No command available"); return end
            clickToAPBusy = true; task.spawn(function()
                if runAdminCommand(p, cmd) then activeCooldowns[cmd] = tick(); ShowNotification("CLICK AP", cmd.." -> "..p.Name) end
                clickToAPBusy = false
            end)
        end
    end
end)
-- FOV persistence: the game can reset camera FOV on respawn, so re-apply the
-- saved value whenever it drifts (mirrors Cryvy's behavior).
-- FOV hard lock (anti disco / boogie zoom)
task.spawn(function()
    local function lockFov()
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local target = tonumber(Config.FOV) or 70
        if Config.AntiBeeDisco ~= false then
            -- always force FOV when anti disco is on
            if math.abs(cam.FieldOfView - target) > 0.1 then
                cam.FieldOfView = target
            end
            -- kill camera effects that cause zoom feel
            pcall(function()
                for _, fx in ipairs(cam:GetChildren()) do
                    if fx:IsA("BlurEffect") or fx:IsA("DepthOfFieldEffect")
                        or fx:IsA("ColorCorrectionEffect") or fx:IsA("BloomEffect") then
                        fx:Destroy()
                    end
                end
            end)
            pcall(function()
                local Lighting = game:GetService("Lighting")
                for _, fx in ipairs(Lighting:GetChildren()) do
                    if fx:IsA("BlurEffect") or fx:IsA("DepthOfFieldEffect") then
                        fx:Destroy()
                    end
                end
            end)
        else
            if Config.FOV and math.abs(cam.FieldOfView - target) > 0.5 then
                cam.FieldOfView = target
            end
        end
    end
    -- RenderStepped = every frame when anti disco ON
    RunService.RenderStepped:Connect(function()
        if Config.AntiBeeDisco ~= false then
            pcall(lockFov)
        end
    end)
    while true do
        pcall(lockFov)
        task.wait(Config.AntiBeeDisco ~= false and 0.05 or 0.4)
    end
end)
local _clickHLLast = 0
RunService.Heartbeat:Connect(function()
    if Config.ClickToAPEnabled then
        local n = os.clock(); if n - _clickHLLast < 0.12 then return end; _clickHLLast = n
        local p = getBestPlayerUnderMouse(); getClickHighlight().Adornee = p and p.Character or nil
    elseif highlight then highlight.Adornee = nil end
    if ProximityAPActive then
        if not proxViz then proxViz = Instance.new("Part"); proxViz.Name = "ProximityAPCircle"; proxViz.Anchored = true; proxViz.CanCollide = false
            proxViz.Shape = Enum.PartType.Cylinder; proxViz.Color = Theme.Accent1; proxViz.Transparency = 0.6; proxViz.CastShadow = false; proxViz.Parent = Workspace end
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then local _ws = Vector3.new(0.5, Config.ProximityAPRange*2, Config.ProximityAPRange*2); if proxViz.Size ~= _ws then proxViz.Size = _ws end; proxViz.CFrame = hrp.CFrame * CFrame.Angles(0,0,math.rad(90)) end
    elseif proxViz then proxViz:Destroy(); proxViz = nil end
end)
task.spawn(function()
    while true do
        task.wait(0.2); if not ProximityAPActive or not _G.runAdminCommand then continue end
        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"); if not myHRP then continue end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                if (p.Character.HumanoidRootPart.Position - myHRP.Position).Magnitude <= Config.ProximityAPRange then
                    for _, cmd in ipairs(ALL_COMMANDS) do pcall(function() if runAdminCommand(p, cmd) then activeCooldowns[cmd] = tick() end end); task.wait(0.1) end
                end
            end
        end
    end
end)
task.defer(function() task.wait(0.5); initHub() end)

-- ===== BARRE DE PROGRESSION DE VOL =====
task.spawn(function()
    task.wait(1)
    local old = PlayerGui:FindFirstChild("SXE_StealBar")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "SXE_StealBar"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999999; sg.Parent = PlayerGui

    -- hud: solo barra + porcentaje, sin borde, sin nombre, centrado arriba
    local hud = Instance.new("Frame", sg)
    hud.Size = UDim2.new(0, 340, 0, 60)
    hud.AnchorPoint = Vector2.new(0.5, 1)
    hud.Position = UDim2.new(0.5, 0, 1, -80)   -- centro horizontal, abajo
    hud.BackgroundTransparency = 1
    hud.BorderSizePixel = 0; hud.Visible = false
    -- sin UIStroke (sin borde)

    -- Attache directement a la barre Auto Grab : impossible qu'elle se decale.
    local statsHud = Instance.new("Frame", hud)
    statsHud.Name = "NomixFPSPing"
    statsHud.Size = UDim2.new(1, 0, 0, 26)
    statsHud.Position = UDim2.new(0, 0, 0, 0)
    statsHud.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    statsHud.BackgroundTransparency = 0.02
    statsHud.BorderSizePixel = 0
    statsHud.ZIndex = 4
    Instance.new("UICorner", statsHud).CornerRadius = UDim.new(0, 13)
    local statsStroke = Instance.new("UIStroke", statsHud)
    statsStroke.Color = Color3.fromRGB(70, 70, 70); statsStroke.Thickness = 1

    local nomixLbl = Instance.new("TextLabel", statsHud)
    nomixLbl.Size = UDim2.new(0.4, -10, 1, 0); nomixLbl.Position = UDim2.fromOffset(10, 0)
    nomixLbl.BackgroundTransparency = 1; nomixLbl.Text = "NOMIX"
    nomixLbl.Font = Enum.Font.GothamBlack; nomixLbl.TextSize = 12
    nomixLbl.TextColor3 = Color3.fromRGB(255, 255, 255); nomixLbl.ZIndex = 5
    nomixLbl.TextXAlignment = Enum.TextXAlignment.Left

    local statsLbl = Instance.new("TextLabel", statsHud)
    statsLbl.Size = UDim2.new(0.6, -10, 1, 0); statsLbl.Position = UDim2.new(0.4, 0, 0, 0)
    statsLbl.BackgroundTransparency = 1; statsLbl.Text = "FPS: --  |  PING: -- ms"
    statsLbl.Font = Enum.Font.GothamBold; statsLbl.TextSize = 11
    statsLbl.TextColor3 = Color3.fromRGB(220, 220, 220); statsLbl.ZIndex = 5
    statsLbl.TextXAlignment = Enum.TextXAlignment.Right

    if getgenv().__NomixStatsConn then
        pcall(function() getgenv().__NomixStatsConn:Disconnect() end)
    end
    local frames, lastUpdate = 0, os.clock()
    getgenv().__NomixStatsConn = RunService.RenderStepped:Connect(function()
        frames = frames + 1
        local now = os.clock()
        local elapsed = now - lastUpdate
        if elapsed >= 0.5 then
            local fps = math.floor((frames / elapsed) + 0.5)
            local ping = 0
            pcall(function() ping = math.floor(LocalPlayer:GetNetworkPing() * 1000 + 0.5) end)
            statsLbl.Text = string.format("FPS: %d  |  PING: %d ms", fps, ping)
            frames, lastUpdate = 0, now
        end
    end)

    -- Ligne 2 : progression Auto Grab, dans le meme bloc que les statistiques.
    local progressHud = Instance.new("Frame", hud)
    progressHud.Name = "AutoGrabProgress"
    progressHud.Size = UDim2.new(1, 0, 0, 28)
    progressHud.Position = UDim2.new(0, 0, 0, 32)
    progressHud.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    progressHud.BackgroundTransparency = 0.08
    progressHud.BorderSizePixel = 0
    Instance.new("UICorner", progressHud).CornerRadius = UDim.new(0, 14)

    -- porcentaje centrado encima de la barra
    local pctLbl = Instance.new("TextLabel", progressHud)
    pctLbl.Size = UDim2.new(1, 0, 1, 0); pctLbl.Position = UDim2.new(0, 0, 0, 0)
    pctLbl.BackgroundTransparency = 1; pctLbl.Text = "0%"
    pctLbl.Font = Enum.Font.GothamBold; pctLbl.TextSize = 13
    pctLbl.TextColor3 = Color3.new(1, 1, 1)
    pctLbl.TextXAlignment = Enum.TextXAlignment.Center
    pctLbl.ZIndex = 3

    -- track ocupa todo el hud
    local track = Instance.new("Frame", progressHud)
    track.Size = UDim2.new(1, 0, 1, 0); track.Position = UDim2.new(0, 0, 0, 0)
    track.BackgroundTransparency = 1; track.BorderSizePixel = 0

    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.new(0, 0, 1, 0); fill.BackgroundColor3 = Color3.fromRGB(80, 210, 80)
    fill.BackgroundTransparency = 0.15; fill.BorderSizePixel = 0; fill.ZIndex = 2
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 14)

    local function fmt(n)
        n = tonumber(n) or 0
        if n >= 1e9 then return string.format("%.2fb", n/1e9) end
        if n >= 1e6 then return string.format("%.2fm", n/1e6) end
        if n >= 1e3 then return string.format("%.1fk", n/1e3) end
        return tostring(math.floor(n))
    end

    local _barLast = 0
    RunService.Heartbeat:Connect(function()
        local _n = os.clock()
        if _n - _barLast < 0.03 then return end
        _barLast = _n
        if not Config.AutoStealEnabled then
            hud.Visible = false
            return
        end
        local st = _G.SXE_StealStatus or {}

        if LocalPlayer:GetAttribute("Stealing") then
            -- llevando el brainrot: 100%
            hud.Visible = true
            fill.Size = UDim2.new(1, 0, 1, 0)
            pctLbl.Text = "100%"
        elseif st.active then
            -- robando activamente: mostrar progreso real
            hud.Visible = true
            local p = math.clamp((tick() - (st.start or 0)) / (st.duration or 1.3), 0, 1)
            fill.Size = UDim2.new(p, 0, 1, 0)
            pctLbl.Text = math.floor(p * 100) .. "%"
        elseif st.target or st.visualTarget then
            local tgt = st.target or st.visualTarget
            hud.Visible = true
            if st.fillStart then
                -- dentro del radius y haciendo el hold: mostrar progreso
                local p = math.clamp((tick() - st.fillStart) / (st.duration or 1.3), 0, 1)
                fill.Size = UDim2.new(p, 0, 1, 0)
                pctLbl.Text = math.floor(p * 100) .. "%"
            else
                -- tiene target pero aun no empieza el hold (fuera de radius): 0%
                fill.Size = UDim2.new(0, 0, 1, 0)
                pctLbl.Text = "0%"
            end
        else
            if hud.Visible then hud.Visible = false end
        end
    end)
end)

-- ============================================================
-- CLEAR ERROR (supprime les popups d'erreur Roblox en continu)
-- ============================================================
task.spawn(function()
    local GS = (pcall(function() return cloneref(game:GetService("GuiService")) end) and cloneref(game:GetService("GuiService")))
        or game:GetService("GuiService")
    while true do
        pcall(function() GS:ClearError() end)
        task.wait(1)
    end
end)

-- =====================================================================
-- AUTO KICK GUI — separada, draggable, estilo foto
-- =====================================================================
if getgenv().__SXE_AutoKickGuiTask then
    -- ya existe una instancia corriendo; destruir la GUI anterior para recrearla limpia
    local _oldAKG = PlayerGui:FindFirstChild("AutoKickGui")
    if _oldAKG then _oldAKG:Destroy() end
    local _oldAKO = PlayerGui:FindFirstChild("AutoKickOverlay")
    if _oldAKO then _oldAKO:Destroy() end
end
getgenv().__SXE_AutoKickGuiTask = true
task.spawn(function()
    task.wait(6) -- delay de 6s antes de mostrar la GUI de Auto Kick
    local pg = PlayerGui
    local UIS2 = UserInputService
    local TS2  = TweenService

    -- Limpiar instancia previa
    local old = pg:FindFirstChild("AutoKickGui")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "AutoKickGui"; sg.ResetOnSpawn = false
    sg.DisplayOrder = 9998; sg.IgnoreGuiInset = true
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.Parent = pg

    -- Colores
    local C_BG     = Color3.fromRGB(22, 22, 22)
    local C_SURF   = Color3.fromRGB(34, 34, 34)
    local C_ON     = Color3.fromRGB(50, 160, 80)
    local C_OFF    = Color3.fromRGB(48, 48, 48)
    local C_TEXT   = Color3.fromRGB(220, 220, 220)
    local C_DIM    = Color3.fromRGB(120, 120, 120)
    local C_STROKE = Color3.fromRGB(55, 55, 55)
    local FONT_B   = Enum.Font.GothamBold
    local W, BTN_H = 190, 34

    local function mkCorner(o, r) local c = Instance.new("UICorner", o); c.CornerRadius = UDim.new(0, r or 6) end
    local function mkStroke(o, col, th) local s = Instance.new("UIStroke", o); s.Color = col or C_STROKE; s.Thickness = th or 1; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end

    -- Panel principal
    local main = Instance.new("Frame", sg)
    main.Size = UDim2.fromOffset(W, 80)   -- tamaño mínimo visible; AutomaticSize lo expande
    main.AutomaticSize = Enum.AutomaticSize.Y
    main.Position = (Config.AutoKickGuiX and Config.AutoKickGuiY)
        and UDim2.fromOffset(Config.AutoKickGuiX, Config.AutoKickGuiY)
        or  UDim2.fromOffset(300, 250)
    main.BackgroundColor3 = C_BG; main.BorderSizePixel = 0
    mkCorner(main, 8); mkStroke(main, C_STROKE)

    local lay = Instance.new("UIListLayout", main)
    lay.Padding = UDim.new(0, 0); lay.SortOrder = Enum.SortOrder.LayoutOrder

    -- ── Header drag ───────────────────────────────────────────────────
    local hdr = Instance.new("Frame", main)
    hdr.LayoutOrder = 1; hdr.Size = UDim2.new(1, 0, 0, 28)
    hdr.BackgroundColor3 = C_SURF; hdr.BorderSizePixel = 0
    mkCorner(hdr, 8)
    local hdrFix = Instance.new("Frame", hdr)
    hdrFix.Size = UDim2.new(1, 0, 0, 12); hdrFix.Position = UDim2.new(0, 0, 1, -12)
    hdrFix.BackgroundColor3 = C_SURF; hdrFix.BorderSizePixel = 0
    local hdrLbl = Instance.new("TextLabel", hdr)
    hdrLbl.Size = UDim2.new(1, -8, 1, 0); hdrLbl.Position = UDim2.fromOffset(8, 0)
    hdrLbl.BackgroundTransparency = 1; hdrLbl.Text = "AUTO KICK  << drag"
    hdrLbl.Font = FONT_B; hdrLbl.TextSize = 11
    hdrLbl.TextColor3 = C_DIM; hdrLbl.TextXAlignment = Enum.TextXAlignment.Left

    -- Drag (mismo sistema que TP+Steal, Steal Target, Admin Panel, etc.)
    local _dragInput, _dragStart, _startPos
    local _drag = false
    local function _stopDrag()
        if not _drag then return end
        _drag = false; _dragInput = nil
        local x, y = frameOffsetPos(main)
        Config.AutoKickGuiX = x
        Config.AutoKickGuiY = y
        -- was pcall(saveConfig): no such global, so this panel never saved at all
        pcall(SaveConfig)
    end
    hdr.InputBegan:Connect(function(i)
        if Config.UILocked then return end
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            _drag = true
            _dragStart = i.Position
            _startPos  = main.Position
            _dragInput = i
            local conn
            conn = i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    if conn then conn:Disconnect() end
                    _stopDrag()
                end
            end)
        end
    end)
    hdr.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            _stopDrag()
        end
    end)
    hdr.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            _dragInput = i
        end
    end)
    UIS2.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            _stopDrag()
        end
    end)
    UIS2.InputChanged:Connect(function(i)
        if Config.UILocked then _drag = false; return end
        if _drag and (i == _dragInput or i.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = i.Position - _dragStart
            main.Position = UDim2.new(_startPos.X.Scale, _startPos.X.Offset + d.X, _startPos.Y.Scale, _startPos.Y.Offset + d.Y)
        end
    end)

    -- ── Fila 1: [AUTO KICK: ON/OFF]  [⚙] ─────────────────────────────
    local row1 = Instance.new("Frame", main)
    row1.LayoutOrder = 2; row1.Size = UDim2.new(1, 0, 0, BTN_H)
    row1.BackgroundTransparency = 1; row1.BorderSizePixel = 0
    local pad1 = Instance.new("UIPadding", row1)
    pad1.PaddingLeft = UDim.new(0, 6); pad1.PaddingRight = UDim.new(0, 6)
    pad1.PaddingTop = UDim.new(0, 4); pad1.PaddingBottom = UDim.new(0, 0)

    local kickBtn = Instance.new("TextButton", row1)
    kickBtn.Size = UDim2.new(1, -BTN_H - 6, 1, -4)
    kickBtn.BackgroundColor3 = Config.AutoKickEnabled and C_ON or C_OFF
    kickBtn.Text = Config.AutoKickEnabled and "AUTO KICK: ON" or "AUTO KICK: OFF"
    kickBtn.Font = FONT_B; kickBtn.TextSize = 13; kickBtn.TextColor3 = C_TEXT
    kickBtn.AutoButtonColor = false; kickBtn.BorderSizePixel = 0
    mkCorner(kickBtn, 6)

    local gearBtn = Instance.new("TextButton", row1)
    gearBtn.Size = UDim2.fromOffset(BTN_H - 2, BTN_H - 6)
    gearBtn.Position = UDim2.new(1, -BTN_H + 2, 0, 2)
    gearBtn.BackgroundColor3 = C_SURF; gearBtn.AutoButtonColor = false
    gearBtn.Text = "⚙"; gearBtn.Font = FONT_B; gearBtn.TextSize = 16
    gearBtn.TextColor3 = C_DIM; gearBtn.BorderSizePixel = 0
    mkCorner(gearBtn, 6); mkStroke(gearBtn, C_STROKE)

    -- ── Fila 2: [REJOIN] ──────────────────────────────────────────────
    local row2 = Instance.new("Frame", main)
    row2.LayoutOrder = 3; row2.Size = UDim2.new(1, 0, 0, BTN_H)
    row2.BackgroundTransparency = 1; row2.BorderSizePixel = 0
    local pad2 = Instance.new("UIPadding", row2)
    pad2.PaddingLeft = UDim.new(0, 6); pad2.PaddingRight = UDim.new(0, 6)
    pad2.PaddingTop = UDim.new(0, 2); pad2.PaddingBottom = UDim.new(0, 6)

    local rejoinBtn = Instance.new("TextButton", row2)
    rejoinBtn.Size = UDim2.new(1, 0, 1, 0)
    rejoinBtn.BackgroundColor3 = C_OFF; rejoinBtn.AutoButtonColor = false
    rejoinBtn.Text = "REJOIN"; rejoinBtn.Font = FONT_B; rejoinBtn.TextSize = 13
    rejoinBtn.TextColor3 = C_TEXT; rejoinBtn.BorderSizePixel = 0
    mkCorner(rejoinBtn, 6)

    -- ── Overlay "Nigga Why U See That" (abre/cierra con ⚙) ──────────
    local overlaySg = Instance.new("ScreenGui", pg)
    overlaySg.Name = "AutoKickOverlay"; overlaySg.ResetOnSpawn = false
    overlaySg.DisplayOrder = 9999; overlaySg.IgnoreGuiInset = true
    overlaySg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local overlayFrame = Instance.new("Frame", overlaySg)
    overlayFrame.Size = UDim2.new(1, 0, 1, 0); overlayFrame.BackgroundTransparency = 1
    overlayFrame.Visible = false; overlayFrame.BorderSizePixel = 0

    local overlayLbl = Instance.new("TextLabel", overlayFrame)
    overlayLbl.Size = UDim2.new(1, 0, 1, 0)
    overlayLbl.BackgroundTransparency = 1
    overlayLbl.Text = "Nigga Why U See That"
    overlayLbl.Font = Enum.Font.GothamBlack; overlayLbl.TextSize = 42
    overlayLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    overlayLbl.TextStrokeTransparency = 0.4
    overlayLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    overlayLbl.TextXAlignment = Enum.TextXAlignment.Center
    overlayLbl.TextYAlignment = Enum.TextYAlignment.Center
    overlayLbl.TextWrapped = true

    local overlayOpen = false

    -- ── Eventos ───────────────────────────────────────────────────────
    local function refreshKick()
        local on = Config.AutoKickEnabled
        TS2:Create(kickBtn, TweenInfo.new(0.12), {BackgroundColor3 = on and C_ON or C_OFF}):Play()
        kickBtn.Text = on and "AUTO KICK: ON" or "AUTO KICK: OFF"
    end

    kickBtn.MouseButton1Click:Connect(function()
        Config.AutoKickEnabled = not Config.AutoKickEnabled
        if Config.AutoKickEnabled then
            autoKickFired = false
            startAutoKick()
        else
            stopAutoKick()
        end
        SaveConfig()
        refreshKick()
    end)

    gearBtn.MouseEnter:Connect(function() TS2:Create(gearBtn, TweenInfo.new(0.12), {TextColor3 = C_TEXT}):Play() end)
    gearBtn.MouseLeave:Connect(function() TS2:Create(gearBtn, TweenInfo.new(0.12), {TextColor3 = C_DIM}):Play() end)
    gearBtn.MouseButton1Click:Connect(function()
        overlayOpen = not overlayOpen
        overlayFrame.Visible = overlayOpen
    end)

    rejoinBtn.MouseEnter:Connect(function() TS2:Create(rejoinBtn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(60, 60, 60)}):Play() end)
    rejoinBtn.MouseLeave:Connect(function() TS2:Create(rejoinBtn, TweenInfo.new(0.12), {BackgroundColor3 = C_OFF}):Play() end)
    rejoinBtn.MouseButton1Click:Connect(function()
        local link = tostring(Config.PrivateServerLink or ""):match("^%s*(.-)%s*$")
        local code = extractPrivateServerCode(link)
        if code and code ~= "" then
            pcall(function()
                game:GetService("ExperienceService"):LaunchExperience({
                    placeId  = PS_PLACE_ID,
                    linkCode = code,
                })
            end)
        else
            pcall(function()
                game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
            end)
        end
    end)

    -- Sync visual con estado inicial
    refreshKick()
end)