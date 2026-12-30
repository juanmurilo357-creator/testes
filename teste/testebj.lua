local HAS_FS = (type(writefile) == "function" and type(readfile) == "function"
                and type(isfile) == "function")
local HAS_CUSTOM_ASSET = (type(getcustomasset) == "function")
local CONFIG_FILE = "bombjump_v10_config.json"
local MEM_CFG_KEY = "__BOMBJUMP_CFG"

local DISCORD_LOCAL_FILE = "bombjump_discord.png"
local DISCORD_ASSET_FALLBACK = "rbxassetid://0"

local defaultCfg = {
    enabled         = false,
    goldEnabled     = false,
    locked          = false,
    openBtnLocked   = false,
    buttonSize      = 78,
    goldSize        = 78,
    openBtnSize     = 58,
    btnX            = 0.78,
    btnY            = 0.52,
    goldBtnX        = 0.78,
    goldBtnY        = 0.72,
    panelX          = 0.12,
    panelY          = 0.12,
    openBtnX        = 0.04,
    openBtnY        = 0.18,
    btnPX           = -1,
    btnPY           = -1,
    goldBtnPX       = -1,
    goldBtnPY       = -1,
    openBtnPX       = -1,
    openBtnPY       = -1,
    panelPX         = -1,
    panelPY         = -1,
    panelOpen       = true,
    panelMin        = false,
    panelScale      = 1,
    keyBJ           = 98,
    keyGJ           = 103,
    keyBJOn         = false,
    keyGJOn         = false,
    activeTab       = "Bomb Jump",
    transparency    = 0.04,
    launchPower     = 34,
    cooldown        = 22,
    goldCooldown    = 4,
    unequipDelay    = 0.10,
    autoEquip       = true,
    autoUnequip     = true,
    autoUnequipGold = true,
    soundOn         = true,
    hideBall        = false,
    hideButtons     = false,
}

local LIMITS = {
    buttonSize   = {50, 160},
    goldSize     = {50, 160},
    openBtnSize  = {30, 60},
    btnX         = {0.01, 0.96},
    btnY         = {0.10, 0.95},
    goldBtnX     = {0.01, 0.96},
    goldBtnY     = {0.10, 0.95},
    panelX       = {0.01, 0.90},
    panelY       = {0.08, 0.90},
    openBtnX     = {0.01, 0.96},
    openBtnY     = {0.10, 0.95},
    transparency = {0, 0.8},
    launchPower  = {12, 85},
    cooldown     = {1, 60},
    goldCooldown = {1, 60},
    unequipDelay = {0.05, 0.5},
    btnPX        = {-10000, 10000},
    btnPY        = {-10000, 10000},
    goldBtnPX    = {-10000, 10000},
    goldBtnPY    = {-10000, 10000},
    openBtnPX    = {-10000, 10000},
    openBtnPY    = {-10000, 10000},
    panelPX      = {-10000, 10000},
    panelPY      = {-10000, 10000},
}

local EDGE_MARGIN = 6
local TOP_SAFE_MARGIN = EDGE_MARGIN

local VALID_TABS = {
    ["Bomb Jump"] = true, ["Extras"] = true,
    ["Supported Games"] = true, ["Config"] = true,
}

local cfg = {}
for k, v in pairs(defaultCfg) do cfg[k] = v end

local function clampVal(key, value)
    local lim = LIMITS[key]
    if not lim then return value end
    if type(value) ~= "number" then return cfg[key] end
    return math.clamp(value, lim[1], lim[2])
end

local function applyKV(key, raw)
    if not key or not raw or defaultCfg[key] == nil then return end
    if raw == "true" then cfg[key] = true
    elseif raw == "false" then cfg[key] = false
    elseif key == "activeTab" then
        if VALID_TABS[raw] then cfg[key] = raw end
    else
        local num = tonumber(raw)
        if num then
            cfg[key] = LIMITS[key] and clampVal(key, num) or num
        end
    end
end

local function loadCfg()
    if HAS_FS then
        pcall(function()
            if isfile(CONFIG_FILE) then
                local data = readfile(CONFIG_FILE)
                if data and #data > 0 then
                    for line in data:gmatch("[^\r\n]+") do
                        local k, v = line:match("^([%w_]+)=(.*)$")
                        applyKV(k, v)
                    end
                end
            end
        end)
    end
    local mem = rawget(_G, MEM_CFG_KEY)
    if type(mem) == "table" then
        for k, v in pairs(mem) do
            if defaultCfg[k] ~= nil then
                if type(v) == "boolean" or type(v) == "string" then
                    cfg[k] = v
                elseif type(v) == "number" then
                    cfg[k] = LIMITS[k] and clampVal(k, v) or v
                end
            end
        end
    end
    cfg.unequipDelay = clampVal("unequipDelay", cfg.unequipDelay)
    cfg.openBtnSize = clampVal("openBtnSize", cfg.openBtnSize)
    if not VALID_TABS[cfg.activeTab] then
        cfg.activeTab = "Bomb Jump"
    end
    if cfg.btnPX == nil then cfg.btnPX = -1 end
    if cfg.btnPY == nil then cfg.btnPY = -1 end
    if cfg.goldBtnPX == nil then cfg.goldBtnPX = -1 end
    if cfg.goldBtnPY == nil then cfg.goldBtnPY = -1 end
    if cfg.openBtnPX == nil then cfg.openBtnPX = -1 end
    if cfg.openBtnPY == nil then cfg.openBtnPY = -1 end
    if cfg.panelPX == nil then cfg.panelPX = -1 end
    if cfg.panelPY == nil then cfg.panelPY = -1 end

    if cfg.btnPY >= 0 and cfg.btnPY < TOP_SAFE_MARGIN then cfg.btnPY = -1 end
    if cfg.goldBtnPY >= 0 and cfg.goldBtnPY < TOP_SAFE_MARGIN then cfg.goldBtnPY = -1 end
end

local function saveCfg()
    if HAS_FS then
        pcall(function()
            local lines = {}
            for k, v in pairs(cfg) do
                lines[#lines+1] = k .. "=" .. tostring(v)
            end
            writefile(CONFIG_FILE, table.concat(lines, "\n"))
        end)
    end
    local mem = {}
    for k, v in pairs(cfg) do mem[k] = v end
    rawset(_G, MEM_CFG_KEY, mem)
end

loadCfg()

local function save(key, value)
    cfg[key] = LIMITS[key] and clampVal(key, value) or value
    saveCfg()
end

local Players           = game:GetService("Players")
local UIS               = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local RunService        = game:GetService("RunService")
local CoreGui           = game:GetService("CoreGui")
local Workspace         = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService      = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local Theme = {
    BgMain     = Color3.fromRGB(0, 0, 0),
    BgSidebar  = Color3.fromRGB(0, 0, 0),
    BgCard     = Color3.fromRGB(0, 0, 0),
    BgCardHead = Color3.fromRGB(8, 8, 8),
    BgRow      = Color3.fromRGB(5, 5, 5),
    BgInput    = Color3.fromRGB(0, 0, 0),
    Border     = Color3.fromRGB(80, 80, 80),
    BorderSoft = Color3.fromRGB(36, 36, 36),
    Accent     = Color3.fromRGB(130, 130, 130),
    BadgeBg    = Color3.fromRGB(45, 45, 45),
    Gold       = Color3.fromRGB(245, 195, 70),
    White      = Color3.fromRGB(240, 240, 240),
    Dim        = Color3.fromRGB(160, 160, 160),
    Green      = Color3.fromRGB(115, 215, 135),
    Red        = Color3.fromRGB(235, 76, 92),
    SwitchOn   = Color3.fromRGB(244, 242, 243),
    SwitchOff  = Color3.fromRGB(64, 64, 64),
}

local GRAD_NORMAL = ColorSequence.new({
    ColorSequenceKeypoint.new(0,    Color3.new(0.0784314, 0.0784314, 0.0784314)),
    ColorSequenceKeypoint.new(0.75, Color3.new(0.0784314, 0.0784314, 0.54902)),
    ColorSequenceKeypoint.new(1,    Color3.new(0.470588,  0.156863,  0.470588)),
})

local GRAD_GOLD = ColorSequence.new({
    ColorSequenceKeypoint.new(0,   Color3.fromRGB(255, 215, 0)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 140, 0)),
    ColorSequenceKeypoint.new(1,   Color3.fromRGB(184, 134, 11)),
})

local BOMB_SOUND_ID = "rbxassetid://3868133279"

local CONFIG = {
    MinSize        = 50,
    MaxSize        = 160,
    MinOpenBtnSize = 30,
    MaxOpenBtnSize = 60,
    MinPower       = 12,
    MaxPower       = 85,
    MinCooldown    = 1,
    MaxCooldown    = 60,
}

local Sounds = {
    Click    = Instance.new("Sound"),
    Cooldown = Instance.new("Sound"),
    Toggle   = Instance.new("Sound"),
}
for _, snd in pairs(Sounds) do snd.Parent = SoundService end
Sounds.Click.SoundId    = "rbxassetid://6895079853"
Sounds.Click.Volume     = 1.0
Sounds.Cooldown.SoundId = "rbxassetid://138090596"
Sounds.Cooldown.Volume  = 1.0
Sounds.Toggle.SoundId   = "rbxassetid://6895079853"
Sounds.Toggle.Volume    = 0.6

local function PlaySound(snd)
    if not cfg.soundOn or not snd then return end
    pcall(function() SoundService:PlayLocalSound(snd) end)
end

