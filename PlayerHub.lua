
-- Player Hub v1.0
-- Client-side player browser and self-teleport UI
-- No forced teleport of other players.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

if not LocalPlayer then
    return
end

local old = game:GetService("CoreGui"):FindFirstChild("PlayerHub")
if old then
    old:Destroy()
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "PlayerHub"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local success = pcall(function()
    GUI.Parent = game:GetService("CoreGui")
end)

if not success then
    GUI.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(330, 390)
Main.Position = UDim2.new(0.5, -165, 0.5, -195)
Main.BackgroundColor3 = Color3.fromRGB(17, 20, 29)
Main.BorderSizePixel = 0
Main.Parent = GUI

Instance.new("UICorner", Main).CornerRadius =
    UDim.new(0, 12)

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(45, 115, 220)
Stroke.Thickness = 1.4
Stroke.Parent = Main

local function create(class, props, parent)
    local obj = Instance.new(class)
    for key, value in pairs(props) do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

local Header = create("TextLabel", {
    Size = UDim2.new(1, -55, 0, 45),
    Position = UDim2.fromOffset(14, 0),
    BackgroundTransparency = 1,
    Text = "PLAYER HUB  |  v1.0",
    TextColor3 = Color3.fromRGB(100, 170, 255),
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Main)

local Close = create("TextButton", {
    Size = UDim2.fromOffset(35, 30),
    Position = UDim2.new(1, -43, 0, 7),
    BackgroundColor3 = Color3.fromRGB(170, 50, 60),
    Text = "X",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 14,
    Font = Enum.Font.GothamBold
}, Main)

local Search = create("TextBox", {
    Size = UDim2.new(1, -28, 0, 35),
    Position = UDim2.fromOffset(14, 52),
    BackgroundColor3 = Color3.fromRGB(29, 34, 47),
    PlaceholderText = "Search username...",
    Text = "",
    TextColor3 = Color3.new(1, 1, 1),
    PlaceholderColor3 = Color3.fromRGB(130, 140, 160),
    TextSize = 13,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
}, Main)

local Refresh = create("TextButton", {
    Size = UDim2.new(1, -28, 0, 32),
    Position = UDim2.fromOffset(14, 96),
    BackgroundColor3 = Color3.fromRGB(35, 95, 180),
    Text = "REFRESH PLAYERS",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 12,
    Font = Enum.Font.GothamBold
}, Main)

local List = create("ScrollingFrame", {
    Size = UDim2.new(1, -28, 1, -155),
    Position = UDim2.fromOffset(14, 137),
    BackgroundColor3 = Color3.fromRGB(23, 27, 38),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new()
}, Main)

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 6)
Layout.Parent = List

local Padding = Instance.new("UIPadding")
Padding.PaddingTop = UDim.new(0, 7)
Padding.PaddingLeft = UDim.new(0, 7)
Padding.PaddingRight = UDim.new(0, 7)
Padding.Parent = List

local function getDistance(player)
    local a = LocalPlayer.Character
    local b = player.Character

    if not a or not b then return "N/A" end

    local ar = a:FindFirstChild("HumanoidRootPart")
    local br = b:FindFirstChild("HumanoidRootPart")

    if not ar or not br then return "N/A" end

    return tostring(math.floor((ar.Position - br.Position).Magnitude)) .. " studs"
end

local function clearList()
    for _, item in ipairs(List:GetChildren()) do
        if item:IsA("TextButton") then
            item:Destroy()
        end
    end
end

local function refresh()
    clearList()

    local query = Search.Text:lower()
    local count = 0

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and
            (query == "" or
            player.Name:lower():find(query, 1, true) or
            player.DisplayName:lower():find(query, 1, true)) then

            count += 1

            local button = create("TextButton", {
                Size = UDim2.new(1, -4, 0, 52),
                BackgroundColor3 = Color3.fromRGB(35, 43, 59),
                Text = "",
                AutoButtonColor = true
            }, List)

            local name = create("TextLabel", {
                Size = UDim2.new(1, -12, 0, 23),
                Position = UDim2.fromOffset(8, 4),
                BackgroundTransparency = 1,
                Text = player.DisplayName .. "  (@" .. player.Name .. ")",
                TextColor3 = Color3.new(1, 1, 1),
                TextSize = 11,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left
            }, button)

            local distance = create("TextLabel", {
                Size = UDim2.new(1, -12, 0, 18),
                Position = UDim2.fromOffset(8, 27),
                BackgroundTransparency = 1,
                Text = "Distance: " .. getDistance(player) ..
                    "  |  TELEPORT TO",
                TextColor3 = Color3.fromRGB(100, 170, 255),
                TextSize = 10,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left
            }, button)

            button.Activated:Connect(function()
                if not player.Parent then return end

                local target = player.Character
                local own = LocalPlayer.Character

                if not target or not own then return end

                local targetRoot =
                    target:FindFirstChild("HumanoidRootPart")
                local ownRoot =
                    own:FindFirstChild("HumanoidRootPart")

                local humanoid = own:FindFirstChildOfClass("Humanoid")

                if targetRoot and ownRoot and humanoid
                    and humanoid.Health > 0 then

                    ownRoot.CFrame =
                        targetRoot.CFrame * CFrame.new(0, 0, 4)
                end
            end)
        end
    end

    List.CanvasSize = UDim2.fromOffset(
        0,
        count * 58 + 12
    )
end

Refresh.Activated:Connect(refresh)
Search:GetPropertyChangedSignal("Text"):Connect(refresh)

Players.PlayerAdded:Connect(refresh)
Players.PlayerRemoving:Connect(refresh)

Close.Activated:Connect(function()
    GUI:Destroy()
end)

-- Drag window
local UserInputService =
    game:GetService("UserInputService")

local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end

    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

refresh()

print("[PlayerHub] Loaded successfully")
