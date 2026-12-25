-- open sourced this cuz i ain’t paying for no obfuscator and its vibe coded anyways<3
-- also i spent a ton of time on the UI hope u like

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local function blankName(length)
    return string.rep("\u{200B}", length or 20)
end
local guiName = blankName(20)
if CoreGui:FindFirstChild(guiName) then return end

local Player = Players.LocalPlayer
local defaultGravity = workspace.Gravity

local configFile = "haunteddnicolas_universal_fly_config.json"
local config = {
    toggledOn = false,
    flySpeed = 100,
    collapsed = false,
    position = { XScale = 0.5, XOffset = 0, YScale = 0.5, YOffset = 0 },
    controllerKeybind = "L3",
    keyboardKeybind = "L"
}

local function saveConfig()
    pcall(function()
        writefile(configFile, HttpService:JSONEncode(config))
    end)
end

local function loadConfig()
    if not isfile(configFile) then return end
    local success, data = pcall(function()
        return HttpService:JSONDecode(readfile(configFile))
    end)
    if success and data then
        config.toggledOn = data.toggledOn == true
        config.flySpeed = tonumber(data.flySpeed) or 100
        config.collapsed = data.collapsed == true
        if data.position then
            config.position = data.position
        end
        if data.controllerKeybind then
            config.controllerKeybind = data.controllerKeybind
        end
        if data.keyboardKeybind then
            config.keyboardKeybind = data.keyboardKeybind
        end
    end
end

loadConfig()

local isToggled = config.toggledOn

local Connections = {}
local function track(conn)
    table.insert(Connections, conn)
    return conn
end

local gui = Instance.new("ScreenGui")
gui.Name = guiName
gui.Parent = CoreGui
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local viewportSize = workspace.CurrentCamera.ViewportSize
local baseScale = math.min(viewportSize.X / 800, viewportSize.Y / 600, 1.5)
local scale = (UserInputService.TouchEnabled and viewportSize.X < 768) and baseScale * 1.3 or (UserInputService.TouchEnabled and baseScale * 0.9 or baseScale * 1.1)

local panelOriginalHeight = 120
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 180 * scale, 0, panelOriginalHeight * scale)
panel.Position = UDim2.new(config.position.XScale, config.position.XOffset, config.position.YScale, config.position.YOffset)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
panel.BackgroundTransparency = 0.02
panel.BorderSizePixel = 0
panel.Active = true
panel.Draggable = true
panel.Parent = gui

Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12 * scale)
local panelStroke = Instance.new("UIStroke", panel)
panelStroke.Color = Color3.fromRGB(0, 0, 0)
panelStroke.Transparency = 0.10
panelStroke.Thickness = 3 * scale

local currentParticles = nil

local function createParticles(parent, count)
    if currentParticles then
        currentParticles.running = false
        for _, p in ipairs(currentParticles.particles) do
            if p.object and p.object.Parent then
                p.object:Destroy()
            end
        end
    end
    
    local newBatch = {
        running = true,
        particles = {}
    }
    
    for i = 1, count do
        local ball = Instance.new("Frame")
        ball.Name = blankName(20)
        local size = math.random(2, 4)
        ball.Size = UDim2.new(0, size * scale, 0, size * scale)
        ball.Position = UDim2.new(
            math.random(5, 95) / 100, 0,
            math.random(5, 95) / 100, 0
        )
        ball.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        ball.BackgroundTransparency = math.random(20, 60) / 100
        ball.BorderSizePixel = 0
        ball.ZIndex = 0
        ball.Parent = parent
        
        local uiCorner = Instance.new("UICorner")
        uiCorner.CornerRadius = UDim.new(1, 0)
        uiCorner.Parent = ball
        
        local verticalSpeed = math.random(8, 18) / 100
        local horizontalSpeed = math.random(1, 3) / 100
        
        table.insert(newBatch.particles, {
            object = ball,
            verticalSpeed = verticalSpeed,
            horizontalSpeed = horizontalSpeed
        })
    end
    
    task.spawn(function()
        while newBatch.running and parent and parent.Parent do
            local delta = RunService.RenderStepped:Wait()
            for _, p in ipairs(newBatch.particles) do
                local obj = p.object
                if obj and obj.Parent then
                    local currentX = obj.Position.X.Scale
                    local currentY = obj.Position.Y.Scale
                    local newX = currentX + p.horizontalSpeed * delta
                    local newY = currentY - p.verticalSpeed * delta
                    
                    if newY < 0 then
                        newY = 1
                        newX = math.random(5, 95) / 100
                    end
                    if newX > 0.98 then
                        newX = 0.02
                    end
                    
                    obj.Position = UDim2.new(newX, 0, newY, 0)
                end
            end
        end
    end)
    
    currentParticles = newBatch
    return newBatch.particles