local function tween(obj, props, duration)
    TweenService:Create(
        obj,
        TweenInfo.new(duration or 0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        props
    ):Play()
end

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
    return c
end

local function stroke(obj, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function GetParentGui()
    local ok = pcall(function()
        local test = Instance.new("Folder")
        test.Parent = CoreGui
        test:Destroy()
        return true
    end)
    if ok then return CoreGui end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function getViewport()
    local cam = Workspace.CurrentCamera
    if cam and cam.ViewportSize.X > 0 and cam.ViewportSize.Y > 0 then
        return cam.ViewportSize
    end
    return Vector2.new(1280, 720)
end

local function clampOffset(x, y, w, h)
    local vp = getViewport()
    local maxX = math.max(EDGE_MARGIN, vp.X - (w or 100) - EDGE_MARGIN)
    local maxY = math.max(EDGE_MARGIN, vp.Y - (h or 100) - EDGE_MARGIN)
    return math.clamp(x, EDGE_MARGIN, maxX),
           math.clamp(y, EDGE_MARGIN, maxY)
end

local function SavePixelPos(frame, pxKey, pyKey, sxKey, syKey)
    if not frame or not frame.Parent then return end
    local vp = getViewport()
    local abs = Vector2.new(frame.Position.X.Offset, frame.Position.Y.Offset)
    local sz  = frame.AbsoluteSize
    local px, py = clampOffset(abs.X, abs.Y, sz.X, sz.Y)

    save(pxKey, px)
    save(pyKey, py)

    if vp.X > 0 and vp.Y > 0 then
        local limX = LIMITS[sxKey] or {0.01, 0.96}
        local limY = LIMITS[syKey] or {0.10, 0.95}
        save(sxKey, math.clamp(px / vp.X, limX[1], limX[2]))
        save(syKey, math.clamp(py / vp.Y, limY[1], limY[2]))
    end
end

local function resolveDiscordImage()
    if HAS_CUSTOM_ASSET and HAS_FS then
        local ok, asset = pcall(function()
            if isfile(DISCORD_LOCAL_FILE) then
                return getcustomasset(DISCORD_LOCAL_FILE)
            end
            return nil
        end)
        if ok and asset and asset ~= "" then
            return asset
        end
    end
    return DISCORD_ASSET_FALLBACK
end

local function populateBallIcon(parent, zIndex)
    local imgAsset = resolveDiscordImage()
    create("ImageLabel", {
        Size = UDim2.new(0.86, 0, 0.86, 0),
        Position = UDim2.new(0.07, 0, 0.07, 0),
        BackgroundTransparency = 1,
        Image = imgAsset,
        ImageColor3 = Theme.White,
        ScaleType = Enum.ScaleType.Fit,
        Visible = (imgAsset ~= DISCORD_ASSET_FALLBACK),
        ZIndex = zIndex,
    }, parent)

    if imgAsset == DISCORD_ASSET_FALLBACK then
        local dcHolder = create("Frame", {
            Size = UDim2.fromOffset(38, 28),
            Position = UDim2.new(0.5, -19, 0.5, -14),
            BackgroundTransparency = 1,
            ZIndex = zIndex,
        }, parent)

        local shell = create("Frame", {
            Size = UDim2.fromOffset(36, 22),
            Position = UDim2.new(0.5, -18, 0.5, -11),
            BackgroundColor3 = Color3.fromRGB(185, 185, 185),
            BorderSizePixel = 0,
            ZIndex = zIndex,
        }, dcHolder)
        corner(shell, 10)

        for _, ox in ipairs({-7, 7}) do
            local eye = create("Frame", {
                Size = UDim2.fromOffset(8, 8),
                Position = UDim2.new(0.5, ox - 4, 0.5, -4),
                BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                BorderSizePixel = 0,
                ZIndex = zIndex + 1,
            }, shell)
            corner(eye, 999)
        end

        local notch = create("Frame", {
            Size = UDim2.fromOffset(14, 4),
            Position = UDim2.new(0.5, -7, 1, -2),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            BorderSizePixel = 0,
            ZIndex = zIndex + 1,
        }, shell)
        corner(notch, 2)
    end
end

local State = {
    CooldownEnd  = 0,
    GoldCooldown = 0,
    Busy         = false,
    GenerationID = 0,
    FakeGen      = 0,
    GoldGen      = 0,
    ScreenGui    = nil,
    Panel        = nil,
    MainBtn      = nil,
    GoldBtn      = nil,
    OpenBtn      = nil,
    Minimized    = cfg.panelMin,
    Open         = cfg.panelOpen,
    ActiveTab    = cfg.activeTab,
    PanelConns   = {},
    RespawnConns = {},
    MainBtnConns = {},
    GoldBtnConns = {},
    OpenBtnConns = {},
    UICallbacks  = {},
    TabButtons   = {},
    TabPages     = {},
    Toast        = nil,
    BtnGradients = {},
    BtnAnimConns = {},
    PosLockUntil = { Main = 0, Gold = 0 },
}

local function addList(list, conn)
    list[#list+1] = conn
    return conn
end

local function clearList(list)
    for _, c in ipairs(list) do
        pcall(function() c:Disconnect() end)
    end
    for i = #list, 1, -1 do list[i] = nil end
end

local function disconnectAll()
    clearList(State.PanelConns)
    clearList(State.RespawnConns)
    clearList(State.MainBtnConns)
    clearList(State.GoldBtnConns)
    clearList(State.OpenBtnConns)
end

local function stopBtnGradientAnim(btn)
    if not btn then return end
    local conn = State.BtnAnimConns[btn]
    if conn then pcall(function() conn:Disconnect() end) end
    State.BtnAnimConns[btn] = nil
    State.BtnGradients[btn] = nil
end

local function startBtnGradientAnim(btn, gradient)
    if not btn or not gradient then return end
    stopBtnGradientAnim(btn)
    State.BtnGradients[btn] = gradient
    State.BtnAnimConns[btn] = RunService.RenderStepped:Connect(function()
        if not btn or not btn.Parent then return end
        gradient.Rotation = (gradient.Rotation + 1) % 360
    end)
end

local function resetButtonVisual(btn, isGold)
    if not btn or not btn.Parent then return end
    btn.Text = isGold and "GJ" or "BJ"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
end

local function setBusy(v)
    State.Busy = v
    if v then
        local gen = State.GenerationID
        task.delay(0.8, function()
            if State.Busy and gen == State.GenerationID then
                State.Busy = false
            end
        end)
    end
end

local function showToast(msg, color)
    if not State.ScreenGui then return end
    if State.Toast then
        pcall(function() State.Toast:Destroy() end)
        State.Toast = nil
    end
    local t = create("TextLabel", {
        Name = "Toast",
        Size = UDim2.fromOffset(270, 34),
        Position = UDim2.new(0.5, -135, 0, 56),
        BackgroundColor3 = Theme.BgCard,
        BackgroundTransparency = 0.05,
        Text = msg,
        TextColor3 = color or Theme.White,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        ZIndex = 999,
        Parent = State.ScreenGui,
    })
    corner(t, 6)
    stroke(t, color or Theme.Accent, 1.2)
    State.Toast = t
    task.delay(2.2, function()
        if t and t.Parent then pcall(function() t:Destroy() end) end
        if State.Toast == t then State.Toast = nil end
    end)
end

local function clearCooldowns(showMsg)
    State.CooldownEnd  = 0
    State.GoldCooldown = 0
    State.Busy         = false
    State.GenerationID = State.GenerationID + 1
    State.FakeGen      = State.FakeGen + 1
    State.GoldGen      = State.GoldGen + 1

    resetButtonVisual(State.MainBtn, false)
    resetButtonVisual(State.GoldBtn, true)

    if showMsg then
        showToast("Respawn detectado: cooldowns zerados!", Theme.Green)
    end
end

local function applyVisibility()
    if State.MainBtn then State.MainBtn.Visible = not cfg.hideButtons end
    if State.GoldBtn then State.GoldBtn.Visible = not cfg.hideButtons end
    if State.OpenBtn then State.OpenBtn.Visible = not cfg.hideBall end
end

local function applySavedButtonPositions()
    applyVisibility()
    local vp = getViewport()
    if vp.X <= 0 or vp.Y <= 0 then return end

    if State.MainBtn and State.MainBtn.Parent then
        local sz = cfg.buttonSize
        local x, y
        if (cfg.btnPX or -1) >= 0 and (cfg.btnPY or -1) >= TOP_SAFE_MARGIN
           and cfg.btnPX <= (vp.X - EDGE_MARGIN) and cfg.btnPY <= (vp.Y - EDGE_MARGIN) then
            x, y = clampOffset(cfg.btnPX, cfg.btnPY, sz, sz)
        else
            local bx = clampVal("btnX", cfg.btnX)
            local by = math.max(0.18, clampVal("btnY", cfg.btnY))
            x, y = clampOffset(bx * vp.X, by * vp.Y, sz, sz)
        end
        State.MainBtn.Size = UDim2.fromOffset(sz, sz)
        State.MainBtn.Position = UDim2.fromOffset(x, y)
        State.PosLockUntil.Main = os.clock() + 1.5
    end

    if State.GoldBtn and State.GoldBtn.Parent then
        local sz = cfg.goldSize
        local x, y
        if (cfg.goldBtnPX or -1) >= 0 and (cfg.goldBtnPY or -1) >= TOP_SAFE_MARGIN
           and cfg.goldBtnPX <= (vp.X - EDGE_MARGIN) and cfg.goldBtnPY <= (vp.Y - EDGE_MARGIN) then
            x, y = clampOffset(cfg.goldBtnPX, cfg.goldBtnPY, sz, sz)
        else
            local gx = clampVal("goldBtnX", cfg.goldBtnX)
            local gy = math.max(0.18, clampVal("goldBtnY", cfg.goldBtnY))
            x, y = clampOffset(gx * vp.X, gy * vp.Y, sz, sz)
        end
        State.GoldBtn.Size = UDim2.fromOffset(sz, sz)
        State.GoldBtn.Position = UDim2.fromOffset(x, y)
        State.PosLockUntil.Gold = os.clock() + 1.5
    end

    if State.OpenBtn and State.OpenBtn.Parent then
        local osz = clampVal("openBtnSize", cfg.openBtnSize)
        local ox, oy
        if (cfg.openBtnPX or -1) >= 0 and (cfg.openBtnPY or -1) >= 0
           and cfg.openBtnPX <= (vp.X - EDGE_MARGIN) and cfg.openBtnPY <= (vp.Y - EDGE_MARGIN) then
            ox, oy = clampOffset(cfg.openBtnPX, cfg.openBtnPY, osz, osz)
        else
            ox, oy = clampOffset(cfg.openBtnX * vp.X, cfg.openBtnY * vp.Y, osz, osz)
        end
        State.OpenBtn.Size = UDim2.fromOffset(osz, osz)
        State.OpenBtn.Position = UDim2.fromOffset(ox, oy)
    end
end

local function ResetAll()
    clearCooldowns(false)
    local keptBtnX, keptBtnY = cfg.btnX, cfg.btnY
    local keptGoldX, keptGoldY = cfg.goldBtnX, cfg.goldBtnY
    local keptOpenX, keptOpenY = cfg.openBtnX, cfg.openBtnY
    local keptPanelX, keptPanelY = cfg.panelX, cfg.panelY
    local keptBtnPX, keptBtnPY = cfg.btnPX, cfg.btnPY
    local keptGoldPX, keptGoldPY = cfg.goldBtnPX, cfg.goldBtnPY
    local keptOpenPX, keptOpenPY = cfg.openBtnPX, cfg.openBtnPY
    local keptPanelPX, keptPanelPY = cfg.panelPX, cfg.panelPY

    for k, v in pairs(defaultCfg) do cfg[k] = v end
    cfg.btnX, cfg.btnY = keptBtnX, keptBtnY
    cfg.goldBtnX, cfg.goldBtnY = keptGoldX, keptGoldY
    cfg.openBtnX, cfg.openBtnY = keptOpenX, keptOpenY
    cfg.panelX, cfg.panelY = keptPanelX, keptPanelY
    cfg.btnPX, cfg.btnPY = keptBtnPX, keptBtnPY
    cfg.goldBtnPX, cfg.goldBtnPY = keptGoldPX, keptGoldPY
    cfg.openBtnPX, cfg.openBtnPY = keptOpenPX, keptOpenPY
    cfg.panelPX, cfg.panelPY = keptPanelPX, keptPanelPY
    saveCfg()

    applySavedButtonPositions()
    if State.Panel then
        local vp = getViewport()
        local x, y
        if (cfg.panelPX or -1) >= 0 and (cfg.panelPY or -1) >= 0 then
            x, y = clampOffset(cfg.panelPX, cfg.panelPY, State.Panel.AbsoluteSize.X, State.Panel.AbsoluteSize.Y)
        else
            x, y = clampOffset(cfg.panelX * vp.X, cfg.panelY * vp.Y, State.Panel.AbsoluteSize.X, State.Panel.AbsoluteSize.Y)
        end
        State.Panel.Position = UDim2.fromOffset(x, y)
    end
    for _, fn in pairs(State.UICallbacks) do pcall(fn) end
    showToast("Configurações resetadas (posições mantidas)!", Theme.Green)
end

local function isFakeBombTool(tool)
    if not tool or not tool:IsA("Tool") then return false end
    local n = tool.Name:lower()
    return tool.Name == "FakeBomb"
        or tool.Name == "Prank Bomb"
        or n:find("fake", 1, true) ~= nil
        or n:find("prank", 1, true) ~= nil
end

local function isGoldBombTool(tool)
    if not tool or not tool:IsA("Tool") then return false end
    local n = tool.Name:lower()
    return tool.Name == "GoldBomb"
        or tool.Name == "Gold Prank Bomb"
        or (n:find("gold", 1, true) ~= nil and n:find("bomb", 1, true) ~= nil)
end

local function isSpecificBomb(tool, isGold)
    if isGold then return isGoldBombTool(tool) end
    return isFakeBombTool(tool)
end

local function cancelPendingBombCycle(isGold)
    if isGold then
        State.GoldGen = State.GoldGen + 1
    else
        State.FakeGen = State.FakeGen + 1
    end
end

local function tryInvokeToy(name)
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local extras  = remotes and remotes:FindFirstChild("Extras")
    local repToy  = extras and extras:FindFirstChild("ReplicateToy")
    if not repToy then return false end
    task.spawn(function()
        pcall(function() repToy:InvokeServer(name) end)
    end)
    return true
end

local function FindBombFast(isGold)
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local exactName = isGold and "GoldBomb" or "FakeBomb"
    local altName   = isGold and "Gold Prank Bomb" or "Prank Bomb"
    local matcher   = isGold and isGoldBombTool or isFakeBombTool

    local function scanContainers()
        for _, container in ipairs({char, bp}) do
            if container then
                local exact = container:FindFirstChild(exactName)
                if exact and exact:IsA("Tool") then return exact end
                local alt = container:FindFirstChild(altName)
                if alt and alt:IsA("Tool") then return alt end
                for _, item in ipairs(container:GetChildren()) do
                    if matcher(item) then return item end
                end
            end
        end
        return nil
    end

    local found = scanContainers()
    if found then return found end

    tryInvokeToy(exactName)

    local t0 = os.clock()
    while os.clock() - t0 < 0.25 do
        found = scanContainers()
        if found then return found end
        task.wait(0.01)
    end

    return nil
end

local function FindGoldBomb()
    return FindBombFast(true)
end

local function FetchFakeBomb()
    return FindBombFast(false)
end

local function UnequipSpecificBomb(bomb, isGold)
    local char = LocalPlayer.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    local bp   = LocalPlayer:FindFirstChild("Backpack")
    if not hum or not char or not bp then return end

    local equipped = char:FindFirstChildOfClass("Tool")
    if not equipped or not isSpecificBomb(equipped, isGold) then
        return
    end
    if bomb and bomb ~= equipped then
        return
    end

    pcall(function() equipped.Parent = bp end)
end

local function EquipBombInstant(bomb, hum, char)
    if not bomb or bomb.Parent == char then return true end
    pcall(function() hum:EquipTool(bomb) end)
    if bomb.Parent ~= char then
        pcall(function() bomb.Parent = char end)
    end
    return bomb.Parent == char
end

local function FindRemoteFast(bomb)
    if not bomb then return nil end
    return bomb:FindFirstChild("Remote")
        or bomb:FindFirstChildWhichIsA("RemoteEvent", true)
end

local function waitJumpFrame(hum, timeoutSec)
    if not hum or not hum.Parent then return false end
    local triggered = false
    local conn = hum.StateChanged:Connect(function(_, newState)
        if newState == Enum.HumanoidStateType.Jumping
        or newState == Enum.HumanoidStateType.Freefall then
            triggered = true
        end
    end)

    local deadline = os.clock() + (timeoutSec or 0.08)
    while not triggered and os.clock() < deadline do
        task.wait()
        if not hum or not hum.Parent then break end
    end

    if conn then pcall(function() conn:Disconnect() end) end
    return triggered
end

local function applySoftImpulse(hum, root, power)
    if not hum or not hum.Parent then return end
    pcall(function()
        hum.Jump = true
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end)

    if root and root.Parent and power then
        local vel = root.AssemblyLinearVelocity
        local targetVy = math.clamp(power * 1.45, 25, 135)
        if vel.Y < targetVy then
            pcall(function()
                root.AssemblyLinearVelocity = Vector3.new(vel.X, targetVy, vel.Z)
            end)
        end
    end
end

local function fireBombAtFeet(bomb, root, power)
    if not bomb or not root or not root.Parent then return false end
    local footCF = CFrame.new(root.Position - Vector3.new(0, 2.2, 0))
    local remote = FindRemoteFast(bomb)
    local ok = false

    if remote then
        ok = pcall(function() remote:FireServer(footCF, power) end)
    end
    if not ok then
        pcall(function() bomb:Activate() end)
        local r2 = FindRemoteFast(bomb)
        if r2 then
            ok = pcall(function() r2:FireServer(footCF, power) end)
        end
    end
    return ok
end

local function ExecuteBombJump(button, fetcher, isGold)
    local now = os.clock()
    local cdEnd = isGold and State.GoldCooldown or State.CooldownEnd
    if now < cdEnd then
        PlaySound(Sounds.Cooldown)
        return
    end

    if State.Busy then return end

    local char = LocalPlayer.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not (hum and root and hum.Health > 0) then return end

    cancelPendingBombCycle(isGold)
    local myBombGen = isGold and State.GoldGen or State.FakeGen
    local genID = State.GenerationID

    local bomb = FindBombFast(isGold) or (fetcher and fetcher())
    if not bomb then
        showToast(isGold and "GoldBomb não encontrada!" or "FakeBomb não encontrada!", Theme.Red)
        return
    end

    if cfg.autoEquip then
        local equipOk = EquipBombInstant(bomb, hum, char)
        if not equipOk then
            pcall(function() bomb.Parent = char end)
        end
    end

    setBusy(true)
    PlaySound(Sounds.Click)

    local power = cfg.launchPower or 34
    applySoftImpulse(hum, root, power)

    task.spawn(function()
        waitJumpFrame(hum, 0.02)

        if genID ~= State.GenerationID then
            setBusy(false)
            return
        end

        local cChar = LocalPlayer.Character
        local cRoot = cChar and cChar:FindFirstChild("HumanoidRootPart")
        local cHum  = cChar and cChar:FindFirstChildOfClass("Humanoid")
        if not (cChar and cRoot and cHum and cHum.Health > 0) then
            setBusy(false)
            return
        end

        local firedAt = os.clock()
        if isGold then
            State.GoldCooldown = firedAt + cfg.goldCooldown
        else
            State.CooldownEnd = firedAt + cfg.cooldown
        end

        fireBombAtFeet(bomb, cRoot, power)

        task.spawn(function()
            while true do
                local c = isGold and State.GoldCooldown or State.CooldownEnd
                if os.clock() >= c or genID ~= State.GenerationID then break end
                if button and button.Parent then
                    local rem = math.max(0, c - os.clock())
                    button.Text = string.format("%.1fs", rem)
                    button.TextColor3 = Color3.fromRGB(255, 255, 255)
                else
                    break
                end
                task.wait(0.1)
            end
            if button and button.Parent and genID == State.GenerationID then
                resetButtonVisual(button, isGold)
            end
        end)

        local shouldUnequip
        if isGold then
            shouldUnequip = (cfg.autoUnequipGold == true)
        else
            shouldUnequip = (cfg.autoUnequip == true)
        end
        if shouldUnequip then
            local delaySec = math.clamp(tonumber(cfg.unequipDelay) or 0.1, 0.05, 0.5)
            task.delay(delaySec, function()
                local currentBombGen = isGold and State.GoldGen or State.FakeGen
                if genID ~= State.GenerationID or currentBombGen ~= myBombGen then return end

                local uChar = LocalPlayer.Character
                local uHum  = uChar and uChar:FindFirstChildOfClass("Humanoid")
                local bp    = LocalPlayer:FindFirstChild("Backpack")
                if not (uChar and uHum and uHum.Health > 0 and bp) then return end

                UnequipSpecificBomb(bomb, isGold)
            end)
        end

        setBusy(false)
    end)
end

local function bindJumpButton(btn, opts, connList, ripple, bombSound, scaleAnim)
    local onTap = opts.onTap
    local saveX = opts.saveX
    local saveY = opts.saveY
    local getSize = opts.getSize
    local threshold = opts.threshold or 14

    local activeInput = nil
    local startScreen = Vector2.zero
    local startFrame  = Vector2.zero
    local dragged = false

    local function playPressAnim()
        if not scaleAnim then return end
        local sz = getSize and getSize() or 78
        local big = sz * 1.10
        tween(btn, { Size = UDim2.fromOffset(big, big) }, 0.14)
    end
    local function playReleaseAnim()
        if not scaleAnim then return end
        local sz = getSize and getSize() or 78
        tween(btn, { Size = UDim2.fromOffset(sz, sz) }, 0.14)
    end

    addList(connList, btn.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
        if activeInput or State.Busy then return end

        activeInput = input
        startScreen = Vector2.new(input.Position.X, input.Position.Y)
        startFrame  = Vector2.new(btn.Position.X.Offset, btn.Position.Y.Offset)
        dragged = false

        if ripple then
            local absPos = btn.AbsolutePosition
            ripple.Position = UDim2.fromOffset(input.Position.X - absPos.X, input.Position.Y - absPos.Y)
            ripple.Size = UDim2.fromOffset(0, 0)
            ripple.BackgroundTransparency = 0.5
            ripple.Visible = true
            TweenService:Create(ripple, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(btn.AbsoluteSize.X * 1.8, btn.AbsoluteSize.X * 1.8),
                BackgroundTransparency = 1,
            }):Play()
        end

        if bombSound and cfg.soundOn then
            pcall(function() bombSound:Play() end)
        end

        playPressAnim()

        if cfg.locked and onTap then
            onTap(btn)
        end
    end))

    addList(connList, UIS.InputChanged:Connect(function(input)
        if input ~= activeInput or cfg.locked or not btn or not btn.Parent then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end

        local cur = Vector2.new(input.Position.X, input.Position.Y)
        local delta = cur - startScreen
        if not dragged and delta.Magnitude >= threshold then
            dragged = true
        end
        if dragged then
            local sz = getSize and getSize() or btn.AbsoluteSize.X
            local nx, ny = clampOffset(startFrame.X + delta.X, startFrame.Y + delta.Y, sz, sz)
            btn.Position = UDim2.fromOffset(nx, ny)
        end
    end))

    addList(connList, UIS.InputEnded:Connect(function(input)
        if input ~= activeInput then return end
        local wasDragged = dragged
        local wasCancelled = (input.UserInputState == Enum.UserInputState.Cancel)
        activeInput = nil
        dragged = false

        playReleaseAnim()

        if wasCancelled then
            return
        end

        if wasDragged then
            if saveX and btn and btn.Parent then
                local pxKey = saveX == "goldBtnX" and "goldBtnPX" or "btnPX"
                local pyKey = saveY == "goldBtnY" and "goldBtnPY" or "btnPY"
                SavePixelPos(btn, pxKey, pyKey, saveX, saveY)
            end
        elseif not cfg.locked and onTap and not State.Busy then
            onTap(btn)
        end
    end))
end

local function CreateNeonJumpButton(name, text, glowColor, posX, posY, fetcher, isGold, saveX, saveY, assign, connList)
    clearList(connList)
    local old
    if isGold then old = State.GoldBtn else old = State.MainBtn end
    if old then
        stopBtnGradientAnim(old)
        pcall(function() old:Destroy() end)
    end
    if isGold then State.GoldBtn = nil else State.MainBtn = nil end

    local size = isGold and cfg.goldSize or cfg.buttonSize
    local vp = getViewport()
    local startX, startY

    local pxKey = isGold and "goldBtnPX" or "btnPX"
    local pyKey = isGold and "goldBtnPY" or "btnPY"
    if (cfg[pxKey] or -1) >= 0 and (cfg[pyKey] or -1) >= TOP_SAFE_MARGIN
       and cfg[pxKey] <= (vp.X - EDGE_MARGIN) and cfg[pyKey] <= (vp.Y - EDGE_MARGIN) then
        startX, startY = clampOffset(cfg[pxKey], cfg[pyKey], size, size)
    else
        startX, startY = clampOffset(posX * vp.X, posY * vp.Y, size, size)
    end

    local btn = create("TextButton", {
        Name = name,
        Size = UDim2.fromOffset(size, size),
        Position = UDim2.fromOffset(startX, startY),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.9,
        Text = text,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextStrokeTransparency = 0.5,
        TextSize = 11,
        Font = Enum.Font.Jura,
        AutoButtonColor = false,
        Active = true,
        ClipsDescendants = true,
        Visible = not cfg.hideButtons,
        ZIndex = 20,
    }, State.ScreenGui)

    corner(btn, 999)

    local strokeObj = stroke(btn, Color3.fromRGB(255, 255, 255), 1.5)
    local grad = Instance.new("UIGradient")
    grad.Color = isGold and GRAD_GOLD or GRAD_NORMAL
    grad.Parent = strokeObj

    local aspect = Instance.new("UIAspectRatioConstraint")
    aspect.AspectRatio = 1
    aspect.Parent = btn

    local ripple = Instance.new("Frame")
    ripple.Name = "@ripple"
    ripple.BackgroundColor3 = isGold and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(0, 155, 255)
    ripple.BackgroundTransparency = 0.5
    ripple.Size = UDim2.fromOffset(0, 0)
    ripple.AnchorPoint = Vector2.new(0.5, 0.5)
    ripple.Visible = false
    ripple.ZIndex = 4
    ripple.Parent = btn
    corner(ripple, 999)

    local bombSound = Instance.new("Sound")
    bombSound.SoundId = BOMB_SOUND_ID
    bombSound.Volume = 0.5
    bombSound.Parent = btn

    if assign then assign(btn) end

    bindJumpButton(btn, {
        onTap = function() ExecuteBombJump(btn, fetcher, isGold) end,
        saveX = saveX,
        saveY = saveY,
        getSize = function() return isGold and cfg.goldSize or cfg.buttonSize end,
        threshold = 14,
    }, connList, ripple, bombSound, true)

    startBtnGradientAnim(btn, grad)

    return btn
end

local function DestroyMainButton()
    clearList(State.MainBtnConns)
    if State.MainBtn then
        stopBtnGradientAnim(State.MainBtn)
        pcall(function() State.MainBtn:Destroy() end)
        State.MainBtn = nil
    end
end

local function DestroyGoldButton()
    clearList(State.GoldBtnConns)
    if State.GoldBtn then
        stopBtnGradientAnim(State.GoldBtn)
        pcall(function() State.GoldBtn:Destroy() end)
        State.GoldBtn = nil
    end
end

local function CreateMainButton()
    if not cfg.enabled or not State.ScreenGui or not State.ScreenGui.Parent then return end
    CreateNeonJumpButton("FakeButton", "BJ", Theme.Accent,
        cfg.btnX, cfg.btnY, FetchFakeBomb, false,
        "btnX", "btnY", function(b) State.MainBtn = b end, State.MainBtnConns)
end

local function CreateGoldButton()
    if not cfg.goldEnabled or not State.ScreenGui or not State.ScreenGui.Parent then return end
    CreateNeonJumpButton("GoldButton", "GJ", Theme.Gold,
        cfg.goldBtnX, cfg.goldBtnY, FindGoldBomb, true,
        "goldBtnX", "goldBtnY", function(b) State.GoldBtn = b end, State.GoldBtnConns)
end

local function syncAllToggleVisuals()
    if State.UICallbacks.enabled then pcall(State.UICallbacks.enabled) end
    if State.UICallbacks.goldEnabled then pcall(State.UICallbacks.goldEnabled) end
end

local function setFakeEnabled(v)
    local nextVal = (v == true)
    save("enabled", nextVal)
    if nextVal then CreateMainButton() else DestroyMainButton() end
    syncAllToggleVisuals()
end

local function setGoldEnabled(v)
    local nextVal = (v == true)
    save("goldEnabled", nextVal)
    if nextVal then CreateGoldButton() else DestroyGoldButton() end
    syncAllToggleVisuals()
end

local function createCollapsibleCard(parent, title, order)
    local card = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.BgCard,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        LayoutOrder = order or 1,
        ClipsDescendants = true,
    }, parent)
    corner(card, 10)
    stroke(card, Theme.BorderSoft, 1)

    local head = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        Position = UDim2.fromOffset(0, 0),
        BackgroundColor3 = Theme.BgCardHead,
        BackgroundTransparency = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 5,
    }, card)
    corner(head, 10)

    local dot = create("Frame", {
        Size = UDim2.fromOffset(8, 8),
        Position = UDim2.new(0, 14, 0.5, -4),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, head)
    corner(dot, 999)

    create("TextLabel", {
        Size = UDim2.new(1, -64, 1, 0),
        Position = UDim2.fromOffset(30, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    }, head)

    local arrow = create("TextLabel", {
        Size = UDim2.fromOffset(24, 24),
        Position = UDim2.new(1, -32, 0.5, -12),
        BackgroundTransparency = 1,
        Text = "^",
        TextColor3 = Theme.Dim,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        ZIndex = 6,
    }, head)

    local body = create("Frame", {
        Size = UDim2.new(1, -16, 0, 0),
        Position = UDim2.fromOffset(8, 44),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 4,
    }, card)

    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 6)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = body

    create("Frame", {
        Size = UDim2.new(1, 0, 0, 8),
        BackgroundTransparency = 1,
        LayoutOrder = 999,
    }, body)

    local collapsed = false
    head.MouseButton1Click:Connect(function()
        collapsed = not collapsed
        body.Visible = not collapsed
        card.AutomaticSize = collapsed and Enum.AutomaticSize.None or Enum.AutomaticSize.Y
        card.Size = collapsed and UDim2.new(1, 0, 0, 38) or UDim2.new(1, 0, 0, 0)
        arrow.Text = collapsed and "v" or "^"
    end)

    return body
end

local function createSwitchRow(parent, label, key, callback, order)
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Theme.BgRow,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        LayoutOrder = order or 1,
    }, parent)
    corner(row, 8)

    create("TextLabel", {
        Size = UDim2.new(1, -78, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local pill = create("TextButton", {
        Size = UDim2.fromOffset(48, 24),
        Position = UDim2.new(1, -60, 0.5, -12),
        BackgroundColor3 = Theme.SwitchOff,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 6,
    }, row)
    corner(pill, 999)

    local knob = create("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Theme.SwitchOn,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, pill)
    corner(knob, 999)

    local function apply(active)
        pill.BackgroundColor3 = active and Theme.Accent or Theme.SwitchOff
        knob.Position = active and UDim2.fromOffset(27, 3) or UDim2.fromOffset(3, 3)
    end
    apply(cfg[key] == true)

    pill.MouseButton1Click:Connect(function()
        local nextVal = not (cfg[key] == true)
        apply(nextVal)
        PlaySound(Sounds.Toggle)
        if callback then callback(nextVal) end
    end)

    State.UICallbacks[key] = function() apply(cfg[key] == true) end
    return row
end

local function createEditableSliderRow(parent, label, min, max, initial, key, suffix, callback, order)
    local value = initial
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Theme.BgRow,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        LayoutOrder = order or 1,
    }, parent)
    corner(row, 8)

    create("TextLabel", {
        Size = UDim2.new(0.30, 0, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local bar = create("Frame", {
        Size = UDim2.new(0.41, 0, 0, 5),
        Position = UDim2.new(0.33, 0, 0.5, -2),
        BackgroundColor3 = Theme.BorderSoft,
        BorderSizePixel = 0,
        Active = true,
        ZIndex = 5,
    }, row)
    corner(bar, 999)

    local initT = math.clamp((value - min) / math.max(1, max - min), 0, 1)
    local fill = create("Frame", {
        Size = UDim2.new(initT, 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, bar)
    corner(fill, 999)

    local function fmt(v)
        return suffix and (tostring(v) .. suffix) or tostring(v)
    end

    local valBox = create("TextBox", {
        Size = UDim2.fromOffset(66, 26),
        Position = UDim2.new(1, -76, 0.5, -13),
        BackgroundColor3 = Theme.BgInput,
        Text = fmt(value),
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        ClearTextOnFocus = false,
        MultiLine = false,
        ZIndex = 12,
    }, row)
    corner(valBox, 6)
    stroke(valBox, Theme.BorderSoft, 1)

    local function applyValue(newVal, fireCb)
        value = math.clamp(math.floor(newVal + 0.5), min, max)
        local t = (value - min) / math.max(1, max - min)
        fill.Size = UDim2.new(t, 0, 1, 0)
        valBox.Text = fmt(value)
        if fireCb and callback then callback(value) end
    end

    local function commitBox()
        local num = tonumber(valBox.Text:match("%-?%d+"))
        if num then
            applyValue(num, true)
        else
            valBox.Text = fmt(value)
        end
    end

    addList(State.PanelConns, valBox.FocusLost:Connect(commitBox))

    local dragInput = nil
    local function updateFromInput(inp)
        local abs, sz = bar.AbsolutePosition.X, bar.AbsoluteSize.X
        if sz <= 0 then return end
        local t = math.clamp((inp.Position.X - abs) / sz, 0, 1)
        applyValue(min + (max - min) * t, true)
    end

    addList(State.PanelConns, bar.InputBegan:Connect(function(inp)
        if dragInput then return end
        if inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch then
            dragInput = inp
            updateFromInput(inp)
        end
    end))
    addList(State.PanelConns, UIS.InputChanged:Connect(function(inp)
        if inp ~= dragInput then return end
        updateFromInput(inp)
    end))
    addList(State.PanelConns, UIS.InputEnded:Connect(function(inp)
        if inp == dragInput then dragInput = nil end
    end))

    if key then
        State.UICallbacks[key] = function()
            local v = cfg[key]
            if key == "unequipDelay" then
                v = math.floor((v or 0.1) * 10 + 0.5)
            end
            applyValue(v, false)
        end
    end
end

local function DestroyPanel()
    clearList(State.PanelConns)
    if State.Panel then State.Panel:Destroy(); State.Panel = nil end
    State.UICallbacks = {}
    State.TabButtons = {}
    State.TabPages = {}
end

local function selectTab(tabName)
    State.ActiveTab = tabName
    save("activeTab", tabName)
    for name, page in pairs(State.TabPages) do
        page.Visible = (name == tabName)
    end
    for name, btn in pairs(State.TabButtons) do
        local active = (name == tabName)
        btn.BackgroundColor3 = active and Theme.BgCardHead or Theme.BgSidebar
        btn.BackgroundTransparency = 0
        btn.TextColor3 = active and Theme.White or Theme.Dim
    end
end

-- ===== ABAS: SUPPORTED GAMES + CONFIG =====
local Profiles = { file = "bombjump_v10_profiles.json", open = false, selected = nil }
local Http = game:GetService("HttpService")
local SKIP = { activeTab = true, panelOpen = true, panelMin = true }

function Profiles.read()
    local raw = rawget(_G, "__BOMBJUMP_PROFILES")
    if HAS_FS then
        pcall(function()
            if isfile(Profiles.file) then raw = readfile(Profiles.file) end
        end)
    end
    local ok, db = pcall(function() return Http:JSONDecode(raw) end)
    if not ok or type(db) ~= "table" then db = {} end
    if type(db.list) ~= "table" then db.list = {} end
    return db
end

function Profiles.write(db)
    local ok, raw = pcall(function() return Http:JSONEncode(db) end)
    if not ok then return false end
    rawset(_G, "__BOMBJUMP_PROFILES", raw)
    return HAS_FS and (pcall(writefile, Profiles.file, raw))
end

function Profiles.apply(data)
    for k, v in pairs(data) do
        if not SKIP[k] and defaultCfg[k] ~= nil and type(v) == type(defaultCfg[k]) then
            cfg[k] = LIMITS[k] and clampVal(k, v) or v
        end
    end
    saveCfg()
end

local function buildSupportedPage(page)
    local card = createCollapsibleCard(page, "Supported Games", 1)
    for i, name in ipairs({ "MM2", "MMV", "MMS" }) do
        local row = create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.BgRow,
            Text = "   " .. name, TextColor3 = Theme.White, Font = Enum.Font.GothamBold,
            TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i,
        }, card)
        corner(row, 8)
    end
    create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, TextWrapped = true, LayoutOrder = 10,
        Text = "Nota: se você executar fora desses jogos, o script não vai funcionar corretamente.",
        TextColor3 = Theme.Gold, Font = Enum.Font.Gotham, TextSize = 11,
    }, card)
end

local function buildConfigPage(page, reload)
    local card = createCollapsibleCard(page, "Config", 1)

    local function button(text, order, onClick, color)
        local b = create("TextButton", {
            Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.BgCardHead,
            Text = text, TextColor3 = color or Theme.White, Font = Enum.Font.GothamBold,
            TextSize = 12, AutoButtonColor = false, LayoutOrder = order, ZIndex = 13,
        }, card)
        corner(b, 8)
        stroke(b, Theme.BorderSoft, 1)
        b.Activated:Connect(function()
            PlaySound(Sounds.Click)
            onClick()
        end)
        return b
    end

    local nameBox = create("TextBox", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.BgRow,
        Text = "", PlaceholderText = "Create Name", ClearTextOnFocus = false,
        TextColor3 = Theme.White, Font = Enum.Font.GothamBold, TextSize = 12,
        LayoutOrder = 1, ZIndex = 13,
    }, card)
    corner(nameBox, 8)
    stroke(nameBox, Theme.BorderSoft, 1)

    local items = {}
    local listBtn

    local function refresh()
        for _, item in ipairs(items) do item:Destroy() end
        items = {}
        listBtn.Text = Profiles.open and "Configs salvas  v" or "Configs salvas  >"
        if not Profiles.open then return end

        local db = Profiles.read()
        local names = {}
        for name in pairs(db.list) do names[#names + 1] = name end
        table.sort(names)

        local order = 10
        local function add(text, onClick, color)
            order = order + 1
            items[#items + 1] = button(text, order, onClick, color)
        end

        if #names == 0 then add("Nenhuma config salva", function() end, Theme.Dim) end

        for _, name in ipairs(names) do
            local auto = (db.autoLoad == name)
            add(name .. (auto and "  (auto)" or ""), function()
                Profiles.selected = (Profiles.selected ~= name) and name or nil
                refresh()
            end)
            if Profiles.selected == name then
                add("Load", function()
                    local data = Profiles.read().list[name]
                    if not data then return end
                    Profiles.apply(data)
                    DestroyMainButton()
                    DestroyGoldButton()
                    CreateMainButton()
                    CreateGoldButton()
                    applySavedButtonPositions()
                    showToast("Config carregada: " .. name, Theme.Green)
                    reload()
                end, Theme.Green)
                add("Delete Config", function()
                    local d = Profiles.read()
                    d.list[name] = nil
                    if d.autoLoad == name then d.autoLoad = nil end
                    Profiles.write(d)
                    Profiles.selected = nil
                    refresh()
                end, Theme.Red)
                add("Auto Load: " .. (auto and "LIGADO" or "DESLIGADO"), function()
                    local d = Profiles.read()
                    d.autoLoad = (d.autoLoad ~= name) and name or nil
                    Profiles.write(d)
                    refresh()
                end, auto and Theme.Green or Theme.Dim)
            end
        end
    end

    button("Save", 2, function()
        local name = nameBox.Text:match("^%s*(.-)%s*$"):sub(1, 24)
        if name == "" then
            showToast("Escreva um nome em Create Name!", Theme.Red)
            return
        end
        local data = {}
        for k, v in pairs(cfg) do
            if not SKIP[k] then data[k] = v end
        end
        local db = Profiles.read()
        db.list[name] = data
        if Profiles.write(db) then
            showToast("Config salva: " .. name, Theme.Green)
        else
            showToast("Salva só nesta sessão (sem writefile)", Theme.Gold)
        end
        Profiles.open = true
        refresh()
    end)

    listBtn = button("", 3, function()
        Profiles.open = not Profiles.open
        refresh()
    end)
    refresh()
end

-- Auto Load: aplica a config marcada antes de criar a interface
do
    local db = Profiles.read()
    local data = db.autoLoad and db.list[db.autoLoad]
    if data then Profiles.apply(data) end
end
-- ===== FIM DAS ABAS NOVAS =====

local function CreatePanel()
    DestroyPanel()
    if not State.ScreenGui then return end

    local vp = getViewport()
    local panelWidth  = math.min(620, vp.X - 24)
    local panelHeight = math.min(365, vp.Y - 28)
    local px, py
    if (cfg.panelPX or -1) >= 0 and (cfg.panelPY or -1) >= 0 then
        px, py = clampOffset(cfg.panelPX, cfg.panelPY, panelWidth, panelHeight)
    else
        px, py = clampOffset(cfg.panelX * vp.X, cfg.panelY * vp.Y, panelWidth, panelHeight)
    end

    local panel = create("Frame", {
        Name = "MystrixPanel",
        Size = UDim2.fromOffset(panelWidth, panelHeight),
        Position = UDim2.fromOffset(px, py),
        BackgroundColor3 = Theme.BgMain,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Active = true,
        Visible = State.Open,
        ClipsDescendants = true,
        ZIndex = 10,
    }, State.ScreenGui)
    corner(panel, 12)
    stroke(panel, Theme.BorderSoft, 1.4)
    State.Panel = panel
    if State.Minimized then panel.Size = UDim2.fromOffset(panelWidth, 44) end

    local topbar = create("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = Theme.BgSidebar,
        BorderSizePixel = 0,
        Active = true,
        ZIndex = 12,
    }, panel)
    stroke(topbar, Theme.BorderSoft, 1)

    local crown = create("Frame", {
        Size = UDim2.fromOffset(26, 26),
        Position = UDim2.fromOffset(10, 9),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 13,
    }, topbar)
    populateBallIcon(crown, 14)

    create("TextLabel", {
        Size = UDim2.new(0, 175, 1, 0),
        Position = UDim2.fromOffset(42, 0),
        BackgroundTransparency = 1,
        Text = "Bomb Jump Hub",
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 13,
    }, topbar)

    local badge = create("TextLabel", {
        Size = UDim2.fromOffset(42, 20),
        Position = UDim2.fromOffset(162, 12),
        BackgroundColor3 = Theme.BadgeBg,
        Text = "v1.3",
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        ZIndex = 13,
    }, topbar)
    corner(badge, 999)

    local minBtn = create("TextButton", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(1, -100, 0.5, -14),
        BackgroundColor3 = Theme.BgCardHead,
        Text = State.Minimized and "+" or "−",
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        AutoButtonColor = false,
        ZIndex = 15,
    }, topbar)
    corner(minBtn, 6)

    local closeBtn = create("TextButton", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(1, -36, 0.5, -14),
        BackgroundColor3 = Theme.BgCardHead,
        Text = "×",
        TextColor3 = Theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        AutoButtonColor = false,
        ZIndex = 15,
    }, topbar)
    corner(closeBtn, 6)

    local sizeBtn = create("TextButton", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(1, -68, 0.5, -14),
        BackgroundColor3 = Theme.BgCardHead,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 15,
    }, topbar)
    corner(sizeBtn, 6)
    local icon = create("Frame", {
        Size = UDim2.fromOffset(12, 12),
        Position = UDim2.new(0.5, -6, 0.5, -6),
        BackgroundTransparency = 1,
        ZIndex = 16,
    }, sizeBtn)
    stroke(icon, Theme.White, 1.5)

    local scaler = create("UIScale", { Scale = cfg.panelScale }, panel)
    if cfg.panelPX >= 0 and cfg.panelPY >= 0 then
        local x, y = clampOffset(cfg.panelPX, cfg.panelPY,
            panelWidth * scaler.Scale, panelHeight * scaler.Scale)
        panel.Position = UDim2.fromOffset(x, y)
    end
    State.UICallbacks.panelScale = function()
        scaler.Scale = cfg.panelScale
    end

    local lastTap = 0
    sizeBtn.Activated:Connect(function()
        local now = os.clock()
        if now - lastTap > 0.4 then lastTap = now return end
        lastTap = 0
        local nextScale = 1
        if cfg.panelScale > 0.85 then nextScale = 0.7
        elseif cfg.panelScale > 0.6 then nextScale = 0.5 end
        save("panelScale", nextScale)
        PlaySound(Sounds.Click)
        tween(scaler, { Scale = nextScale })
    end)

    local dragInput = nil
    local dragOffset = Vector2.zero
    addList(State.PanelConns, topbar.InputBegan:Connect(function(inp)
        if dragInput then return end
        if inp.UserInputType == Enum.UserInputType.MouseButton1
        or inp.UserInputType == Enum.UserInputType.Touch then
            dragInput = inp
            dragOffset = Vector2.new(inp.Position.X, inp.Position.Y) - panel.AbsolutePosition
        end
    end))
    addList(State.PanelConns, UIS.InputChanged:Connect(function(inp)
        if inp ~= dragInput then return end
        local curH = State.Minimized and 44 or panelHeight
        local s = scaler.Scale
        local nx, ny = clampOffset(inp.Position.X - dragOffset.X, inp.Position.Y - dragOffset.Y, panelWidth * s, curH * s)
        panel.Position = UDim2.fromOffset(nx, ny)
    end))
    addList(State.PanelConns, UIS.InputEnded:Connect(function(inp)
        if inp == dragInput then
            dragInput = nil
            SavePixelPos(panel, "panelPX", "panelPY", "panelX", "panelY")
        end
    end))

    local sidebar = create("Frame", {
        Size = UDim2.new(0, 162, 1, -44),
        Position = UDim2.fromOffset(0, 44),
        BackgroundColor3 = Theme.BgSidebar,
        BorderSizePixel = 0,
        Visible = not State.Minimized,
        ZIndex = 11,
    }, panel)
    stroke(sidebar, Theme.BorderSoft, 1)

    local tabNames = { "Bomb Jump", "Extras", "Supported Games", "Config" }
    for idx, tabName in ipairs(tabNames) do
        local tb = create("TextButton", {
            Size = UDim2.new(1, -16, 0, 36),
            Position = UDim2.fromOffset(8, 12 + (idx - 1) * 44),
            BackgroundColor3 = Theme.BgCardHead,
            BackgroundTransparency = 0,
            Text = tabName,
            TextColor3 = Theme.Dim,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
            ZIndex = 12,
        }, sidebar)
        corner(tb, 8)
        create("UIPadding", { PaddingLeft = UDim.new(0, 12) }, tb)
        State.TabButtons[tabName] = tb
        tb.MouseButton1Click:Connect(function()
            PlaySound(Sounds.Click)
            selectTab(tabName)
        end)
    end

    local prof = create("Frame", {
        Size = UDim2.new(1, -16, 0, 50),
        Position = UDim2.new(0, 8, 1, -58),
        BackgroundColor3 = Theme.BgCardHead,
        BackgroundTransparency = 0,
        ZIndex = 12,
    }, sidebar)
    corner(prof, 8)

    local avatar = create("ImageLabel", {
        Size = UDim2.fromOffset(32, 32),
        Position = UDim2.fromOffset(8, 9),
        BackgroundColor3 = Theme.BgInput,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150",
        ZIndex = 13,
    }, prof)
    corner(avatar, 999)

    create("TextLabel", {
        Size = UDim2.new(1, -48, 0, 18),
        Position = UDim2.fromOffset(46, 7),
        BackgroundTransparency = 1,
        Text = LocalPlayer.Name,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 13,
    }, prof)
    create("TextLabel", {
        Size = UDim2.new(1, -48, 0, 14),
        Position = UDim2.fromOffset(46, 25),
        BackgroundTransparency = 1,
        Text = "Bomb Jump Hub",
        TextColor3 = Theme.Dim,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 13,
    }, prof)

    local body = create("Frame", {
        Size = UDim2.new(1, -162, 1, -44),
        Position = UDim2.fromOffset(162, 44),
        BackgroundTransparency = 1,
        Visible = not State.Minimized,
        ZIndex = 11,
    }, panel)

    local function makePage(name)
        local sf = create("ScrollingFrame", {
            Name = name .. "Page",
            Size = UDim2.new(1, -18, 1, -16),
            Position = UDim2.fromOffset(9, 8),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            ZIndex = 12,
        }, body)
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 10)
        lay.SortOrder = Enum.SortOrder.LayoutOrder
        lay.Parent = sf
        State.TabPages[name] = sf
        return sf
    end

    local bombPage = makePage("Bomb Jump")
    local bombCard = createCollapsibleCard(bombPage, "Bomb Jump", 1)
    createSwitchRow(bombCard, "Botão BJ", "enabled", setFakeEnabled, 1)
    createSwitchRow(bombCard, "Botão GJ", "goldEnabled", setGoldEnabled, 3)
    createSwitchRow(bombCard, "Desequipar FakeBomb", "autoUnequip", function(v) save("autoUnequip", v) end, 5)
    createSwitchRow(bombCard, "Desequipar GoldBomb", "autoUnequipGold", function(v) save("autoUnequipGold", v) end, 6)

    local function keyName(value)
        for _, k in ipairs(Enum.KeyCode:GetEnumItems()) do
            if k.Value == value then return k.Name end
        end
        return "?"
    end
    local function keyRow(label, key, onKey, order)
        local row = createSwitchRow(bombCard, label, onKey, function(v) save(onKey, v) end, order)
        local b = create("TextButton", {
            Size = UDim2.fromOffset(62, 24),
            Position = UDim2.new(1, -130, 0.5, -12),
            BackgroundColor3 = Theme.BadgeBg,
            Text = keyName(cfg[key]),
            TextColor3 = Theme.White,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 8,
        }, row)
        corner(b, 6)
        State.UICallbacks[key] = function() b.Text = keyName(cfg[key]) end
        b.Activated:Connect(function()
            if State.Listening == key then
                State.Listening = nil
                b.Text = keyName(cfg[key])
                return
            end
            local old = State.Listening
            State.Listening = key
            if old and State.UICallbacks[old] then State.UICallbacks[old]() end
            b.Text = "..."
        end)
    end
    keyRow("Keybind BJ", "keyBJ", "keyBJOn", 2)
    keyRow("Keybind GJ", "keyGJ", "keyGJOn", 4)
    createSwitchRow(bombCard, "Esconder BJ e GJ", "hideButtons", function(v)
        save("hideButtons", v)
        applyVisibility()
    end, 7)

    local sizeCard = createCollapsibleCard(bombPage, "Tamanhos & Força", 2)
    createEditableSliderRow(sizeCard, "Tam. BJ", CONFIG.MinSize, CONFIG.MaxSize, cfg.buttonSize, "buttonSize", "px", function(v)
        save("buttonSize", v)
        applySavedButtonPositions()
    end, 1)
    createEditableSliderRow(sizeCard, "Tam. GJ", CONFIG.MinSize, CONFIG.MaxSize, cfg.goldSize, "goldSize", "px", function(v)
        save("goldSize", v)
        applySavedButtonPositions()
    end, 2)
    createEditableSliderRow(sizeCard, "Tam. Bolinha", CONFIG.MinOpenBtnSize, CONFIG.MaxOpenBtnSize, cfg.openBtnSize, "openBtnSize", "px", function(v)
        save("openBtnSize", v)
        applySavedButtonPositions()
    end, 3)
    createEditableSliderRow(sizeCard, "Força", CONFIG.MinPower, CONFIG.MaxPower, cfg.launchPower, "launchPower", nil, function(v)
        save("launchPower", v)
    end, 4)

    local extrasPage = makePage("Extras")
    local extrasCard = createCollapsibleCard(extrasPage, "Extras", 1)
    createSwitchRow(extrasCard, "Travar Posição", "locked", function(v) save("locked", v) end, 1)
    createSwitchRow(extrasCard, "Travar Bolinha", "openBtnLocked", function(v) save("openBtnLocked", v) end, 2)
    createSwitchRow(extrasCard, "Auto-Equipar", "autoEquip", function(v) save("autoEquip", v) end, 3)
    createSwitchRow(extrasCard, "Sons", "soundOn", function(v) save("soundOn", v) end, 4)
    createSwitchRow(extrasCard, "Esconder Bolinha", "hideBall", function(v)
        save("hideBall", v)
        applyVisibility()
    end, 5)

    local delayCard = createCollapsibleCard(extrasPage, "Cooldowns & Delay", 2)
    createEditableSliderRow(delayCard, "Cd Fake", CONFIG.MinCooldown, CONFIG.MaxCooldown, cfg.cooldown, "cooldown", "s", function(v)
        save("cooldown", v)
    end, 1)
    createEditableSliderRow(delayCard, "Cd Gold", CONFIG.MinCooldown, CONFIG.MaxCooldown, cfg.goldCooldown, "goldCooldown", "s", function(v)
        save("goldCooldown", v)
    end, 2)
    local delayInit = math.clamp(math.floor((cfg.unequipDelay or 0.1) * 10 + 0.5), 1, 5)
    createEditableSliderRow(delayCard, "Delay x10", 1, 5, delayInit, "unequipDelay", nil, function(v)
        save("unequipDelay", v / 10)
    end, 3)

    local actionsRow = create("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundTransparency = 1,
        LayoutOrder = 3,
    }, extrasPage)

    local autoBtn = create("TextButton", {
        Size = UDim2.new(0.48, 0, 1, 0),
        BackgroundColor3 = Theme.BgCardHead,
        Text = "Auto Equip/Unequip",
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        ZIndex = 13,
    }, actionsRow)
    corner(autoBtn, 8)
    stroke(autoBtn, Theme.BorderSoft, 1)
    autoBtn.MouseButton1Click:Connect(function()
        PlaySound(Sounds.Click)
        local n = not cfg.autoEquip
        cfg.autoEquip = n
        saveCfg()
        for k, fn in pairs(State.UICallbacks) do
            if k == "autoEquip" then pcall(fn) end
        end
    end)

    local resetBtn = create("TextButton", {
        Size = UDim2.new(0.48, 0, 1, 0),
        Position = UDim2.new(0.52, 0, 0, 0),
        BackgroundColor3 = Theme.BadgeBg,
        Text = "Reset Tudo",
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        ZIndex = 13,
    }, actionsRow)
    corner(resetBtn, 8)
    resetBtn.MouseButton1Click:Connect(function()
        PlaySound(Sounds.Click)
        ResetAll()
    end)

    buildSupportedPage(makePage("Supported Games"))
    buildConfigPage(makePage("Config"), function()
        task.defer(CreatePanel)
    end)

    selectTab(State.ActiveTab or "Bomb Jump")

    minBtn.MouseButton1Click:Connect(function()
        State.Minimized = not State.Minimized
        sidebar.Visible = not State.Minimized
        body.Visible = not State.Minimized
        tween(panel, {
            Size = State.Minimized and UDim2.fromOffset(panelWidth, 44)
                                  or UDim2.fromOffset(panelWidth, panelHeight)
        })
        minBtn.Text = State.Minimized and "+" or "−"
        save("panelMin", State.Minimized)
    end)

    closeBtn.MouseButton1Click:Connect(function()
        State.Open = false
        panel.Visible = false
        save("panelOpen", false)
        EnsureOpenButton()
    end)
