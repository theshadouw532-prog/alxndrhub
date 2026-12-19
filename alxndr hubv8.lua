-- alxndr hub v8 (PC + Mobile)
-- ПК: Alt=Fly, G=Noclip, E=ESP, T=TeamESP, Q=Aimbot(hold), P=InfJump, H=Invis, Z=WalkSpeed, X=JumpPower
-- ПК: RightShift = скрыть/показать меню, M = свернуть/развернуть, RightControl = полное отключение
-- Телефон: Fly — обычный стик (как ходьба). Вверх/вниз — кнопки Fly Up / Fly Down.
-- Invis (телефон): левая половина — ходьба, правая — камера.

print("[alxndr hub] старт")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local LP = Players.LocalPlayer
local Lighting = game:GetService("Lighting")

local isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled

local flying, noclip, espOn, teamEspOn, aimbotOn, infJump, invis = false, false, false, false, false, false, false
local walkSpeedOn, jumpPowerOn = false, false
local fullbrightOn, nofogOn, nolagOn, antiAfkOn = false, false, false, false
local bodyVel, bodyGyro = nil, nil
local espFolder = nil
local aimSpeed = 3
local isShutdown = false
local menuGui = nil
local mainFrame = nil
local miniBtn = nil
local antiAfkConn = nil
local fullbrightConn = nil

-- === SPEED CONFIG ===
local flySpeed = 50
local walkSpeedVal = 50
local jumpPowerVal = 100

-- === ORIGINAL HUMANOID VALUES ===
local origWalkSpeed = nil
local origJumpPower = nil
local origUseJumpPower = nil
local flySavedWalk = nil

-- === INVIS CONFIG ===
local farHidePos  = Vector3.new(0, -1000, 0)
local cloneAlpha  = 0.3
local camDistance = 12
local camHeight   = 2

local floorY, clonePos = nil, nil
local camYaw, camPitch = 0, 0
local fakeClone = nil
local invisSaved, savedHum = {}, {}
local invisLoop = nil

-- === MISC SAVED ===
local savedLighting = {}
local savedNoLag = {}

local statusButtons = {}
local miscButtons = {}
local refreshStatus = function() end

local lastInfJump = 0

-- === FLY VERTICAL BUTTONS ===
local flyBtnUp = false
local flyBtnDown = false

-- === MOBILE INVIS STATE ===
local invisMoveTouchId = nil
local invisMoveTouchStart = nil
local invisCamTouchId = nil
local invisCamTouchLast = nil
local invisMoveVec = Vector2.new(0, 0)
local invisCamDelta = Vector2.new(0, 0)

local function safe(fn, tag)
    local ok, err = pcall(fn)
    if not ok then warn("[alxndr hub] " .. tag .. ": " .. tostring(err)) end
end

local function getHum()
    local char = LP.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