end

createParticles(panel, 10)

local header = Instance.new("Frame")
header.Size = UDim2.new(1,0,0,32*scale)
header.BackgroundTransparency = 1
header.Parent = panel

local headerLabel = Instance.new("TextLabel")
headerLabel.Size = UDim2.new(1,-60*scale,1,0)
headerLabel.Position = UDim2.new(0.5,0,0.5,-5*scale)
headerLabel.AnchorPoint = Vector2.new(0.5,0.5)
headerLabel.BackgroundTransparency = 1
headerLabel.Text = "Universal Fly"
headerLabel.Font = Enum.Font.GothamBold
headerLabel.TextSize = 16*scale
headerLabel.TextColor3 = Color3.fromRGB(255,255,255)
headerLabel.TextXAlignment = Enum.TextXAlignment.Center
headerLabel.Parent = header

local subHeader = Instance.new("TextLabel")
subHeader.Size = UDim2.new(1,0,0,14*scale)
subHeader.Position = UDim2.new(0,0,0.6,2*scale - 5*scale)
subHeader.BackgroundTransparency = 1
subHeader.Text = "made by haunteddnicolas"
subHeader.Font = Enum.Font.IndieFlower
subHeader.TextSize = 14*scale
subHeader.TextColor3 = Color3.fromRGB(200,200,200)
subHeader.TextXAlignment = Enum.TextXAlignment.Center
subHeader.Parent = header

local collapseBtn = Instance.new("ImageButton")
collapseBtn.Size = UDim2.new(0,22*scale,0,22*scale)
collapseBtn.Position = UDim2.new(0,4*scale,0,4*scale)
collapseBtn.BackgroundTransparency = 1
collapseBtn.Image = "rbxassetid://137805819128674"
collapseBtn.AutoButtonColor = false
collapseBtn.Selectable = false
collapseBtn.Parent = header

local closeBtn = Instance.new("ImageButton")
closeBtn.Size = UDim2.new(0,22*scale,0,22*scale)
closeBtn.Position = UDim2.new(1,-26*scale,0,4*scale)
closeBtn.BackgroundTransparency = 1
closeBtn.Image = "rbxassetid://132261474823036"
closeBtn.AutoButtonColor = false
closeBtn.Selectable = false
closeBtn.Parent = header

local flyText = Instance.new("TextLabel")
flyText.Size = UDim2.new(0,60*scale,0,25*scale)
flyText.Position = UDim2.new(0,-1*scale,0,50*scale)
flyText.BackgroundTransparency = 1
flyText.Text = "Fly"
flyText.TextColor3 = Color3.fromRGB(255,255,255)
flyText.TextSize = 28*scale
flyText.Font = Enum.Font.GothamBold
flyText.TextXAlignment = Enum.TextXAlignment.Center
flyText.Parent = panel