end

function EnsureOpenButton()
    if not State.ScreenGui then return end
    if State.OpenBtn and State.OpenBtn.Parent then return end
    if State.Open then return end

    local btnSize = clampVal("openBtnSize", cfg.openBtnSize)
    local vp = getViewport()
    local startX, startY
    if (cfg.openBtnPX or -1) >= 0 and (cfg.openBtnPY or -1) >= 0
       and cfg.openBtnPX <= (vp.X - EDGE_MARGIN) and cfg.openBtnPY <= (vp.Y - EDGE_MARGIN) then
        startX, startY = clampOffset(cfg.openBtnPX, cfg.openBtnPY, btnSize, btnSize)
    else
        startX, startY = clampOffset(cfg.openBtnX * vp.X, cfg.openBtnY * vp.Y, btnSize, btnSize)
    end

    local b = create("TextButton", {
        Name = "OpenDiscordBtn",
        Size = UDim2.fromOffset(btnSize, btnSize),
        Position = UDim2.fromOffset(startX, startY),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        Text = "",
        AutoButtonColor = false,
        Active = true,
        Visible = not cfg.hideBall,
        ZIndex = 35,
    }, State.ScreenGui)
    corner(b, 999)
    stroke(b, Theme.BorderSoft, 1.5)
    State.OpenBtn = b

    populateBallIcon(b, 36)

    local dragInput = nil
    local startScreen = Vector2.zero
    local startFrame  = Vector2.zero
    local moved = false

    addList(State.OpenBtnConns, b.InputBegan:Connect(function(inp)
        if inp.UserInputType ~= Enum.UserInputType.MouseButton1
        and inp.UserInputType ~= Enum.UserInputType.Touch then return end
        if dragInput then return end
        dragInput = inp
        startScreen = Vector2.new(inp.Position.X, inp.Position.Y)
        startFrame  = Vector2.new(b.Position.X.Offset, b.Position.Y.Offset)
        moved = false
    end))
    addList(State.OpenBtnConns, UIS.InputChanged:Connect(function(inp)
        if inp ~= dragInput or cfg.openBtnLocked then return end
        local curSz = clampVal("openBtnSize", cfg.openBtnSize)
        local delta = Vector2.new(inp.Position.X, inp.Position.Y) - startScreen
        if delta.Magnitude >= 12 then moved = true end
        if moved then
            local nx, ny = clampOffset(startFrame.X + delta.X, startFrame.Y + delta.Y, curSz, curSz)
            b.Position = UDim2.fromOffset(nx, ny)
        end
    end))
    addList(State.OpenBtnConns, UIS.InputEnded:Connect(function(inp)
        if inp ~= dragInput then return end
        dragInput = nil
        if moved then
            SavePixelPos(b, "openBtnPX", "openBtnPY", "openBtnX", "openBtnY")
        else
            State.Open = true
            save("panelOpen", true)
            clearList(State.OpenBtnConns)
            b:Destroy(); State.OpenBtn = nil
            if not State.Panel or not State.Panel.Parent then
                CreatePanel()
            else
                State.Panel.Visible = true
                syncAllToggleVisuals()
            end
        end
    end))
