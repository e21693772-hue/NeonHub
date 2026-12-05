
--========================================================
--                 NEON HUB v3.0
--       HOME | PERFORMANCE | WEATHER | SETTINGS
--========================================================
-- Run as a LocalScript in StarterPlayerScripts.
-- Designed for your own Roblox test experience.
--========================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--========================================================
-- CONFIG
--========================================================

local Themes = {
    Neon = {
        Main = Color3.fromRGB(13, 9, 25),
        Side = Color3.fromRGB(20, 13, 36),
        Card = Color3.fromRGB(30, 20, 49),
        Accent = Color3.fromRGB(190, 75, 255),
        Text = Color3.fromRGB(245, 235, 255)
    },

    Cyber = {
        Main = Color3.fromRGB(8, 17, 20),
        Side = Color3.fromRGB(12, 27, 30),
        Card = Color3.fromRGB(20, 40, 42),
        Accent = Color3.fromRGB(0, 255, 170),
        Text = Color3.fromRGB(230, 255, 245)
    },

    Ocean = {
        Main = Color3.fromRGB(8, 13, 28),
        Side = Color3.fromRGB(13, 21, 42),
        Card = Color3.fromRGB(23, 35, 60),
        Accent = Color3.fromRGB(40, 180, 255),
        Text = Color3.fromRGB(230, 245, 255)
    }
}

local ThemeName = "Neon"
local Theme = Themes[ThemeName]

local Animations = true
local CurrentTab = "HOME"
local WeatherName = "Default"
local WeatherIntensity = 65

local FPS = 0
local Ping = 0

local Connections = {}
local AccentObjects = {}
local WeatherEmitters = {}

local function track(connection)
    table.insert(Connections, connection)
    return connection
end

--========================================================
-- GUI
--========================================================

local GUI = Instance.new("ScreenGui")
GUI.Name = "NeonHubV3"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 50
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(690, 465)
Main.Position = UDim2.new(0.5, -345, 0.5, -232)
Main.BackgroundColor3 = Theme.Main
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = GUI

Instance.new("UICorner", Main).CornerRadius =
    UDim.new(0, 15)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Theme.Accent
MainStroke.Thickness = 2
MainStroke.Parent = Main

table.insert(AccentObjects, MainStroke)

--========================================================
-- SIDEBAR
--========================================================

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 155, 1, 0)
Sidebar.BackgroundColor3 = Theme.Side
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.new(1, -15, 0, 55)
Logo.Position = UDim2.fromOffset(12, 5)
Logo.BackgroundTransparency = 1
Logo.Text = "✦ NEON HUB"
Logo.TextColor3 = Theme.Accent
Logo.Font = Enum.Font.GothamBold
Logo.TextSize = 19
Logo.Parent = Sidebar

--========================================================
-- CONTENT
--========================================================

local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(155, 0)
Content.Size = UDim2.new(1, -155, 1, 0)
Content.BackgroundTransparency = 1
Content.Parent = Main

local TopTitle = Instance.new("TextLabel")
TopTitle.Position = UDim2.fromOffset(20, 10)
TopTitle.Size = UDim2.new(1, -90, 0, 40)
TopTitle.BackgroundTransparency = 1
TopTitle.Text = "HOME"
TopTitle.TextColor3 = Theme.Text
TopTitle.Font = Enum.Font.GothamBold
TopTitle.TextSize = 22
TopTitle.TextXAlignment = Enum.TextXAlignment.Left
TopTitle.Parent = Content

local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(35, 30)
Minimize.Position = UDim2.new(1, -48, 0, 13)
Minimize.Text = "—"
Minimize.TextSize = 20
Minimize.TextColor3 = Theme.Text
Minimize.BackgroundColor3 = Theme.Card
Minimize.Parent = Content

Instance.new("UICorner", Minimize).CornerRadius =
    UDim.new(0, 7)

local Pages = {}