local lastValidSpeed = config.flySpeed
local speedContainer = Instance.new("Frame")
speedContainer.Size = UDim2.new(0,150*scale,0,22*scale)
speedContainer.Position = UDim2.new(0,35*scale,0,90*scale)
speedContainer.BackgroundTransparency = 1
speedContainer.Parent = panel

local decrementBtn = Instance.new("TextButton")
decrementBtn.Size = UDim2.new(0,22*scale,0,22*scale)
decrementBtn.Position = UDim2.new(0,0,0,0)
decrementBtn.BackgroundColor3 = Color3.fromRGB(20,20,20)
decrementBtn.BackgroundTransparency = 0.2
decrementBtn.TextColor3 = Color3.fromRGB(255,255,255)
decrementBtn.Text = "-"
decrementBtn.TextSize = 18*scale
decrementBtn.Font = Enum.Font.GothamBold
decrementBtn.BorderSizePixel = 0
decrementBtn.AutoButtonColor = false
decrementBtn.Selectable = false
decrementBtn.Parent = speedContainer
Instance.new("UICorner", decrementBtn).CornerRadius = UDim.new(0,6*scale)

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0,60*scale,0,22*scale)
speedBox.Position = UDim2.new(0,27*scale,0,0)
speedBox.BackgroundColor3 = Color3.fromRGB(20,20,20)
speedBox.BackgroundTransparency = 0.2
speedBox.TextColor3 = Color3.fromRGB(255,255,255)
speedBox.Text = tostring(config.flySpeed)
speedBox.Font = Enum.Font.GothamBold
speedBox.TextSize = 14*scale
speedBox.ClearTextOnFocus = false
speedBox.BorderSizePixel = 0
speedBox.Selectable = false
speedBox.Parent = speedContainer
Instance.new("UICorner", speedBox).CornerRadius = UDim.new(0,6*scale)

local incrementBtn = Instance.new("TextButton")
incrementBtn.Size = UDim2.new(0,22*scale,0,22*scale)
incrementBtn.Position = UDim2.new(0,92*scale,0,0)
incrementBtn.BackgroundColor3 = Color3.fromRGB(20,20,20)
incrementBtn.BackgroundTransparency = 0.2
incrementBtn.TextColor3 = Color3.fromRGB(255,255,255)
incrementBtn.Text = "+"
incrementBtn.TextSize = 18*scale
incrementBtn.Font = Enum.Font.GothamBold
incrementBtn.BorderSizePixel = 0
incrementBtn.AutoButtonColor = false
incrementBtn.Selectable = false
incrementBtn.Parent = speedContainer
Instance.new("UICorner", incrementBtn).CornerRadius = UDim.new(0,6*scale)

local Character, Humanoid, RootPart
local flyActive = false
local flyConnection = nil

local function startFly()
    if flyActive or not RootPart or not Humanoid then return end
    flyActive = true
    workspace.Gravity = 0
    flyConnection = RunService.Heartbeat:Connect(function()
        local Camera = workspace.CurrentCamera
        local MoveDirection = Vector3.zero
        local FlySpeed = tonumber(speedBox.Text) or lastValidSpeed

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then MoveDirection += Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then MoveDirection -= Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then MoveDirection += Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then MoveDirection -= Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then MoveDirection += Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then MoveDirection -= Vector3.new(0,1,0) end

        local TouchModule = Player.PlayerScripts:FindFirstChild("PlayerModule")
        if TouchModule then
            local ControlModule = require(TouchModule:WaitForChild("ControlModule"))
            local MobileInput = ControlModule:GetMoveVector()
            if MobileInput.Magnitude > 0 then
                MoveDirection += (Camera.CFrame.LookVector * -MobileInput.Z + Camera.CFrame.RightVector * MobileInput.X)
            end
        end

        if MoveDirection.Magnitude > 0 then MoveDirection = MoveDirection.Unit end
        RootPart.AssemblyLinearVelocity = MoveDirection * FlySpeed
    end)
end