-- ===================== МЕНЮ =====================
safe(function()
    local gui = Instance.new("ScreenGui")
    gui.Name = "alxndrHubGui"
    gui.ResetOnSpawn = false
    gui.Parent = LP:WaitForChild("PlayerGui")
    menuGui = gui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 250, 0, 400)
    frame.Position = UDim2.new(0, 20, 0, 20)
    frame.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = gui
    mainFrame = frame
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 8) c.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -60, 0, 28)
    title.Position = UDim2.new(0, 5, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "alxndr hub v8"
    title.TextColor3 = Color3.fromRGB(190, 190, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 24, 0, 24)
    minBtn.Position = UDim2.new(1, -56, 0, 2)
    minBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
    minBtn.Text = "—"
    minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 14
    minBtn.Parent = frame
    local mbCorner = Instance.new("UICorner") mbCorner.CornerRadius = UDim.new(0, 4) mbCorner.Parent = minBtn
    minBtn.MouseButton1Click:Connect(function()
        safe(function()
            frame.Visible = false
            if miniBtn then miniBtn.Visible = true end
        end, "minimize")
    end)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 24, 0, 24)
    closeBtn.Position = UDim2.new(1, -28, 0, 2)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 14
    closeBtn.Parent = frame
    local cbCorner = Instance.new("UICorner") cbCorner.CornerRadius = UDim.new(0, 4) cbCorner.Parent = closeBtn
    closeBtn.MouseButton1Click:Connect(function()
        safe(shutdownScript, "shutdown")
    end)

    miniBtn = Instance.new("TextButton")
    miniBtn.Size = UDim2.new(0, 110, 0, 30)
    miniBtn.Position = UDim2.new(0, 20, 0, 20)
    miniBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    miniBtn.Text = "alxndr hub"
    miniBtn.TextColor3 = Color3.fromRGB(190, 190, 255)
    miniBtn.Font = Enum.Font.GothamBold
    miniBtn.TextSize = 12
    miniBtn.Visible = false
    miniBtn.Parent = gui
    local miniCorner = Instance.new("UICorner") miniCorner.CornerRadius = UDim.new(0, 6) miniCorner.Parent = miniBtn
    miniBtn.MouseButton1Click:Connect(function()
        safe(function()
            miniBtn.Visible = false
            frame.Visible = true
        end, "restore")
    end)

    local tabStatusBtn = Instance.new("TextButton")
    tabStatusBtn.Size = UDim2.new(0.31, 0, 0, 26)
    tabStatusBtn.Position = UDim2.new(0.02, 0, 0, 30)
    tabStatusBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
    tabStatusBtn.Text = "Status"
    tabStatusBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
    tabStatusBtn.Font = Enum.Font.GothamBold
    tabStatusBtn.TextSize = 11
    tabStatusBtn.Parent = frame
    local t1 = Instance.new("UICorner") t1.CornerRadius = UDim.new(0, 6) t1.Parent = tabStatusBtn

    local tabSpeedBtn = Instance.new("TextButton")
    tabSpeedBtn.Size = UDim2.new(0.31, 0, 0, 26)
    tabSpeedBtn.Position = UDim2.new(0.34, 0, 0, 30)
    tabSpeedBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    tabSpeedBtn.Text = "Speed"
    tabSpeedBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
    tabSpeedBtn.Font = Enum.Font.GothamBold
    tabSpeedBtn.TextSize = 11
    tabSpeedBtn.Parent = frame
    local t2 = Instance.new("UICorner") t2.CornerRadius = UDim.new(0, 6) t2.Parent = tabSpeedBtn

    local tabMiscBtn = Instance.new("TextButton")
    tabMiscBtn.Size = UDim2.new(0.31, 0, 0, 26)
    tabMiscBtn.Position = UDim2.new(0.66, 0, 0, 30)
    tabMiscBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    tabMiscBtn.Text = "Misc"
    tabMiscBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
    tabMiscBtn.Font = Enum.Font.GothamBold
    tabMiscBtn.TextSize = 11
    tabMiscBtn.Parent = frame
    local t3 = Instance.new("UICorner") t3.CornerRadius = UDim.new(0, 6) t3.Parent = tabMiscBtn

    local hint = Instance.new("TextLabel")
    hint.Size = UDim2.new(1, -10, 0, 58)
    hint.Position = UDim2.new(0, 5, 1, -62)
    hint.BackgroundTransparency = 1
    hint.Text = isMobile
        and "Fly: обычный стик, как ходьба. Вверх/вниз — Fly Up/Down.\nInvis: левая половина — ходьба, правая — камера."
        or  "ПК: Alt Fly | G Noclip | E ESP | T TeamESP | Q Aim\nP InfJump | H Invis | Z Speed | X JumpPower\nM — свернуть | RightShift — меню | RightControl — выкл"
    hint.TextColor3 = Color3.fromRGB(150, 150, 170)
    hint.Font = Enum.Font.Gotham
    hint.TextSize = 10
    hint.TextWrapped = true
    hint.TextXAlignment = Enum.TextXAlignment.Left
    hint.TextYAlignment = Enum.TextYAlignment.Top
    hint.Parent = frame

    local statusPage = Instance.new("Frame")
    statusPage.Size = UDim2.new(0.96, 0, 0, 260)
    statusPage.Position = UDim2.new(0.02, 0, 0, 60)
    statusPage.BackgroundTransparency = 1
    statusPage.Parent = frame

    local function makeStatusButton(text, y, callback)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 24)
        b.Position = UDim2.new(0, 0, 0, y)
        b.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
        b.Text = text
        b.TextColor3 = Color3.fromRGB(200, 200, 200)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 12
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.Parent = statusPage
        local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 4) bc.Parent = b
        b.MouseButton1Click:Connect(function()
            safe(callback, "statusBtn")
        end)
        return b
    end

    statusButtons.fly     = makeStatusButton("Fly: ВЫКЛ", 0, function() setFly(not flying) end)
    statusButtons.noclip  = makeStatusButton("Noclip: ВЫКЛ", 26, function() setNoclip(not noclip) end)
    statusButtons.esp     = makeStatusButton("ESP: ВЫКЛ", 52, function() setESP(not espOn) end)
    statusButtons.teamEsp = makeStatusButton("Team ESP: ВЫКЛ", 78, function() setTeamESP(not teamEspOn) end)
    statusButtons.aimbot  = makeStatusButton("Aimbot: ВЫКЛ", 104, function() setAimbot(not aimbotOn) end)
    statusButtons.jump    = makeStatusButton("InfJump: ВЫКЛ", 130, function() setInfJump(not infJump) end)
    statusButtons.invis   = makeStatusButton("Invis: ВЫКЛ", 156, function() setInvis(not invis) end)
    statusButtons.walk    = makeStatusButton("WalkSpeed: ВЫКЛ", 182, function() setWalkSpeed(not walkSpeedOn) end)
    statusButtons.up      = makeStatusButton("Fly Up: ВЫКЛ", 208, function()
        flyBtnUp = not flyBtnUp
        refreshStatus()
    end)
    statusButtons.down    = makeStatusButton("Fly Down: ВЫКЛ", 234, function()
        flyBtnDown = not flyBtnDown
        refreshStatus()
    end)

    local speedPage = Instance.new("Frame")
    speedPage.Size = UDim2.new(0.96, 0, 0, 180)
    speedPage.Position = UDim2.new(0.02, 0, 0, 60)
    speedPage.BackgroundTransparency = 1
    speedPage.Visible = false
    speedPage.Parent = frame

    local function makeInput(text, defaultVal, y, callback)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.5, 0, 0, 20)
        lbl.Position = UDim2.new(0, 0, 0, y)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = speedPage

        local box = Instance.new("TextBox")
        box.Size = UDim2.new(0.4, 0, 0, 24)
        box.Position = UDim2.new(0.55, 0, 0, y)
        box.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
        box.TextColor3 = Color3.fromRGB(255, 255, 255)
        box.Font = Enum.Font.Gotham
        box.TextSize = 14
        box.Text = tostring(defaultVal)
        box.Parent = speedPage
        local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 4) bc.Parent = box

        box.FocusLost:Connect(function()
            local num = tonumber(box.Text)
            if num then callback(num) else box.Text = tostring(defaultVal) end
        end)
    end

    makeInput("Fly Speed:", flySpeed, 0, function(v) flySpeed = v end)
    makeInput("Walk Speed:", walkSpeedVal, 40, function(v) walkSpeedVal = v end)
    makeInput("Jump Power:", jumpPowerVal, 80, function(v) jumpPowerVal = v end)

    local miscPage = Instance.new("Frame")
    miscPage.Size = UDim2.new(0.96, 0, 0, 180)
    miscPage.Position = UDim2.new(0.02, 0, 0, 60)
    miscPage.BackgroundTransparency = 1
    miscPage.Visible = false
    miscPage.Parent = frame

    local function makeMiscButton(text, y, callback)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 24)
        b.Position = UDim2.new(0, 0, 0, y)
        b.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
        b.Text = text
        b.TextColor3 = Color3.fromRGB(200, 200, 200)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 12
        b.Parent = miscPage
        local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(0, 4) bc.Parent = b
        b.MouseButton1Click:Connect(callback)
        return b
    end

    miscButtons.fullbright = makeMiscButton("Fullbright: ВЫКЛ", 0, function()
        safe(function() setFullbright(not fullbrightOn) end, "setFullbright")
    end)
    miscButtons.nofog = makeMiscButton("NoFog: ВЫКЛ", 28, function()
        safe(function() setNoFog(not nofogOn) end, "setNoFog")
    end)
    miscButtons.nolag = makeMiscButton("NoLag (Potato): ВЫКЛ", 56, function()
        safe(function() setNoLag(not nolagOn) end, "setNoLag")
    end)
    miscButtons.antiafk = makeMiscButton("Anti-AFK: ВЫКЛ", 84, function()
        safe(function() setAntiAfk(not antiAfkOn) end, "setAntiAfk")
    end)

    local function showTab(page, activeBtn, inactive1, inactive2)
        statusPage.Visible = false
        speedPage.Visible = false
        miscPage.Visible = false
        page.Visible = true
        activeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
        inactive1.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
        inactive2.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    end

    tabStatusBtn.MouseButton1Click:Connect(function() showTab(statusPage, tabStatusBtn, tabSpeedBtn, tabMiscBtn) end)
    tabSpeedBtn.MouseButton1Click:Connect(function() showTab(speedPage, tabSpeedBtn, tabStatusBtn, tabMiscBtn) end)
    tabMiscBtn.MouseButton1Click:Connect(function() showTab(miscPage, tabMiscBtn, tabStatusBtn, tabSpeedBtn) end)
    showTab(statusPage, tabStatusBtn, tabSpeedBtn, tabMiscBtn)

    refreshStatus = function()
        local function setBtn(btn, txt, on)
            if btn then
                btn.Text = txt
                btn.TextColor3 = on and Color3.fromRGB(120, 230, 120) or Color3.fromRGB(200, 200, 200)
                btn.BackgroundColor3 = on and Color3.fromRGB(40, 110, 60) or Color3.fromRGB(45, 45, 55)
            end
        end

        setBtn(statusButtons.fly,     "Fly: " .. (flying and "ВКЛ" or "ВЫКЛ"), flying)
        setBtn(statusButtons.noclip,  "Noclip: " .. (noclip and "ВКЛ" or "ВЫКЛ"), noclip)
        setBtn(statusButtons.esp,     "ESP: " .. (espOn and "ВКЛ" or "ВЫКЛ"), espOn)
        setBtn(statusButtons.teamEsp, "Team ESP: " .. (teamEspOn and "ВКЛ" or "ВЫКЛ"), teamEspOn)
        setBtn(statusButtons.aimbot,  "Aimbot: " .. (aimbotOn and "ВКЛ" or "ВЫКЛ"), aimbotOn)
        setBtn(statusButtons.jump,    "InfJump: " .. (infJump and "ВКЛ" or "ВЫКЛ"), infJump)
        setBtn(statusButtons.invis,   "Invis: " .. (invis and "ВКЛ" or "ВЫКЛ"), invis)
        setBtn(statusButtons.walk,    "WalkSpeed: " .. (walkSpeedOn and "ВКЛ" or "ВЫКЛ"), walkSpeedOn)
        setBtn(statusButtons.up,      "Fly Up: " .. (flyBtnUp and "ВКЛ" or "ВЫКЛ"), flyBtnUp)
        setBtn(statusButtons.down,    "Fly Down: " .. (flyBtnDown and "ВКЛ" or "ВЫКЛ"), flyBtnDown)

        setBtn(miscButtons.fullbright, "Fullbright: " .. (fullbrightOn and "ВКЛ" or "ВЫКЛ"), fullbrightOn)
        setBtn(miscButtons.nofog,      "NoFog: " .. (nofogOn and "ВКЛ" or "ВЫКЛ"), nofogOn)
        setBtn(miscButtons.nolag,      "NoLag (Potato): " .. (nolagOn and "ВКЛ" or "ВЫКЛ"), nolagOn)
        setBtn(miscButtons.antiafk,    "Anti-AFK: " .. (antiAfkOn and "ВКЛ" or "ВЫКЛ"), antiAfkOn)
    end
    refreshStatus()
