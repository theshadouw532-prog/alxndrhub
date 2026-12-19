-- alxndr hub v6 (PC + Mobile)
-- ПК: Alt=Fly, G=Noclip, E=ESP, T=TeamESP, Q=Aimbot(hold), P=InfJump, H=Invis, Z=WalkSpeed, X=JumpPower
-- ПК: RightShift = скрыть/показать меню, M = свернуть/развернуть, RightControl = полное отключение
-- Телефон: всё кнопками. Fly — тяни палец по экрану.
-- Invis (телефон): левая половина экрана — ходьба, правая — камера.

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

-- === ORIGINAL HUMANOID VALUES (сохраняем при включении) ===
local origWalkSpeed = nil
local origJumpPower = nil
local origUseJumpPower = nil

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

-- mobile fly
local flyMoveDir = Vector3.new(0, 0, 0)

-- mobile invis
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
    frame.Size = UDim2.new(0, 250, 0, 360)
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
    title.Text = "alxndr hub v6"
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
        and "Телефон: всё кнопками в меню.\nFly: тяни палец по экрану.\nInvis: левая половина — ходьба, правая — камера."
        or  "ПК: Alt Fly | G Noclip | E ESP | T TeamESP | Q Aim\nP InfJump | H Invis | Z Speed | X JumpPower\nM — свернуть | RightShift — показать меню | RightControl — выкл"
    hint.TextColor3 = Color3.fromRGB(150, 150, 170)
    hint.Font = Enum.Font.Gotham
    hint.TextSize = 10
    hint.TextWrapped = true
    hint.TextXAlignment = Enum.TextXAlignment.Left
    hint.TextYAlignment = Enum.TextYAlignment.Top
    hint.Parent = frame

    local statusPage = Instance.new("Frame")
    statusPage.Size = UDim2.new(0.96, 0, 0, 220)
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
        hum.PlatformStand = true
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
        hum.PlatformStand = false
        flyMoveDir = Vector3.new(0, 0, 0)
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

-- WalkSpeed с сохранением/восстановлением оригинала
function setWalkSpeed(state)
    if walkSpeedOn == state then return end
    walkSpeedOn = state
    local hum = getHum()
    if hum then
        if walkSpeedOn then
            if origWalkSpeed == nil then
                origWalkSpeed = hum.WalkSpeed
            end
            hum.WalkSpeed = walkSpeedVal
        else
            if origWalkSpeed ~= nil then
                hum.WalkSpeed = origWalkSpeed
            else
                hum.WalkSpeed = 16
            end
            origWalkSpeed = nil
        end
    end
    refreshStatus()
end

-- JumpPower с сохранением/восстановлением оригинала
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
            if origJumpPower ~= nil then
                hum.UseJumpPower = origUseJumpPower
                hum.JumpPower = origJumpPower
            else
                hum.UseJumpPower = false
            end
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
    if invis == state then return end
    invis = state
    if invis then safe(applyInvis, "applyInvis") else safe(restoreInvis, "restoreInvis") end
    refreshStatus()
end

-- ===================== MISC =====================
function setFullbright(state)
    if fullbrightOn == state then return end
    fullbrightOn = state
    if fullbrightOn then
        savedLighting.Ambient = Lighting.Ambient
        savedLighting.OutdoorAmbient = Lighting.OutdoorAmbient
        savedLighting.Brightness = Lighting.Brightness
        savedLighting.GlobalShadows = Lighting.GlobalShadows
        savedLighting.EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale
        savedLighting.EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness = 2
        Lighting.GlobalShadows = false
        Lighting.EnvironmentDiffuseScale = 1
        Lighting.EnvironmentSpecularScale = 1

        if not fullbrightConn then
            fullbrightConn = task.spawn(function()
                while fullbrightOn and not isShutdown do
                    task.wait(7)
                    if not fullbrightOn or isShutdown then break end
                    safe(function()
                        if Lighting.Brightness < 1.5 then
                            Lighting.Ambient = Color3.fromRGB(255, 255, 255)
                            Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
                            Lighting.Brightness = 2
                            Lighting.GlobalShadows = false
                        end
                    end, "fullbrightReforce")
                end
                fullbrightConn = nil
            end)
        end
    else
        if savedLighting.Ambient then
            Lighting.Ambient = savedLighting.Ambient
            Lighting.OutdoorAmbient = savedLighting.OutdoorAmbient
            Lighting.Brightness = savedLighting.Brightness
            Lighting.GlobalShadows = savedLighting.GlobalShadows
            Lighting.EnvironmentDiffuseScale = savedLighting.EnvironmentDiffuseScale
            Lighting.EnvironmentSpecularScale = savedLighting.EnvironmentSpecularScale
        end
    end
    refreshStatus()