end

local function EnsureScreenGui()
    if State.ScreenGui and State.ScreenGui.Parent then return end
    local parent = GetParentGui()
    local old = parent:FindFirstChild("BJP_ScreenGui")
    if old then pcall(function() old:Destroy() end) end

    local gui = Instance.new("ScreenGui")
    gui.Name = "BJP_ScreenGui"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent
    State.ScreenGui = gui

    if cfg.enabled then CreateMainButton() end
    if cfg.goldEnabled then CreateGoldButton() end
    applySavedButtonPositions()

    if cfg.panelOpen then
        State.Open = true
        CreatePanel()
    else
        State.Open = false
        EnsureOpenButton()
    end
end

local lastRespawnChar = nil
local lastRespawnTick = 0
local activeDeathConn = nil

local function clearDeathConn()
    if activeDeathConn then pcall(function() activeDeathConn:Disconnect() end); activeDeathConn = nil end
end

local function attachCharacterDeathListener(character)
    clearDeathConn()
    if not character then return end
    task.spawn(function()
        local hum = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
        if not hum or LocalPlayer.Character ~= character then return end
        clearDeathConn()
        activeDeathConn = hum.Died:Connect(function() clearCooldowns(false) end)
    end)
end

local function reconcileUIAfterRespawn(character)
    local now = os.clock()
    if character and character == lastRespawnChar and (now - lastRespawnTick) < 0.35 then return end
    lastRespawnChar = character
    lastRespawnTick = now

    clearCooldowns(true)
    task.spawn(function()
        for _, delaySec in ipairs({0.15, 0.5, 1.0}) do
            task.wait(delaySec)
            if LocalPlayer.Character ~= character then return end
            if cfg.enabled and (not State.MainBtn or not State.MainBtn.Parent) then CreateMainButton() end
            if cfg.goldEnabled and (not State.GoldBtn or not State.GoldBtn.Parent) then CreateGoldButton() end
            applySavedButtonPositions()
        end
        syncAllToggleVisuals()
    end)
    attachCharacterDeathListener(character)
