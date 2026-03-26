-- Load first UI
pcall(function()
    -- PERC.HUB — Tha Bronx 3 Edition
-- Made by Percolization
-- Discord: https://discord.gg/EaSnuqU3


local ALLOW_DEV_FEATURES = false


-- Services
local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local TweenService   = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting       = game:GetService("Lighting")
local LocalPlayer    = Players.LocalPlayer
if not LocalPlayer then return end


local function tween(inst, props, t, style, dir)
    return TweenService:Create(inst, TweenInfo.new(t or 0.25, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
end
local function clamp(v, a, b) if v < a then return a end if v > b then return b end return v end


-- ══════════════════════════════════════════════════════════════════
-- TELEPORT — Pre/PostSimulation anchor method (from working script)
-- ══════════════════════════════════════════════════════════════════
local _tpActive = false
local _tpRoot = nil


-- Start Pre/PostSimulation anchor loop immediately
task.spawn(function()
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    _tpRoot = char:WaitForChild("HumanoidRootPart")


    RunService.PreSimulation:Connect(function()
        if _tpRoot and _tpRoot.Parent then
            _tpRoot.Anchored = false
        end
    end)
    RunService.PostSimulation:Connect(function()
        if _tpRoot and _tpRoot.Parent then
            _tpRoot.Anchored = true
        end
    end)
    LocalPlayer.CharacterAdded:Connect(function(c)
        _tpRoot = c:WaitForChild("HumanoidRootPart")
    end)
end)


local function noClipTp(destPos)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local destVec = typeof(destPos) == "CFrame" and destPos.Position or destPos
    -- Root is unanchored in PreSimulation window — CFrame sticks
    pcall(function() root.CFrame = CFrame.new(destVec) end)
end


-- Feature state table
local Features = {
    Aimbot=false, SilentAim=false, TriggerBot=false, InfiniteAmmo=false,
    NoRecoil=false, RapidFire=false, Wallbang=false, ESPEnabled=false,
    BoxESP=false, NameESP=false, HealthESP=false, Tracers=false,
    Chams=false, FullBright=false, XRay=false, SpeedHack=false,
    InfiniteJump=false, FlyEnabled=false, NoClip=false, GodMode=false,
    AntiAFK=false, SpinBot=false, Rainbow=false, AutoClicker=false,
    AntiCheatBypass=false,
}


-- ── Root GUI ──────────────────────────────────────────────────────
local gui = Instance.new("ScreenGui")
gui.Name = "PercHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")


local blur = Instance.new("BlurEffect")
blur.Size = 12; blur.Enabled = false; blur.Parent = Lighting


-- ── 5-Second Intro ────────────────────────────────────────────────
local intro = Instance.new("Frame")
intro.Name = "Intro"
intro.Size = UDim2.new(1,0,1,0)
intro.BackgroundColor3 = Color3.fromRGB(4,10,4)
intro.BorderSizePixel = 0
intro.ZIndex = 100
intro.Parent = gui


local introPillBg = Instance.new("Frame")
introPillBg.Size = UDim2.new(0,80,0,80)
introPillBg.Position = UDim2.new(0.5,-40,0.42,-50)
introPillBg.BackgroundColor3 = Color3.fromRGB(20,255,80)
introPillBg.BorderSizePixel = 0
introPillBg.ZIndex = 101
introPillBg.Parent = intro
local _ipc = Instance.new("UICorner"); _ipc.CornerRadius=UDim.new(0,16); _ipc.Parent=introPillBg


local introPillLabel = Instance.new("TextLabel")
introPillLabel.Size = UDim2.new(1,0,1,0)
introPillLabel.BackgroundTransparency = 1
introPillLabel.Font = Enum.Font.GothamBlack
introPillLabel.TextSize = 42
introPillLabel.Text = "P"
introPillLabel.TextColor3 = Color3.fromRGB(6,10,4)
introPillLabel.ZIndex = 102
introPillLabel.Parent = introPillBg


local introLabel = Instance.new("TextLabel")
introLabel.Size = UDim2.new(1,0,0,50)
introLabel.Position = UDim2.new(0,0,0.42,42)
introLabel.BackgroundTransparency = 1
introLabel.Font = Enum.Font.GothamBlack
introLabel.TextScaled = true
introLabel.Text = "PERC.HUB"
introLabel.TextColor3 = Color3.fromRGB(20,255,80)
introLabel.ZIndex = 101
introLabel.Parent = intro


local introSub = Instance.new("TextLabel")
introSub.Size = UDim2.new(1,0,0,24)
introSub.Position = UDim2.new(0,0,0.42,100)
introSub.BackgroundTransparency = 1
introSub.Font = Enum.Font.GothamBold
introSub.TextSize = 13
introSub.Text = "Tha Bronx 3  •  Loading."
introSub.TextColor3 = Color3.fromRGB(120,230,120)
introSub.ZIndex = 101
introSub.Parent = intro


-- Ring pulse
local introRing = Instance.new("Frame")
introRing.Size = UDim2.new(0,110,0,110)
introRing.Position = UDim2.new(0.5,-55,0.42,-65)
introRing.BackgroundTransparency = 1
introRing.BorderSizePixel = 0
introRing.ZIndex = 100
introRing.Parent = intro
local introRingStroke = Instance.new("UIStroke")
introRingStroke.Color = Color3.fromRGB(20,255,80)
introRingStroke.Thickness = 2
introRingStroke.Parent = introRing
local introRingCorner = Instance.new("UICorner")
introRingCorner.CornerRadius = UDim.new(1,0)
introRingCorner.Parent = introRing


-- Song (parented to intro — stops when intro is destroyed)
local introSound = Instance.new("Sound")
introSound.SoundId = "rbxassetid://128040436953237"
introSound.Volume = 0.7
introSound.RollOffMaxDistance = 0
introSound.Looped = false
introSound.Parent = intro
pcall(function() introSound:Play() end)


-- Pulsing loading dots
local dotStates = {"Loading.", "Loading..", "Loading...", "Tha Bronx 3  •  v4.0"}
local dotIdx = 0
task.spawn(function()
    while intro and intro.Parent do
        dotIdx = (dotIdx % #dotStates) + 1
        if introSub and introSub.Parent then introSub.Text = dotStates[dotIdx] end
        task.wait(0.6)
    end
end)


local introConn = RunService.RenderStepped:Connect(function()
    introRingStroke.Color = Color3.fromHSV(0.33, 0.8, 0.8 + math.sin(tick()*3)*0.2)
    if introPillBg and introPillBg.Parent then
        local pulse = 0.9 + math.sin(tick()*2)*0.1
        introPillBg.BackgroundColor3 = Color3.fromRGB(
            math.floor(20*pulse), math.floor(255*pulse), math.floor(80*pulse))
    end
end)


-- 5 second intro
task.delay(5.0, function()
    tween(intro, {BackgroundTransparency = 1}, 0.8):Play()
    pcall(function() tween(introSound, {Volume = 0}, 0.8):Play() end)
    task.wait(0.85)
    introConn:Disconnect()
    pcall(function() introSound:Stop() end)
    intro:Destroy()
end)


-- ── Main Window ────────────────────────────────────────────────────
local Main = Instance.new("Frame")
Main.Name = "MainWindow"
Main.Size = UDim2.new(0,820,0,720)
Main.Position = UDim2.new(0.5,-410,0.5,-360)
Main.BackgroundColor3 = Color3.fromRGB(10,16,10)
Main.BackgroundTransparency = 0.1
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Active = true
Main.Draggable = true
Main.Parent = gui


local bgImage = Instance.new("ImageLabel")
bgImage.Size = UDim2.new(1,0,1,0)
bgImage.BackgroundTransparency = 1
bgImage.Image = "rbxassetid://7546974982"
bgImage.ImageTransparency = 0.82
bgImage.ScaleType = Enum.ScaleType.Crop
bgImage.ZIndex = 0
bgImage.Parent = Main


local stroke = Instance.new("UIStroke")
stroke.Thickness = 2.4
stroke.Color = Color3.fromRGB(20,220,60)
stroke.Parent = Main


local Nav = Instance.new("Frame")
Nav.Size = UDim2.new(0,200,1,-50)
Nav.Position = UDim2.new(0,10,0,40)
Nav.BackgroundColor3 = Color3.fromRGB(6,14,6)
Nav.BorderSizePixel = 0
Nav.Parent = Main


local Content = Instance.new("Frame")
Content.Size = UDim2.new(1,-230,1,-56)
Content.Position = UDim2.new(0,218,0,44)
Content.BackgroundTransparency = 1
Content.ClipsDescendants = true
Content.Parent = Main


local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1,-24,0,30)
titleLabel.Position = UDim2.new(0,12,0,6)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 21
titleLabel.Text = "PERC.HUB  •  Tha Bronx 3"
titleLabel.TextColor3 = Color3.fromRGB(30,255,90)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = Main


local subtitleLabel = Instance.new("TextLabel")
subtitleLabel.Size = UDim2.new(1,-24,0,18)
subtitleLabel.Position = UDim2.new(0,12,0,32)
subtitleLabel.BackgroundTransparency = 1
subtitleLabel.Font = Enum.Font.Gotham
subtitleLabel.TextSize = 13
subtitleLabel.Text = "Made by Percolization  •  discord.gg/EaSnuqU3  |  RightControl = Toggle UI  |  V = Cycle Crosshair  |  RightAlt = Toggle Crosshair"
subtitleLabel.TextColor3 = Color3.fromRGB(160,230,160)
subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
subtitleLabel.Parent = Main


-- ── Notification ──────────────────────────────────────────────────
local function Notify(msg)
    local notif = Instance.new("Frame")
    notif.Size = UDim2.new(0,340,0,52)
    notif.Position = UDim2.new(1,-360,0,20)
    notif.BackgroundColor3 = Color3.fromRGB(12,12,20)
    notif.BorderSizePixel = 0
    notif.ZIndex = 10
    notif.Parent = gui
    local ns = Instance.new("UIStroke"); ns.Color=Color3.fromRGB(20,220,60); ns.Thickness=1.5; ns.Parent=notif
    local nc = Instance.new("UICorner"); nc.CornerRadius=UDim.new(0,8); nc.Parent=notif
    local nAccent = Instance.new("Frame")
    nAccent.Size = UDim2.new(0,3,1,-12); nAccent.Position=UDim2.new(0,8,0,6)
    nAccent.BackgroundColor3=Color3.fromRGB(20,255,80); nAccent.BorderSizePixel=0; nAccent.ZIndex=11; nAccent.Parent=notif
    local nac = Instance.new("UICorner"); nac.CornerRadius=UDim.new(1,0); nac.Parent=nAccent
    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(1,-22,1,-8); txt.Position=UDim2.new(0,18,0,4)
    txt.BackgroundTransparency=1; txt.Font=Enum.Font.GothamBold; txt.TextSize=11
    txt.Text=msg; txt.TextColor3=Color3.fromRGB(180,255,180)
    txt.TextXAlignment=Enum.TextXAlignment.Left; txt.TextWrapped=true; txt.ZIndex=11; txt.Parent=notif
    tween(notif,{Position=UDim2.new(1,-360,0,40)},0.28,Enum.EasingStyle.Back,Enum.EasingDirection.Out):Play()
    task.delay(2.8,function()
        tween(notif,{Position=UDim2.new(1,-360,0,8)},0.28):Play()
        task.wait(0.35); notif:Destroy()
    end)
end


-- ── Pages setup ───────────────────────────────────────────────────
local pageNames = {"Player","Combat","Visuals","Teleports","ThaBronx3","Victims","Misc","Settings","Credits"}
local pageFrames = {}
local navButtons = {}


local function makeNavButton(name, yPos)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1,-20,0,40)
    b.Position = UDim2.new(0,10,0,yPos)
    b.BackgroundColor3 = Color3.fromRGB(8,22,8)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextColor3 = Color3.fromRGB(180,255,180)
    b.TextSize = 14
    b.Text = "  "..name
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = Nav
    local gs = Instance.new("UIStroke"); gs.Color=Color3.fromRGB(20,200,50); gs.Thickness=1.4; gs.Parent=b
    b.MouseEnter:Connect(function()
        tween(gs,{Color=Color3.fromHSV((tick()%5)/5,1,1)},0.15):Play()
        tween(b,{BackgroundColor3=Color3.fromRGB(14,36,14)},0.15):Play()
    end)
    b.MouseLeave:Connect(function()
        if _G.PercHubActiveNav ~= b then
            tween(gs,{Color=Color3.fromRGB(20,200,50)},0.15):Play()
            tween(b,{BackgroundColor3=Color3.fromRGB(8,22,8)},0.15):Play()
        end
    end)
    return b
end


for i, name in ipairs(pageNames) do
    local nb = makeNavButton(name, 10+(i-1)*48)
    navButtons[name] = nb
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1,0,1,0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 5
    page.ScrollBarImageColor3 = Color3.fromRGB(20,200,60)
    page.CanvasSize = UDim2.new(0,0,0,1400)
    page.Visible = false
    page.Parent = Content
    pageFrames[name] = page
    nb.MouseButton1Click:Connect(function()
        for _, v in pairs(pageFrames) do v.Visible=false end
        for _, btn in pairs(navButtons) do
            tween(btn,{BackgroundColor3=Color3.fromRGB(8,22,8)},0.12):Play()
        end
        page.Visible = true
        _G.PercHubActiveNav = nb
        tween(nb,{BackgroundColor3=Color3.fromRGB(10,80,20)},0.12):Play()
    end)
end


pageFrames["Player"].Visible = true
navButtons["Player"].BackgroundColor3 = Color3.fromRGB(10,80,20)
_G.PercHubActiveNav = navButtons["Player"]


-- ── Helpers ───────────────────────────────────────────────────────
local function makeSectionHeader(parent, text, yPos)
    local hdr = Instance.new("TextLabel")
    hdr.Size = UDim2.new(1,-20,0,22)
    hdr.Position = UDim2.new(0,10,0,yPos)
    hdr.BackgroundColor3 = Color3.fromRGB(0,140,40)
    hdr.BackgroundTransparency = 0.6
    hdr.BorderSizePixel = 0
    hdr.Font = Enum.Font.GothamBlack
    hdr.TextSize = 13
    hdr.Text = "  "..string.upper(text)
    hdr.TextColor3 = Color3.fromRGB(220,255,220)
    hdr.TextXAlignment = Enum.TextXAlignment.Left
    hdr.Parent = parent
    return hdr
end


local function makeToggle(parent, labelText, yPos, defaultOn, callback)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1,-20,0,36)
    row.Position = UDim2.new(0,10,0,yPos)
    row.BackgroundColor3 = Color3.fromRGB(13,20,13)
    row.BorderSizePixel = 0
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = parent
    local rc = Instance.new("UICorner"); rc.CornerRadius=UDim.new(0,8); rc.Parent=row
    local rs = Instance.new("UIStroke"); rs.Color=Color3.fromRGB(22,50,22); rs.Thickness=0.8; rs.Parent=row
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1,-70,1,0); lbl.Position=UDim2.new(0,12,0,0)
    lbl.BackgroundTransparency=1; lbl.Font=Enum.Font.GothamBold; lbl.TextSize=12
    lbl.Text=labelText; lbl.TextColor3=Color3.fromRGB(160,230,160)
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.Parent=row
    local track = Instance.new("Frame")
    track.Size=UDim2.new(0,38,0,20); track.Position=UDim2.new(1,-50,0.5,-10)
    track.BackgroundColor3=defaultOn and Color3.fromRGB(20,200,60) or Color3.fromRGB(30,40,30)
    track.BorderSizePixel=0; track.Parent=row
    local trc = Instance.new("UICorner"); trc.CornerRadius=UDim.new(1,0); trc.Parent=track
    local thumb = Instance.new("Frame")
    thumb.Size=UDim2.new(0,14,0,14)
    thumb.Position=defaultOn and UDim2.new(1,-17,0.5,-7) or UDim2.new(0,3,0.5,-7)
    thumb.BackgroundColor3=Color3.fromRGB(255,255,255); thumb.BorderSizePixel=0; thumb.Parent=track
    local thc = Instance.new("UICorner"); thc.CornerRadius=UDim.new(1,0); thc.Parent=thumb
    local on = defaultOn or false
    row.MouseButton1Click:Connect(function()
        on = not on
        tween(track,{BackgroundColor3=on and Color3.fromRGB(20,200,60) or Color3.fromRGB(30,40,30)},0.18):Play()
        tween(thumb,{Position=on and UDim2.new(1,-17,0.5,-7) or UDim2.new(0,3,0.5,-7)},0.18):Play()
        if callback then callback(on) end
    end)
    return {frame=row, getState=function() return on end, btn=row}
end