end

function setNoFog(state)
    if nofogOn == state then return end
    nofogOn = state
    if nofogOn then
        savedLighting.FogEnd = Lighting.FogEnd
        savedLighting.FogStart = Lighting.FogStart
        Lighting.FogEnd = 100000
        Lighting.FogStart = 0
    else
        if savedLighting.FogEnd then
            Lighting.FogEnd = savedLighting.FogEnd
            Lighting.FogStart = savedLighting.FogStart
        end
    end
    refreshStatus()
end

function setNoLag(state)
    if nolagOn == state then return end
    nolagOn = state
    if nolagOn then
        savedNoLag = {}
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke")
            or obj:IsA("Fire") or obj:IsA("Sparkles") or obj:IsA("PointLight")
            or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
                savedNoLag[obj] = obj.Enabled
                pcall(function() obj.Enabled = false end)
            end
        end
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
    else
        for obj, was in pairs(savedNoLag) do
            if obj and obj.Parent then
                pcall(function() obj.Enabled = was end)
            end
        end
        savedNoLag = {}
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level09
        end)
    end
    refreshStatus()
end

function setAntiAfk(state)
    if antiAfkOn == state then return end
    antiAfkOn = state
    if antiAfkConn then
        antiAfkConn:Disconnect()
        antiAfkConn = nil
    end
    if antiAfkOn then
        antiAfkConn = LP.Idled:Connect(function()
            pcall(function()
                VirtualUser:CaptureControllerState()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end)
    end
    refreshStatus()
end

-- ===================== ESP =====================
local function clearESP()
    if espFolder then espFolder:Destroy() espFolder = nil end
end

function buildESP()
    if isShutdown then return end
    clearESP()
    if not espOn then return end

    espFolder = Instance.new("Folder")
    espFolder.Name = "alxndrESP"
    espFolder.Parent = game.CoreGui

    local function addHL(model, color, outline)
        if not model then return end
        local hl = Instance.new("Highlight")
        hl.FillColor = color or Color3.fromRGB(255, 80, 80)
        hl.OutlineColor = outline or Color3.fromRGB(255, 255, 255)
        hl.FillTransparency = 0.5
        hl.OutlineTransparency = 0
        hl.Adornee = model
        hl.Parent = espFolder
    end

    local myTeam = LP.Team
    local myTeamColor = LP.TeamColor
    local teamColorMap = {}
    local availableColors = {
        Color3.fromRGB(80, 255, 80), Color3.fromRGB(255, 80, 80),
        Color3.fromRGB(80, 160, 255), Color3.fromRGB(255, 255, 80),
    }
    local myTeamName = myTeam and myTeam.Name or (myTeamColor and myTeamColor.Name or "None")
    teamColorMap[myTeamName] = availableColors[1]
    local currentColorIndex = 2

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            local color, outline
            if teamEspOn then
                local pTeam = plr.Team
                local pColor = plr.TeamColor
                local pTeamName = pTeam and pTeam.Name or (pColor and pColor.Name or "None")
                if not teamColorMap[pTeamName] then
                    teamColorMap[pTeamName] = availableColors[currentColorIndex] or Color3.fromRGB(200, 200, 200)
                    currentColorIndex = currentColorIndex + 1
                end
                color = teamColorMap[pTeamName]
                outline = color:Lerp(Color3.new(1,1,1), 0.5)
            else
                color = Color3.fromRGB(80, 160, 255)
                outline = Color3.fromRGB(255, 255, 255)
            end
            addHL(plr.Character, color, outline)
        end
    end

    for _, name in ipairs({"Titans", "Titan", "TitanFolder"}) do
        local f = workspace:FindFirstChild(name)
        if f then
            for _, m in ipairs(f:GetChildren()) do
                if m:IsA("Model") then addHL(m, Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 255, 255)) end
            end
        end
    end