local function createPage(name)
    local page = Instance.new("Frame")
    page.Name = name
    page.Position = UDim2.fromOffset(15, 60)
    page.Size = UDim2.new(1, -30, 1, -75)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = Content

    Pages[name] = page
    return page
end

local HomePage = createPage("HOME")
local PerformancePage = createPage("PERFORMANCE")
local WeatherPage = createPage("WEATHER")
local SettingsPage = createPage("SETTINGS")

--========================================================
-- HELPERS
--========================================================

local function createLabel(parent, text, position, size, textSize)
    local label = Instance.new("TextLabel")
    label.Position = position
    label.Size = size
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.Text
    label.Font = Enum.Font.GothamMedium
    label.TextSize = textSize or 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent

    return label
end

local function createCard(parent, position, size)
    local card = Instance.new("Frame")
    card.Position = position
    card.Size = size
    card.BackgroundColor3 = Theme.Card
    card.BorderSizePixel = 0
    card.Parent = parent

    Instance.new("UICorner", card).CornerRadius =
        UDim.new(0, 11)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Theme.Accent
    stroke.Transparency = 0.7
    stroke.Parent = card

    table.insert(AccentObjects, stroke)

    return card
end

local function createButton(parent, text, position, size, callback)
    local button = Instance.new("TextButton")
    button.Position = position
    button.Size = size
    button.BackgroundColor3 = Theme.Card
    button.Text = text
    button.TextColor3 = Theme.Text
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.AutoButtonColor = false
    button.Parent = parent

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 9)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Theme.Accent
    stroke.Transparency = 0.55
    stroke.Parent = button

    table.insert(AccentObjects, stroke)

    button.MouseButton1Click:Connect(function()
        if Animations then
            TweenService:Create(
                button,
                TweenInfo.new(0.12),
                {BackgroundColor3 = Theme.Accent}
            ):Play()

            task.delay(0.15, function()
                if button.Parent then
                    TweenService:Create(
                        button,
                        TweenInfo.new(0.2),
                        {BackgroundColor3 = Theme.Card}
                    ):Play()
                end
            end)
        end

        callback()
    end)

    return button
end

--========================================================
-- NAVIGATION
--========================================================

local TabButtons = {}

local function switchTab(name)
    CurrentTab = name
    TopTitle.Text = name

    for pageName, page in pairs(Pages) do
        page.Visible = pageName == name
    end

    for tabName, button in pairs(TabButtons) do
        button.TextColor3 =
            tabName == name and Theme.Accent or Theme.Text

        button.BackgroundColor3 =
            tabName == name and Theme.Card or Theme.Side
    end
end

local tabNames = {
    "HOME",
    "PERFORMANCE",
    "WEATHER",
    "SETTINGS"
}

for i, name in ipairs(tabNames) do
    local button = Instance.new("TextButton")
    button.Position = UDim2.fromOffset(9, 85 + (i - 1) * 49)
    button.Size = UDim2.new(1, -18, 0, 40)
    button.BackgroundColor3 = Theme.Side
    button.Text = "   " .. name
    button.TextColor3 = Theme.Text
    button.TextSize = 12
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.Font = Enum.Font.GothamBold
    button.Parent = Sidebar

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 8)

    TabButtons[name] = button

    button.MouseButton1Click:Connect(function()
        switchTab(name)
    end)
end

--========================================================
-- HOME
--========================================================

local Welcome = createCard(
    HomePage,
    UDim2.fromOffset(0, 5),
    UDim2.new(1, 0, 0, 105)
)

createLabel(
    Welcome,
    "WELCOME TO NEON HUB",
    UDim2.fromOffset(15, 15),
    UDim2.new(1, -30, 0, 28),
    19
)

createLabel(
    Welcome,
    "Your personal performance and visual control center.",
    UDim2.fromOffset(15, 51),
    UDim2.new(1, -30, 0, 25),
    12
)

local HomeFPS = createCard(
    HomePage,
    UDim2.fromOffset(0, 125),
    UDim2.new(0.48, -5, 0, 105)
)