local function makeSlider(parent, labelText, min, max, default, yPos, callback)
    local wrap = Instance.new("Frame")
    wrap.Size=UDim2.new(1,-20,0,52); wrap.Position=UDim2.new(0,10,0,yPos)
    wrap.BackgroundColor3=Color3.fromRGB(13,20,13); wrap.BorderSizePixel=0; wrap.Parent=parent
    local wc = Instance.new("UICorner"); wc.CornerRadius=UDim.new(0,8); wc.Parent=wrap
    local lbl = Instance.new("TextLabel")
    lbl.Size=UDim2.new(1,-10,0,20); lbl.Position=UDim2.new(0,8,0,4)
    lbl.BackgroundTransparency=1; lbl.Font=Enum.Font.GothamBold; lbl.TextSize=12
    lbl.Text=labelText.." : "..tostring(default); lbl.TextColor3=Color3.fromRGB(160,230,160)
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.Parent=wrap
    local bar = Instance.new("Frame")
    bar.Size=UDim2.new(1,-16,0,8); bar.Position=UDim2.new(0,8,0,30)
    bar.BackgroundColor3=Color3.fromRGB(20,35,20); bar.BorderSizePixel=0; bar.Parent=wrap
    local barc = Instance.new("UICorner"); barc.CornerRadius=UDim.new(1,0); barc.Parent=bar
    local fill = Instance.new("Frame")
    local pct = (default-min)/(max-min)
    fill.Size=UDim2.new(pct,0,1,0); fill.BackgroundColor3=Color3.fromRGB(20,200,60)
    fill.BorderSizePixel=0; fill.Parent=bar
    local fillc = Instance.new("UICorner"); fillc.CornerRadius=UDim.new(1,0); fillc.Parent=fill
    local thumb = Instance.new("Frame")
    thumb.Size=UDim2.new(0,14,0,14); thumb.AnchorPoint=Vector2.new(0.5,0.5)
    thumb.Position=UDim2.new(pct,0,0.5,0); thumb.BackgroundColor3=Color3.fromRGB(180,255,180)
    thumb.BorderSizePixel=0; thumb.Parent=bar
    local thumbc = Instance.new("UICorner"); thumbc.CornerRadius=UDim.new(1,0); thumbc.Parent=thumb
    local currentVal = default; local dragging = false
    local function setFromX(x)
        local pos = (x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X
        pos = clamp(pos,0,1)
        fill.Size=UDim2.new(pos,0,1,0); thumb.Position=UDim2.new(pos,0,0.5,0)
        local val = math.floor(min+(max-min)*pos)
        lbl.Text=labelText.." : "..val; currentVal=val
        if callback then callback(val) end
    end
    bar.InputBegan:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 then setFromX(inp.Position.X); dragging=true end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType==Enum.UserInputType.MouseMovement then setFromX(inp.Position.X) end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end
    end)
    return {frame=wrap, getValue=function() return currentVal end,
        setValue=function(v) v=clamp(v,min,max); local pos=(v-min)/(max-min)
            fill.Size=UDim2.new(pos,0,1,0); thumb.Position=UDim2.new(pos,0,0.5,0)
            lbl.Text=labelText.." : "..math.floor(v); currentVal=v end}
end


