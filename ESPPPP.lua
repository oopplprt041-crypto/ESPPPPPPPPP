-- LocalScript (StarterPlayerScripts)

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

local espEnabled = false

-- ฟังก์ชันสร้าง ESP
local function createESP(character, player)
    local head = character:WaitForChild("Head", 5)
    local humanoid = character:WaitForChild("Humanoid", 5)
    if not head or not humanoid then return end

    -- ถ้ามี ESP เดิมอยู่แล้ว ลบก่อน
    if head:FindFirstChild("ESP") then
        head:FindFirstChild("ESP"):Destroy()
    end

    if not espEnabled then return end

    -- BillboardGui
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 200, 0, 60)
    billboard.AlwaysOnTop = true
    billboard.Parent = head

    -- TextLabel
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 0, 0) -- สีแดง
    label.TextStrokeTransparency = 0.2
    label.Font = Enum.Font.SourceSansBold
    label.TextScaled = false
    label.TextSize = 14 -- ขนาดเล็กลง
    label.Parent = billboard

    -- อัพเดตข้อมูลแบบเรียลไทม์
    RunService.RenderStepped:Connect(function()
        if character.Parent == nil or not head:IsDescendantOf(workspace) then
            if billboard then billboard:Destroy() end
            return
        end

        local root = character:FindFirstChild("HumanoidRootPart")
        if root and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local myRoot = localPlayer.Character.HumanoidRootPart
            local distance = (root.Position - myRoot.Position).Magnitude
            local hp = math.floor(humanoid.Health)
            label.Text = string.format("%s | HP: %d | %.1f studs", player.Name, hp, distance)
        end
    end)
end

-- ฟังก์ชันลบ ESP ของผู้เล่น
local function removeESP(character)
    local head = character:FindFirstChild("Head")
    if head and head:FindFirstChild("ESP") then
        head.ESP:Destroy()
    end
end

-- ฟังก์ชันเชื่อมต่อ Character ของผู้เล่น
local function onCharacterAdded(character, player)
    if espEnabled then
        createESP(character, player)
    end
end

-- ฟังก์ชันเชื่อมต่อผู้เล่นใหม่
local function onPlayerAdded(player)
    player.CharacterAdded:Connect(function(char)
        onCharacterAdded(char, player)
    end)

    -- ถ้าเกิดตัวละครแล้วให้ทำเลย
    if player.Character then
        onCharacterAdded(player.Character, player)
    end
end

-- Loop ผ่านผู้เล่นที่มีอยู่แล้ว
for _, player in pairs(Players:GetPlayers()) do
    if player ~= localPlayer then
        onPlayerAdded(player)
    end
end

-- ผู้เล่นใหม่เข้ามา
Players.PlayerAdded:Connect(function(player)
    if player ~= localPlayer then
        onPlayerAdded(player)
    end
end)

-- ผู้เล่นออก
Players.PlayerRemoving:Connect(function(player)
    if player.Character then
        removeESP(player.Character)
    end
end)

-- ===== สร้าง GUI =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = localPlayer:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false -- 👈 ทำให้ GUI ไม่หายเวลา respawn

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0, 120, 0, 50)
ToggleButton.Position = UDim2.new(0, 10, 0, 10)
ToggleButton.Text = "เปิด ESP"
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.TextScaled = true
ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Parent = ScreenGui

ToggleButton.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    ToggleButton.Text = espEnabled and "ปิด ESP" or "เปิด ESP"

    -- Update ESP ของผู้เล่นทั้งหมด
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= localPlayer and player.Character then
            if espEnabled then
                createESP(player.Character, player)
            else
                removeESP(player.Character)
            end
        end
    end
end)