end

local function bindRespawnSystem()
    clearList(State.RespawnConns)
    if LocalPlayer.Character then attachCharacterDeathListener(LocalPlayer.Character) end
    addList(State.RespawnConns, LocalPlayer.CharacterAdded:Connect(function(character)
        task.spawn(function()
            character:WaitForChild("HumanoidRootPart", 5)
            if LocalPlayer.Character == character then reconcileUIAfterRespawn(character) end
        end)
    end))
    addList(State.RespawnConns, LocalPlayer.CharacterRemoving:Connect(function() clearCooldowns(false) end))
end

if _G.__BOMBJUMP_CLEANUP then pcall(_G.__BOMBJUMP_CLEANUP) end
_G.__BOMBJUMP_CLEANUP = function()
    pcall(function()
        clearDeathConn()
        disconnectAll()
        for _, conn in pairs(State.BtnAnimConns) do
            pcall(function() conn:Disconnect() end)
        end
        State.BtnAnimConns = {}
        State.BtnGradients = {}
        if State.ScreenGui then State.ScreenGui:Destroy() end
    end)
end

local okBoot, errBoot = pcall(function()
    EnsureScreenGui()
    bindRespawnSystem()
end)

if not okBoot then
    warn("[BOMB JUMP v10.8.3] Erro ao iniciar:", tostring(errBoot))