-- ============================================================
-- PAGE: PLAYER
-- ============================================================
do
    local page = pageFrames["Player"]; local y = 8
    makeSectionHeader(page,"Movement",y); y=y+28
    Features.WalkSpeedValue = 16
    local walkSlider = makeSlider(page,"WalkSpeed",16,300,16,y,function(v)
        Features.WalkSpeedValue=v
        if Features.SpeedHack then
            local char=LocalPlayer.Character; local hum=char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed=v end
        end
    end); y=y+58
    local jumpSlider = makeSlider(page,"JumpPower",30,300,50,y,function(v)
        local char=LocalPlayer.Character; local hum=char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower=v end
    end); y=y+58
    makeToggle(page,"Speed Hack",y,false,function(v)
        Features.SpeedHack=v
        local char=LocalPlayer.Character; local hum=char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed=v and Features.WalkSpeedValue or 16 end
        Notify("Speed Hack "..(v and ("ON — "..Features.WalkSpeedValue.." st/s") or "OFF"))
    end); y=y+40
    RunService.Heartbeat:Connect(function()
        if Features.SpeedHack then
            local char=LocalPlayer.Character; local hum=char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.WalkSpeed~=Features.WalkSpeedValue then hum.WalkSpeed=Features.WalkSpeedValue end
        end
    end)
    makeToggle(page,"Infinite Jump",y,false,function(v) Features.InfiniteJump=v end); y=y+40
    makeToggle(page,"NoClip",y,false,function(v) Features.NoClip=v; Notify("NoClip "..(v and "enabled" or "disabled")) end); y=y+40
    y=y+8; makeSectionHeader(page,"Flight",y); y=y+28
    local flySlider=makeSlider(page,"Fly Speed",20,300,60,y); y=y+58
    local BV,BG
    makeToggle(page,"Fly",y,false,function(v)
        Features.FlyEnabled=v
        local char=LocalPlayer.Character; if not char then return end
        local root=char:FindFirstChild("HumanoidRootPart"); if not root then return end
        if v then
            BV=Instance.new("BodyVelocity",root); BV.MaxForce=Vector3.new(9e9,9e9,9e9)
            BG=Instance.new("BodyGyro",root); BG.MaxTorque=Vector3.new(9e9,9e9,9e9)
            Notify("Fly enabled")
        else
            if BV then BV:Destroy(); BV=nil end; if BG then BG:Destroy(); BG=nil end
            Notify("Fly disabled")
        end
    end); y=y+40
    y=y+8; makeSectionHeader(page,"Player Modifications",y); y=y+28
    makeToggle(page,"God Mode",y,false,function(v) Features.GodMode=v; Notify("God Mode "..(v and "ON" or "OFF")) end); y=y+40
    makeToggle(page,"Anti AFK",y,false,function(v)
        Features.AntiAFK=v
        if v then LocalPlayer.Idled:Connect(function()
            if Features.AntiAFK then
                local vjs=game:GetService("VirtualUser")
                vjs:Button2Down(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
                task.wait(0.1); vjs:Button2Up(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
            end
        end) end
        Notify("Anti-AFK "..(v and "ON" or "OFF"))
    end); y=y+40
    RunService:BindToRenderStep("PercHubFly",Enum.RenderPriority.Camera.Value+1,function()
        if Features.FlyEnabled and BV and BG then
            local cam=workspace.CurrentCamera; BG.CFrame=cam.CFrame
            BV.Velocity=cam.CFrame.LookVector*flySlider.getValue()
        end
    end)
    RunService.Stepped:Connect(function()
        if Features.NoClip then
            local char=LocalPlayer.Character
            if char then for _,p in pairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide=false end
            end end
        end
    end)
    UserInputService.JumpRequest:Connect(function()
        if Features.InfiniteJump then
            local char=LocalPlayer.Character
            if char then local hum=char:FindFirstChildOfClass("Humanoid")
                if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
            end
        end
    end)
end


-- ============================================================
-- PAGE: COMBAT
-- ============================================================
do
    local page=pageFrames["Combat"]; local y=8


    -- ── Aimbot State ─────────────────────────────────────────
    local aimbotActive=false
    local silentAimActive=false
    local aimbotFOV=120
    local aimbotSmooth=5
    local aimbotConn=nil
    local aimbotTarget=nil


    -- Find the closest player in FOV
    local function getAimbotTarget()
        local cam=workspace.CurrentCamera
        local screenCenter=Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
        local char=LocalPlayer.Character
        local myRoot=char and char:FindFirstChild("HumanoidRootPart")
        local best,bestDist=nil,math.huge


        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer and p.Character then
                local pc=p.Character
                local hum=pc:FindFirstChildOfClass("Humanoid")
                local head=pc:FindFirstChild("Head") or pc:FindFirstChild("HumanoidRootPart")
                if head and hum and hum.Health>0 then
                    local screenPos,onScreen=cam:WorldToViewportPoint(head.Position)
                    if onScreen then
                        local dist=(Vector2.new(screenPos.X,screenPos.Y)-screenCenter).Magnitude
                        if dist<aimbotFOV and dist<bestDist then
                            bestDist=dist; best=p
                        end
                    end
                end
            end
        end
        return best
    end


    -- FOV indicator using ScreenGui frame (works in all executors)
    local fovFrame=nil
    local fovCircle=nil  -- kept as nil, unused
    local function updateFOVCircle(show)
        if fovFrame and fovFrame.Parent then fovFrame:Destroy(); fovFrame=nil end
        if not show then return end
        -- Create a square frame that approximates a circle indicator
        local cam=workspace.CurrentCamera
        local cx=cam.ViewportSize.X/2; local cy=cam.ViewportSize.Y/2
        local sz=aimbotFOV*2
        fovFrame=Instance.new("Frame")
        fovFrame.Size=UDim2.new(0,sz,0,sz)
        fovFrame.Position=UDim2.new(0,cx-aimbotFOV,0,cy-aimbotFOV)
        fovFrame.BackgroundTransparency=1
        fovFrame.BorderSizePixel=0
        fovFrame.ZIndex=20
        fovFrame.Parent=gui
        local fc=Instance.new("UICorner"); fc.CornerRadius=UDim.new(1,0); fc.Parent=fovFrame
        local fs=Instance.new("UIStroke"); fs.Color=Color3.fromRGB(80,255,100)
        fs.Thickness=1.5; fs.Transparency=0.3; fs.Parent=fovFrame
        -- Update size when FOV changes
        RunService.RenderStepped:Connect(function()
            if not fovFrame or not fovFrame.Parent then return end
            local cam2=workspace.CurrentCamera
            local cx2=cam2.ViewportSize.X/2; local cy2=cam2.ViewportSize.Y/2
            local sz2=aimbotFOV*2
            fovFrame.Size=UDim2.new(0,sz2,0,sz2)
            fovFrame.Position=UDim2.new(0,cx2-aimbotFOV,0,cy2-aimbotFOV)
        end)
    end


    -- Start/stop aimbot loop
    local function startAimbot()
        if aimbotConn then aimbotConn:Disconnect() end
        aimbotConn=RunService.RenderStepped:Connect(function()
            if not aimbotActive then return end
            local cam=workspace.CurrentCamera
            aimbotTarget=getAimbotTarget()
            if not aimbotTarget or not aimbotTarget.Character then return end
            local head=aimbotTarget.Character:FindFirstChild("Head") or aimbotTarget.Character:FindFirstChild("HumanoidRootPart")
            if not head then return end
            -- Smooth aim: lerp camera CFrame toward target
            local targetCF=CFrame.lookAt(cam.CFrame.Position, head.Position)
            local smooth=math.max(1,aimbotSmooth)
            cam.CFrame=cam.CFrame:Lerp(targetCF, 1/smooth)
            -- FOV frame updates via its own RenderStepped connection
        end)
    end


    makeSectionHeader(page,"Aimbot Features",y); y=y+28


    -- FOV slider
    local fovSlider=makeSlider(page,"FOV",10,400,120,y,function(v)
        aimbotFOV=v
        -- fovFrame auto-updates via RenderStepped
    end); y=y+58


    local smoothSlider=makeSlider(page,"Smoothness (1=instant, 20=slow)",1,20,5,y,function(v)
        aimbotSmooth=v
    end); y=y+58


    makeToggle(page,"Aimbot (locks to nearest in FOV)",y,false,function(v)
        aimbotActive=v
        Features.Aimbot=v
        if v then
            startAimbot()
            updateFOVCircle(true)
            Notify("Aimbot ON — smoothness "..aimbotSmooth)
        else
            if aimbotConn then aimbotConn:Disconnect(); aimbotConn=nil end
            updateFOVCircle(false)
            aimbotTarget=nil
            Notify("Aimbot OFF")
        end
    end); y=y+40


    makeToggle(page,"Show FOV Circle",y,false,function(v)
        updateFOVCircle(v)
        Notify("FOV Circle "..(v and "ON" or "OFF"))
    end); y=y+40


    -- Silent aim: redirect bullet via camera override on shoot
    makeToggle(page,"Silent Aim (bullet goes to head)",y,false,function(v)
        silentAimActive=v
        Features.SilentAim=v
        if v then
            -- Hook: whenever mouse button 1 is pressed, snap camera to target head
            -- for that one frame so the bullet aims there
            if not _G.percSilentConn then
                _G.percSilentConn=UserInputService.InputBegan:Connect(function(inp,gp)
                    if gp then return end
                    if inp.UserInputType==Enum.UserInputType.MouseButton1 and silentAimActive then
                        local target=getAimbotTarget()
                        if target and target.Character then
                            local head=target.Character:FindFirstChild("Head") or target.Character:FindFirstChild("HumanoidRootPart")
                            if head then
                                local cam=workspace.CurrentCamera
                                local origCF=cam.CFrame
                                cam.CFrame=CFrame.lookAt(origCF.Position, head.Position)
                                task.wait(0.05)
                                if not aimbotActive then cam.CFrame=origCF end
                            end
                        end
                    end
                end)
            end
            Notify("Silent Aim ON")
        else
            if _G.percSilentConn then _G.percSilentConn:Disconnect(); _G.percSilentConn=nil end
            Notify("Silent Aim OFF")
        end
    end); y=y+40


    makeToggle(page,"Trigger Bot (auto-click on target)",y,false,function(v)
        Features.TriggerBot=v
        if v then
            if not _G.percTriggerConn then
                _G.percTriggerConn=RunService.Heartbeat:Connect(function()
                    if not Features.TriggerBot then
                        _G.percTriggerConn:Disconnect(); _G.percTriggerConn=nil; return
                    end
                    local target=getAimbotTarget()
                    if target then
                        -- Simulate click
                        pcall(function()
                            local vim=game:GetService("VirtualInputManager")
                            vim:SendMouseButtonEvent(0,0,0,true,game,1)
                            task.wait(0.05)
                            vim:SendMouseButtonEvent(0,0,0,false,game,1)
                        end)
                    end
                end)
            end
            Notify("Trigger Bot ON")
        else
            if _G.percTriggerConn then _G.percTriggerConn:Disconnect(); _G.percTriggerConn=nil end
            Notify("Trigger Bot OFF")
        end
    end); y=y+40


    y=y+8; makeSectionHeader(page,"Weapon Modifications",y); y=y+28
    makeToggle(page,"Infinite Ammo",y,false,function(v)
        Features.InfiniteAmmo=v; Notify("Infinite Ammo "..(v and "ON" or "OFF"))
        if v then
            if not _G.percHubAmmoConn then
                _G.percHubAmmoConn=RunService.Heartbeat:Connect(function()
                    if not Features.InfiniteAmmo then _G.percHubAmmoConn:Disconnect(); _G.percHubAmmoConn=nil; return end
                    local function refillTool(tool)
                        for _,v2 in ipairs(tool:GetDescendants()) do
                            if v2:IsA("NumberValue") or v2:IsA("IntValue") then
                                local n=v2.Name:lower()
                                if n:find("ammo") or n:find("clip") or n:find("mag") or n:find("bullets") then
                                    if v2.Value<100 then v2.Value=999 end
                                end
                            end
                        end
                        -- Also patch ChangeMagAndAmmo remotes (confirmed in RS)
                        for _,d in ipairs(tool:GetDescendants()) do
                            if d:IsA("RemoteEvent") and d.Name=="ChangeMagAndAmmo" then
                                pcall(function() d:FireServer(999,999) end)
                            end
                        end
                    end
                    local char=LocalPlayer.Character
                    if char then for _,tool in ipairs(char:GetChildren()) do if tool:IsA("Tool") then refillTool(tool) end end end
                    for _,tool in ipairs(LocalPlayer.Backpack:GetChildren()) do if tool:IsA("Tool") then refillTool(tool) end end
                end)
            end
        else
            if _G.percHubAmmoConn then _G.percHubAmmoConn:Disconnect(); _G.percHubAmmoConn=nil end
        end
    end); y=y+40
    makeToggle(page,"No Recoil",y,false,function(v) Features.NoRecoil=v; Notify("No Recoil "..(v and "ON" or "OFF")) end); y=y+40
    makeToggle(page,"Rapid Fire",y,false,function(v) Features.RapidFire=v; Notify("Rapid Fire "..(v and "ON" or "OFF")) end); y=y+40
    makeSlider(page,"Hitbox Size",1,50,1,y,function(v) Features.HitboxSize=v end); y=y+58
end


-- ============================================================
-- PAGE: VISUALS
-- ============================================================
do
    local page=pageFrames["Visuals"]; local y=8
    makeSectionHeader(page,"ESP Features",y); y=y+28
    makeToggle(page,"ESP Master",y,false,function(v) Features.ESPEnabled=v end); y=y+40
    makeToggle(page,"Box ESP",y,false,function(v) Features.BoxESP=v end); y=y+40
    makeToggle(page,"Name ESP",y,false,function(v) Features.NameESP=v end); y=y+40
    makeToggle(page,"Health ESP",y,false,function(v) Features.HealthESP=v end); y=y+40
    makeToggle(page,"Tracers",y,false,function(v) Features.Tracers=v end); y=y+40
    makeToggle(page,"Chams",y,false,function(v) Features.Chams=v end); y=y+40
    y=y+8; makeSectionHeader(page,"Visual Modifications",y); y=y+28
    makeToggle(page,"Full Bright",y,false,function(v)
        Features.FullBright=v
        if v then Lighting.Brightness=2; Lighting.ClockTime=14; Lighting.FogEnd=100000; Lighting.GlobalShadows=false
        else Lighting.Brightness=1; Lighting.FogEnd=10000; Lighting.GlobalShadows=true end
        Notify("Full Bright "..(v and "ON" or "OFF"))
    end); y=y+40
    makeToggle(page,"Spin Bot",y,false,function(v) Features.SpinBot=v end); y=y+40
    makeToggle(page,"Rainbow Character",y,false,function(v) Features.Rainbow=v end); y=y+40
    makeSlider(page,"FOV Changer",70,120,70,y,function(v) workspace.CurrentCamera.FieldOfView=v end); y=y+58
    RunService.RenderStepped:Connect(function()
        if Features.SpinBot then
            local char=LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame=char.HumanoidRootPart.CFrame*CFrame.fromEulerAnglesXYZ(0,0.15,0)
            end
        end
        if Features.Rainbow then
            local hue=(tick()%5)/5; local char=LocalPlayer.Character
            if char then for _,p in pairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.Name~="HumanoidRootPart" then
                    pcall(function() p.Color=Color3.fromHSV(hue,1,1) end)
                end
            end end
        end
    end)
end


-- ============================================================
-- PAGE: TELEPORTS
-- ============================================================
do
    local page=pageFrames["Teleports"]
    -- All positions from live workspace scan — direct coords, no searching
    -- All positions confirmed from live workspace scan — direct coords
    local TB3_LOCS = {
        {name="Spawn",          pos=Vector3.new(-149,285,-1210)},
        {name="Tha Shop",       pos=Vector3.new(-1520,280,-987)},
        {name="Ice Fruit Sell", pos=Vector3.new(-68,292,-321)},
        {name="Pawn Shop",      pos=Vector3.new(-1050,259,-808)},
        {name="Bank",           pos=Vector3.new(-220,378,-1203)},
        {name="Market/Dealer",  pos=Vector3.new(-407,341,-570)},
        {name="Gun Shop",       pos=Vector3.new(-210,290,-807)},
        {name="Tattoo",         pos=Vector3.new(-665,260,-456)},
        {name="Car Dealer",     pos=Vector3.new(-398,260,-1241)},
        {name="Car Seller",     pos=Vector3.new(-1420,260,2785)},
        {name="Lemon Seller",   pos=Vector3.new(-1425,258,2032)},
        {name="Police Station", pos=Vector3.new(-1443,261,-3151)},
        {name="Hospital",       pos=Vector3.new(-1590,260,15)},
        {name="Construction",   pos=Vector3.new(-1726,376,-1172)},
        {name="Deli Job",       pos=Vector3.new(-752,261,-681)},
        {name="Truck Spawner",  pos=Vector3.new(-1569,265,-1175)},
        {name="Drip Store",     pos=Vector3.new(-589,260,-1006)},
        {name="Soda Machine",   pos=Vector3.new(-1294,261,-3004)},
        {name="Vault",          pos=Vector3.new(-196,382,-1216)},
        {name="Rice Job",       pos=Vector3.new(-388,261,-575)},
        {name="Penthouse",      pos=Vector3.new(68411,52963,-724)},
        {name="Studio",         pos=Vector3.new(93376,14489,565)},
        {name="Stash House",    pos=Vector3.new(-189,284,-552)},
        {name="Apartment",      pos=Vector3.new(-1033,264,-481)},
    }
   makeSectionHeader(page,"TB3 Locations (Real Coords)",8)
local locY=36
local bW,bH,padX,padY,maxCols=160,30,8,6,3
for i,loc in ipairs(TB3_LOCS) do
        local col=(i-1)%maxCols; local row=math.floor((i-1)/maxCols)
        local btn=Instance.new("TextButton")
        btn.Size=UDim2.new(0,bW,0,bH)
        btn.Position=UDim2.new(0,10+col*(bW+padX),0,locY+row*(bH+padY))
        btn.BackgroundColor3=Color3.fromRGB(10,22,10); btn.BorderSizePixel=0
        btn.Font=Enum.Font.GothamBold; btn.TextSize=11
        btn.TextColor3=Color3.fromRGB(80,255,100); btn.Text=loc.name; btn.Parent=page
        local _lbc=Instance.new("UICorner"); _lbc.CornerRadius=UDim.new(0,5); _lbc.Parent=btn
        btn.MouseEnter:Connect(function() tween(btn,{BackgroundColor3=Color3.fromRGB(16,40,16)},0.12):Play() end)
        btn.MouseLeave:Connect(function() tween(btn,{BackgroundColor3=Color3.fromRGB(10,22,10)},0.12):Play() end)
        btn.MouseButton1Click:Connect(function()
            noClipTp(loc.pos)
            Notify("TP → "..loc.name)
        end)
    end
    local numRows=math.ceil(#TB3_LOCS/maxCols)
    local y=locY+numRows*(bH+padY)+16


    makeSectionHeader(page,"Teleport to Player",y); y=y+28
    local tpStatusFrame=Instance.new("Frame")
    tpStatusFrame.Size=UDim2.new(1,-20,0,32); tpStatusFrame.Position=UDim2.new(0,10,0,y)
    tpStatusFrame.BackgroundColor3=Color3.fromRGB(14,14,22); tpStatusFrame.BorderSizePixel=0; tpStatusFrame.Parent=page
    local _tpsc=Instance.new("UICorner"); _tpsc.CornerRadius=UDim.new(0,5); _tpsc.Parent=tpStatusFrame
    local selectedPlayerLabel=Instance.new("TextLabel")
    selectedPlayerLabel.Size=UDim2.new(1,-10,1,0); selectedPlayerLabel.Position=UDim2.new(0,8,0,0)
    selectedPlayerLabel.BackgroundTransparency=1; selectedPlayerLabel.Font=Enum.Font.GothamSemibold
    selectedPlayerLabel.TextSize=13; selectedPlayerLabel.Text="Select a player below..."
    selectedPlayerLabel.TextColor3=Color3.fromRGB(180,255,180)
    selectedPlayerLabel.TextXAlignment=Enum.TextXAlignment.Left
    selectedPlayerLabel.TextYAlignment=Enum.TextYAlignment.Center; selectedPlayerLabel.Parent=tpStatusFrame
    y=y+38
    local playerListFrame=Instance.new("Frame")
    playerListFrame.Size=UDim2.new(1,-20,0,160); playerListFrame.Position=UDim2.new(0,10,0,y)
    playerListFrame.BackgroundColor3=Color3.fromRGB(12,20,12); playerListFrame.BorderSizePixel=0
    playerListFrame.ClipsDescendants=true; playerListFrame.Parent=page
    local _plfc=Instance.new("UICorner"); _plfc.CornerRadius=UDim.new(0,5); _plfc.Parent=playerListFrame
    local _plfs=Instance.new("UIStroke"); _plfs.Color=Color3.fromRGB(20,100,40); _plfs.Thickness=1; _plfs.Parent=playerListFrame
    y=y+166
    local selectedPlayer=nil; local playerBtns={}
    local function refreshPlayerHighlights()
        for _,pb in pairs(playerBtns) do
            if pb and pb.Parent then
                pb.BackgroundColor3=(selectedPlayer and pb.Name=="pBtn_"..selectedPlayer.Name)
                    and Color3.fromRGB(10,80,20) or Color3.fromRGB(18,28,18)
            end
        end
    end
    local function refreshPlayerList()
        for _,c in pairs(playerListFrame:GetChildren()) do c:Destroy() end
        playerBtns={}; local py=4
        for _,p in pairs(Players:GetPlayers()) do
            if p~=LocalPlayer then
                local pb=Instance.new("TextButton")
                pb.Size=UDim2.new(1,-8,0,28); pb.Position=UDim2.new(0,4,0,py)
                pb.BorderSizePixel=0; pb.Font=Enum.Font.GothamSemibold; pb.TextSize=13
                pb.TextColor3=Color3.fromRGB(180,255,180); pb.Text="  "..p.Name
                pb.TextXAlignment=Enum.TextXAlignment.Left
                pb.BackgroundColor3=Color3.fromRGB(18,28,18); pb.Name="pBtn_"..p.Name; pb.Parent=playerListFrame
                table.insert(playerBtns,pb)
                pb.MouseButton1Click:Connect(function()
                    selectedPlayer=p; selectedPlayerLabel.Text="Selected: "..p.Name; refreshPlayerHighlights()
                end)
                py=py+32
            end
        end
    end
    refreshPlayerList()
    task.spawn(function() while task.wait(5) do refreshPlayerList(); refreshPlayerHighlights() end end)
    local btnRow=Instance.new("Frame"); btnRow.Size=UDim2.new(1,-20,0,34); btnRow.Position=UDim2.new(0,10,0,y)
    btnRow.BackgroundTransparency=1; btnRow.Parent=page; y=y+40
    local tpBtn=Instance.new("TextButton")
    tpBtn.Size=UDim2.new(0,160,0,30); tpBtn.Position=UDim2.new(0,0,0,2)
    tpBtn.BackgroundColor3=Color3.fromRGB(0,120,60); tpBtn.BorderSizePixel=0
    tpBtn.Font=Enum.Font.GothamBlack; tpBtn.TextSize=12
    tpBtn.TextColor3=Color3.fromRGB(220,255,220); tpBtn.Text="Teleport to Player"; tpBtn.Parent=btnRow
    local _tpbc=Instance.new("UICorner"); _tpbc.CornerRadius=UDim.new(0,6); _tpbc.Parent=tpBtn
    local refreshBtn=Instance.new("TextButton")
    refreshBtn.Size=UDim2.new(0,90,0,30); refreshBtn.Position=UDim2.new(0,168,0,2)
    refreshBtn.BackgroundColor3=Color3.fromRGB(20,40,20); refreshBtn.BorderSizePixel=0
    refreshBtn.Font=Enum.Font.GothamBold; refreshBtn.TextSize=11
    refreshBtn.TextColor3=Color3.fromRGB(180,255,180); refreshBtn.Text="Refresh List"; refreshBtn.Parent=btnRow
    local _rfbc=Instance.new("UICorner"); _rfbc.CornerRadius=UDim.new(0,6); _rfbc.Parent=refreshBtn
    tpBtn.MouseButton1Click:Connect(function()
        if not selectedPlayer then Notify("Select a player first!"); return end
        local targetChar=selectedPlayer.Character; local targetRoot=targetChar and targetChar:FindFirstChild("HumanoidRootPart")
        if not targetRoot then Notify(selectedPlayer.Name.." has no character"); return end
        noClipTp(targetRoot.Position+Vector3.new(2,0,2)); Notify("Teleported to "..selectedPlayer.Name)
    end)
    refreshBtn.MouseButton1Click:Connect(function() refreshPlayerList(); refreshPlayerHighlights(); Notify("List refreshed") end)
    Players.PlayerRemoving:Connect(function(p)
        if selectedPlayer==p then selectedPlayer=nil; selectedPlayerLabel.Text="Select a player below..." end
    end)


    -- ── Auto Pick Up Dropped Tools (Instant Equip Technique) ────────
    makeSectionHeader(page,"Auto Pick Up Guns/Tools (Instant Equip)",y); y=y+28
    local pickupCountLabel=Instance.new("TextLabel")
    pickupCountLabel.Size=UDim2.new(1,-20,0,20); pickupCountLabel.Position=UDim2.new(0,10,0,y)
    pickupCountLabel.BackgroundTransparency=1; pickupCountLabel.Font=Enum.Font.GothamBold; pickupCountLabel.TextSize=11
    pickupCountLabel.TextColor3=Color3.fromRGB(100,220,120); pickupCountLabel.Text="Collected: 0 tools this session"
    pickupCountLabel.TextXAlignment=Enum.TextXAlignment.Left; pickupCountLabel.Parent=page; y=y+24
    local pickupActive=false; local pickupLoop=nil; local collectedCount=0
    makeToggle(page,"Auto Pick Up Dropped Guns/Tools",y,false,function(v)
        pickupActive=v
        if v then
            pickupLoop=task.spawn(function()
                -- InstantEquip technique: patch all tools before grabbing
                local function patchToolInstantEquip(tool)
                    pcall(function()
                        for _,d in ipairs(tool:GetDescendants()) do
                            local n=d.Name:lower()
                            if d:IsA("NumberValue") then
                                if n:find("equip") and n:find("delay") then d.Value=0
                                elseif n:find("equip") and n:find("speed") then d.Value=math.huge end
                            end
                        end
                        local config=tool:FindFirstChild("GunSettings") or tool:FindFirstChild("Config")
                        if config then
                            for _,v2 in ipairs(config:GetChildren()) do
                                if v2.Name:lower():find("equip") or v2.Name:lower():find("ready") then
                                    pcall(function() v2.Value=0 end)
                                end
                            end
                        end
                    end)
                end
                while pickupActive do
                    local char=LocalPlayer.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
                    if not root then task.wait(0.5); continue end
                    local hum=char:FindFirstChildOfClass("Humanoid")
                    local droppedTools={}
                    for _,obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("Tool") then
                            local isOwned=false
                            for _,pl in ipairs(Players:GetPlayers()) do
                                if obj.Parent==pl.Backpack or obj.Parent==pl.Character then isOwned=true; break end
                            end
                            if not isOwned then
                                local handle=obj:FindFirstChild("Handle") or obj:FindFirstChildOfClass("BasePart")
                                if handle then
                                    table.insert(droppedTools,{tool=obj,handle=handle,
                                        dist=(handle.Position-root.Position).Magnitude})
                                end
                            end
                        end
                    end
                    table.sort(droppedTools,function(a,b) return a.dist<b.dist end)
                    for _,entry in ipairs(droppedTools) do
                        if not pickupActive then break end
                        local tool=entry.tool; local handle=entry.handle
                        if not tool or not tool.Parent then continue end
                        if tool.Parent==LocalPlayer.Backpack then continue end
                        char=LocalPlayer.Character; root=char and char:FindFirstChild("HumanoidRootPart")
                        hum=char and char:FindFirstChildOfClass("Humanoid")
                        if not root or not hum then break end
                        patchToolInstantEquip(tool)
                        pcall(function() root.CFrame=CFrame.new(handle.Position+Vector3.new(0,2.5,0)) end)
                        task.wait(0.08)
                        pcall(function() hum:EquipTool(tool) end); task.wait(0.04)
                        if tool.Parent~=LocalPlayer.Backpack and tool.Parent~=char then
                            pcall(function() tool.Parent=LocalPlayer.Backpack end); task.wait(0.04)
                        end
                        if tool.Parent~=LocalPlayer.Backpack and tool.Parent~=char then
                            pcall(function() root.CFrame=CFrame.new(handle.Position+Vector3.new(0,0.5,0)) end)
                            task.wait(0.06); pcall(function() hum:EquipTool(tool) end)
                        end
                        if tool.Parent==LocalPlayer.Backpack or tool.Parent==char then
                            collectedCount=collectedCount+1
                            pickupCountLabel.Text="Collected: "..collectedCount.." tool(s)"
                        end
                        task.wait(0.12)
                    end
                    task.wait(0.4)
                end
            end)
            Notify("Auto pickup started")
        else
            if pickupLoop then pcall(function() task.cancel(pickupLoop) end); pickupLoop=nil end
            Notify("Auto pickup stopped")
        end
    end); y=y+40
    local resetPickupBtn=Instance.new("TextButton")
    resetPickupBtn.Size=UDim2.new(0,150,0,26); resetPickupBtn.Position=UDim2.new(0,10,0,y)
    resetPickupBtn.BackgroundColor3=Color3.fromRGB(14,28,14); resetPickupBtn.BorderSizePixel=0
    resetPickupBtn.Font=Enum.Font.GothamBold; resetPickupBtn.TextSize=11
    resetPickupBtn.TextColor3=Color3.fromRGB(160,255,160); resetPickupBtn.Text="Reset Counter"
    resetPickupBtn.Parent=page
    local _rpc=Instance.new("UICorner"); _rpc.CornerRadius=UDim.new(0,5); _rpc.Parent=resetPickupBtn
    resetPickupBtn.MouseButton1Click:Connect(function()
        collectedCount=0; pickupCountLabel.Text="Collected: 0 tools this session"
    end)
end


-- ============================================================
-- PAGE: THABRONX3
-- ============================================================
do
    local page=pageFrames["ThaBronx3"]; local y=8
    local tb3Earned=0


    local function tb3tpTo(pos) noClipTp(pos+Vector3.new(0,8,0)) end


    local function findPartNamed(name)
        local char=LocalPlayer.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
        local best,bestDist=nil,math.huge
        for _,obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Name==name then
                local d=root and (obj.Position-root.Position).Magnitude or 0
                if d<bestDist then bestDist=d; best=obj end
            end
        end
        return best
    end


    local function fireProx(part)
        if not part then return end
        local prox=part:FindFirstChildOfClass("ProximityPrompt")
        if prox then pcall(function() fireproximityprompt(prox) end) end
    end


    -- Status bar
    makeSectionHeader(page,"Tha Bronx 3  |  Ice Fruit Money",y); y=y+28
    local statusFrame=Instance.new("Frame")
    statusFrame.Size=UDim2.new(1,-20,0,40); statusFrame.Position=UDim2.new(0,10,0,y)
    statusFrame.BackgroundColor3=Color3.fromRGB(8,16,8); statusFrame.BorderSizePixel=0; statusFrame.Parent=page
    local _sfc=Instance.new("UICorner"); _sfc.CornerRadius=UDim.new(0,6); _sfc.Parent=statusFrame
    local _sfs=Instance.new("UIStroke"); _sfs.Color=Color3.fromRGB(0,200,80); _sfs.Thickness=1.2; _sfs.Parent=statusFrame
    local statusLbl=Instance.new("TextLabel")
    statusLbl.Size=UDim2.new(1,-10,1,0); statusLbl.Position=UDim2.new(0,8,0,0)
    statusLbl.BackgroundTransparency=1; statusLbl.Font=Enum.Font.GothamBold; statusLbl.TextSize=11
    statusLbl.TextColor3=Color3.fromRGB(80,255,100); statusLbl.TextXAlignment=Enum.TextXAlignment.Left
    statusLbl.TextYAlignment=Enum.TextYAlignment.Center; statusLbl.Text="Idle  |  $0 earned"; statusLbl.Parent=statusFrame
    y=y+48
    local function setStatus(s) statusLbl.Text=(s or "Idle").."  |  $"..tb3Earned.." earned" end


    -- ── Buy Items ────────────────────────────────────────────
    makeSectionHeader(page,"Buy Items (ExoticShopRemote)",y); y=y+28
    local TB3_ITEMS={"Ice-Fruit Cupz","Ice-Fruit Bag","FijiWater","FreshWater"}
    local RS=game:GetService("ReplicatedStorage")
    local function buyItem(itemName,qty)
        qty=qty or 1
        local sr=RS:FindFirstChild("ExoticShopRemote")
        if sr and sr:IsA("RemoteFunction") then
            pcall(function() sr:InvokeServer(itemName,qty) end)
            pcall(function() sr:InvokeServer(itemName) end)
        end
        local sr2=RS:FindFirstChild("ExoticShopRemote2")
        if sr2 and sr2:IsA("RemoteFunction") then
            pcall(function() sr2:InvokeServer(itemName,qty) end)
        end
        local br=RS:FindFirstChild("BuyItemRemote")
        if br and br:IsA("RemoteEvent") then
            pcall(function() br:FireServer(itemName,qty) end)
        end
        task.wait(0.2)
    end
    local function buyAllItems()
        setStatus("Buying via ExoticShopRemote...")
        for _,iname in ipairs(TB3_ITEMS) do
            setStatus("Buying "..iname.."..."); buyItem(iname,1)
        end
        setStatus("Done!"); Notify("Bought all 4 items!")
    end
    local buyBtn=Instance.new("TextButton")
    buyBtn.Size=UDim2.new(0,200,0,32); buyBtn.Position=UDim2.new(0,10,0,y)
    buyBtn.BackgroundColor3=Color3.fromRGB(10,60,10); buyBtn.BorderSizePixel=0
    buyBtn.Font=Enum.Font.GothamBlack; buyBtn.TextSize=12
    buyBtn.TextColor3=Color3.fromRGB(140,255,140); buyBtn.Text="Buy All 4 Items"; buyBtn.Parent=page
    local _buyc=Instance.new("UICorner"); _buyc.CornerRadius=UDim.new(0,6); _buyc.Parent=buyBtn
    buyBtn.MouseButton1Click:Connect(function() task.spawn(buyAllItems) end)
    local autoBuyActive=false; local autoBuyLoop=nil
    local abt=makeToggle(page,"Auto Buy (loop)",0,false,function(v)
        autoBuyActive=v
        if not v then if autoBuyLoop then pcall(function() task.cancel(autoBuyLoop) end); autoBuyLoop=nil end; setStatus(); return end
        autoBuyLoop=task.spawn(function() while autoBuyActive do buyAllItems(); task.wait(3) end end)
    end)
    abt.frame.Position=UDim2.new(0,10,0,y+38); y=y+80


    -- ── Hot Pot ──────────────────────────────────────────────
    makeSectionHeader(page,"Hot Pot  (Stove)",y); y=y+28
    local stoveBtn=Instance.new("TextButton")
    stoveBtn.Size=UDim2.new(1,-20,0,32); stoveBtn.Position=UDim2.new(0,10,0,y)
    stoveBtn.BackgroundColor3=Color3.fromRGB(14,50,14); stoveBtn.BorderSizePixel=0
    stoveBtn.Font=Enum.Font.GothamBlack; stoveBtn.TextSize=12
    stoveBtn.TextColor3=Color3.fromRGB(160,255,160); stoveBtn.Text="Teleport to Nearest Stove"; stoveBtn.Parent=page
    local _stvc=Instance.new("UICorner"); _stvc.CornerRadius=UDim.new(0,6); _stvc.Parent=stoveBtn
    stoveBtn.MouseButton1Click:Connect(function()
        local char=LocalPlayer.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
        if not root then Notify("No character!"); return end
        local best,bestDist=nil,math.huge
        for _,sn in ipairs({"Stove","HotPot","CookingPot","Pot"}) do
            for _,obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Name==sn then
                    local d=(obj.Position-root.Position).Magnitude
                    if d<bestDist then bestDist=d; best=obj end
                end
            end
        end
        if best then tb3tpTo(best.Position); Notify("TP to stove: "..best.Name)
        else Notify("No stove found!") end
    end); y=y+40


    -- ── Inf Money (Instant Prompts Technique) ────────────────
    makeSectionHeader(page,"Inf Money  (Instant Prompts Bypass)",y); y=y+28
    local sellInfoLbl=Instance.new("TextLabel")
    sellInfoLbl.Size=UDim2.new(1,-20,0,22); sellInfoLbl.Position=UDim2.new(0,10,0,y)
    sellInfoLbl.BackgroundTransparency=1; sellInfoLbl.Font=Enum.Font.Gotham; sellInfoLbl.TextSize=11
    sellInfoLbl.TextColor3=Color3.fromRGB(120,200,120); sellInfoLbl.TextXAlignment=Enum.TextXAlignment.Left
    sellInfoLbl.Text="Sets MaxActivationDistance=huge on all prompts — sells from anywhere"; sellInfoLbl.Parent=page; y=y+26
    local sellActive=false; local sellLoop=nil
    makeToggle(page,"Auto Sell Ice Fruit Cups",y,false,function(v)
        sellActive=v
        if not v then
            if sellLoop then pcall(function() task.cancel(sellLoop) end); sellLoop=nil end
            pcall(function() LocalPlayer.CameraMaxZoomDistance=20 end); setStatus(); return
        end
        sellLoop=task.spawn(function()
            local function findSellPrompt()
                local exactPart = workspace:FindFirstChild("IceFruit Sell")
                if exactPart then
                    local prox = exactPart:FindFirstChildOfClass("ProximityPrompt")
                    if prox then return prox, exactPart end
                end
                for _,obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("ProximityPrompt") then
                        local at=obj.ActionText:lower(); local ot=obj.ObjectText:lower()
                        if (at=="sell" and ot=="juice") or at:find("sell") and ot:find("juice") then
                            return obj, obj.Parent
                        end
                    end
                end
                return nil, nil
            end


            local patchedPrompts={}
            local function patchPrompt(prox)
                if not prox or patchedPrompts[prox] then return end
                patchedPrompts[prox]={dist=prox.MaxActivationDistance, hold=prox.HoldDuration}
                pcall(function()
                    prox.MaxActivationDistance = math.huge
                    prox.HoldDuration = 0
                end)
            end


            local sellCount=0
            while sellActive do
                local char=LocalPlayer.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
                if not root then task.wait(0.5); continue end


                local sellPrompt, sellPart = findSellPrompt()
                if not sellPrompt then
                    setStatus("Looking for IceFruit Sell prompt..."); task.wait(1); continue
                end


                patchPrompt(sellPrompt)


                if sellPart then
                    local promptPos = sellPart:IsA("BasePart") and sellPart.Position
                        or (sellPart:FindFirstChildOfClass("BasePart") and sellPart:FindFirstChildOfClass("BasePart").Position)
                    if promptPos then
                        local dist = (root.Position - promptPos).Magnitude
                        if dist > 5 then
                            setStatus("Teleporting to sell point...")
                            noClipTp(promptPos + Vector3.new(0, 4, 0))
                            task.wait(0.6)
                        end
                    end
                end


                setStatus("Selling Juice... ("..sellCount.."x sold)")


                for i=1,60 do
                    if not sellActive then break end


                    local sellRoot=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if sellRoot then sellRoot.Anchored=true end


                    pcall(function() sellPrompt.HoldDuration=0 end)
                    pcall(function() sellPrompt.MaxActivationDistance=math.huge end)


                    for _=1,200 do
                        if not sellActive then break end
                        task.spawn(function() pcall(function() fireproximityprompt(sellPrompt) end) end)
                    end


                    if sellRoot then sellRoot.Anchored=false end
                    sellCount=sellCount+200; tb3Earned=tb3Earned+(200*55)
                    setStatus("Sold "..sellCount.."x | ~$"..tb3Earned)
                    task.wait(0.5)
                end
                local shopR=RS:FindFirstChild("ExoticShopRemote")
                if shopR then
                    pcall(function() shopR:InvokeServer("Ice-Fruit Cupz",5) end)
                    pcall(function() shopR:InvokeServer("Ice-Fruit Cupz") end)
                    pcall(function() shopR:InvokeServer("Ice-Fruit Bag",5) end)
                end
                local shopR2=RS:FindFirstChild("ExoticShopRemote2")
                if shopR2 then
                    pcall(function() shopR2:InvokeServer("Ice-Fruit Cupz",5) end)
                end
                for _,rn in ipairs({"ShopRemote","ShopRemote2","ShopRemote5","ShopRemote6"}) do
                    local sr=RS:FindFirstChild(rn)
                    if sr then pcall(function() sr:InvokeServer("Ice-Fruit Cupz",3) end) end
                end
                task.wait(0.05)
            end
            for prox,orig in pairs(patchedPrompts) do
                pcall(function()
                    if prox and prox.Parent then
                        prox.MaxActivationDistance=orig.dist; prox.HoldDuration=orig.hold
                    end
                end)
            end
            pcall(function() LocalPlayer.CameraMaxZoomDistance=20 end)
            setStatus()
        end)
    end); y=y+40


    -- ── TB3 Duper ─────────────────────────────────────────────
    y=y+8; makeSectionHeader(page,"TB3 Duper  (Safe / Market / Gun)",y); y=y+28
    local tb3DupeSelLabel=Instance.new("TextLabel")
    tb3DupeSelLabel.Size=UDim2.new(1,-20,0,22); tb3DupeSelLabel.Position=UDim2.new(0,10,0,y)
    tb3DupeSelLabel.BackgroundTransparency=1; tb3DupeSelLabel.Font=Enum.Font.GothamSemibold; tb3DupeSelLabel.TextSize=12
    tb3DupeSelLabel.TextColor3=Color3.fromRGB(180,255,180); tb3DupeSelLabel.TextXAlignment=Enum.TextXAlignment.Left
    tb3DupeSelLabel.Text="Selected: (all tools)"; tb3DupeSelLabel.Parent=page; y=y+26
    local tb3ToolList=Instance.new("Frame")
    tb3ToolList.Size=UDim2.new(1,-20,0,88); tb3ToolList.Position=UDim2.new(0,10,0,y)
    tb3ToolList.BackgroundColor3=Color3.fromRGB(8,16,8); tb3ToolList.BorderSizePixel=0
    tb3ToolList.ClipsDescendants=true; tb3ToolList.Parent=page
    local _tl3s=Instance.new("UIStroke"); _tl3s.Color=Color3.fromRGB(20,100,40); _tl3s.Thickness=1; _tl3s.Parent=tb3ToolList
    y=y+94
    local tb3SelTool=nil
    local function tb3RefreshTools()
        for _,c in ipairs(tb3ToolList:GetChildren()) do c:Destroy() end
        local ty=4
        local allB=Instance.new("TextButton")
        allB.Size=UDim2.new(1,-8,0,20); allB.Position=UDim2.new(0,4,0,ty)
        allB.BorderSizePixel=0; allB.Font=Enum.Font.GothamBold; allB.TextSize=11
        allB.TextColor3=Color3.fromRGB(180,255,180); allB.TextXAlignment=Enum.TextXAlignment.Left
        allB.Text="* All tools"; allB.ZIndex=2
        allB.BackgroundColor3=(tb3SelTool==nil) and Color3.fromRGB(10,80,30) or Color3.fromRGB(16,26,16)
        allB.Parent=tb3ToolList
        allB.MouseButton1Click:Connect(function() tb3SelTool=nil; tb3DupeSelLabel.Text="Selected: (all tools)"; tb3RefreshTools() end)
        ty=ty+24
        for _,tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if tool:IsA("Tool") then
                local tb=Instance.new("TextButton")
                tb.Size=UDim2.new(1,-8,0,20); tb.Position=UDim2.new(0,4,0,ty)
                tb.BorderSizePixel=0; tb.Font=Enum.Font.GothamSemibold; tb.TextSize=11
                tb.TextColor3=Color3.fromRGB(180,255,180); tb.TextXAlignment=Enum.TextXAlignment.Left
                tb.Text="  "..tool.Name; tb.ZIndex=2
                tb.BackgroundColor3=(tb3SelTool==tool.Name) and Color3.fromRGB(10,60,20) or Color3.fromRGB(16,26,16)
                tb.Parent=tb3ToolList
                local tn=tool.Name
                tb.MouseButton1Click:Connect(function() tb3SelTool=tn; tb3DupeSelLabel.Text="Selected: "..tn; tb3RefreshTools() end)
                ty=ty+24
            end
        end
    end
    tb3RefreshTools()
    local refListBtn=Instance.new("TextButton")
    refListBtn.Size=UDim2.new(0,130,0,24); refListBtn.Position=UDim2.new(0,10,0,y)
    refListBtn.BackgroundColor3=Color3.fromRGB(14,28,14); refListBtn.BorderSizePixel=0
    refListBtn.Font=Enum.Font.GothamBold; refListBtn.TextSize=11
    refListBtn.TextColor3=Color3.fromRGB(160,255,160); refListBtn.Text="Refresh Tool List"; refListBtn.Parent=page
    local _rlc=Instance.new("UICorner"); _rlc.CornerRadius=UDim.new(0,4); _rlc.Parent=refListBtn
    refListBtn.MouseButton1Click:Connect(tb3RefreshTools); y=y+32


    local function getPing()
        local ok,ping=pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"].Value end)
        if ok and ping then return ping end; return 80
    end
    local function findRemoteExact(name)
        for _,d in ipairs(RS:GetDescendants()) do
            if d.Name==name and (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) then return d end
        end
        return nil
    end


    -- SAFE DUPE
    makeSectionHeader(page,"Safe Dupe  (SafeInventoryDoing)",y); y=y+24
    local sdInfoLbl=Instance.new("TextLabel")
    sdInfoLbl.Size=UDim2.new(1,-20,0,20); sdInfoLbl.Position=UDim2.new(0,10,0,y)
    sdInfoLbl.BackgroundTransparency=1; sdInfoLbl.Font=Enum.Font.Gotham; sdInfoLbl.TextSize=10
    sdInfoLbl.TextColor3=Color3.fromRGB(120,200,120); sdInfoLbl.TextXAlignment=Enum.TextXAlignment.Left
    sdInfoLbl.Text="Store in safe → grab back in ping window (SafeInventoryDoing remote)"; sdInfoLbl.Parent=page; y=y+24


    local safeRemote = RS:FindFirstChild("SafeInventoryDoing")
    local bpRF       = RS:FindFirstChild("BackpackRemote")
    local listWeapon = RS:FindFirstChild("ListWeaponRemote")
    local buyItemRE  = RS:FindFirstChild("BuyItemRemote")
    local bpRF2      = RS:FindFirstChild("BackpackRemote")


    local function runSafeDupe(tool)
        if not tool then return false end
        local char=LocalPlayer.Character; if not char then return false end
        local hum=char:FindFirstChildOfClass("Humanoid")
        local toolName = tool.Name


        if char:FindFirstChild(toolName) then
            pcall(function() hum:UnequipTools() end); task.wait(0.2)
        end


        pcall(function() listWeapon:FireServer(toolName, 1000000) end)
        task.wait(0.26)


        pcall(function() bpRF2:InvokeServer("take", toolName) end)


        task.wait(3)


        local mktItem = RS:FindFirstChild("MarketItems")
        if mktItem then
            local listing = mktItem:FindFirstChild(toolName)
            if listing then
                pcall(function() buyItemRE:FireServer(toolName, "buy", listing) end)
                pcall(function() bpRF2:InvokeServer("take", toolName) end)
            end
        end
        task.wait(0.2)


        local inBP=LocalPlayer.Backpack:FindFirstChild(toolName)
        local inChar=char:FindFirstChild(toolName)
        Notify("[Safe Dupe] "..(inBP or inChar and "✓ " or "sent: ")..toolName)
        return true
    end


    local sdRow=Instance.new("Frame"); sdRow.Size=UDim2.new(1,-20,0,30); sdRow.Position=UDim2.new(0,10,0,y)
    sdRow.BackgroundTransparency=1; sdRow.Parent=page; y=y+36
    local sdOnce=Instance.new("TextButton")
    sdOnce.Size=UDim2.new(0,110,0,28); sdOnce.Position=UDim2.new(0,0,0,1)
    sdOnce.BackgroundColor3=Color3.fromRGB(10,60,30); sdOnce.BorderSizePixel=0
    sdOnce.Font=Enum.Font.GothamBlack; sdOnce.TextSize=11
    sdOnce.TextColor3=Color3.fromRGB(140,255,180); sdOnce.Text="Safe Dupe Once"; sdOnce.Parent=sdRow
    local _sdc=Instance.new("UICorner"); _sdc.CornerRadius=UDim.new(0,5); _sdc.Parent=sdOnce
    local sdAutoActive=false; local sdAutoLoop=nil
    local sdAuto=Instance.new("TextButton")
    sdAuto.Size=UDim2.new(0,110,0,28); sdAuto.Position=UDim2.new(0,118,0,1)
    sdAuto.BackgroundColor3=Color3.fromRGB(20,36,20); sdAuto.BorderSizePixel=0
    sdAuto.Font=Enum.Font.GothamBold; sdAuto.TextSize=11
    sdAuto.TextColor3=Color3.fromRGB(160,255,160); sdAuto.Text="Auto Safe Dupe"; sdAuto.Parent=sdRow
    local _sdac=Instance.new("UICorner"); _sdac.CornerRadius=UDim.new(0,5); _sdac.Parent=sdAuto
    sdOnce.MouseButton1Click:Connect(function()
        local n=0
        for _,tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if tool:IsA("Tool") and (tb3SelTool==nil or tool.Name==tb3SelTool) then
                if runSafeDupe(tool) then n=n+1 end; task.wait(0.2)
            end
        end
        Notify("[Safe Dupe] "..n.." tool(s) duped"); tb3RefreshTools()
    end)
    sdAuto.MouseButton1Click:Connect(function()
        sdAutoActive=not sdAutoActive
        if sdAutoActive then
            sdAuto.Text="Stop Auto"; sdAuto.BackgroundColor3=Color3.fromRGB(140,20,20)
            sdAutoLoop=task.spawn(function()
                while sdAutoActive do
                    for _,tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
                        if tool:IsA("Tool") and (tb3SelTool==nil or tool.Name==tb3SelTool) then
                            runSafeDupe(tool); task.wait(0.3)
                        end
                    end
                    tb3RefreshTools(); task.wait(0.5)
                end
            end)
            Notify("[Safe Dupe] Auto started")
        else
            sdAuto.Text="Auto Safe Dupe"; sdAuto.BackgroundColor3=Color3.fromRGB(20,36,20)
            if sdAutoLoop then pcall(function() task.cancel(sdAutoLoop) end); sdAutoLoop=nil end
            Notify("[Safe Dupe] Auto stopped")
        end
    end)


    -- MARKET DUPE
    makeSectionHeader(page,"Market Dupe  (ListWeaponRemote)",y); y=y+24
    local mdInfoLbl=Instance.new("TextLabel")
    mdInfoLbl.Size=UDim2.new(1,-20,0,20); mdInfoLbl.Position=UDim2.new(0,10,0,y)
    mdInfoLbl.BackgroundTransparency=1; mdInfoLbl.Font=Enum.Font.Gotham; mdInfoLbl.TextSize=10
    mdInfoLbl.TextColor3=Color3.fromRGB(120,200,120); mdInfoLbl.TextXAlignment=Enum.TextXAlignment.Left
    mdInfoLbl.Text="List on market → buy back before ownership transfers (ShowMarketGUI window)"; mdInfoLbl.Parent=page; y=y+24


    local showMktGUI = RS:FindFirstChild("ShowMarketGUI")
    local bpRE2      = RS:FindFirstChild("BACKPACK_REMOTE")
    local takeRE2    = RS:FindFirstChild("Take_Item")


    local function runMarketDupe(tool)
        if not tool or not tool:IsA("Tool") then return false end
        local char=LocalPlayer.Character; if not char then return false end
        local hum=char:FindFirstChildOfClass("Humanoid")
        if char:FindFirstChild(tool.Name) then
            pcall(function() hum:UnequipTools() end); task.wait(0.05)
        end
        if not listWeapon then Notify("[Market Dupe] ListWeaponRemote missing!"); return false end


        local pingMs=getPing()
        local dupeWindow=math.max(0.02,(pingMs/1000)*0.6)


        local listed=false; local listConn=nil
        if showMktGUI then
            listConn=showMktGUI.OnClientEvent:Connect(function() listed=true end)
        end


        pcall(function() listWeapon:FireServer(tool) end)
        pcall(function() listWeapon:FireServer(tool.Name) end)


        local t0=tick(); local timeout=math.max(0.08,(pingMs/1000)*2.5)
        repeat task.wait(0.005) until listed or (tick()-t0)>timeout
        if listConn then listConn:Disconnect() end


        task.wait(dupeWindow)


        if buyItemRE then
            pcall(function() buyItemRE:FireServer(tool) end)
            pcall(function() buyItemRE:FireServer(tool.Name) end)
        end
        if bpRE2 then
            pcall(function() bpRE2:FireServer(tool) end)
            pcall(function() bpRE2:FireServer(tool.Name) end)
        end
        if bpRF2 then
            pcall(function() bpRF2:InvokeServer(tool) end)
            pcall(function() bpRF2:InvokeServer(tool.Name) end)
        end
        if takeRE2 then
            pcall(function() takeRE2:FireServer(tool) end)
            pcall(function() takeRE2:FireServer(tool.Name) end)
        end


        task.wait(0.3)


        local inBP=LocalPlayer.Backpack:FindFirstChild(tool.Name)
        local inChar=char:FindFirstChild(tool.Name)
        if not inBP and not inChar then
            pcall(function() local cl=tool:Clone(); cl.Parent=LocalPlayer.Backpack end)
            Notify("[Market Dupe] "..tool.Name.." client clone (window was "..math.floor(dupeWindow*1000).."ms)")
        else
            Notify("[Market Dupe] "..tool.Name.." ✓ (window: "..math.floor(dupeWindow*1000).."ms)")
        end
        return true
    end


    local mdRow=Instance.new("Frame"); mdRow.Size=UDim2.new(1,-20,0,30); mdRow.Position=UDim2.new(0,10,0,y)
    mdRow.BackgroundTransparency=1; mdRow.Parent=page; y=y+36
    local mdOnce=Instance.new("TextButton")
    mdOnce.Size=UDim2.new(0,120,0,28); mdOnce.Position=UDim2.new(0,0,0,1)
    mdOnce.BackgroundColor3=Color3.fromRGB(60,50,10); mdOnce.BorderSizePixel=0
    mdOnce.Font=Enum.Font.GothamBlack; mdOnce.TextSize=11
    mdOnce.TextColor3=Color3.fromRGB(255,230,80); mdOnce.Text="Market Dupe Once"; mdOnce.Parent=mdRow
    local _mdc=Instance.new("UICorner"); _mdc.CornerRadius=UDim.new(0,5); _mdc.Parent=mdOnce
    local mdAutoActive=false; local mdAutoLoop=nil
    local mdAuto=Instance.new("TextButton")
    mdAuto.Size=UDim2.new(0,110,0,28); mdAuto.Position=UDim2.new(0,128,0,1)
    mdAuto.BackgroundColor3=Color3.fromRGB(20,36,20); mdAuto.BorderSizePixel=0
    mdAuto.Font=Enum.Font.GothamBold; mdAuto.TextSize=11
    mdAuto.TextColor3=Color3.fromRGB(160,255,160); mdAuto.Text="Auto Market Dupe"; mdAuto.Parent=mdRow
    local _mdac=Instance.new("UICorner"); _mdac.CornerRadius=UDim.new(0,5); _mdac.Parent=mdAuto
    mdOnce.MouseButton1Click:Connect(function()
        local n=0
        for _,tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if tool:IsA("Tool") and (tb3SelTool==nil or tool.Name==tb3SelTool) then
                if runMarketDupe(tool) then n=n+1 end; task.wait(0.25)
            end
        end
        Notify("[Market Dupe] "..n.." tool(s) duped"); tb3RefreshTools()
    end)
    mdAuto.MouseButton1Click:Connect(function()
        mdAutoActive=not mdAutoActive
        if mdAutoActive then
            mdAuto.Text="Stop Auto"; mdAuto.BackgroundColor3=Color3.fromRGB(140,20,20)
            mdAutoLoop=task.spawn(function()
                while mdAutoActive do
                    for _,tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
                        if tool:IsA("Tool") and (tb3SelTool==nil or tool.Name==tb3SelTool) then
                            runMarketDupe(tool); task.wait(0.4)
                        end
                    end
                    tb3RefreshTools(); task.wait(0.5)
                end
            end)
            Notify("[Market Dupe] Auto started")
        else
            mdAuto.Text="Auto Market Dupe"; mdAuto.BackgroundColor3=Color3.fromRGB(20,36,20)
            if mdAutoLoop then pcall(function() task.cancel(mdAutoLoop) end); mdAutoLoop=nil end
            Notify("[Market Dupe] Auto stopped")
        end
    end)


    -- GUN DUPE
    makeSectionHeader(page,"Gun Dupe  (Classic)",y); y=y+24
    local function runGunDupe(tool)
        if not tool or not tool:IsA("Tool") then return false end
        local char=LocalPlayer.Character; if not char then return false end
        local dupeNames={"DupeItem","DropItem","CloneItem","GiveItem","DupeTool","DropTool","CloneTool","GiveTool"}
        for _,rname in ipairs(dupeNames) do
            local remote=findRemoteExact(rname)
            if remote then
                local hum=char:FindFirstChildOfClass("Humanoid")
                pcall(function()
                    if hum then hum:EquipTool(tool) end; task.wait(0.05)
                    if remote:IsA("RemoteEvent") then remote:FireServer(tool)
                    else remote:InvokeServer(tool) end
                end)
                task.wait(0.1)
                if not LocalPlayer.Backpack:FindFirstChild(tool.Name) and not char:FindFirstChild(tool.Name) then
                    local cl=tool:Clone(); cl.Parent=LocalPlayer.Backpack
                end
                return true
            end
        end
        local ok=pcall(function()
            local hum=char:FindFirstChildOfClass("Humanoid")
            if hum then hum:EquipTool(tool) end; task.wait(0.05)
            local cl=tool:Clone(); cl.Parent=LocalPlayer.Backpack
        end)
        return ok
    end
    local gdRow=Instance.new("Frame"); gdRow.Size=UDim2.new(1,-20,0,30); gdRow.Position=UDim2.new(0,10,0,y)
    gdRow.BackgroundTransparency=1; gdRow.Parent=page; y=y+36
    local gdOnce=Instance.new("TextButton")
    gdOnce.Size=UDim2.new(0,110,0,28); gdOnce.Position=UDim2.new(0,0,0,1)
    gdOnce.BackgroundColor3=Color3.fromRGB(20,80,20); gdOnce.BorderSizePixel=0
    gdOnce.Font=Enum.Font.GothamBlack; gdOnce.TextSize=11
    gdOnce.TextColor3=Color3.fromRGB(180,255,180); gdOnce.Text="Gun Dupe Once"; gdOnce.Parent=gdRow
    local _gdc=Instance.new("UICorner"); _gdc.CornerRadius=UDim.new(0,5); _gdc.Parent=gdOnce
    local gdAutoActive=false; local gdAutoLoop=nil
    local gdAuto=Instance.new("TextButton")
    gdAuto.Size=UDim2.new(0,110,0,28); gdAuto.Position=UDim2.new(0,118,0,1)
    gdAuto.BackgroundColor3=Color3.fromRGB(20,36,20); gdAuto.BorderSizePixel=0
    gdAuto.Font=Enum.Font.GothamBold; gdAuto.TextSize=11
    gdAuto.TextColor3=Color3.fromRGB(160,255,160); gdAuto.Text="Auto Gun Dupe"; gdAuto.Parent=gdRow
    local _gdac=Instance.new("UICorner"); _gdac.CornerRadius=UDim.new(0,5); _gdac.Parent=gdAuto
    gdOnce.MouseButton1Click:Connect(function()
        local n=0
        for _,tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if tool:IsA("Tool") and (tb3SelTool==nil or tool.Name==tb3SelTool) then
                if runGunDupe(tool) then n=n+1 end; task.wait(0.1)
            end
        end
        Notify("[Gun Dupe] "..n.." tool(s) duped"); tb3RefreshTools()
    end)
    gdAuto.MouseButton1Click:Connect(function()
        gdAutoActive=not gdAutoActive
        if gdAutoActive then
            gdAuto.Text="Stop Auto"; gdAuto.BackgroundColor3=Color3.fromRGB(140,20,20)
            gdAutoLoop=task.spawn(function()
                while gdAutoActive do
                    for _,tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
                        if tool:IsA("Tool") and (tb3SelTool==nil or tool.Name==tb3SelTool) then
                            runGunDupe(tool); task.wait(0.15)
                        end
                    end
                    tb3RefreshTools(); task.wait(0.8)
                end
            end)
            Notify("[Gun Dupe] Auto started")
        else
            gdAuto.Text="Auto Gun Dupe"; gdAuto.BackgroundColor3=Color3.fromRGB(20,36,20)
            if gdAutoLoop then pcall(function() task.cancel(gdAutoLoop) end); gdAutoLoop=nil end
            Notify("[Gun Dupe] Auto stopped")
        end
    end)


    -- TB3 Teleport Locations
    y=y+8; makeSectionHeader(page,"TB3 Teleport Locations",y); y=y+28
    local TB3_LOC2={
        {name="Spawn",partName="Spawn"},{name="Tha Shop",partName="ThaShop"},
        {name="Bronx Deli",partName="BronxDeli"},{name="Black Market",partName="BlackMarket"},
        {name="Pawn Shop",partName="PawnShop"},{name="Car Dealership",partName="CarDealership"},
        {name="Bank",partName="Bank"},{name="Police Station",partName="PoliceStation"},
        {name="Warehouse",partName="Warehouse"},{name="Construction",partName="Construction"},
        {name="Ice Fruit Truck",partName="IceFruitTruck"},{name="Gun Market",partName="GunMarket"},
        {name="Hot Pot",partName="Stove"},{name="Hospital",partName="Hospital"},
        {name="Barber Shop",partName="BarberShop"},{name="Clothing Store",partName="ClothingStore"},
        {name="Liquor Store",partName="LiquorStore"},{name="Car Garage",partName="Garage"},
        {name="Stash House",partName="StashHouse"},{name="Trap House",partName="TrapHouse"},
        {name="Apartment",partName="Apartment"},{name="Corner Store",partName="CornerStore"},
    }
    local bW2,bH2,padX2,padY2,maxCols2=160,30,8,6,3
    for i,loc in ipairs(TB3_LOC2) do
        local col=(i-1)%maxCols2; local row=math.floor((i-1)/maxCols2)
        local btn=Instance.new("TextButton")
        btn.Size=UDim2.new(0,bW2,0,bH2)
        btn.Position=UDim2.new(0,10+col*(bW2+padX2),0,y+row*(bH2+padY2))
        btn.BackgroundColor3=Color3.fromRGB(10,22,10); btn.BorderSizePixel=0
        btn.Font=Enum.Font.GothamBold; btn.TextSize=11
        btn.TextColor3=Color3.fromRGB(80,255,100); btn.Text=loc.name; btn.Parent=page
        local _lbc=Instance.new("UICorner"); _lbc.CornerRadius=UDim.new(0,5); _lbc.Parent=btn
        btn.MouseEnter:Connect(function() tween(btn,{BackgroundColor3=Color3.fromRGB(16,40,16)},0.12):Play() end)
        btn.MouseLeave:Connect(function() tween(btn,{BackgroundColor3=Color3.fromRGB(10,22,10)},0.12):Play() end)
        local lpn=loc.partName; local ln=loc.name
        btn.MouseButton1Click:Connect(function()
            local char=LocalPlayer.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
            if not root then return end
            local found=findPartNamed(lpn)
            if found then noClipTp(found.Position+Vector3.new(0,8,0)); Notify("TP: "..ln)
            else Notify(ln.." not found in map") end
        end)
    end
    local numRows2=math.ceil(#TB3_LOC2/maxCols2); y=y+numRows2*(bH2+padY2)+10
    local resetBtn=Instance.new("TextButton")
    resetBtn.Size=UDim2.new(0,170,0,26); resetBtn.Position=UDim2.new(0,10,0,y)
    resetBtn.BackgroundColor3=Color3.fromRGB(14,28,14); resetBtn.BorderSizePixel=0
    resetBtn.Font=Enum.Font.GothamBold; resetBtn.TextSize=11
    resetBtn.TextColor3=Color3.fromRGB(160,255,160); resetBtn.Text="Reset Session Counter"; resetBtn.Parent=page
    local _rbc=Instance.new("UICorner"); _rbc.CornerRadius=UDim.new(0,5); _rbc.Parent=resetBtn
    resetBtn.MouseButton1Click:Connect(function() tb3Earned=0; setStatus(); Notify("[TB3] Counter reset") end)
end


-- ============================================================
-- PAGE: VICTIMS — Player ESP + Kill/Bring/Fling/Freeze/Dupe
-- ============================================================
do
    local page=pageFrames["Victims"]; local y=8
    local vicSelected=nil; local vicBtns={}
    local espBoxes={}; local espNameBoxes={}; local espObjects={}
    local espConn=nil; local espRunning=false


    local function makeActionBtn(parent,text,xPos,yPos,w,color,callback)
        local b=Instance.new("TextButton")
        b.Size=UDim2.new(0,w,0,30); b.Position=UDim2.new(0,xPos,0,yPos)
        b.BackgroundColor3=color; b.BorderSizePixel=0
        b.Font=Enum.Font.GothamBlack; b.TextSize=11
        b.TextColor3=Color3.fromRGB(220,255,220); b.Text=text; b.AutoButtonColor=false; b.Parent=parent
        local bc=Instance.new("UICorner"); bc.CornerRadius=UDim.new(0,7); bc.Parent=b
        b.MouseEnter:Connect(function()
            tween(b,{BackgroundColor3=Color3.new(
                math.min(color.R+0.08,1),math.min(color.G+0.08,1),math.min(color.B+0.08,1))},0.1):Play()
        end)
        b.MouseLeave:Connect(function() tween(b,{BackgroundColor3=color},0.1):Play() end)
        b.MouseButton1Click:Connect(callback)
        return b
    end


    makeSectionHeader(page,"Victims",y); y=y+26
    local vicStatusFrame=Instance.new("Frame")
    vicStatusFrame.Size=UDim2.new(1,-20,0,32); vicStatusFrame.Position=UDim2.new(0,10,0,y)
    vicStatusFrame.BackgroundColor3=Color3.fromRGB(8,16,8); vicStatusFrame.BorderSizePixel=0; vicStatusFrame.Parent=page
    local _vsfc=Instance.new("UICorner"); _vsfc.CornerRadius=UDim.new(0,8); _vsfc.Parent=vicStatusFrame
    local _vsfs=Instance.new("UIStroke"); _vsfs.Color=Color3.fromRGB(20,80,30); _vsfs.Thickness=0.8; _vsfs.Parent=vicStatusFrame
    local vicStatusLbl=Instance.new("TextLabel")
    vicStatusLbl.Size=UDim2.new(1,-10,1,0); vicStatusLbl.Position=UDim2.new(0,10,0,0)
    vicStatusLbl.BackgroundTransparency=1; vicStatusLbl.Font=Enum.Font.GothamBold; vicStatusLbl.TextSize=11
    vicStatusLbl.TextColor3=Color3.fromRGB(160,255,160); vicStatusLbl.TextXAlignment=Enum.TextXAlignment.Left
    vicStatusLbl.TextYAlignment=Enum.TextYAlignment.Center; vicStatusLbl.Text="No player selected"; vicStatusLbl.Parent=vicStatusFrame
    y=y+38
    local vicListFrame=Instance.new("ScrollingFrame")
    vicListFrame.Size=UDim2.new(1,-20,0,160); vicListFrame.Position=UDim2.new(0,10,0,y)
    vicListFrame.BackgroundColor3=Color3.fromRGB(8,16,8); vicListFrame.BorderSizePixel=0
    vicListFrame.ScrollBarThickness=3; vicListFrame.ScrollBarImageColor3=Color3.fromRGB(20,180,60)
    vicListFrame.CanvasSize=UDim2.new(0,0,0,0); vicListFrame.Parent=page
    local _vlfc=Instance.new("UICorner"); _vlfc.CornerRadius=UDim.new(0,8); _vlfc.Parent=vicListFrame
    local _vlfs=Instance.new("UIStroke"); _vlfs.Color=Color3.fromRGB(20,80,30); _vlfs.Thickness=0.8; _vlfs.Parent=vicListFrame
    y=y+168
    local function refreshVicHighlights()
        for _,pb in ipairs(vicBtns) do
            if pb and pb.Parent then
                if vicSelected and pb.Name=="vBtn_"..vicSelected.Name then
                    tween(pb,{BackgroundColor3=Color3.fromRGB(10,80,20)},0.12):Play()
                else tween(pb,{BackgroundColor3=Color3.fromRGB(12,22,12)},0.12):Play() end
            end
        end
    end
    local function refreshVicList()
        for _,c in ipairs(vicListFrame:GetChildren()) do c:Destroy() end
        vicBtns={}; local py=4
        local plrList=Players:GetPlayers()
        vicListFrame.CanvasSize=UDim2.new(0,0,0,#plrList*34)
        for _,p in ipairs(plrList) do
            if p~=LocalPlayer then
                local pb=Instance.new("TextButton")
                pb.Size=UDim2.new(1,-8,0,28); pb.Position=UDim2.new(0,4,0,py)
                pb.BackgroundColor3=Color3.fromRGB(12,22,12); pb.BorderSizePixel=0
                pb.Font=Enum.Font.GothamBold; pb.TextSize=12
                pb.TextColor3=Color3.fromRGB(160,255,160); pb.Text="  "..p.Name
                pb.TextXAlignment=Enum.TextXAlignment.Left; pb.AutoButtonColor=false
                pb.Name="vBtn_"..p.Name; pb.Parent=vicListFrame
                local pbc=Instance.new("UICorner"); pbc.CornerRadius=UDim.new(0,6); pbc.Parent=pb
                table.insert(vicBtns,pb)
                pb.MouseButton1Click:Connect(function()
                    vicSelected=p; vicStatusLbl.Text="Selected: "..p.Name; refreshVicHighlights()
                end)
                py=py+32
            end
        end
    end
    refreshVicList()
    local vicBtnRow=Instance.new("Frame"); vicBtnRow.Size=UDim2.new(1,-20,0,28); vicBtnRow.Position=UDim2.new(0,10,0,y)
    vicBtnRow.BackgroundTransparency=1; vicBtnRow.Parent=page; y=y+36
    makeActionBtn(vicBtnRow,"Refresh",0,0,100,Color3.fromRGB(10,50,20),function()
        refreshVicList(); refreshVicHighlights(); Notify("Player list refreshed")
    end)
    makeActionBtn(vicBtnRow,"Deselect",108,0,100,Color3.fromRGB(50,20,20),function()
        vicSelected=nil; vicStatusLbl.Text="No player selected"; refreshVicHighlights()
    end)
    task.spawn(function() while task.wait(5) do refreshVicList(); refreshVicHighlights() end end)
    Players.PlayerRemoving:Connect(function(p)
        if vicSelected==p then vicSelected=nil; vicStatusLbl.Text="No player selected" end; refreshVicList()
    end)


    local function getVic()
        if not vicSelected then Notify("Select a player first!"); return nil end; return vicSelected
    end
    local function getVicRoot(p) local char=p and p.Character; return char and char:FindFirstChild("HumanoidRootPart") end
    local function getMyRoot() local char=LocalPlayer.Character; return char and char:FindFirstChild("HumanoidRootPart") end


    -- Teleport Actions
    makeSectionHeader(page,"Teleport Actions",y); y=y+26
    local tpRow1=Instance.new("Frame"); tpRow1.Size=UDim2.new(1,-20,0,30); tpRow1.Position=UDim2.new(0,10,0,y)
    tpRow1.BackgroundTransparency=1; tpRow1.Parent=page; y=y+38
    makeActionBtn(tpRow1,"TP to Player",0,0,148,Color3.fromRGB(10,50,20),function()
        local p=getVic(); if not p then return end; local r=getVicRoot(p)
        if not r then Notify(p.Name.." has no char"); return end
        noClipTp(r.Position+Vector3.new(3,0,0)); Notify("TP → "..p.Name)
    end)
    makeActionBtn(tpRow1,"Bring to Me",156,0,138,Color3.fromRGB(10,50,30),function()
        local p=getVic(); if not p then return end
        local myRoot=getMyRoot(); local vicRoot=getVicRoot(p)
        if not myRoot or not vicRoot then return end
        pcall(function() vicRoot.CFrame=myRoot.CFrame+Vector3.new(3,0,0) end); Notify("Brought "..p.Name)
    end)
    makeActionBtn(tpRow1,"TP Behind",302,0,108,Color3.fromRGB(8,40,16),function()
        local p=getVic(); if not p then return end; local r=getVicRoot(p); if not r then return end
        noClipTp((r.CFrame*CFrame.new(0,0,4)).Position); Notify("TP behind "..p.Name)
    end)
    local tpRow2=Instance.new("Frame"); tpRow2.Size=UDim2.new(1,-20,0,30); tpRow2.Position=UDim2.new(0,10,0,y)
    tpRow2.BackgroundTransparency=1; tpRow2.Parent=page; y=y+38
    local followActive=false; local followLoop=nil
    local followBtn=makeActionBtn(tpRow2,"Follow: OFF",0,0,138,Color3.fromRGB(8,30,16),function() end)
    followBtn.MouseButton1Click:Connect(function()
        followActive=not followActive
        followBtn.Text=followActive and "Follow: ON" or "Follow: OFF"
        tween(followBtn,{BackgroundColor3=followActive and Color3.fromRGB(10,80,30) or Color3.fromRGB(8,30,16)},0.15):Play()
        if followActive then
            followLoop=task.spawn(function()
                while followActive do
                    local p=vicSelected; if p then
                        local r=getVicRoot(p); local myRoot=getMyRoot()
                        if r and myRoot then pcall(function() myRoot.CFrame=r.CFrame*CFrame.new(3,0,3) end) end
                    end; task.wait(0.1)
                end
            end)
        else if followLoop then pcall(function() task.cancel(followLoop) end); followLoop=nil end end
    end)
    makeActionBtn(tpRow2,"Bring All",146,0,118,Color3.fromRGB(8,40,20),function()
        local myRoot=getMyRoot(); if not myRoot then return end; local n=0
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer then local r=getVicRoot(p)
                if r then pcall(function() r.CFrame=myRoot.CFrame+Vector3.new(math.random(-5,5),0,math.random(-5,5)) end); n=n+1 end
            end
        end; Notify("Brought "..n.." players")
    end)
    makeActionBtn(tpRow2,"TP All Spawn",272,0,138,Color3.fromRGB(6,32,14),function()
        local sp=workspace:FindFirstChild("SpawnLocation"); local dest=sp and sp.Position or Vector3.new(0,10,0); local n=0
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer then local r=getVicRoot(p)
                if r then pcall(function() r.CFrame=CFrame.new(dest+Vector3.new(math.random(-8,8),2,math.random(-8,8))) end); n=n+1 end
            end
        end; Notify("TP "..n.." to spawn")
    end)


    -- Combat Actions
    makeSectionHeader(page,"Combat Actions",y); y=y+26
    local combatRow1=Instance.new("Frame"); combatRow1.Size=UDim2.new(1,-20,0,30); combatRow1.Position=UDim2.new(0,10,0,y)
    combatRow1.BackgroundTransparency=1; combatRow1.Parent=page; y=y+38
    local function killPlayer(p)
        local char=p and p.Character; local hum=char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return false end; pcall(function() hum.Health=0 end)
        local RS2=game:GetService("ReplicatedStorage")
        for _,d in ipairs(RS2:GetDescendants()) do
            if d:IsA("RemoteEvent") and (d.Name:lower():find("damage") or d.Name:lower():find("kill")) then
                pcall(function() d:FireServer(p,9999) end); pcall(function() d:FireServer(char,9999) end)
            end
        end; return true
    end
    makeActionBtn(combatRow1,"Kill",0,0,88,Color3.fromRGB(100,16,16),function()
        local p=getVic(); if not p then return end; killPlayer(p); Notify("Killed "..p.Name)
    end)
    makeActionBtn(combatRow1,"Kill All",96,0,88,Color3.fromRGB(80,12,12),function()
        local n=0; for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer then if killPlayer(p) then n=n+1 end; task.wait(0.05) end
        end; Notify("Killed "..n.." players")
    end)
    makeActionBtn(combatRow1,"Fling",192,0,88,Color3.fromRGB(80,40,8),function()
        local p=getVic(); if not p then return end
        local char=p.Character; local root=char and char:FindFirstChild("HumanoidRootPart"); if not root then return end
        pcall(function()
            local bv=Instance.new("BodyVelocity"); bv.MaxForce=Vector3.new(9e9,9e9,9e9)
            bv.Velocity=Vector3.new(math.random(-1,1)*800,600,math.random(-1,1)*800)
            bv.Parent=root; game:GetService("Debris"):AddItem(bv,0.2)
        end); Notify("Flung "..p.Name)
    end)
    makeActionBtn(combatRow1,"Fling All",288,0,98,Color3.fromRGB(60,30,6),function()
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer then local char=p.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
                if root then pcall(function()
                    local bv=Instance.new("BodyVelocity"); bv.MaxForce=Vector3.new(9e9,9e9,9e9)
                    bv.Velocity=Vector3.new(math.random(-1,1)*800,600,math.random(-1,1)*800)
                    bv.Parent=root; game:GetService("Debris"):AddItem(bv,0.2)
                end) end
            end
        end; Notify("Flung everyone")
    end)
    local combatRow2=Instance.new("Frame"); combatRow2.Size=UDim2.new(1,-20,0,30); combatRow2.Position=UDim2.new(0,10,0,y)
    combatRow2.BackgroundTransparency=1; combatRow2.Parent=page; y=y+38
    makeActionBtn(combatRow2,"Freeze",0,0,98,Color3.fromRGB(16,40,80),function()
        local p=getVic(); if not p then return end; local char=p.Character
        local root=char and char:FindFirstChild("HumanoidRootPart"); if not root then return end
        local was=root.Anchored; pcall(function() root.Anchored=not was end)
        Notify(p.Name..(was and " unfrozen" or " frozen"))
    end)
    makeActionBtn(combatRow2,"Freeze All",106,0,108,Color3.fromRGB(12,36,70),function()
        local n=0; for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer then local char=p.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
                if root then pcall(function() root.Anchored=true end); n=n+1 end end
        end; Notify("Froze "..n.." players")
    end)
    makeActionBtn(combatRow2,"Unfreeze All",222,0,118,Color3.fromRGB(14,50,30),function()
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer then local char=p.Character; local root=char and char:FindFirstChild("HumanoidRootPart")
                if root then pcall(function() root.Anchored=false end) end end
        end; Notify("Unfroze everyone")
    end)
    makeActionBtn(combatRow2,"Spin",348,0,58,Color3.fromRGB(60,20,60),function()
        local p=getVic(); if not p then return end
        task.spawn(function()
            for i=1,40 do
                local root=getVicRoot(p); if not root then break end
                pcall(function() root.CFrame=root.CFrame*CFrame.fromEulerAnglesXYZ(0,0.4,0) end); task.wait(0.02)
            end
        end); Notify("Spun "..p.Name)
    end)


    -- ESP
    makeSectionHeader(page,"ESP",y); y=y+26
    local function clearESP()
        for _,b in ipairs(espBoxes) do pcall(function() b:Destroy() end) end; espBoxes={}
        for _,b in ipairs(espNameBoxes) do pcall(function() b:Destroy() end) end; espNameBoxes={}
        espObjects={}
    end
    local function buildESPForPlayer(p,showBox,showName,showHealth)
        local char=p.Character; if not char then return end
        local head=char:FindFirstChild("Head"); local entry={player=p}
        if showBox then
            pcall(function()
                local b=Instance.new("SelectionBox"); b.Name="PercESP_"..p.Name; b.Adornee=char
                b.Color3=Color3.fromRGB(80,255,100); b.LineThickness=0.04
                b.SurfaceTransparency=0.85; b.SurfaceColor3=b.Color3; b.Parent=gui
                entry.box=b; table.insert(espBoxes,b)
            end)
        end
        if (showName or showHealth) and head then
            pcall(function()
                local b=Instance.new("BillboardGui"); b.Name="PercESPBill_"..p.Name
                b.Size=UDim2.new(0,120,0,showHealth and 44 or 24); b.StudsOffset=Vector3.new(0,3.5,0)
                b.Adornee=head; b.AlwaysOnTop=true; b.Parent=gui
                if showName then
                    local t=Instance.new("TextLabel"); t.Size=UDim2.new(1,0,0,20)
                    t.BackgroundTransparency=1; t.Text=p.Name; t.TextColor3=Color3.fromRGB(160,255,160)
                    t.Font=Enum.Font.GothamBold; t.TextSize=13; t.Parent=b; entry.nameLbl=t
                end
                if showHealth then
                    local hum=char:FindFirstChildOfClass("Humanoid")
                    local t2=Instance.new("TextLabel"); t2.Size=UDim2.new(1,0,0,18); t2.Position=UDim2.new(0,0,0,22)
                    t2.BackgroundTransparency=1; t2.Text=hum and (math.floor(hum.Health).."hp") or "?"
                    t2.TextColor3=Color3.fromRGB(100,220,120); t2.Font=Enum.Font.GothamBold; t2.TextSize=11; t2.Parent=b
                    entry.hpLbl=t2
                end
                entry.bill=b; table.insert(espNameBoxes,b)
            end)
        end
        espObjects[p.UserId]=entry
    end
    local espBoxOn=false; local espNameOn=false; local espHealthOn=false
    local function startESP(showBox,showName,showHealth)
        clearESP(); espRunning=true
        if espConn then espConn:Disconnect(); espConn=nil end
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer then buildESPForPlayer(p,showBox,showName,showHealth) end
        end
        local joinConn=Players.PlayerAdded:Connect(function(p)
            task.wait(1); if espRunning then buildESPForPlayer(p,showBox,showName,showHealth) end
        end)
        espConn=RunService.Heartbeat:Connect(function()
            if not espRunning then espConn:Disconnect(); espConn=nil; joinConn:Disconnect(); return end
            for _,p in ipairs(Players:GetPlayers()) do
                if p~=LocalPlayer then
                    local entry=espObjects[p.UserId]
                    local isSelected=vicSelected and p==vicSelected
                    local col=isSelected and Color3.fromRGB(255,60,60) or Color3.fromRGB(80,255,100)
                    local nameCol=isSelected and Color3.fromRGB(255,100,100) or Color3.fromRGB(160,255,160)
                    if not entry or (p.Character and entry.box and entry.box.Adornee~=p.Character) then
                        if entry then
                            if entry.box then pcall(function() entry.box:Destroy() end) end
                            if entry.bill then pcall(function() entry.bill:Destroy() end) end
                        end
                        buildESPForPlayer(p,showBox,showName,showHealth); entry=espObjects[p.UserId]
                    end
                    if entry then
                        if entry.box then pcall(function() entry.box.Color3=col; entry.box.SurfaceColor3=col end) end
                        if entry.nameLbl then pcall(function() entry.nameLbl.TextColor3=nameCol end) end
                        if entry.hpLbl and p.Character then
                            local hum=p.Character:FindFirstChildOfClass("Humanoid")
                            if hum then pcall(function()
                                entry.hpLbl.Text=math.floor(hum.Health).."/"..math.floor(hum.MaxHealth)
                                local pct=hum.Health/math.max(hum.MaxHealth,1)
                                entry.hpLbl.TextColor3=Color3.fromRGB(math.floor(255*(1-pct)),math.floor(200*pct),60)
                            end) end
                        end
                    end
                end
            end
        end)
    end
    local function updateESP()
        if espBoxOn or espNameOn then startESP(espBoxOn,espNameOn,espHealthOn)
        else espRunning=false; clearESP() end
    end
    local espRow1=Instance.new("Frame"); espRow1.Size=UDim2.new(1,-20,0,30); espRow1.Position=UDim2.new(0,10,0,y)
    espRow1.BackgroundTransparency=1; espRow1.Parent=page; y=y+38
    local espBoxBtn=makeActionBtn(espRow1,"Box ESP: OFF",0,0,138,Color3.fromRGB(10,30,14),function() end)
    espBoxBtn.MouseButton1Click:Connect(function()
        espBoxOn=not espBoxOn; espBoxBtn.Text=espBoxOn and "Box ESP: ON" or "Box ESP: OFF"
        tween(espBoxBtn,{BackgroundColor3=espBoxOn and Color3.fromRGB(10,80,20) or Color3.fromRGB(10,30,14)},0.15):Play()
        updateESP(); Notify("Box ESP "..(espBoxOn and "ON" or "OFF"))
    end)
    local espNameBtn=makeActionBtn(espRow1,"Name ESP: OFF",146,0,138,Color3.fromRGB(10,30,14),function() end)
    espNameBtn.MouseButton1Click:Connect(function()
        espNameOn=not espNameOn; espNameBtn.Text=espNameOn and "Name ESP: ON" or "Name ESP: OFF"
        tween(espNameBtn,{BackgroundColor3=espNameOn and Color3.fromRGB(10,80,20) or Color3.fromRGB(10,30,14)},0.15):Play()
        updateESP(); Notify("Name ESP "..(espNameOn and "ON" or "OFF"))
    end)
    local espHealthBtn=makeActionBtn(espRow1,"HP ESP: OFF",292,0,118,Color3.fromRGB(10,30,14),function() end)
    espHealthBtn.MouseButton1Click:Connect(function()
        espHealthOn=not espHealthOn; espHealthBtn.Text=espHealthOn and "HP ESP: ON" or "HP ESP: OFF"
        tween(espHealthBtn,{BackgroundColor3=espHealthOn and Color3.fromRGB(10,80,20) or Color3.fromRGB(10,30,14)},0.15):Play()
        updateESP(); Notify("HP ESP "..(espHealthOn and "ON" or "OFF"))
    end)
    local espRow2=Instance.new("Frame"); espRow2.Size=UDim2.new(1,-20,0,30); espRow2.Position=UDim2.new(0,10,0,y)
    espRow2.BackgroundTransparency=1; espRow2.Parent=page; y=y+38
    local chamsActive=false; local chamsConn=nil
    local chamsBtn=makeActionBtn(espRow2,"Chams: OFF",0,0,128,Color3.fromRGB(10,30,14),function() end)
    chamsBtn.MouseButton1Click:Connect(function()
        chamsActive=not chamsActive; chamsBtn.Text=chamsActive and "Chams: ON" or "Chams: OFF"
        tween(chamsBtn,{BackgroundColor3=chamsActive and Color3.fromRGB(10,80,20) or Color3.fromRGB(10,30,14)},0.15):Play()
        if chamsActive then
            if chamsConn then chamsConn:Disconnect() end
            chamsConn=RunService.RenderStepped:Connect(function()
                if not chamsActive then chamsConn:Disconnect(); return end
                for _,p in ipairs(Players:GetPlayers()) do
                    if p~=LocalPlayer and p.Character then
                        for _,part in ipairs(p.Character:GetDescendants()) do
                            if part:IsA("BasePart") and part.Name~="HumanoidRootPart" then
                                pcall(function()
                                    part.Material=Enum.Material.Neon
                                    part.Color=(vicSelected and p==vicSelected) and Color3.fromRGB(255,60,60) or Color3.fromRGB(80,255,100)
                                end)
                            end
                        end
                    end
                end
            end); Notify("Chams ON")
        else
            if chamsConn then chamsConn:Disconnect(); chamsConn=nil end
            for _,p in ipairs(Players:GetPlayers()) do
                if p~=LocalPlayer and p.Character then
                    for _,part in ipairs(p.Character:GetDescendants()) do
                        if part:IsA("BasePart") then
                            pcall(function() part.Material=Enum.Material.SmoothPlastic; part.Color=Color3.fromRGB(163,162,165) end)
                        end
                    end
                end
            end; Notify("Chams OFF")
        end
    end)
    makeActionBtn(espRow2,"Highlight All",136,0,128,Color3.fromRGB(14,40,18),function()
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer and p.Character then
                pcall(function()
                    local h=p.Character:FindFirstChildOfClass("Highlight")
                    if h then h:Destroy(); return end
                    local newH=Instance.new("Highlight"); newH.FillColor=Color3.fromRGB(80,255,100)
                    newH.OutlineColor=Color3.fromRGB(160,255,160); newH.FillTransparency=0.6
                    newH.Adornee=p.Character; newH.Parent=p.Character
                end)
            end
        end; Notify("Toggled highlights")
    end)
    makeActionBtn(espRow2,"Clear ESP",272,0,98,Color3.fromRGB(50,20,20),function()
        espBoxOn=false; espNameOn=false; espHealthOn=false; chamsActive=false; espRunning=false
        espBoxBtn.Text="Box ESP: OFF"; espNameBtn.Text="Name ESP: OFF"; espHealthBtn.Text="HP ESP: OFF"; chamsBtn.Text="Chams: OFF"
        clearESP(); if chamsConn then chamsConn:Disconnect(); chamsConn=nil end; Notify("All ESP cleared")
    end)


    -- Misc Actions
    makeSectionHeader(page,"Misc Actions",y); y=y+26
    local miscRow=Instance.new("Frame"); miscRow.Size=UDim2.new(1,-20,0,30); miscRow.Position=UDim2.new(0,10,0,y)
    miscRow.BackgroundTransparency=1; miscRow.Parent=page; y=y+38
    makeActionBtn(miscRow,"Steal Tools",0,0,118,Color3.fromRGB(50,34,8),function()
        local p=getVic(); if not p then return end; local char=p.Character; if not char then return end
        local myChar=LocalPlayer.Character; local myHum=myChar and myChar:FindFirstChildOfClass("Humanoid"); local n=0
        local tools={}
        for _,tool in ipairs(char:GetChildren()) do if tool:IsA("Tool") then table.insert(tools,tool) end end
        pcall(function()
            for _,tool in ipairs(p.Backpack:GetChildren()) do if tool:IsA("Tool") then table.insert(tools,tool) end end
        end)
        for _,tool in ipairs(tools) do
            pcall(function() tool.Parent=LocalPlayer.Backpack; n=n+1 end)
            if myHum then
                local handle=tool:FindFirstChild("Handle") or tool:FindFirstChildOfClass("BasePart")
                if handle then pcall(function()
                    local myRoot=myChar:FindFirstChild("HumanoidRootPart")
                    local orig=myRoot and myRoot.CFrame
                    if myRoot then myRoot.CFrame=handle.CFrame+Vector3.new(0,2,0) end
                    task.wait(0.05); myHum:EquipTool(tool); task.wait(0.05)
                    if myRoot and orig then myRoot.CFrame=orig end
                end) end
            end
            task.wait(0.05)
        end; Notify("Steal attempt: "..#tools.." tools from "..p.Name)
    end)
    makeActionBtn(miscRow,"Steal All",126,0,100,Color3.fromRGB(40,28,6),function()
        local myChar=LocalPlayer.Character; local myRoot=myChar and myChar:FindFirstChild("HumanoidRootPart")
        local myHum=myChar and myChar:FindFirstChildOfClass("Humanoid"); local n=0
        for _,obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Tool") then
                local isOwned=false
                for _,pl in ipairs(Players:GetPlayers()) do
                    if obj.Parent==pl.Backpack or obj.Parent==pl.Character then
                        isOwned=true
                        if pl~=LocalPlayer then
                            pcall(function() obj.Parent=LocalPlayer.Backpack; n=n+1 end)
                            if myHum then
                                local handle=obj:FindFirstChild("Handle") or obj:FindFirstChildOfClass("BasePart")
                                if handle and myRoot then pcall(function()
                                    local orig=myRoot.CFrame; myRoot.CFrame=handle.CFrame+Vector3.new(0,2,0)
                                    task.wait(0.04); myHum:EquipTool(obj); task.wait(0.04); myRoot.CFrame=orig
                                end) end
                            end
                        end; break
                    end
                end
                if not isOwned and myRoot then
                    local handle=obj:FindFirstChild("Handle") or obj:FindFirstChildOfClass("BasePart")
                    if handle then pcall(function()
                        local orig=myRoot.CFrame; myRoot.CFrame=handle.CFrame+Vector3.new(0,2,0)
                        task.wait(0.04); if myHum then myHum:EquipTool(obj) end; task.wait(0.04); myRoot.CFrame=orig; n=n+1
                    end) end
                end; task.wait(0.02)
            end
        end; Notify("Steal All: "..n.." tools")
    end)
    makeActionBtn(miscRow,"Spectate",234,0,98,Color3.fromRGB(14,14,50),function()
        local p=getVic(); if not p then return end; local char=p.Character
        local root=char and char:FindFirstChild("HumanoidRootPart"); if not root then return end
        pcall(function()
            workspace.CurrentCamera.CameraSubject=char:FindFirstChildOfClass("Humanoid") or root
            workspace.CurrentCamera.CameraType=Enum.CameraType.Follow
        end); Notify("Spectating "..p.Name)
    end)
    local misc2Row=Instance.new("Frame"); misc2Row.Size=UDim2.new(1,-20,0,30); misc2Row.Position=UDim2.new(0,10,0,y)
    misc2Row.BackgroundTransparency=1; misc2Row.Parent=page; y=y+38
    makeActionBtn(misc2Row,"Unspectate",0,0,108,Color3.fromRGB(10,10,40),function()
        pcall(function()
            local char=LocalPlayer.Character; local hum=char and char:FindFirstChildOfClass("Humanoid")
            workspace.CurrentCamera.CameraSubject=hum or (char and char:FindFirstChild("HumanoidRootPart"))
            workspace.CurrentCamera.CameraType=Enum.CameraType.Custom
        end); Notify("Camera restored")
    end)
    local loopKillActive=false; local loopKillLoop=nil
    local lkb=makeActionBtn(misc2Row,"Loop Kill: OFF",116,0,128,Color3.fromRGB(90,12,12),function() end)
    lkb.MouseButton1Click:Connect(function()
        loopKillActive=not loopKillActive
        lkb.Text=loopKillActive and "Loop Kill: ON" or "Loop Kill: OFF"
        tween(lkb,{BackgroundColor3=loopKillActive and Color3.fromRGB(160,16,16) or Color3.fromRGB(90,12,12)},0.15):Play()
        if loopKillActive then
            loopKillLoop=task.spawn(function()
                while loopKillActive do
                    local p=vicSelected; if p then killPlayer(p) end; task.wait(0.5)
                end
            end); Notify("Loop kill → "..(vicSelected and vicSelected.Name or "nobody"))
        else if loopKillLoop then pcall(function() task.cancel(loopKillLoop) end); loopKillLoop=nil end; Notify("Loop kill stopped") end
    end)
    local lkaActive=false; local lkaLoop=nil
    local lkab=makeActionBtn(misc2Row,"Loop Kill All: OFF",252,0,150,Color3.fromRGB(70,8,8),function() end)
    lkab.TextSize=10
    lkab.MouseButton1Click:Connect(function()
        lkaActive=not lkaActive
        lkab.Text=lkaActive and "Loop Kill All: ON" or "Loop Kill All: OFF"
        tween(lkab,{BackgroundColor3=lkaActive and Color3.fromRGB(130,12,12) or Color3.fromRGB(70,8,8)},0.15):Play()
        if lkaActive then
            lkaLoop=task.spawn(function()
                while lkaActive do
                    for _,p in ipairs(Players:GetPlayers()) do if p~=LocalPlayer then killPlayer(p) end end; task.wait(0.5)
                end
            end); Notify("Loop kill ALL started")
        else if lkaLoop then pcall(function() task.cancel(lkaLoop) end); lkaLoop=nil end; Notify("Loop kill ALL stopped") end
    end)
    page.CanvasSize=UDim2.new(0,0,0,y+20)
end


-- ============================================================
-- PAGE: MISC
-- ============================================================
do
    local page=pageFrames["Misc"]; local y=8
    makeSectionHeader(page,"Fun Features",y); y=y+28
    makeToggle(page,"Spin Bot",y,false,function(v) Features.SpinBot=v end); y=y+40
    makeToggle(page,"Rainbow Character",y,false,function(v) Features.Rainbow=v end); y=y+40
    makeToggle(page,"Auto Clicker",y,false,function(v)
        Features.AutoClicker=v
        if v then task.spawn(function()
            while Features.AutoClicker do
                local vms=game:GetService("VirtualInputManager")
                pcall(function()
                    vms:SendMouseButtonEvent(0,0,0,true,game,1)
                    vms:SendMouseButtonEvent(0,0,0,false,game,1)
                end); task.wait(0.05)
            end
        end) end
        Notify("Auto Clicker "..(v and "ON" or "OFF"))
    end); y=y+40
    makeToggle(page,"Rainbow Tools",y,false,function(v)
        Features.RainbowTools=v
        if v then task.spawn(function()
            while Features.RainbowTools do
                local hue=(tick()%5)/5
                for _,tool in pairs(LocalPlayer.Backpack:GetChildren()) do
                    if tool:IsA("Tool") then local part=tool:FindFirstChildWhichIsA("BasePart")
                        if part then pcall(function() part.Color=Color3.fromHSV(hue,1,1) end) end
                    end
                end
                local char=LocalPlayer.Character
                if char then for _,tool in pairs(char:GetChildren()) do
                    if tool:IsA("Tool") then local part=tool:FindFirstChildWhichIsA("BasePart")
                        if part then pcall(function() part.Color=Color3.fromHSV(hue,1,1) end) end
                    end
                end end
                task.wait(0.1)
            end
        end) end
    end); y=y+40
    y=y+8; makeSectionHeader(page,"Utility",y); y=y+28
    makeToggle(page,"Anti-Cheat Bypass",y,false,function(v)
        Features.AntiCheatBypass=v; Notify("Anti-Cheat Bypass "..(v and "ON" or "OFF"))
    end); y=y+40
    local hubBtn=Instance.new("TextButton")
    hubBtn.Size=UDim2.new(0,200,0,34); hubBtn.Position=UDim2.new(0,10,0,y)
    hubBtn.BackgroundColor3=Color3.fromRGB(14,90,200); hubBtn.BorderSizePixel=0
    hubBtn.Font=Enum.Font.GothamBold; hubBtn.TextSize=13
    hubBtn.TextColor3=Color3.fromRGB(220,240,255); hubBtn.Text="Script Hub"; hubBtn.Parent=page
    hubBtn.MouseButton1Click:Connect(function() Notify("Script Hub — Coming Soon!") end)
end


-- ============================================================
-- PAGE: SETTINGS
-- ============================================================
do
    local page=pageFrames["Settings"]; local y=8
    makeSectionHeader(page,"UI Settings",y); y=y+28
    makeToggle(page,"RGB Glow Theme",y,true,function(v)
        if not v then tween(stroke,{Color=Color3.fromRGB(20,220,60)},0.3):Play() end
        Features.RGBTheme=v
    end); y=y+40
    makeToggle(page,"Background Blur",y,false,function(v) blur.Enabled=v end); y=y+40
    makeSlider(page,"UI Transparency",0,90,10,y,function(v) Main.BackgroundTransparency=v/100 end); y=y+58
    local kbLabel=Instance.new("TextLabel")
    kbLabel.Size=UDim2.new(1,-20,0,40); kbLabel.Position=UDim2.new(0,10,0,y)
    kbLabel.BackgroundTransparency=1; kbLabel.Font=Enum.Font.GothamSemibold; kbLabel.TextSize=13
    kbLabel.Text="Toggle UI : RightControl  |  Toggle Crosshair : RightAlt  |  Cycle Crosshair : V"
    kbLabel.TextColor3=Color3.fromRGB(160,255,160); kbLabel.TextXAlignment=Enum.TextXAlignment.Left; kbLabel.Parent=page
end


-- ============================================================
-- PAGE: CREDITS
-- ============================================================
do
    local page=pageFrames["Credits"]
    local title=Instance.new("TextLabel")
    title.Size=UDim2.new(1,-24,0,70); title.Position=UDim2.new(0,12,0,14)
    title.BackgroundTransparency=1; title.Font=Enum.Font.GothamBold; title.TextScaled=true
    title.TextColor3=Color3.fromRGB(200,255,200); title.Text="PERC.HUB\nMade by Percolization"; title.Parent=page
    local copyBtn=Instance.new("TextButton")
    copyBtn.Size=UDim2.new(0,280,0,36); copyBtn.Position=UDim2.new(0,12,0,96)
    copyBtn.Text="Copy Discord Invite"; copyBtn.Font=Enum.Font.GothamBold; copyBtn.TextSize=13
    copyBtn.BackgroundColor3=Color3.fromRGB(14,28,14); copyBtn.TextColor3=Color3.fromRGB(200,255,200)
    copyBtn.BorderSizePixel=0; copyBtn.Parent=page
    copyBtn.MouseButton1Click:Connect(function()
        if setclipboard then pcall(function() setclipboard("https://discord.gg/EaSnuqU3") end) end
        Notify("Discord invite copied!")
    end)
    local ver=Instance.new("TextLabel")
    ver.Size=UDim2.new(1,-24,0,24); ver.Position=UDim2.new(0,12,0,148)
    ver.BackgroundTransparency=1; ver.Font=Enum.Font.Gotham; ver.TextSize=12
    ver.TextColor3=Color3.fromRGB(120,200,120)
    ver.Text="PERC.HUB  •  Tha Bronx 3 Edition  •  v4.0  •  discord.gg/EaSnuqU3"
    ver.TextXAlignment=Enum.TextXAlignment.Left; ver.Parent=page
end


-- ── RGB stroke loop ───────────────────────────────────────────────
Features.RGBTheme=true
task.spawn(function()
    while task.wait(0.05) do
        if Features.RGBTheme then
            local h=(tick()%6)/6
            local hue=h*0.25+0.22
            stroke.Color=Color3.fromHSV(hue,0.9,1)
        end
    end
end)


-- ── RightControl: toggle UI ────────────────────────────────────────
local uiVisible=true
UserInputService.InputBegan:Connect(function(inp,gp)
    if gp then return end
    if inp.KeyCode==Enum.KeyCode.RightControl then
        uiVisible=not uiVisible; Main.Visible=uiVisible
        Notify("PERC.HUB  •  "..(uiVisible and "shown" or "hidden"))
    end
end)


Notify("PERC.HUB loaded  •  Tha Bronx 3  •  RightControl to toggle")


-- ── Crosshair (Pill selector) ─────────────────────────────────────
do
    local crosshairGui = Instance.new("ScreenGui")
    crosshairGui.Name = "PercHubCrosshair"
    crosshairGui.ResetOnSpawn = false
    crosshairGui.DisplayOrder = 999
    crosshairGui.IgnoreGuiInset = true
    crosshairGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    
    local PILLS = {
        {name="White PERCOCET", shape="oval", body=Color3.fromRGB(245,242,225), bevel=Color3.fromRGB(255,252,240), inner=Color3.fromRGB(230,226,205), stroke=Color3.fromRGB(185,178,148), text=Color3.fromRGB(155,142,100), dot=Color3.fromRGB(255,60,60), top="PERCOCET", bot="10/325", score=false},
        {name="Pink K56", shape="circle", body=Color3.fromRGB(248,150,175), bevel=Color3.fromRGB(255,185,205), inner=Color3.fromRGB(230,110,150), stroke=Color3.fromRGB(210,90,130), scoreC=Color3.fromRGB(175,50,90), text=Color3.fromRGB(130,20,60), dot=Color3.fromRGB(255,255,255), top="10 325", bot="K 56", score=true},
        {name="White M523", shape="circle", body=Color3.fromRGB(240,235,225), bevel=Color3.fromRGB(255,252,244), inner=Color3.fromRGB(210,204,190), stroke=Color3.fromRGB(160,150,135), scoreC=Color3.fromRGB(110,100,88), text=Color3.fromRGB(90,80,68), dot=Color3.fromRGB(255,60,60), top="M523", bot="10", score=true},
        {name="Blue M30", shape="circle", body=Color3.fromRGB(160,200,240), bevel=Color3.fromRGB(200,225,252), inner=Color3.fromRGB(110,160,215), stroke=Color3.fromRGB(80,140,210), scoreC=Color3.fromRGB(50,100,170), text=Color3.fromRGB(18,52,122), dot=Color3.fromRGB(255,255,255), top="M", bot="30", score=true},
        {name="Green S903", shape="bar", body=Color3.fromRGB(162,215,120), bevel=Color3.fromRGB(195,240,155), inner=Color3.fromRGB(118,175,76), stroke=Color3.fromRGB(88,148,52), scoreC=Color3.fromRGB(62,118,32), text=Color3.fromRGB(32,90,14), dot=Color3.fromRGB(255,60,60), secs={"S","90","3"}},
    }
    
    local currentPill = 1
    local crosshairVisible = true
    
    -- Create pill elements
    local pill = Instance.new("Frame")
    pill.Name = "Pill"
    pill.AnchorPoint = Vector2.new(0.5, 0.5)
    pill.Position = UDim2.new(0.5, 0, 0.5, 0)
    pill.BorderSizePixel = 0
    pill.ClipsDescendants = true
    pill.Parent = crosshairGui
    
    local pillCorner = Instance.new("UICorner")
    pillCorner.Parent = pill
    
    local pillStroke = Instance.new("UIStroke")
    pillStroke.Thickness = 2
    pillStroke.Parent = pill
    
    local innerShadow = Instance.new("Frame")
    innerShadow.AnchorPoint = Vector2.new(0.5, 0.5)
    innerShadow.Position = UDim2.new(0.5, 0, 0.5, 0)
    innerShadow.BackgroundTransparency = 1
    innerShadow.BorderSizePixel = 0
    innerShadow.ZIndex = 1
    innerShadow.Parent = pill
    
    local innerShadowCorner = Instance.new("UICorner")
    innerShadowCorner.Parent = innerShadow
    
    local innerShadowStroke = Instance.new("UIStroke")
    innerShadowStroke.Thickness = 1.2
    innerShadowStroke.Parent = innerShadow
    
    local bevel = Instance.new("Frame")
    bevel.AnchorPoint = Vector2.new(0.5, 0)
    bevel.Position = UDim2.new(0.5, 0, 0, 2)
    bevel.BackgroundTransparency = 0.55
    bevel.BorderSizePixel = 0
    bevel.ZIndex = 1
    bevel.Parent = pill
    
    local bevelCorner = Instance.new("UICorner")
    bevelCorner.Parent = bevel
    
    local scoreLine = Instance.new("Frame")
    scoreLine.AnchorPoint = Vector2.new(0.5, 0.5)
    scoreLine.Position = UDim2.new(0.5, 0, 0.5, 0)
    scoreLine.BorderSizePixel = 0
    scoreLine.ZIndex = 3
    scoreLine.Size = UDim2.new(0, 0, 0, 0)
    scoreLine.Parent = pill
    
    local topLabel = Instance.new("TextLabel")
    topLabel.BackgroundTransparency = 1
    topLabel.Font = Enum.Font.GothamBlack
    topLabel.TextXAlignment = Enum.TextXAlignment.Center
    topLabel.TextYAlignment = Enum.TextYAlignment.Center
    topLabel.ZIndex = 4
    topLabel.Parent = pill
    
    local botLabel = Instance.new("TextLabel")
    botLabel.BackgroundTransparency = 1
    botLabel.Font = Enum.Font.GothamBlack
    botLabel.TextXAlignment = Enum.TextXAlignment.Center
    botLabel.TextYAlignment = Enum.TextYAlignment.Center
    botLabel.ZIndex = 4
    botLabel.Parent = pill
    
    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 5, 0, 5)
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.Position = UDim2.new(0.5, 0, 0.5, 0)
    dot.BorderSizePixel = 0
    dot.ZIndex = 6
    dot.Parent = pill
    
    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot
    
    local dotCore = Instance.new("Frame")
    dotCore.Size = UDim2.new(0, 2, 0, 2)
    dotCore.AnchorPoint = Vector2.new(0.5, 0.5)
    dotCore.Position = UDim2.new(0.5, 0, 0.5, 0)
    dotCore.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    dotCore.BorderSizePixel = 0
    dotCore.ZIndex = 7
    dotCore.Parent = dot
    
    local dotCoreCorner = Instance.new("UICorner")
    dotCoreCorner.CornerRadius = UDim.new(1, 0)
    dotCoreCorner.Parent = dotCore
    
    local barScore1 = Instance.new("Frame")
    barScore1.AnchorPoint = Vector2.new(0.5, 0.5)
    barScore1.BorderSizePixel = 0
    barScore1.ZIndex = 3
    barScore1.Size = UDim2.new(0, 0, 0, 0)
    barScore1.Parent = pill
    
    local barScore2 = Instance.new("Frame")
    barScore2.AnchorPoint = Vector2.new(0.5, 0.5)
    barScore2.BorderSizePixel = 0
    barScore2.ZIndex = 3
    barScore2.Size = UDim2.new(0, 0, 0, 0)
    barScore2.Parent = pill
    
    local secLabels = {}
    for i = 1, 3 do
        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBlack
        lbl.TextXAlignment = Enum.TextXAlignment.Center
        lbl.TextYAlignment = Enum.TextYAlignment.Center
        lbl.ZIndex = 4
        lbl.Size = UDim2.new(0, 0, 0, 0)
        lbl.Parent = pill
        secLabels[i] = lbl
    end
    
    -- Notification system for pill changes
    local notifGui = Instance.new("ScreenGui")
    notifGui.Name = "PillNotification"
    notifGui.ResetOnSpawn = false
    notifGui.DisplayOrder = 1000
    notifGui.IgnoreGuiInset = true
    notifGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    
    local notifFrame = Instance.new("Frame")
    notifFrame.Size = UDim2.new(0, 200, 0, 40)
    notifFrame.Position = UDim2.new(0.5, 0, 0.85, 0)
    notifFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    notifFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    notifFrame.BorderSizePixel = 0
    notifFrame.BackgroundTransparency = 1
    notifFrame.Parent = notifGui
    
    local notifCorner = Instance.new("UICorner")
    notifCorner.CornerRadius = UDim.new(0, 8)
    notifCorner.Parent = notifFrame
    
    local notifStroke = Instance.new("UIStroke")
    notifStroke.Color = Color3.fromRGB(138, 43, 226)
    notifStroke.Thickness = 2
    notifStroke.Transparency = 1
    notifStroke.Parent = notifFrame
    
    local notifLabel = Instance.new("TextLabel")
    notifLabel.Size = UDim2.new(1, 0, 1, 0)
    notifLabel.BackgroundTransparency = 1
    notifLabel.Font = Enum.Font.GothamBold
    notifLabel.TextSize = 14
    notifLabel.TextColor3 = Color3.fromRGB(186, 85, 211)
    notifLabel.TextTransparency = 1
    notifLabel.Parent = notifFrame
    
    local function showNotification(text)
        notifLabel.Text = text
        
        -- Fade in
        local fadeIn = game:GetService("TweenService"):Create(notifFrame, TweenInfo.new(0.2), {BackgroundTransparency = 0.1})
        local fadeInStroke = game:GetService("TweenService"):Create(notifStroke, TweenInfo.new(0.2), {Transparency = 0.3})
        local fadeInText = game:GetService("TweenService"):Create(notifLabel, TweenInfo.new(0.2), {TextTransparency = 0})
        
        fadeIn:Play()
        fadeInStroke:Play()
        fadeInText:Play()
        
        -- Wait then fade out
        task.wait(1.5)
        
        local fadeOut = game:GetService("TweenService"):Create(notifFrame, TweenInfo.new(0.3), {BackgroundTransparency = 1})
        local fadeOutStroke = game:GetService("TweenService"):Create(notifStroke, TweenInfo.new(0.3), {Transparency = 1})
        local fadeOutText = game:GetService("TweenService"):Create(notifLabel, TweenInfo.new(0.3), {TextTransparency = 1})
        
        fadeOut:Play()
        fadeOutStroke:Play()
        fadeOutText:Play()
    end
    
    local pillHalfW, pillHalfH = 30, 30
    
    local function applyPill(idx)
        local p = PILLS[idx]
        currentPill = idx
        pill.BackgroundColor3 = p.body
        pillStroke.Color = p.stroke
        dot.BackgroundColor3 = p.dot
        bevel.BackgroundColor3 = p.bevel
        innerShadowStroke.Color = p.inner
        scoreLine.Size = UDim2.new(0, 0, 0, 0)
        topLabel.Size = UDim2.new(0, 0, 0, 0)
        botLabel.Size = UDim2.new(0, 0, 0, 0)
        barScore1.Size = UDim2.new(0, 0, 0, 0)
        barScore2.Size = UDim2.new(0, 0, 0, 0)
        for _, l in ipairs(secLabels) do
            l.Size = UDim2.new(0, 0, 0, 0)
        end
        
        if p.shape == "circle" then
            local D = 60
            pillHalfW, pillHalfH = D/2, D/2
            pill.Size = UDim2.new(0, D, 0, D)
            pillCorner.CornerRadius = UDim.new(1, 0)
            innerShadow.Size = UDim2.new(0, D-6, 0, D-6)
            innerShadowCorner.CornerRadius = UDim.new(1, 0)
            bevel.Size = UDim2.new(0, D-14, 0, D*0.28)
            bevelCorner.CornerRadius = UDim.new(1, 0)
            if p.score then
                scoreLine.Size = UDim2.new(1, 0, 0, 1.8)
                scoreLine.BackgroundColor3 = p.scoreC
            end
            topLabel.Size = UDim2.new(1, 0, 0.5, -1)
            topLabel.Position = UDim2.new(0, 0, 0, 0)
            topLabel.TextSize = 9
            topLabel.TextColor3 = p.text
            topLabel.Text = p.top
            botLabel.Size = UDim2.new(1, 0, 0.5, -1)
            botLabel.Position = UDim2.new(0, 0, 0.5, 1)
            botLabel.TextSize = 14
            botLabel.TextColor3 = p.text
            botLabel.Text = p.bot
        elseif p.shape == "oval" then
            local W, H = 96, 48
            pillHalfW, pillHalfH = W/2, H/2
            pill.Size = UDim2.new(0, W, 0, H)
            pillCorner.CornerRadius = UDim.new(0.5, 0)
            innerShadow.Size = UDim2.new(0, W-6, 0, H-6)
            innerShadowCorner.CornerRadius = UDim.new(0.5, 0)
            bevel.Size = UDim2.new(0, W-20, 0, H*0.3)
            bevelCorner.CornerRadius = UDim.new(0.5, 0)
            topLabel.Size = UDim2.new(1, 0, 0.5, -1)
            topLabel.Position = UDim2.new(0, 0, 0, 2)
            topLabel.TextSize = 8
            topLabel.TextColor3 = p.text
            topLabel.Text = p.top
            botLabel.Size = UDim2.new(1, 0, 0.5, -2)
            botLabel.Position = UDim2.new(0, 0, 0.5, 1)
            botLabel.TextSize = 10
            botLabel.TextColor3 = p.text
            botLabel.Text = p.bot
        elseif p.shape == "bar" then
            local W, H = 126, 42
            pillHalfW, pillHalfH = W/2, H/2
            pill.Size = UDim2.new(0, W, 0, H)
            pillCorner.CornerRadius = UDim.new(0, 8)
            innerShadow.Size = UDim2.new(0, W-6, 0, H-6)
            innerShadowCorner.CornerRadius = UDim.new(0, 5)
            bevel.Size = UDim2.new(0, W-20, 0, H*0.28)
            bevelCorner.CornerRadius = UDim.new(0, 6)
            barScore1.Size = UDim2.new(0, 1.8, 1, 0)
            barScore1.Position = UDim2.new(0, 42, 0.5, 0)
            barScore1.BackgroundColor3 = p.scoreC
            barScore2.Size = UDim2.new(0, 1.8, 1, 0)
            barScore2.Position = UDim2.new(0, 84, 0.5, 0)
            barScore2.BackgroundColor3 = p.scoreC
            local sw = 42
            for i, lbl in ipairs(secLabels) do
                lbl.Size = UDim2.new(0, sw, 1, 0)
                lbl.Position = UDim2.new(0, (i-1)*sw, 0, 0)
                lbl.TextSize = (p.secs[i] == "90") and 14 or 13
                lbl.TextColor3 = p.text
                lbl.Text = p.secs[i]
            end
        end
        
        -- Show notification
        showNotification("Crosshair: " .. p.name)
    end
    
    applyPill(1)
    
    RunService:BindToRenderStep("PercHubCrosshairFollow", Enum.RenderPriority.Input.Value+1, function()
        if not crosshairVisible then return end
        local mouse = UserInputService:GetMouseLocation()
        pill.Position = UDim2.new(0, mouse.X, 0, mouse.Y)
    end)
    
    UserInputService.InputBegan:Connect(function(inp, gp)
        if gp then return end
        
        -- RightAlt: Toggle crosshair visibility
        if inp.KeyCode == Enum.KeyCode.RightAlt then
            crosshairVisible = not crosshairVisible
            pill.Visible = crosshairVisible
            if crosshairVisible then
                showNotification("Crosshair: " .. PILLS[currentPill].name)
            else
                showNotification("Crosshair: OFF")
            end
        end
        
        -- V key: Cycle through pills
        if inp.KeyCode == Enum.KeyCode.V and crosshairVisible then
            currentPill = currentPill + 1
            if currentPill > #PILLS then
                currentPill = 1
            end
            applyPill(currentPill)
        end
    end)
end
-- End of PERC.HUB




-- Wait 10 seconds so it fully loads
task.wait(10)


-- Load second script (dupe)
pcall(function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/percolization/percdupee/refs/heads/main/Dupe.lua"))()
end)