local function stopFly()
    if not flyActive then return end
    flyActive = false
    if flyConnection then flyConnection:Disconnect() flyConnection = nil end
    if RootPart then RootPart.AssemblyLinearVelocity = Vector3.zero end
    workspace.Gravity = defaultGravity
end

local function setupCharacter(char)
    Character = char
    Humanoid = char:WaitForChild("Humanoid")
    RootPart = char:WaitForChild("HumanoidRootPart")
    if isToggled and not flyActive then
        startFly()
    end
end

setupCharacter(Player.Character or Player.CharacterAdded:Wait())
track(Player.CharacterAdded:Connect(setupCharacter))

local gap = 4 * scale

local function cleanKeyName(rawName)
    if rawName:find("Button") == 1 then
        return rawName:sub(7)
    elseif rawName:find("DPad") == 1 then
        return rawName:sub(5)
    else
        return rawName
    end
end

local function getDisplayName(rawName)
    if rawName == "Up" or rawName == "Down" or rawName == "Left" or rawName == "Right" then
        return "D-Pad " .. rawName
    else
        return "Button\n" .. rawName
    end
end

local leftKeyBtn = Instance.new("TextButton")
leftKeyBtn.Size = UDim2.new(0,26*scale,0,22*scale)
leftKeyBtn.Position = UDim2.new(0, (28 - 22 - gap/scale) * scale, 0, 90*scale)
leftKeyBtn.BackgroundColor3 = Color3.fromRGB(20,20,20)
leftKeyBtn.BackgroundTransparency = 0.2
leftKeyBtn.TextColor3 = Color3.fromRGB(255,255,255)
leftKeyBtn.Text = getDisplayName(config.controllerKeybind)
leftKeyBtn.Font = Enum.Font.GothamBold
leftKeyBtn.TextSize = 8.5*scale
leftKeyBtn.TextWrapped = true
leftKeyBtn.TextXAlignment = Enum.TextXAlignment.Center
leftKeyBtn.TextYAlignment = Enum.TextYAlignment.Center
leftKeyBtn.TextTransparency = 0
leftKeyBtn.BorderSizePixel = 0
leftKeyBtn.ZIndex = 5
leftKeyBtn.AutoButtonColor = false
leftKeyBtn.Selectable = false
leftKeyBtn.Parent = panel
Instance.new("UICorner", leftKeyBtn).CornerRadius = UDim.new(0,6*scale)

local rightKeyBtn = Instance.new("TextButton")
rightKeyBtn.Size = UDim2.new(0,26*scale,0,22*scale)
rightKeyBtn.Position = UDim2.new(0, (35.5 + 92 + 22 + gap/scale) * scale, 0, 90*scale)
rightKeyBtn.BackgroundColor3 = Color3.fromRGB(20,20,20)
rightKeyBtn.BackgroundTransparency = 0.2
rightKeyBtn.TextColor3 = Color3.fromRGB(255,255,255)
rightKeyBtn.Text = config.keyboardKeybind
rightKeyBtn.Font = Enum.Font.GothamBold
rightKeyBtn.TextSize = 14*scale
rightKeyBtn.TextWrapped = false
rightKeyBtn.TextXAlignment = Enum.TextXAlignment.Center
rightKeyBtn.TextYAlignment = Enum.TextYAlignment.Center
rightKeyBtn.TextTransparency = 0
rightKeyBtn.BorderSizePixel = 0
rightKeyBtn.ZIndex = 5
rightKeyBtn.AutoButtonColor = false
rightKeyBtn.Selectable = false
rightKeyBtn.Parent = panel
Instance.new("UICorner", rightKeyBtn).CornerRadius = UDim.new(0,6*scale)

local listeningLeft = false
local listeningRight = false
local oldLeft = config.controllerKeybind
local oldRight = config.keyboardKeybind
local cooldown = false