local HomePing = createCard(
    HomePage,
    UDim2.new(0.52, 5, 0, 125),
    UDim2.new(0.48, -5, 0, 105)
)

createLabel(
    HomeFPS, "CURRENT FPS",
    UDim2.fromOffset(13, 12),
    UDim2.new(1, -20, 0, 23), 12
)

local HomeFPSValue = createLabel(
    HomeFPS, "--",
    UDim2.fromOffset(13, 39),
    UDim2.new(1, -20, 0, 45), 28
)

createLabel(
    HomePing, "NETWORK PING",
    UDim2.fromOffset(13, 12),
    UDim2.new(1, -20, 0, 23), 12
)

local HomePingValue = createLabel(
    HomePing, "-- ms",
    UDim2.fromOffset(13, 39),
    UDim2.new(1, -20, 0, 45), 28
)

local WeatherStatus = createCard(
    HomePage,
    UDim2.fromOffset(0, 245),
    UDim2.new(1, 0, 0, 75)
)

createLabel(
    WeatherStatus,
    "ACTIVE WEATHER",
    UDim2.fromOffset(15, 10),
    UDim2.new(1, -30, 0, 20), 11
)

local WeatherStatusLabel = createLabel(
    WeatherStatus,
    "☀ DEFAULT",
    UDim2.fromOffset(15, 34),
    UDim2.new(1, -30, 0, 27), 17
)

createButton(
    HomePage,
    "OPEN PERFORMANCE",
    UDim2.fromOffset(0, 335),
    UDim2.new(0.48, -5, 0, 38),
    function()
        switchTab("PERFORMANCE")
    end
)

createButton(
    HomePage,
    "OPEN WEATHER",
    UDim2.new(0.52, 5, 0, 335),
    UDim2.new(0.48, -5, 0, 38),
    function()
        switchTab("WEATHER")
    end
)

--========================================================
-- PERFORMANCE
--========================================================

local FPSCard = createCard(
    PerformancePage,
    UDim2.fromOffset(0, 5),
    UDim2.new(0.48, -5, 0, 90)
)

local PingCard = createCard(
    PerformancePage,
    UDim2.new(0.52, 5, 0, 5),
    UDim2.new(0.48, -5, 0, 90)
)

createLabel(
    FPSCard, "FPS",
    UDim2.fromOffset(13, 10),
    UDim2.new(1, -20, 0, 20), 12
)

local FPSValue = createLabel(
    FPSCard, "--",
    UDim2.fromOffset(13, 34),
    UDim2.new(1, -20, 0, 40), 27
)

createLabel(
    PingCard, "PING",
    UDim2.fromOffset(13, 10),
    UDim2.new(1, -20, 0, 20), 12
)

local PingValue = createLabel(
    PingCard, "-- ms",
    UDim2.fromOffset(13, 34),
    UDim2.new(1, -20, 0, 40), 27
)

local GraphCard = createCard(
    PerformancePage,
    UDim2.fromOffset(0, 110),
    UDim2.new(1, 0, 0, 210)
)

createLabel(
    GraphCard, "FPS HISTORY",
    UDim2.fromOffset(14, 9),
    UDim2.new(1, -25, 0, 24), 14
)

local Graph = Instance.new("Frame")
Graph.Position = UDim2.fromOffset(12, 42)
Graph.Size = UDim2.new(1, -24, 1, -55)
Graph.BackgroundColor3 = Theme.Main
Graph.BorderSizePixel = 0
Graph.ClipsDescendants = true
Graph.Parent = GraphCard

Instance.new("UICorner", Graph).CornerRadius =
    UDim.new(0, 7)

local Bars = {}
local MAX_BARS = 40

