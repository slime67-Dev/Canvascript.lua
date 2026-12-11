local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "NoChatUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local icon = Instance.new("TextButton")
icon.Size = UDim2.fromOffset(45, 45)
icon.Position = UDim2.new(0, 20, 0.5, -22)
icon.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
icon.TextColor3 = Color3.new(1, 1, 1)
icon.Text = "N"
icon.TextSize = 20
icon.Font = Enum.Font.GothamBold
icon.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = icon

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(280, 90)
frame.Position = UDim2.new(0, 75, 0.5, -45)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.Visible = false
frame.Parent = gui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 8)
frameCorner.Parent = frame

local input = Instance.new("TextBox")
input.Size = UDim2.new(1, -20, 1, -20)
input.Position = UDim2.fromOffset(10, 10)
input.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
input.TextColor3 = Color3.new(1, 1, 1)
input.PlaceholderText = "Enter your message..."
input.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
input.Text = ""
input.TextSize = 14
input.Font = Enum.Font.Code
input.TextWrapped = true
input.ClearTextOnFocus = false
input.Parent = frame

local inputCorner = Instance.new("UICorner")
inputCorner.CornerRadius = UDim.new(0, 6)
inputCorner.Parent = input

-- Dragging
local dragging = false
local dragStart
local startPos

icon.InputBegan:Connect(function(io)
    if io.UserInputType == Enum.UserInputType.MouseButton1
        or io.UserInputType == Enum.UserInputType.Touch then

        dragging = false
        dragStart = io.Position
        startPos = icon.Position

        local connection
        connection = UserInputService.InputChanged:Connect(function(change)
            if change.UserInputType == Enum.UserInputType.MouseMovement
                or change.UserInputType == Enum.UserInputType.Touch then

                local delta = change.Position - dragStart

                if delta.Magnitude > 5 then
                    dragging = true
                end

                icon.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            end
        end)

        local ended
        ended = UserInputService.InputEnded:Connect(function(endInput)
            if endInput.UserInputType == io.UserInputType then
                connection:Disconnect()
                ended:Disconnect()
            end
        end)
    end
end)

-- Toggle UI
icon.Activated:Connect(function()
    if dragging then
        return
    end

    frame.Visible = not frame.Visible

    if frame.Visible then
        task.defer(function()
            input:CaptureFocus()
        end)
    else
        input:ReleaseFocus()
    end
end)

-- Close without losing draft
UserInputService.InputBegan:Connect(function(io)
    if not frame.Visible then
        return
    end

    if io.UserInputType == Enum.UserInputType.MouseButton1
        or io.UserInputType == Enum.UserInputType.Touch then

        local pos = io.Position
        local framePos = frame.AbsolutePosition
        local frameSize = frame.AbsoluteSize

        local inside =
            pos.X >= framePos.X
            and pos.X <= framePos.X + frameSize.X
            and pos.Y >= framePos.Y
            and pos.Y <= framePos.Y + frameSize.Y

        local iconPos = icon.AbsolutePosition
        local iconSize = icon.AbsoluteSize

        local onIcon =
            pos.X >= iconPos.X
            and pos.X <= iconPos.X + iconSize.X
            and pos.Y >= iconPos.Y
            and pos.Y <= iconPos.Y + iconSize.Y

        if not inside and not onIcon then
            frame.Visible = false
            input:ReleaseFocus()
        end
    end
end)

-- Malform and send
input.FocusLost:Connect(function(enterPressed)
    if not enterPressed then
        return
    end

    local message = input.Text
    if message == "" then
        return
    end

    local tags = {
        "<font",
        "font>",
        "&&",
        "</font>"
    }

    local split = string.split(message, "")
    local output = ""

    for _, char in split do
        output ..= tags[math.random(1, #tags)] .. char
    end

    game.Lighting.NoChat:FireServer(output)

    input.Text = ""
    frame.Visible = false
end)