local function acceptLeft(newKey)
    if cooldown then return end
    cooldown = true
    task.wait(0.1)
    cooldown = false
    
    config.controllerKeybind = newKey
    saveConfig()
    leftKeyBtn.Text = getDisplayName(newKey)
    leftKeyBtn.TextSize = 8.5*scale
    leftKeyBtn.TextTransparency = 0
    listeningLeft = false
end

local function acceptRight(newKey)
    if cooldown then return end
    cooldown = true
    task.wait(0.1)
    cooldown = false
    
    config.keyboardKeybind = newKey
    saveConfig()
    rightKeyBtn.Text = newKey
    rightKeyBtn.TextTransparency = 0
    listeningRight = false
end

local function cancelLeft()
    listeningLeft = false
    leftKeyBtn.Text = getDisplayName(oldLeft)
    leftKeyBtn.TextSize = 8.5*scale
    leftKeyBtn.TextTransparency = 0
end

local function cancelRight()
    listeningRight = false
    rightKeyBtn.Text = oldRight
    rightKeyBtn.TextTransparency = 0
end

leftKeyBtn.MouseButton1Click:Connect(function()
    if listeningLeft then
        cancelLeft()
        return
    end
    listeningLeft = true
    oldLeft = config.controllerKeybind
    leftKeyBtn.Text = "..."
    leftKeyBtn.TextSize = 14*scale
    leftKeyBtn.TextTransparency = 0.3
end)

rightKeyBtn.MouseButton1Click:Connect(function()
    if listeningRight then
        cancelRight()
        return
    end
    listeningRight = true
    oldRight = config.keyboardKeybind
    rightKeyBtn.Text = "..."
    rightKeyBtn.TextTransparency = 0.3
end)

local function saveSpeedToConfig()
    config.flySpeed = tonumber(speedBox.Text) or lastValidSpeed
    saveConfig()
end

speedBox.FocusLost:Connect(function()
    local value = tonumber(speedBox.Text)
    if value then 
        lastValidSpeed = value
        speedBox.Text = tostring(lastValidSpeed)
    else 
        speedBox.Text = tostring(lastValidSpeed)
    end
    saveSpeedToConfig()
end)

decrementBtn.MouseButton1Click:Connect(function()
    local currentValue = tonumber(speedBox.Text) or lastValidSpeed
    lastValidSpeed = math.max(0,currentValue-10)
    speedBox.Text = tostring(lastValidSpeed)
    saveSpeedToConfig()
end)

incrementBtn.MouseButton1Click:Connect(function()
    local currentValue = tonumber(speedBox.Text) or lastValidSpeed
    lastValidSpeed = currentValue+10
    speedBox.Text = tostring(lastValidSpeed)
    saveSpeedToConfig()
end)

local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0,49*scale,0,23*scale)
toggleButton.Position = UDim2.new(0,120*scale,0,50*scale)
toggleButton.BackgroundColor3 = Color3.fromRGB(20,20,20)
toggleButton.BackgroundTransparency = 0.2
toggleButton.Text = "OFF"
toggleButton.TextColor3 = Color3.fromRGB(255,255,255)
toggleButton.TextSize = 12*scale
toggleButton.Font = Enum.Font.GothamBold
toggleButton.BorderSizePixel = 0
toggleButton.AutoButtonColor = false
toggleButton.Selectable = false
toggleButton.Parent = panel
Instance.new("UICorner", toggleButton).CornerRadius = UDim.new(0,(23*scale)/2)

local middleImage = Instance.new("ImageLabel")
middleImage.Size = UDim2.new(0,30*scale,0,30*scale)
middleImage.Position = UDim2.new(0.5, 0, 0.5, 0)
middleImage.AnchorPoint = Vector2.new(0.5, 0.5)
middleImage.BackgroundTransparency = 1
middleImage.Image = "rbxassetid://73598966558406"
middleImage.Parent = panel
local middleStroke = Instance.new("UIStroke", middleImage)
middleStroke.Color = Color3.fromRGB(0, 0, 0)
middleStroke.Transparency = 0.2