for i = 1, MAX_BARS do
    local bar = Instance.new("Frame")
    bar.AnchorPoint = Vector2.new(0, 1)
    bar.Position = UDim2.new((i - 1) / MAX_BARS, 0, 1, 0)
    bar.Size = UDim2.new(1 / MAX_BARS - 0.012, 0, 0.03, 0)
    bar.BackgroundColor3 = Theme.Accent
    bar.BorderSizePixel = 0
    bar.Parent = Graph

    table.insert(Bars, bar)
end

local Samples = {}

local function updateGraph(value)
    table.insert(Samples, value)

    if #Samples > MAX_BARS then
        table.remove(Samples, 1)
    end

    for i, bar in ipairs(Bars) do
        local sample = Samples[i] or 0
        local height = math.clamp(sample / 120, 0.04, 1)

        bar.Size = UDim2.new(
            1 / MAX_BARS - 0.012,
            0,
            height,
            0
        )
    end
end

createLabel(
    PerformancePage,
    "FPS is measured locally. Ping is read from Roblox network statistics.",
    UDim2.fromOffset(3, 332),
    UDim2.new(1, -6, 0, 38),
    11
)

--========================================================
-- WEATHER SYSTEM
--========================================================

local OriginalLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogStart = Lighting.FogStart,
    FogEnd = Lighting.FogEnd,
    FogColor = Lighting.FogColor,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient
}

local WeatherGeneration = 0
local WeatherPart
local WeatherAttachment

local WeatherPresets = {
    Sunny = {
        Brightness = 3,
        ClockTime = 14,
        FogStart = 0,
        FogEnd = 100000,
        FogColor = Color3.fromRGB(200, 220, 255),
        Ambient = Color3.fromRGB(140, 140, 160),
        OutdoorAmbient = Color3.fromRGB(160, 160, 180)
    },

    Rain = {
        Brightness = 1.5,
        ClockTime = 17,
        FogStart = 0,
        FogEnd = 1200,
        FogColor = Color3.fromRGB(90, 105, 130),
        Ambient = Color3.fromRGB(75, 85, 110),
        OutdoorAmbient = Color3.fromRGB(80, 90, 110)
    },

    Snow = {
        Brightness = 2,
        ClockTime = 13,
        FogStart = 0,
        FogEnd = 1500,
        FogColor = Color3.fromRGB(190, 210, 240),
        Ambient = Color3.fromRGB(170, 190, 220),
        OutdoorAmbient = Color3.fromRGB(180, 195, 220)
    },

    Fog = {
        Brightness = 1,
        ClockTime = 12,
        FogStart = 0,
        FogEnd = 100,
        FogColor = Color3.fromRGB(140, 145, 160),
        Ambient = Color3.fromRGB(125, 130, 145),
        OutdoorAmbient = Color3.fromRGB(125, 130, 145)
    },

    Storm = {
        Brightness = 0.7,
        ClockTime = 19,
        FogStart = 0,
        FogEnd = 700,
        FogColor = Color3.fromRGB(55, 60, 85),
        Ambient = Color3.fromRGB(55, 55, 85),
        OutdoorAmbient = Color3.fromRGB(60, 60, 85)
    },

    Sunset = {
        Brightness = 2,
        ClockTime = 18,
        FogStart = 0,
        FogEnd = 3000,
        FogColor = Color3.fromRGB(255, 150, 100),
        Ambient = Color3.fromRGB(220, 120, 100),
        OutdoorAmbient = Color3.fromRGB(200, 120, 100)
    }
}

local function clearWeatherParticles()
    for _, emitter in ipairs(WeatherEmitters) do
        if emitter.Parent then
            emitter:Destroy()
        end
    end

    table.clear(WeatherEmitters)
end

local function createWeatherEmitter(texture, rate, speed, size, lifetime)
    local emitter = Instance.new("ParticleEmitter")
    emitter.Texture = texture
    emitter.Rate = math.floor(rate * WeatherIntensity / 65)
    emitter.Speed = NumberRange.new(speed)
    emitter.Lifetime = NumberRange.new(lifetime)
    emitter.Size = NumberSequence.new(size)
    emitter.SpreadAngle = Vector2.new(15, 15)
    emitter.EmissionDirection = Enum.NormalId.Bottom
    emitter.Acceleration = Vector3.new(0, -8, 0)
    emitter.Parent = WeatherAttachment

    table.insert(WeatherEmitters, emitter)
