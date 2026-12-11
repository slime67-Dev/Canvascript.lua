-- my scriot ez hahahahah poop gongy eat my fart
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local backpack = player:WaitForChild("Backpack")
local mouse = player:GetMouse()

local gui = script:FindFirstAncestorWhichIsA("ScreenGui")
gui.Enabled = false
gui.ResetOnSpawn = false

local function create(class, props, parent)
    local obj = Instance.new(class)
    for property, value in pairs(props) do
        obj[property] = value
    end
    obj.Parent = parent
    return obj
end

local frame = create("Frame", {
    Name = "Frame",
    Size = UDim2.fromOffset(320, 260),
    Position = UDim2.new(0.5, -160, 0.5, -130),
    BackgroundColor3 = Color3.fromRGB(20, 24, 25),
    BorderSizePixel = 0
}, gui)

create("UICorner", {
    CornerRadius = UDim.new(0, 12)
}, frame)

create("UIStroke", {
    Color = Color3.fromRGB(65, 190, 120),
    Thickness = 1.5
}, frame)

local title = create("TextLabel", {
    Name = "Title",
    Size = UDim2.new(1, -55, 0, 45),
    Position = UDim2.fromOffset(15, 5),
    BackgroundTransparency = 1,
    Text = "ROTOOL",
    TextColor3 = Color3.fromRGB(90, 230, 145),
    TextSize = 23,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, frame)

create("TextLabel", {
    Name = "Subtitle",
    Size = UDim2.new(1, -30, 0, 20),
    Position = UDim2.fromOffset(15, 43),
    BackgroundTransparency = 1,
    Text = "BY SLIME | ROTATION TOOL",
    TextColor3 = Color3.fromRGB(145, 155, 150),
    TextSize = 10,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, frame)

local close = create("TextButton", {
    Name = "Close",
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.new(1, -40, 0, 10),
    BackgroundColor3 = Color3.fromRGB(45, 55, 50),
    Text = "X",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 14,
    Font = Enum.Font.GothamBold
}, frame)

create("UICorner", {
    CornerRadius = UDim.new(0, 7)
}, close)

close.MouseButton1Click:Connect(function()
    gui.Enabled = false
end)

local xyz = create("Frame", {
    Name = "XYZ",
    Size = UDim2.new(1, -30, 0, 150),
    Position = UDim2.fromOffset(15, 85),
    BackgroundTransparency = 1
}, frame)

local axes = {
    {Name = "X", Color = Color3.fromRGB(255, 100, 100)},
    {Name = "Y", Color = Color3.fromRGB(100, 220, 130)},
    {Name = "Z", Color = Color3.fromRGB(100, 160, 255)}
}

for i, axis in ipairs(axes) do
    local row = create("Frame", {
        Name = axis.Name,
        Size = UDim2.new(1, 0, 0, 38),
        Position = UDim2.fromOffset(0, (i - 1) * 45),
        BackgroundTransparency = 1
    }, xyz)

    create("TextLabel", {
        Size = UDim2.fromOffset(35, 38),
        BackgroundTransparency = 1,
        Text = axis.Name,
        TextColor3 = axis.Color,
        TextSize = 17,
        Font = Enum.Font.GothamBold
    }, row)

    local textbox = create("TextBox", {
        Name = "TextBox",
        Size = UDim2.new(1, -45, 1, 0),
        Position = UDim2.fromOffset(45, 0),
        BackgroundColor3 = Color3.fromRGB(35, 42, 40),
        Text = "0",
        PlaceholderText = "Degrees",
        TextColor3 = Color3.fromRGB(240, 245, 240),
        TextSize = 15,
        Font = Enum.Font.GothamMedium,
        ClearTextOnFocus = false
    }, row)

    create("UICorner", {
        CornerRadius = UDim.new(0, 7)
    }, textbox)

    create("UIStroke", {
        Color = Color3.fromRGB(65, 80, 70),
        Thickness = 1
    }, textbox)
end

local axisframe = gui.Frame.XYZ

local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local tool = Instance.new("Tool")
tool.Name = "Rotation Tool"
tool.RequiresHandle = false
tool.Parent = backpack

local snapAngle = 15
local selectedPart = nil
local ghostPart = nil
local handlePart = nil
local dragStartCFrame = nil

local arcHandles = Instance.new("ArcHandles")
arcHandles.Parent = player:WaitForChild("PlayerGui")

local selectionBox = Instance.new("SelectionBox")
selectionBox.LineThickness = 0.05
selectionBox.SurfaceTransparency = 1
selectionBox.Color3 = Color3.fromRGB(255, 255, 255)
selectionBox.Parent = workspace

local function clearSelection()
    if ghostPart then ghostPart:Destroy() end
    if handlePart then handlePart:Destroy() end

    ghostPart = nil
    handlePart = nil
    selectionBox.Adornee = nil
    arcHandles.Adornee = nil
    selectedPart = nil
    dragStartCFrame = nil
end

tool.Equipped:Connect(function()
    gui.Enabled = true
end)

tool.Unequipped:Connect(function()
    gui.Enabled = false
    clearSelection()
end)

mouse.Button1Down:Connect(function()
    if not gui.Enabled then return end

    local bricks = workspace:FindFirstChild("Bricks")
    local hitPart = mouse.Target

    if hitPart
        and hitPart:IsA("BasePart")
        and bricks
        and hitPart:IsDescendantOf(bricks)
        and selectedPart ~= hitPart then

        clearSelection()
        selectedPart = hitPart

        ghostPart = selectedPart:Clone()
        ghostPart.Size = ghostPart.Size + Vector3.new(0.01, 0.01, 0.01)
        ghostPart.Transparency = 0.5
        ghostPart.Anchored = true
        ghostPart.CanCollide = false
        ghostPart.CanTouch = false
        ghostPart.CanQuery = false
        ghostPart.Parent = workspace

        handlePart = selectedPart:Clone()
        handlePart.Size = selectedPart.Size + Vector3.new(0.01, 0.01, 0.01)
        handlePart.Transparency = 1
        handlePart.Anchored = true
        handlePart.CanCollide = false
        handlePart.CanTouch = false
        handlePart.CanQuery = false
        handlePart.Parent = workspace

        selectionBox.Adornee = ghostPart
        arcHandles.Adornee = handlePart

        local rx, ry, rz = selectedPart.CFrame:ToEulerAnglesXYZ()

        axisframe.X.TextBox.Text = tostring(math.round(math.deg(rx)))
        axisframe.Y.TextBox.Text = tostring(math.round(math.deg(ry)))
        axisframe.Z.TextBox.Text = tostring(math.round(math.deg(rz)))
    end
end)

arcHandles.MouseButton1Down:Connect(function(axis)
    if not handlePart then return end

    dragStartCFrame = handlePart.CFrame
    arcHandles.Axes = Axes.new(axis)
end)

arcHandles.MouseDrag:Connect(function(axis, relativeAngle)
    if not ghostPart or not dragStartCFrame then return end

    local snapped = math.rad(
        math.round(math.deg(relativeAngle) / snapAngle) * snapAngle
    )

    local rx, ry, rz = 0, 0, 0

    if axis == Enum.Axis.X then
        rx = snapped
    elseif axis == Enum.Axis.Y then
        ry = snapped
    elseif axis == Enum.Axis.Z then
        rz = snapped
    end

    local newCFrame = dragStartCFrame * CFrame.Angles(rx, ry, rz)

    ghostPart.CFrame = newCFrame
    handlePart.CFrame = newCFrame

    local rx2, ry2, rz2 = newCFrame:ToEulerAnglesXYZ()

    axisframe.X.TextBox.Text = tostring(math.round(math.deg(rx2)))
    axisframe.Y.TextBox.Text = tostring(math.round(math.deg(ry2)))
    axisframe.Z.TextBox.Text = tostring(math.round(math.deg(rz2)))
end)

arcHandles.MouseButton1Up:Connect(function()
    if selectedPart and ghostPart then
        selectedPart.CFrame = ghostPart.CFrame
    end

    arcHandles.Axes = Axes.new(
        Enum.Axis.X,
        Enum.Axis.Y,
        Enum.Axis.Z
    )
end)

local function applyTextBoxRotation()
    if not ghostPart or not selectedPart then return end

    local rx = math.rad(tonumber(axisframe.X.TextBox.Text) or 0)
    local ry = math.rad(tonumber(axisframe.Y.TextBox.Text) or 0)
    local rz = math.rad(tonumber(axisframe.Z.TextBox.Text) or 0)

    local newCFrame =
        CFrame.new(selectedPart.Position)
        * CFrame.Angles(rx, ry, rz)

    ghostPart.CFrame = newCFrame
    handlePart.CFrame = newCFrame
    selectedPart.CFrame = newCFrame

    local frx, fry, frz = newCFrame:ToEulerAnglesXYZ()

    axisframe.X.TextBox.Text = tostring(math.round(math.deg(frx)))
    axisframe.Y.TextBox.Text = tostring(math.round(math.deg(fry)))
    axisframe.Z.TextBox.Text = tostring(math.round(math.deg(frz)))
end

for _, axisname in ipairs({"X", "Y", "Z"}) do
    axisframe[axisname].TextBox.FocusLost:Connect(function()
        local textbox = axisframe[axisname].TextBox
        local num = tonumber(textbox.Text)

        if num then
            textbox.Text = tostring(math.round(num) % 360)
        else
            textbox.Text = "0"
        end

        applyTextBoxRotation()
    end)
end

arcHandles.Axes = Axes.new(
    Enum.Axis.X,
    Enum.Axis.Y,
    Enum.Axis.Z
)