task.spawn(function()
    local ok, result = pcall(function()
        local url = "https://raw.githubusercontent.com/drowsynicolas/drowsynicolas-ODH-icon/refs/heads/main/image.png"
        writefile("img.png", game:HttpGet(url))
        return getcustomasset("img.png")
    end)
    if ok and result and middleImage and middleImage.Parent then
        middleImage.Image = result
    end
end)

local function setZIndexRecursive(obj, zIndex)
    if obj:IsA("GuiObject") and not obj.Name:find("FloatingParticle") then
        obj.ZIndex = zIndex
    end
    for _, child in ipairs(obj:GetChildren()) do
        setZIndexRecursive(child, zIndex)
    end
end
setZIndexRecursive(panel, 5)
if currentParticles and currentParticles.particles then
    for _, p in ipairs(currentParticles.particles) do
        if p.object then p.object.ZIndex = 0 end
    end
end

local function updateToggleVisual()
    toggleButton.Text = isToggled and "ON" or "OFF"
end

updateToggleVisual()

local function toggleFlyState()
    isToggled = not isToggled
    updateToggleVisual()
    config.toggledOn = isToggled
    saveConfig()
    if isToggled then
        startFly()
    else
        stopFly()
    end
end

toggleButton.MouseButton1Click:Connect(toggleFlyState)

track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if cooldown then return end

    if listeningLeft then
        if input.UserInputType == Enum.UserInputType.Gamepad1 or input.UserInputType == Enum.UserInputType.Gamepad2 then
            local name = input.KeyCode.Name
            if name ~= "DPadUp" and name ~= "DPadDown" and name ~= "DPadLeft" and name ~= "DPadRight" and name ~= "ButtonA" then
                acceptLeft(cleanKeyName(name))
            end
        end
        return
    end

    if listeningRight then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local name = input.KeyCode.Name
            if #name == 1 and name:match("^[A-Z]$") then
                acceptRight(name)
            end
        end
        return
    end

    local keyName = input.KeyCode.Name
    local cleanName = cleanKeyName(keyName)
    if cleanName == config.controllerKeybind or keyName == config.keyboardKeybind then
        toggleFlyState()
    end
end))

track(UserInputService.InputChanged:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if cooldown then return end
    
    if listeningLeft then
        if input.UserInputType == Enum.UserInputType.Gamepad1 or input.UserInputType == Enum.UserInputType.Gamepad2 then
            local name = input.KeyCode.Name
            if name == "L2" or name == "R2" or name == "LT" or name == "RT" or name == "TriggerL" or name == "TriggerR" then
                acceptLeft(cleanKeyName(name))
            end
        end
        return
    end
end))

local dragStartPos = nil
local startFramePos = nil
local dragThresholdPixels = 5

panel.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragStartPos = input.Position
        startFramePos = panel.Position
    end
end)

panel.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if dragStartPos then
            local currentPos = panel.Position
            local deltaX = currentPos.X.Offset - startFramePos.X.Offset
            local deltaY = currentPos.Y.Offset - startFramePos.Y.Offset
            local distance = math.sqrt(deltaX^2 + deltaY^2)
            
            if distance >= dragThresholdPixels then
                config.position = {
                    XScale = currentPos.X.Scale,
                    XOffset = currentPos.X.Offset,
                    YScale = currentPos.Y.Scale,
                    YOffset = currentPos.Y.Offset
                }
                saveConfig()
            end
        end
        dragStartPos = nil
        startFramePos = nil
    end
end)

track(UserInputService.InputChanged:Connect(function(input)
    if dragStartPos and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStartPos
        panel.Position = UDim2.new(
            startFramePos.X.Scale,
            startFramePos.X.Offset + delta.X,
            startFramePos.Y.Scale,
            startFramePos.Y.Offset + delta.Y
        )
    end
end))

