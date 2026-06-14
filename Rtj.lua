-- ULTRA HUB | MEGA SIMPLE | TEST
local player = game.Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "UltraHub"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- КНОПКА МЕНЮ
local menuBtn = Instance.new("TextButton")
menuBtn.Size = UDim2.new(0, 80, 0, 80)
menuBtn.Position = UDim2.new(0.5, -40, 0.9, -40)
menuBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
menuBtn.BorderSizePixel = 0
menuBtn.Text = "MENU"
menuBtn.TextColor3 = Color3.new(1, 1, 1)
menuBtn.TextSize = 18
menuBtn.Font = Enum.Font.SourceSans
menuBtn.Parent = gui

-- МЕНЮ ФРЕЙМ (БЕЗ ВКЛАДОК, БЕЗ СКРОЛЛА)
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 300, 0, 350)
main.Position = UDim2.new(0.5, -150, 0.5, -175)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 40)
main.BorderSizePixel = 0
main.Visible = false
main.Parent = gui

-- ЗАГОЛОВОК
local head = Instance.new("TextLabel")
head.Size = UDim2.new(1, 0, 0, 40)
head.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
head.BorderSizePixel = 0
head.Text = "ULTRA HUB"
head.TextColor3 = Color3.new(1, 1, 1)
head.TextSize = 20
head.Font = Enum.Font.SourceSans
head.Parent = main

-- ЗАКРЫТЬ
local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 40, 0, 40)
close.Position = UDim2.new(1, -45, 0, 0)
close.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
close.BorderSizePixel = 0
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 20
close.Font = Enum.Font.SourceSans
close.Parent = main

-- ФУНКЦИЯ ТОГГЛА (ПРОСТО КНОПКИ ДРУГ НАД ДРУГОМ)
local yPos = 45

local function addButton(text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 45)
    btn.Position = UDim2.new(0, 10, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = 16
    btn.Font = Enum.Font.SourceSans
    btn.Parent = main
    
    local on = false
    btn.MouseButton1Click:Connect(function()
        on = not on
        if on then
            btn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
            btn.Text = text .. " : ON"
        else
            btn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
            btn.Text = text .. " : OFF"
        end
        callback(on)
    end)
    
    yPos = yPos + 50
end

-- ЛОГИКА
local flying = false
local flinging = false
local espOn = false
local flyConn, flingConn, espConn = nil, nil, nil
local bodyVel = nil

local function getChar()
    local c = player.Character
    if not c or not c.Parent then return nil end
    local h = c:FindFirstChild("Humanoid")
    local r = c:FindFirstChild("HumanoidRootPart")
    if not h or not r or h.Health <= 0 then return nil end
    return c, h, r
end

-- ПОЛЁТ
addButton("FLY", function(s)
    flying = s
    if s then
        local _, _, rp = getChar()
        if rp then
            if bodyVel then bodyVel:Destroy() end
            bodyVel = Instance.new("BodyVelocity")
            bodyVel.MaxForce = Vector3.new(1e8, 1e8, 1e8)
            bodyVel.Parent = rp
            
            flyConn = game:GetService("RunService").Heartbeat:Connect(function()
                if not flying then return end
                local _, _, rp2 = getChar()
                if not rp2 then return end
                if not bodyVel or not bodyVel.Parent then
                    bodyVel = Instance.new("BodyVelocity")
                    bodyVel.MaxForce = Vector3.new(1e8, 1e8, 1e8)
                    bodyVel.Parent = rp2
                end
                bodyVel.Velocity = Vector3.new(0, 30, 0) -- летит вверх
            end)
        end
    else
        if flyConn then flyConn:Disconnect() end
        if bodyVel then bodyVel:Destroy(); bodyVel = nil end
    end
end)

-- ФЛИНГ
addButton("FLING", function(s)
    flinging = s
    if s then
        flingConn = game:GetService("RunService").Heartbeat:Connect(function()
            local _, _, myRp = getChar()
            if not myRp then return end
            for _, p in pairs(game.Players:GetPlayers()) do
                if p ~= player then
                    local c = p.Character
                    if c and c.Parent then
                        local rp = c:FindFirstChild("HumanoidRootPart")
                        if rp and (rp.Position - myRp.Position).Magnitude <= 50 then
                            pcall(function()
                                local bv = Instance.new("BodyVelocity")
                                bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                                bv.Velocity = Vector3.new(0, 300, 0)
                                bv.Parent = rp
                                task.delay(0.3, function() if bv and bv.Parent then bv:Destroy() end end)
                            end)
                        end
                    end
                end
            end
        end)
    else
        if flingConn then flingConn:Disconnect() end
    end
end)

-- ESP
addButton("ESP", function(s)
    espOn = s
    if s then
        local boxes = {}
        espConn = game:GetService("RunService").RenderStepped:Connect(function()
            for _, p in pairs(game.Players:GetPlayers()) do
                if p ~= player then
                    local c = p.Character
                    if c and c.Parent then
                        local rp = c:FindFirstChild("HumanoidRootPart")
                        if rp and not boxes[p] then
                            local box = Instance.new("BoxHandleAdornment")
                            box.Size = Vector3.new(3, 5, 2)
                            box.Color3 = Color3.fromRGB(255, 0, 0)
                            box.Transparency = 0.4
                            box.AlwaysOnTop = true
                            box.Adornee = rp
                            box.Parent = gui
                            boxes[p] = box
                        end
                    end
                end
            end
        end)
    else
        if espConn then espConn:Disconnect() end
    end
end)

-- ОТКРЫТИЕ/ЗАКРЫТИЕ
menuBtn.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

close.MouseButton1Click:Connect(function()
    main.Visible = false
end)

-- РЕСПАВН
player.CharacterAdded:Connect(function()
    task.wait(0.5)
    if flying then
        local _, _, rp = getChar()
        if rp then
            if bodyVel then bodyVel:Destroy() end
            bodyVel = Instance.new("BodyVelocity")
            bodyVel.MaxForce = Vector3.new(1e8, 1e8, 1e8)
            bodyVel.Parent = rp
        end
    end
end)

print("TEST HUB LOADED")