end

local function tweenWeather(properties)
    TweenService:Create(
        Lighting,
        TweenInfo.new(1.5, Enum.EasingStyle.Sine),
        properties
    ):Play()
end

local function resetWeather()
    WeatherGeneration += 1
    clearWeatherParticles()

    for property, value in pairs(OriginalLighting) do
        Lighting[property] = value
    end

    WeatherName = "Default"
    WeatherStatusLabel.Text = "☀ DEFAULT"
end

local function setWeather(name)
    local preset = WeatherPresets[name]
    if not preset then return end

    WeatherGeneration += 1
    local generation = WeatherGeneration

    WeatherName = name
    clearWeatherParticles()

    tweenWeather(preset)
    WeatherStatusLabel.Text = "✦ " .. string.upper(name)

    if name == "Rain" then
        createWeatherEmitter(
            "rbxasset://textures/particles/rain_main.dds",
            400, 90, 0.4, 2
        )

    elseif name == "Snow" then
        createWeatherEmitter(
            "rbxasset://textures/particles/sparkles_main.dds",
            100, 8, 0.35, 5
        )

    elseif name == "Storm" then
        createWeatherEmitter(
            "rbxasset://textures/particles/rain_main.dds",
            600, 110, 0.5, 2
        )

        task.spawn(function()
            while WeatherName == "Storm"
                and WeatherGeneration == generation do

                task.wait(math.random(5, 10))

                if WeatherGeneration ~= generation then
                    break
                end

                local baseBrightness = preset.Brightness

                Lighting.Brightness = 5
                task.wait(0.1)

                if WeatherGeneration == generation then
                    Lighting.Brightness = baseBrightness
                end

                task.wait(0.2)

                if WeatherGeneration == generation then
                    Lighting.Brightness = 4
                    task.wait(0.08)
                    Lighting.Brightness = baseBrightness
                end
            end
        end)
    end
end

-- Local particle emitter follows the camera

WeatherPart = Instance.new("Part")
WeatherPart.Name = "NeonLocalWeather"
WeatherPart.Anchored = true
WeatherPart.CanCollide = false
WeatherPart.CanTouch = false
WeatherPart.CanQuery = false
WeatherPart.Transparency = 1
WeatherPart.Size = Vector3.new(1, 1, 1)
WeatherPart.Parent = workspace

WeatherAttachment = Instance.new("Attachment")
WeatherAttachment.Parent = WeatherPart

-- WEATHER PAGE

createLabel(
    WeatherPage,
    "SELECT VISUAL WEATHER",
    UDim2.fromOffset(0, 0),
    UDim2.new(1, 0, 0, 27), 14
)

local weatherButtons = {}

local weatherOptions = {
    {"☀ SUNNY", "Sunny"},
    {"🌧 RAIN", "Rain"},
    {"❄ SNOW", "Snow"},
    {"🌫 FOG", "Fog"},
    {"⛈ STORM", "Storm"},
    {"🌅 SUNSET", "Sunset"}
}

for i, data in ipairs(weatherOptions) do
    local column = (i - 1) % 2
    local row = math.floor((i - 1) / 2)

    local button = createButton(
        WeatherPage,
        data[1],
        UDim2.fromOffset(
            column * 245,
            38 + row * 53
        ),
        UDim2.fromOffset(230, 43),
        function()
            setWeather(data[2])

            for _, b in ipairs(weatherButtons) do
                b.TextColor3 = Theme.Text
            end

            button = nil
        end
    )

    table.insert(weatherButtons, button)
end

createLabel(
    WeatherPage,
    "WEATHER INTENSITY",
    UDim2.fromOffset(0, 205),
    UDim2.new(1, 0, 0, 25), 13
)