local collapsed = false
collapseBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    collapseBtn.Image = collapsed and "rbxassetid://92023845052369" or "rbxassetid://137805819128674"
    local targetHeight = collapsed and header.Size.Y.Offset or panelOriginalHeight*scale
    TweenService:Create(panel, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Size = UDim2.new(panel.Size.X.Scale, panel.Size.X.Offset, 0, targetHeight)}):Play()

    for _, child in pairs(panel:GetChildren()) do
        if child ~= header and not child.Name:find("FloatingParticle") then
            if child:IsA("GuiObject") then child.Visible = not collapsed child.Active = not collapsed end
        end
    end
    
    if collapsed then
        createParticles(panel, 5)
    else
        createParticles(panel, 10)
    end
    if currentParticles and currentParticles.particles then
        for _, p in ipairs(currentParticles.particles) do
            if p.object then p.object.ZIndex = 0 end
        end
    end

    config.collapsed = collapsed
    saveConfig()
end)

if config.collapsed then
    collapsed = true
    collapseBtn.Image = "rbxassetid://92023845052369"
    panel.Size = UDim2.new(panel.Size.X.Scale, panel.Size.X.Offset, 0, header.Size.Y.Offset)
    for _, child in pairs(panel:GetChildren()) do
        if child ~= header and not child.Name:find("FloatingParticle") then
            if child:IsA("GuiObject") then child.Visible = false child.Active = false end
        end
    end
    createParticles(panel, 5)
    if currentParticles and currentParticles.particles then
        for _, p in ipairs(currentParticles.particles) do
            if p.object then p.object.ZIndex = 0 end
        end
    end
end

local function collectFadeTweens(root, tweenInfo)
    local tweens = {}
    for _, obj in ipairs(root:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            table.insert(tweens, TweenService:Create(obj, tweenInfo, {
                TextTransparency = 1,
                BackgroundTransparency = 1,
                TextStrokeTransparency = 1
            }))
        elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
            table.insert(tweens, TweenService:Create(obj, tweenInfo, {
                ImageTransparency = 1,
                BackgroundTransparency = 1
            }))
        elseif obj:IsA("Frame") then
            table.insert(tweens, TweenService:Create(obj, tweenInfo, {
                BackgroundTransparency = 1
            }))
        elseif obj:IsA("UIStroke") then
            table.insert(tweens, TweenService:Create(obj, tweenInfo, {
                Transparency = 1
            }))
        end
    end
    return tweens
end

local destroyed = false
local function shutdown()
    if destroyed then return end
    destroyed = true

    stopFly()
    if currentParticles then
        currentParticles.running = false
    end

    for _, c in ipairs(Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(Connections)

    panel.Active = false
    panel.Draggable = false
    panel.ClipsDescendants = true
    dragStartPos = nil
    startFramePos = nil

    local fadeInfo = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    for _, t in ipairs(collectFadeTweens(gui, fadeInfo)) do
        t:Play()
    end

    local squeeze = TweenService:Create(
        panel,
        TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        {Size = UDim2.new(0, 0, 0, panel.Size.Y.Offset)}
    )
    squeeze:Play()
    squeeze.Completed:Wait()

    local vanish = TweenService:Create(
        panel,
        TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        {Size = UDim2.new(0, 0, 0, 0)}
    )
    vanish:Play()
    vanish.Completed:Wait()

    if gui then gui:Destroy() end
end

closeBtn.MouseButton1Click:Connect(shutdown)

track(gui.Destroying:Connect(function()
    for _, c in ipairs(Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(Connections)
    stopFly()
    if currentParticles then
        currentParticles.running = false
    end
end))

local function makeBlankNames(obj)
    obj.Name = blankName(20)
    for _, child in ipairs(obj:GetChildren()) do
        makeBlankNames(child)
    end
end
makeBlankNames(gui)