end, "gui")

-- ===================== ПОЛНОЕ ОТКЛЮЧЕНИЕ =====================
function shutdownScript()
    if isShutdown then return end
    isShutdown = true
    print("[alxndr hub] Полное отключение...")

    safe(function() setFly(false) end, "offFly")
    safe(function() setNoclip(false) end, "offNoclip")
    safe(function() setInfJump(false) end, "offJump")
    safe(function() setAimbot(false) end, "offAim")
    safe(function() setWalkSpeed(false) end, "offWalk")
    safe(function() setJumpPower(false) end, "offJumpPow")
    safe(function() setInvis(false) end, "offInvis")
    safe(function() setFullbright(false) end, "offFullbright")
    safe(function() setNoFog(false) end, "offNoFog")
    safe(function() setNoLag(false) end, "offNoLag")
    safe(function() setAntiAfk(false) end, "offAntiAfk")

    if fullbrightConn then fullbrightConn:Disconnect() fullbrightConn = nil end

    safe(function()
        espOn = false
        teamEspOn = false
        if espFolder then espFolder:Destroy() espFolder = nil end
    end, "offESP")

    safe(function()
        local gui = LP:WaitForChild("PlayerGui"):FindFirstChild("alxndrHubGui")
        if gui then gui:Destroy() end
    end, "destroyGui")

    flying, noclip, espOn, teamEspOn, aimbotOn, infJump, invis = false, false, false, false, false, false, false
    walkSpeedOn, jumpPowerOn = false, false
    fullbrightOn, nofogOn, nolagOn, antiAfkOn = false, false, false, false
    bodyVel, bodyGyro = nil, nil
    espFolder = nil
    menuGui = nil
    mainFrame = nil
    miniBtn = nil
    antiAfkConn = nil

    print("[alxndr hub] Скрипт выключен.")