end

task.spawn(function()
    while true do
        task.wait(1.5)
        pcall(function()
            if not State.ScreenGui or not State.ScreenGui.Parent then
                State.OpenBtn = nil
                EnsureScreenGui()
                return
            end
            if cfg.enabled and (not State.MainBtn or not State.MainBtn.Parent) then
                CreateMainButton()
            end
            if cfg.goldEnabled and (not State.GoldBtn or not State.GoldBtn.Parent) then
                CreateGoldButton()
            end
        end)
    end
end)

addList(State.RespawnConns, UIS.InputBegan:Connect(function(input, processed)
    if input.UserInputType ~= Enum.UserInputType.Keyboard or UIS:GetFocusedTextBox() then return end
    if State.Listening then
        local name = State.Listening
        State.Listening = nil
        save(name, input.KeyCode.Value)
        if State.UICallbacks[name] then State.UICallbacks[name]() end
        return
    end
    if processed then return end
    if cfg.keyBJOn and input.KeyCode.Value == cfg.keyBJ and cfg.enabled and State.MainBtn then
        ExecuteBombJump(State.MainBtn, FetchFakeBomb, false)
    end
    if cfg.keyGJOn and input.KeyCode.Value == cfg.keyGJ and cfg.goldEnabled and State.GoldBtn then
        ExecuteBombJump(State.GoldBtn, FindGoldBomb, true)
    end
end))