end

-- ===================== AIMBOT =====================
local function getClosestTarget()
    local best, bestDist = nil, math.huge
    local cam = workspace.CurrentCamera
    local center = cam.ViewportSize / 2
    local function consider(model)
        if not model then return end
        local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
        if not root then return end
        local pos, onScreen = cam:WorldToViewportPoint(root.Position)
        if not onScreen then return end
        local d = (Vector2.new(pos.X, pos.Y) - Vector2.new(center.X, center.Y)).Magnitude
        if d < bestDist then bestDist = d best = root end
    end
    for _, name in ipairs({"Titans", "Titan", "TitanFolder"}) do
        local f = workspace:FindFirstChild(name)
        if f then
            for _, m in ipairs(f:GetChildren()) do
                if m:IsA("Model") then consider(m) end
            end
        end
    end
    if not best then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP then consider(plr.Character) end
        end
    end
    return best
end

local function aimbotTick()
    local target = getClosestTarget()
    if not target then return end
    local cam = workspace.CurrentCamera
    cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, target.Position), 1 / aimSpeed)
    if isMobile then
        local char = LP.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if tool then pcall(function() tool:Activate() end) end
    end
end

-- ===================== INVIS =====================
local function spawnFakeClone(cf)
    local char = LP.Character
    if not char then return nil end
    char.Archivable = true
    local ok, fake = pcall(function() return char:Clone() end)
    if not ok or not fake then return nil end
    fake.Name = "alxndrFakeSelf"
    for _, d in ipairs(fake:GetDescendants()) do
        if d:IsA("Humanoid") or d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Animator") or d:IsA("AnimationController") then
            pcall(function() d:Destroy() end)
        end
    end
    for _, d in ipairs(fake:GetDescendants()) do
        if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then
            pcall(function()
                d.Transparency = cloneAlpha
                if d:IsA("BasePart") then d.Anchored = true d.CanCollide = false d.CanQuery = false d.CanTouch = false end
            end)
        end
    end
    fake.Parent = workspace
    pcall(function() fake:PivotTo(cf) end)
    return fake
end