end

-- ===================== СЕТТЕРЫ =====================
function setFly(state)
    if flying == state then return end
    flying = state
    local char = LP.Character
    if not char then refreshStatus() return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then refreshStatus() return end

    if flying then
        -- НЕ ставим PlatformStand: мобильный стик и WASD должны работать.
        flySavedWalk = hum.WalkSpeed
        hum.WalkSpeed = 0

        bodyVel = Instance.new("BodyVelocity")
        bodyVel.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        bodyVel.Velocity = Vector3.new(0, 0, 0)
        bodyVel.Parent = hrp
        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
        bodyGyro.P = 1000
        bodyGyro.D = 50
        bodyGyro.Parent = hrp
    else
        if bodyVel then bodyVel:Destroy() bodyVel = nil end
        if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
        hum.WalkSpeed = flySavedWalk or (walkSpeedOn and walkSpeedVal or 16)
        flySavedWalk = nil
        flyBtnUp = false
        flyBtnDown = false
    end
    refreshStatus()
end

function setNoclip(state)
    noclip = state
    if noclip and LP.Character then
        safe(function()
            for _, p in ipairs(LP.Character:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end, "noclipNow")
    end
    refreshStatus()
end

function setInfJump(state) infJump = state refreshStatus() end
function setAimbot(state) aimbotOn = state refreshStatus() end

function setWalkSpeed(state)
    if walkSpeedOn == state then return end
    walkSpeedOn = state
    local hum = getHum()
    if hum then
        if walkSpeedOn then
            if origWalkSpeed == nil then origWalkSpeed = hum.WalkSpeed end
            if not flying then hum.WalkSpeed = walkSpeedVal end
        else
            if not flying then hum.WalkSpeed = origWalkSpeed or 16 end
            origWalkSpeed = nil
        end
    end
    refreshStatus()
end

function setJumpPower(state)
    if jumpPowerOn == state then return end
    jumpPowerOn = state
    local hum = getHum()
    if hum then
        if jumpPowerOn then
            if origJumpPower == nil then
                origJumpPower = hum.JumpPower
                origUseJumpPower = hum.UseJumpPower
            end
            hum.UseJumpPower = true
            hum.JumpPower = jumpPowerVal
        else
            hum.UseJumpPower = origUseJumpPower and origUseJumpPower or false
            hum.JumpPower = origJumpPower or 50
            origJumpPower = nil
            origUseJumpPower = nil
        end
    end
    refreshStatus()
end

function setESP(state)
    espOn = state
    if not espOn then teamEspOn = false end
    safe(buildESP, "buildESP")
    refreshStatus()
end

function setTeamESP(state)
    if state and not espOn then espOn = true end
    teamEspOn = state
    safe(buildESP, "buildESP")
    refreshStatus()
end

function setInvis(state)
    if invis == state 