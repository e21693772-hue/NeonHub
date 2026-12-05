
--==================================================
-- NEON WEATHER STUDIO v2.0
-- Local visual weather controller
-- Place inside the same LocalScript as Performance Hub
--==================================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local oldWeather = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogStart = Lighting.FogStart,
    FogEnd = Lighting.FogEnd,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient
}

local accent = Color3.fromRGB(190, 75, 255)
local background = Color3.fromRGB(15, 10, 28)

local selectedWeather = "Sunny"
local intensity = 65
local effectsEnabled = true
local particles = {}
local connections = {}
local weatherGeneration = 0

local gui = Instance.new("ScreenGui")
gui.Name = "NeonWeatherStudio"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

-- MAIN PANEL

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(340, 475)
panel.Position = UDim2.new(0.5, 170, 0.5, -237)
panel.BackgroundColor3 = background
panel.BorderSizePixel = 0
panel.Parent = gui

Instance.new("UICorner", panel).CornerRadius =
    UDim.new(0, 16)

local outline = Instance.new("UIStroke")
outline.Color = accent
outline.Thickness = 2
outline.Parent = panel

-- HEADER

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -55, 0, 48)
header.Position = UDim2.fromOffset(15, 4)
header.BackgroundTransparency = 1
header.Text = "✦ NEON WEATHER STUDIO"
header.TextColor3 = accent
header.Font = Enum.Font.GothamBold
header.TextSize = 17
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = panel

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(32, 32)
close.Position = UDim2.new(1, -42, 0, 10)
close.BackgroundColor3 = Color3.fromRGB(55, 25, 70)
close.Text = "×"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 22
close.Font = Enum.Font.GothamBold
close.Parent = panel

Instance.new("UICorner", close).CornerRadius =
    UDim.new(0, 8)

close.MouseButton1Click:Connect(function()
    panel.Visible = false
end)

-- DRAG

local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = panel.Position
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- LABEL

local function label(text, y)
    local object = Instance.new("TextLabel")
    object.Size = UDim2.new(1, -30, 0, 25)
    object.Position = UDim2.fromOffset(15, y)
    object.BackgroundTransparency = 1
    object.Text = text
    object.TextColor3 = Color3.fromRGB(220, 205, 240)
    object.TextSize = 13
    object.Font = Enum.Font.GothamBold
    object.TextXAlignment = Enum.TextXAlignment.Left
    object.Parent = panel
    return object
end

label("SELECT WEATHER PRESET", 58)

local status = label("CURRENT: SUNNY", 185)
status.TextColor3 = accent

-- BUTTON

local function makeButton(text, x, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(145, 42)
    button.Position = UDim2.fromOffset(x, y)
    button.BackgroundColor3 = Color3.fromRGB(39, 23, 58)
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = 13
    button.Font = Enum.Font.GothamBold
    button.AutoButtonColor = false
    button.Parent = panel

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 9)

    local stroke = Instance.new("UIStroke")
    stroke.Color = accent
    stroke.Transparency = 0.5
    stroke.Parent = button

    button.MouseButton1Click:Connect(callback)

    return button
end

-- PARTICLE SYSTEM

local particlePart = Instance.new("Part")
particlePart.Name = "LocalWeatherEmitter"
particlePart.Size = Vector3.new(1, 1, 1)
particlePart.Transparency = 1
particlePart.Anchored = true
particlePart.CanCollide = false
particlePart.CanTouch = false
particlePart.CanQuery = false
particlePart.Parent = workspace

local function clearParticles()
    for _, emitter in ipairs(particles) do
        emitter:Destroy()
    end
    table.clear(particles)
end

local function createEmitter(texture, rate, speed, size, lifetime)
    local emitter = Instance.new("ParticleEmitter")
    emitter.Texture = texture
    emitter.Rate = math.floor(rate * intensity / 65)
    emitter.Speed = NumberRange.new(speed)
    emitter.Lifetime = NumberRange.new(lifetime)
    emitter.Size = NumberSequence.new(size)
    emitter.SpreadAngle = Vector2.new(15, 15)
    emitter.EmissionDirection = Enum.NormalId.Bottom
    emitter.Acceleration = Vector3.new(0, -8, 0)
    emitter.Parent = particlePart

    table.insert(particles, emitter)
end

-- LIGHTING TRANSITIONS

local function tweenLighting(properties)
    TweenService:Create(
        Lighting,
        TweenInfo.new(1.5, Enum.EasingStyle.Sine),
        properties
    ):Play()
end