function applyInvis()
    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    invisMoveTouchId = nil
    invisMoveTouchStart = nil
    invisMoveVec = Vector2.new(0, 0)
    invisCamTouchId = nil
    invisCamTouchLast = nil
    invisCamDelta = Vector2.new(0, 0)

    local initialCF = hrp.CFrame
    floorY = initialCF.Position.Y
    clonePos = Vector3.new(initialCF.Position.X, floorY, initialCF.Position.Z)
    camYaw = math.atan2(-initialCF.LookVector.X, -initialCF.LookVector.Z)
    camPitch = 0

    savedHum = {walk = hum.WalkSpeed, jumpPower = hum.JumpPower, jumpHeight = hum.JumpHeight, useJumpPower = hum.UseJumpPower, platform = hum.PlatformStand}

    invisSaved = {}
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then
            pcall(function()
                invisSaved[d] = {trans=d.Transparency, collide=d.CanCollide, query=d.CanQuery, touch=d.CanTouch}
                d.Transparency = 1
                if d:IsA("BasePart") then d.CanCollide = false d.CanQuery = false d.CanTouch = false end
            end)
        end
    end

    hrp.Anchored = true
    hrp.CFrame = CFrame.new(farHidePos)
    hum.PlatformStand = true
    hum.WalkSpeed = 0

    fakeClone = spawnFakeClone(CFrame.new(clonePos, clonePos + initialCF.LookVector))

    pcall(function()
        workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
    end)
    if not isMobile then
        pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.LockCenter end)
    end
    pcall(function() UIS.MouseIconEnabled = false end)

    invisLoop = RunService.RenderStepped:Connect(function(dt)
        safe(function()
            if isShutdown then return end
            local cam = workspace.CurrentCamera
            if not cam then return end
            if cam.CameraType ~= Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Scriptable end
            if not isMobile then
                pcall(function()
                    if UIS.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
                        UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
                    end
                end)
            end

            if isMobile then
                if invisCamDelta.Magnitude > 0 then
                    camYaw = camYaw - invisCamDelta.X * 0.008
                    camPitch = math.clamp(camPitch + invisCamDelta.Y * 0.008, -1.3, 1.3)
                    invisCamDelta = Vector2.new(0, 0)
                end
            else
                local delta = UIS:GetMouseDelta()
                if delta then
                    camYaw = camYaw - delta.X * 0.005
                    camPitch = math.clamp(camPitch + delta.Y * 0.005, -1.3, 1.3)
                end
            end

            local fFlat = Vector3.new(-math.sin(camYaw), 0, -math.cos(camYaw))
            local rFlat = Vector3.new(math.cos(camYaw), 0, -math.sin(camYaw))

            local mv = Vector3.new(0, 0, 0)
            if isMobile then
                if invisMoveVec.Y > 0.05 then mv = mv + fFlat * invisMoveVec.Y end
                if invisMoveVec.Y < -0.05 then mv = mv - fFlat * (-invisMoveVec.Y) end
                if invisMoveVec.X > 0.05 then mv = mv + rFlat * invisMoveVec.X end
                if invisMoveVec.X < -0.05 then mv = mv - rFlat * (-invisMoveVec.X) end
            else
                if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + fFlat end
                if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv - fFlat end
                if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + rFlat end
                if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv - rFlat end
            end

            local speed = (walkSpeedOn and walkSpeedVal or 18)
            if mv.Magnitude > 0 then
                if isMobile then
                    local mag = math.min(mv.Magnitude, 1)
                    mv = mv.Unit * mag * speed * dt
                else
                    mv = mv.Unit * speed * dt
                end
            end
            clonePos = Vector3.new(clonePos.X + mv.X, floorY, clonePos.Z + mv.Z)

            if fakeClone and fakeClone.Parent then
                pcall(function() fakeClone:PivotTo(CFrame.lookAt(clonePos, clonePos + fFlat)) end)
            end

            local focusPos = clonePos + Vector3.new(0, camHeight, 0)
            local camOffset = Vector3.new(math.sin(camYaw)*math.cos(camPitch), math.sin(camPitch), math.cos(camYaw)*math.cos(camPitch)) * camDistance
            cam.CFrame = CFrame.new(focusPos + camOffset, focusPos)

            local c = LP.Character
            if c then
                local r = c:FindFirstChild("HumanoidRootPart")
                if r then r.Anchored = true r.CFrame = CFrame.new(farHidePos) end
            end
        end, "invisLoop")
    end)
end

