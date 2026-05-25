-- ☠️ FUCK BOX ☠️
-- Auto Kill + Spectate System
-- Dragable, Input USN, Send = Auto Kill Loop, Spectate = Lihat target kemana aja

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local targetPlayer = nil
local spectating = false
local killLoopConnection = nil
local originalCameraSubject = nil

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FuckBox"
screenGui.ResetOnSpawn = false
screenGui.Parent = game:GetService("CoreGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 220, 0, 140)
mainFrame.Position = UDim2.new(0.5, -110, 0.7, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
mainFrame.BackgroundTransparency = 0.25
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0.25, 0)
title.BackgroundTransparency = 1
title.Text = "☠️ FUCK BOX ☠️"
title.TextColor3 = Color3.fromRGB(255, 0, 0)
title.TextScaled = true
title.Font = Enum.Font.GothamBlack
title.Parent = mainFrame

local inputBox = Instance.new("TextBox")
inputBox.Size = UDim2.new(1, -20, 0.25, 0)
inputBox.Position = UDim2.new(0, 10, 0.28, 0)
inputBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
inputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
inputBox.PlaceholderText = "USN target..."
inputBox.Text = ""
inputBox.Font = Enum.Font.Gotham
inputBox.TextSize = 14
inputBox.Parent = mainFrame

local sendBtn = Instance.new("TextButton")
sendBtn.Size = UDim2.new(0.45, -5, 0.22, 0)
sendBtn.Position = UDim2.new(0, 5, 0.58, 0)
sendBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
sendBtn.Text = "📡 SEND"
sendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
sendBtn.Font = Enum.Font.GothamBold
sendBtn.TextSize = 14
sendBtn.Parent = mainFrame

local spectateBtn = Instance.new("TextButton")
spectateBtn.Size = UDim2.new(0.45, -5, 0.22, 0)
spectateBtn.Position = UDim2.new(0.55, 0, 0.58, 0)
spectateBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 150)
spectateBtn.Text = "👁️ SPECTATE"
spectateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
spectateBtn.Font = Enum.Font.GothamBold
spectateBtn.TextSize = 14
spectateBtn.Parent = mainFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0.18, 0)
statusLabel.Position = UDim2.new(0, 0, 0.82, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "⚡ Siap"
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.TextScaled = true
statusLabel.Font = Enum.Font.Gotham
statusLabel.Parent = mainFrame

-- Cari target
local function findTarget(username)
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if string.lower(plr.Name) == string.lower(username) or string.lower(plr.DisplayName) == string.lower(username) then
                return plr
            end
        end
    end
    return nil
end

-- Kill target (paksa mati)
local function killTarget(target)
    if not target or not target.Character then return false end
    
    local humanoid = target.Character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.Health = 0
        -- Fallback: pake explosion
        local hrp = target.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            local boom = Instance.new("Explosion")
            boom.BlastRadius = 5
            boom.Position = hrp.Position
            boom.Parent = workspace
        end
        return true
    end
    return false
end

-- Auto Kill Loop (setiap hidup langsung mati)
local function startAutoKill(target)
    if killLoopConnection then killLoopConnection:Disconnect() end
    
    killLoopConnection = target.CharacterAdded:Connect(function(character)
        task.wait(0.1) -- Tunggu karakter spawn
        killTarget(target)
        statusLabel.Text = "💀 Auto Kill: " .. target.Name
        statusLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
    end)
    
    -- Kill langsung kalo lagi hidup
    if target.Character then
        killTarget(target)
    end
    
    statusLabel.Text = "🔄 Auto Kill AKTIF untuk " .. target.Name
end

-- Stop Auto Kill
local function stopAutoKill()
    if killLoopConnection then
        killLoopConnection:Disconnect()
        killLoopConnection = nil
    end
end

-- Spectate target
local function startSpectate(target)
    if spectating then
        -- Balikin kamera ke diri sendiri
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            Camera.CameraSubject = LocalPlayer.Character.Humanoid
        end
        spectating = false
        spectateBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 150)
        spectateBtn.Text = "👁️ SPECTATE"
        statusLabel.Text = "🔴 Spectate berhenti"
        statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        return
    end
    
    if not target then
        statusLabel.Text = "❌ Target gak ada"
        return
    end
    
    originalCameraSubject = Camera.CameraSubject
    
    local function spectateLoop()
        while spectating and target and target.Character and target.Character:FindFirstChild("Humanoid") do
            Camera.CameraSubject = target.Character.Humanoid
            task.wait(0.1)
        end
        if spectating then
            -- Kalo target mati, tunggu respawn
            target.CharacterAdded:Wait()
            if spectating then
                Camera.CameraSubject = target.Character.Humanoid
            end
        end
    end
    
    spectating = true
    spectateBtn.BackgroundColor3 = Color3.fromRGB(255, 165, 0)
    spectateBtn.Text = "🛑 STOP"
    statusLabel.Text = "👁️ Spectating: " .. target.Name
    statusLabel.TextColor3 = Color3.fromRGB(0, 255, 255)
    
    task.spawn(spectateLoop)
end

-- SEND: set target + start auto kill
sendBtn.MouseButton1Click:Connect(function()
    local username = inputBox.Text
    if username == "" then
        statusLabel.Text = "❌ Isi USN dulu"
        return
    end
    
    local target = findTarget(username)
    if target then
        targetPlayer = target
        stopAutoKill()
        startAutoKill(targetPlayer)
        title.Text = "🎯 " .. targetPlayer.Name
        title.TextColor3 = Color3.fromRGB(255, 200, 0)
        inputBox.Text = ""
        statusLabel.Text = "✅ Target: " .. targetPlayer.Name .. " | Auto Kill ON"
    else
        statusLabel.Text = "❌ Gak ketemu: " .. username
        title.Text = "☠️ FUCK BOX ☠️"
        title.TextColor3 = Color3.fromRGB(255, 0, 0)
    end
end)

-- SPECTATE: lihat target
spectateBtn.MouseButton1Click:Connect(function()
    if not targetPlayer then
        statusLabel.Text = "❌ Kirim USN dulu pake SEND"
        return
    end
    startSpectate(targetPlayer)
end)

print("✅ FUCK BOX LOADED")
print("📌 Dragable black box muncul")
print("📌 SEND = Auto Kill Loop (setiap hidup langsung mati)")
print("📌 SPECTATE = Lihat karakter target kemana aja")