local function setWeather(name)
    selectedWeather = name
    weatherGeneration += 1
    local generation = weatherGeneration

    clearParticles()

    local presets = {
        Sunny = {
            Brightness = 3,
            ClockTime = 14,
            FogStart = 0,
            FogEnd = 100000,
            Ambient = Color3.fromRGB(140, 140, 160)
        },

        Rain = {
            Brightness = 1.5,
            ClockTime = 17,
            FogStart = 0,
            FogEnd = 1000,
            Ambient = Color3.fromRGB(75, 85, 110)
        },

        Snow = {
            Brightness = 2,
            ClockTime = 13,
            FogStart = 0,
            FogEnd = 1200,
            Ambient = Color3.fromRGB(170, 190, 220)
        },

        Fog = {
            Brightness = 1,
            ClockTime = 12,
            FogStart = 0,
            FogEnd = 100,
            Ambient = Color3.fromRGB(125, 130, 145)
        },

        Storm = {
            Brightness = 0.7,
            ClockTime = 19,
            FogStart = 0,
            FogEnd = 700,
            Ambient = Color3.fromRGB(55, 55, 85)
        },

        Sunset = {
            Brightness = 2,
            ClockTime = 18,
            FogStart = 0,
            FogEnd = 3000,
            Ambient = Color3.fromRGB(220, 120, 100)
        }
    }

    local preset = presets[name]
    if not preset then return end

    tweenLighting(preset)
    status.Text = "CURRENT: " .. string.upper(name)

    if name == "Rain" then
        createEmitter(
            "rbxasset://textures/particles/rain_main.dds",
            400, 90, 0.4, 2
        )

    elseif name == "Snow" then
        createEmitter(
            "rbxasset://textures/particles/sparkles_main.dds",
            100, 8, 0.35, 5
        )

    elseif name == "Storm" then
        createEmitter(
            "rbxasset://textures/particles/rain_main.dds",
            600, 110, 0.5, 2
        )

        task.spawn(function()
            while selectedWeather == "Storm"
                and weatherGeneration == generation do

                task.wait(math.random(5, 10))

                if selectedWeather ~= "Storm"
                    or weatherGeneration ~= generation then
                    break
                end

                local originalBrightness = Lighting.Brightness

                local flash = TweenService:Create(
                    Lighting,
                    TweenInfo.new(0.08),
                    {Brightness = 5}
                )

                flash:Play()
                flash.Completed:Wait()

                if weatherGeneration == generation then
                    TweenService:Create(
                        Lighting,
                        TweenInfo.new(0.5),
                        {Brightness = originalBrightness}
                    ):Play()
                end
            end
        end)
    end
end

-- WEATHER BUTTONS

local presets = {
    {"☀ SUNNY", "Sunny"},
    {"🌧 RAIN", "Rain"},
    {"❄ SNOW", "Snow"},
    {"🌫 FOG", "Fog"},
    {"⛈ STORM", "Storm"},
    {"🌅 SUNSET", "Sunset"}
}

for i, data in ipairs(presets) do
    local column = (i - 1) % 2
    local row = math.floor((i - 1) / 2)

    makeButton(
        data[1],
        15 + column * 155,
        90 + row * 48,
        function()
            setWeather(data[2])
        end
    )
end

-- INTENSITY SLIDER

label("WEATHER INTENSITY", 222)

local valueLabel = label("65%", 245)
valueLabel.TextColor3 = accent
valueLabel.TextXAlignment = Enum.TextXAlignment.Right

local slider = Instance.new("TextButton")
slider.Size = UDim2.new(1, -30, 0, 12)
slider.Position = UDim2.fromOffset(15, 274)
slider.BackgroundColor3 = Color3.fromRGB(55, 40, 70)
slider.Text = ""
slider.Parent = panel

Instance.new("UICorner", slider).CornerRadius =
    UDim.new(1, 0)

local fill = Instance.new("Frame")
fill.Size = UDim2.new(0.65, 0, 1, 0)
fill.BackgroundColor3 = accent
fill.Parent = slider

Instance.new("UICorner", fill).CornerRadius =
    UDim.new(1, 0)

local UIS = game:GetService("UserInputService")

local function updateSlider(input)
    local percent = math.clamp(
        (input.Position.X - slider.AbsolutePosition.X)
        / slider.AbsoluteSize.X,
        0, 1
    )

    intensity = math.floor(percent * 100)
    fill.Size = UDim2.new(percent, 0, 1, 0)
    valueLabel.Text = intensity .. "%"

    for _, emitter in ipairs(particles) do
        emitter.Rate = math.floor(
            (selectedWeather == "Snow" and 100 or 400)
            * intensity / 65
        )
    end
end

slider.MouseButton1Down:Connect(function()
    updateSlider(UIS:GetMouseLocation())
end)

UIS.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        if slider then
            local mouse = UIS:GetMouseLocation()
            local p = slider.AbsolutePosition
            local s = slider.AbsoluteSize

            if mouse.Y >= p.Y - 15 and mouse.Y <= p.Y + s.Y + 15
                and mouse.X >= p.X - 5 and mouse.X <= p.X + s.X + 5 then
                updateSlider(mouse)
            end
        end
    end
end)

-- RESET

makeButton("↻ RESET WEATHER", 15, 310, function()
    weatherGeneration += 1
    clearParticles()

    for property, value in pairs(oldWeather) do
        Lighting[property] = value
    end

    selectedWeather = "Sunny"
    status.Text = "CURRENT: DEFAULT"
end)

-- ANIMATION

local pulseConnection = RunService.RenderStepped:Connect(function()
    if not panel.Parent then return end

    local pulse = 0.4 + math.sin(os.clock() * 2) * 0.15
    outline.Transparency = pulse

    if camera then
        particlePart.CFrame =
            camera.CFrame * CFrame.new(0, 20, -8)
    end
end)

-- CLEANUP

gui.Destroying:Connect(function()
    pulseConnection:Disconnect()
    clearParticles()
    particlePart:Destroy()

    for property, value in pairs(oldWeather) do
        Lighting[property] = value
    end
end)

setWeather("Sunny")

print("NEON WEATHER STUDIO LOADED!")