function restoreInvis()
    if invisLoop then invisLoop:Disconnect() invisLoop = nil end
    pcall(function()
        workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
    end)
    pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.Default end)
    pcall(function() UIS.MouseIconEnabled = true end)

    invisMoveTouchId = nil
    invisMoveTouchStart = nil
    invisMoveVec = Vector2.new(0, 0)
    invisCamTouchId = nil
    invisCamTouchLast = nil
    invisCamDelta = Vector2.new(0, 0)

    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if char and clonePos and floorY then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then pcall(function() hrp.Anchored = false hrp.CFrame = CFrame.new(clonePos.X, floorY + 3, clonePos.Z) end) end
    end

    if char then
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then
                local data = invisSaved[d]
                pcall(function()
                    if data then
                        d.Transparency = data.trans
                        if d:IsA("BasePart") then d.CanCollide = data.collide d.CanQuery = data.query d.CanTouch = data.touch end
                    else d.Transparency = 0 end
                end)
            end
        end
    end

    if char and hum then
        pcall(function()
            hum.PlatformStand = false
            hum.Sit = false
            hum.WalkSpeed = walkSpeedOn and walkSpeedVal or (origWalkSpeed or savedHum.walk or 16)
            if jumpPowerOn then
                hum.UseJumpPower = true
                hum.JumpPower = jumpPowerVal
            else
                if savedHum.useJumpPower ~= nil then hum.UseJumpPower = savedHum.useJumpPower end
                hum.JumpPower = origJumpPower or savedHum.jumpPower or 50
                hum.JumpHeight = savedHum.jumpHeight or 7.2
            end
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
        task.wait(0.05)
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
    end

    if fakeClone then pcall(function() fakeClone:Destroy() end) fakeClone = nil end
    invisSaved = {}
    savedHum = {}
    floorY = nil
    clonePos = nil
end

-- ===================== INF JUMP =====================
local function hookInfJump(hum)
    if not hum then return end
    hum:GetPropertyChangedSignal("Jump"):Connect(function()
        if not infJump or invis or isShutdown then return end
        if hum.Jump ~= true then return end
        if tick() - lastInfJump < 0.1 then return end
        lastInfJump = tick()
        local hrp = hum.Parent and hum.Parent:FindFirstChild("HumanoidRootPart")
        if hrp then
            local vel = hrp.AssemblyLinearVelocity
            hrp.AssemblyLinearVelocity = Vector3.new(vel.X, 50, vel.Z)
        end
    end)
end

if LP.Character then
    local hum = LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hookInfJump(hum) end
end

LP.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid", 5)
    if hum then hookInfJump(hum) end
end)

-- ===================== МОБИЛЬНЫЕ ТАЧ-КОНТРОЛЫ =====================
if isMobile then
    UIS.TouchMoved:Connect(function(touch)
        if not flying or isShutdown or invis then return end
        safe(function()
            local cam = workspace.CurrentCamera
            if not cam then return end
            local dir = cam.CFrame.LookVector
            if touch.Position.Y > cam.ViewportSize.Y * 0.5 then dir = -dir end
            flyMoveDir = Vector3.new(dir.X, 0, dir.Z)
        end, "flyTouchMove")
    end)
    UIS.TouchEnded:Connect(function()
        flyMoveDir = Vector3.new(0, 0, 0)
    end)

    UIS.InputBegan:Connect(function(input, gp)
        if not invis or isShutdown or gp then return end
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local vpX = cam.ViewportSize.X
        if input.Position.X < vpX * 0.5 then
            if not invisMoveTouchId then
                invisMoveTouchId = input.Id
                invisMoveTouchStart = Vector2.new(input.Position.X, input.Position.Y)
            end
        else
            if not invisCamTouchId then
                invisCamTouchId = input.Id
                invisCamTouchLast = Vector2.new(input.Position.X, input.Position.Y)
            end
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if not invis or isShutdown then return end
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        if input.Id == invisMoveTouchId then
            local cur = Vector2.new(input.Position.X, input.Position.Y)
            local d = cur - invisMoveTouchStart
            local v = Vector2.new(d.X / 70, d.Y / 70)
            if v.Magnitude > 1 then v = v.Unit end
            invisMoveVec = Vector2.new(v.X, -v.Y)
        elseif input.Id == invisCamTouchId then
            local cur = Vector2.new(input.Position.X, input.Position.Y)
            local d = cur - invisCamTouchLast
            invisCamDelta = invisCamDelta + d
            invisCamTouchLast = cur
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        if input.Id == invisMoveTouchId then
            invisMoveTouchId = nil
            invisMoveTouchStart = nil
            invisMoveVec = Vector2.new(0, 0)
        elseif input.Id == invisCamTouchId then
            invisCamTouchId = nil
            invisCamTouchLast = nil
        end
    end)
end