-- 3 toques rápidos numa área livre da tela mostram de novo o que foi escondido
do
    local taps, lastTime, lastPos = 0, 0, Vector2.zero
    local pending = {}

    addList(State.RespawnConns, UIS.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
        pending[input] = { time = os.clock(), pos = Vector2.new(input.Position.X, input.Position.Y) }
    end))

    addList(State.RespawnConns, UIS.InputEnded:Connect(function(input)
        local start = pending[input]
        if not start then return end
        pending[input] = nil
        if not (cfg.hideBall or cfg.hideButtons) then taps = 0 return end

        local now = os.clock()
        local pos = Vector2.new(input.Position.X, input.Position.Y)
        -- ignora arrastos (câmera) e toques segurados
        if now - start.time > 0.3 or (pos - start.pos).Magnitude > 25 then taps = 0 return end

        if now - lastTime <= 0.45 and (pos - lastPos).Magnitude <= 100 then
            taps = taps + 1
        else
            taps = 1
        end
        lastTime, lastPos = now, pos

        if taps >= 3 then
            taps = 0
            save("hideBall", false)
            save("hideButtons", false)
            applyVisibility()
            if State.UICallbacks.hideBall then State.UICallbacks.hideBall() end
            if State.UICallbacks.hideButtons then State.UICallbacks.hideButtons() end
        end
    end))
end

print("[BOMB JUMP v10.8.3] Carregado com sucesso!")