local IntensityValue = createLabel(
    WeatherPage,
    "65%",
    UDim2.new(1, -60, 0, 205),
    UDim2.fromOffset(60, 25), 13
)

IntensityValue.TextColor3 = Theme.Accent
IntensityValue.TextXAlignment = Enum.TextXAlignment.Right

local Slider = Instance.new("Frame")
Slider.Position = UDim2.fromOffset(0, 239)
Slider.Size = UDim2.new(1, -5, 0, 12)
Slider.BackgroundColor3 = Theme.Card
Slider.BorderSizePixel = 0
Slider.Parent = WeatherPage

Instance.new("UICorner", Slider).CornerRadius =
    UDim.new(1, 0)

local SliderFill = Instance.new("Frame")
SliderFill.Size = UDim2.new(0.65, 0, 1, 0)
SliderFill.BackgroundColor3 = Theme.Accent
SliderFill.BorderSizePixel = 0
SliderFill.Parent = Slider

Instance.new("UICorner", SliderFill).CornerRadius =
    UDim.new(1, 0)

local SliderInput = Instance.new("TextButton")
SliderInput.BackgroundTransparency = 1
SliderInput.Text = ""
SliderInput.Size = UDim2.new(1, 0, 1, 0)
SliderInput.Parent = Slider

local function updateIntensity(input)
    local percent = math.clamp(
        (input.Position.X - Slider.AbsolutePosition.X)
        / Slider.AbsoluteSize.X,
        0, 1
    )

    WeatherIntensity = math.floor(percent * 100)
    SliderFill.Size = UDim2.new(percent, 0, 1, 0)
    IntensityValue.Text = WeatherIntensity .. "%"

    for _, emitter in ipairs(WeatherEmitters) do
        local baseRate = WeatherName == "Snow" and 100 or 400
        if WeatherName == "Storm" then
            baseRate = 600
        end

        emitter.Rate = math.floor(
            baseRate * WeatherIntensity / 65
        )
    end
end

SliderInput.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        updateIntensity(input)
    end
end)

UIS.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

        if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
            or input.UserInputType == Enum.UserInputType.Touch then

            local pos = input.Position
            local start = Slider.AbsolutePosition
            local size = Slider.AbsoluteSize

            if pos.X >= start.X - 10
                and pos.X <= start.X + size.X + 10
                and pos.Y >= start.Y - 15
                and pos.Y <= start.Y + size.Y + 15 then

                updateIntensity(input)
            end
        end
    end
end)

createButton(
    WeatherPage,
    "↻ RESET WEATHER",
    UDim2.fromOffset(0, 275),
    UDim2.new(1, -5, 0, 42),
    resetWeather
)

--========================================================
-- SETTINGS
--========================================================

createLabel(
    SettingsPage,
    "APPEARANCE",
    UDim2.fromOffset(0, 0),
    UDim2.new(1, 0, 0, 25), 14
)

local function applyTheme(name)
    ThemeName = name
    Theme = Themes[name]

    Main.BackgroundColor3 = Theme.Main
    Sidebar.BackgroundColor3 = Theme.Side
    TopTitle.TextColor3 = Theme.Text
    Logo.TextColor3 = Theme.Accent
    MainStroke.Color = Theme.Accent

    for _, object in ipairs(AccentObjects) do
        if object.Parent then
            object.Color = Theme.Accent
        end
    end

    for _, page in pairs(Pages) do
        for _, object in ipairs(page:GetDescendants()) do
            if object:IsA("TextLabel") then
                object.TextColor3 = Theme.Text
            elseif object:IsA("Frame") and object.BackgroundColor3 == Themes.Neon.Card then
                object.BackgroundColor3 = Theme.Card
            end
        end
    end

    for _, button in pairs(TabButtons) do
        button.BackgroundColor3 = Theme.Side
        button.TextColor3 = Theme.Text
    end

    switchTab(CurrentTab)
end