-- ===================== ХОТКЕИ (ПК) =====================
if not isMobile then
    UIS.InputBegan:Connect(function(input, processed)
        if processed or isShutdown then return end

        if input.KeyCode == Enum.KeyCode.RightControl then
            safe(shutdownScript, "shutdownKey")
            return
        end

        if input.KeyCode == Enum.KeyCode.LeftAlt or input.KeyCode == Enum.KeyCode.RightAlt then
            safe(function() setFly(not flying) end, "setFly")
        elseif input.KeyCode == Enum.KeyCode.G then
            safe(function() setNoclip(not noclip) end, "setNoclip")
        elseif input.KeyCode == Enum.KeyCode.E then
            safe(function() setESP(not espOn) end, "setESP")
        elseif input.KeyCode == Enum.KeyCode.T then
            safe(function() setTeamESP(not teamEspOn) end, "setTeamESP")
        elseif input.KeyCode == Enum.KeyCode.Q then
            safe(function() setAimbot(true) end, "setAimbot")
        elseif input.KeyCode == Enum.KeyCode.P then
            safe(function() setInfJump(not infJump) end, "setInfJump")
        elseif input.KeyCode == Enum.KeyCode.H then
            safe(function() setInvis(not invis) end, "setInvis")
        elseif input.KeyCode == Enum.KeyCode.Z then
            safe(function() setWalkSpeed(not walkSpeedOn) end, "setWalkSpeed")
        elseif input.KeyCode == Enum.KeyCode.X then
            safe(function() setJumpPower(not jumpPowerOn) end, "setJumpPower")
        elseif input.KeyCode == Enum.KeyCode.M then
            safe(function()
                if not mainFrame then return end
                local newVis = not mainFrame.Visible
                mainFrame.Visible = newVis
                if miniBtn then miniBtn.Visible = not newVis end
            end, "toggleMenu")
        elseif input.KeyCode == Enum.KeyCode.RightShift then
            if menuGui then
                menuGui.Enabled = not menuGui.Enabled
            end
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if isShutdown then return end
        if input.KeyCode == Enum.KeyCode.Q then
            safe(function() setAimbot(false) end, "setAimbot")
        end
    end)
end

-- ===================== ЦИКЛЫ =====================
RunService.Heartbeat:Connect(function(dt)
    if isShutdown then return end

    if espOn and tick() % 7 < 0.05 then safe(buildESP, "autoESP") end

    if flying and not invis then
        safe(function()
            local char = LP.Character
            if not char or not bodyVel or not bodyGyro then return end
            local cam = workspace.CurrentCamera
            local mv = Vector3.new(0,0,0)
            local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
            if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + look end
            if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv - look end
            if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + right end
            if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv - right end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then mv = mv + Vector3.new(0,1,0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then mv = mv - Vector3.new(0,1,0) end
            if isMobile and flyMoveDir.Magnitude > 0 then mv = mv + flyMoveDir.Unit end
            bodyVel.Velocity = mv.Magnitude > 0 and mv.Unit * flySpeed or Vector3.new(0,0,0)
            bodyGyro.CFrame = cam.CFrame
        end, "flyLoop")
    end

    if aimbotOn and not invis then safe(aimbotTick, "aimbot") end

    if not invis then
        safe(function()
            local hum = getHum()
            if hum then
                if walkSpeedOn then hum.WalkSpeed = walkSpeedVal end
                if jumpPowerOn then hum.UseJumpPower = true hum.JumpPower = jumpPowerVal end
            end
        end, "speedLoop")
    end
end)

RunService.Stepped:Connect(function()
    if isShutdown then return end
    if noclip then
        safe(function()
            local char = LP.Character
            if not char then return end
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end, "noclipLoop")
    end
end)

LP.CharacterAdded:Connect(function(char)
    if isShutdown then return end
    bodyVel = nil
    bodyGyro = nil
    local wasFlying = flying
    flying = false
    if invis then
        invis = false
        safe(restoreInvis, "restoreInvisDeath")
    end

    -- оригиналы берём с нового Humanoid
    origWalkSpeed = nil
    origJumpPower = nil
    origUseJumpPower = nil

    task.wait(0.2)
    if wasFlying then
        safe(function() setFly(true) end, "refly")
    end
    refreshStatus()
end)

print("[alxndr hub v6] загружен. Платформа: " .. (isMobile and "Телефон" or "ПК"))