local themeOptions = {
    {"💜 NEON PURPLE", "Neon"},
    {"💚 CYBER GREEN", "Cyber"},
    {"💙 OCEAN BLUE", "Ocean"}
}

for i, data in ipairs(themeOptions) do
    createButton(
        SettingsPage,
        data[1],
        UDim2.fromOffset(0, 35 + (i - 1) * 52),
        UDim2.new(1, -5, 0, 42),
        function()
            applyTheme(data[2])
        end
    )
end

createLabel(
    SettingsPage,
    "INTERFACE OPTIONS",
    UDim2.fromOffset(0, 205),
    UDim2.new(1, 0, 0, 25), 14
)

local AnimationButton

AnimationButton = createButton(
    SettingsPage,
    "ANIMATIONS: ON",
    UDim2.fromOffset(0, 242),
    UDim2.new(1, -5, 0, 42),
    function()
        Animations = not Animations
        AnimationButton.Text =
            "ANIMATIONS: " .. (Animations and "ON" or "OFF")
    end
)

createButton(
    SettingsPage,
    "RESET WEATHER & LIGHTING",
    UDim2.fromOffset(0, 294),
    UDim2.new(1, -5, 0, 42),
    resetWeather
)

--========================================================
-- DRAG WINDOW
--========================================================

local dragging = false
local dragStart
local startPosition

local function startDrag(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end

TopTitle.InputBegan:Connect(startDrag)
Logo.InputBegan:Connect(startDrag)

track(UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end))

track(UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end))

--========================================================
-- MINIMIZE
--========================================================

local minimized = false

Minimize.MouseButton1Click:Connect(function()
    minimized = not minimized

    Sidebar.Visible = not minimized

    TweenService:Create(
        Main,
        TweenInfo.new(0.25),
        {
            Size = minimized
                and UDim2.fromOffset(690, 60)
                or UDim2.fromOffset(690, 465)
        }
    ):Play()

    Minimize.Text = minimized and "+" or "—"
end)

--========================================================
-- PERFORMANCE UPDATE
--========================================================

local frameCount = 0
local elapsed = 0
local graphElapsed = 0

track(RunService.RenderStepped:Connect(function(dt)
    frameCount += 1
    elapsed += dt
    graphElapsed += dt

    if WeatherPart and workspace.CurrentCamera then
        WeatherPart.CFrame =
            workspace.CurrentCamera.CFrame * CFrame.new(0, 16, 0)
    end

    if elapsed >= 0.5 then
        FPS = math.floor(frameCount / elapsed)

        local success, ping = pcall(function()
            return Stats.Network.ServerStatsItem[
                "Data Ping"
            ]:GetValue()
        end)

        if success then
            Ping = math.floor(ping)
        else
            Ping = 0
        end

        FPSValue.Text = tostring(FPS)
        PingValue.Text = Ping > 0 and Ping .. " ms" or "N/A"

        HomeFPSValue.Text = tostring(FPS)
        HomePingValue.Text = Ping > 0 and Ping .. " ms" or "N/A"

        frameCount = 0
        elapsed = 0
    end

    if graphElapsed >= 0.5 then
        updateGraph(FPS)
        graphElapsed = 0
    end

    if Animations then
        MainStroke.Transparency =
            0.3 + math.sin(os.clock() * 2) * 0.2
    else
        MainStroke.Transparency = 0
    end
end))

--========================================================
-- CLEANUP
--========================================================

local function cleanup()
    WeatherGeneration += 1
    clearWeatherParticles()

    if WeatherPart then
        WeatherPart:Destroy()
    end

    for property, value in pairs(OriginalLighting) do
        Lighting[property] = value
    end

    for _, connection in ipairs(Connections) do
        connection:Disconnect()
    end
end

GUI.Destroying:Connect(cleanup)

--========================================================
-- START
--========================================================

switchTab("HOME")
resetWeather()

print("================================")
print("       NEON HUB v3.0")
print("       SUCCESSFULLY LOADED")
print("================================")
