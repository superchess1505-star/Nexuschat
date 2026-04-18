-- =============================================
-- NEXUS CHAT - Full Advanced Roblox Chat Script
-- Hoàn chỉnh, mượt, hiện đại - Dùng cho Codex Executor
-- =============================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ==================== CONFIG ====================
local CONFIG = {
    GUI_NAME = "NEXUS_CHAT",
    VERSION = "2.0",
    DARK_BG = Color3.fromRGB(15, 15, 22),
    ACCENT = Color3.fromRGB(0, 255, 200),
    TEXT_COLOR = Color3.fromRGB(220, 220, 255),
    LOADING_TIME = 3
}

local savedSettings = getgenv().NexusChatSettings or {
    bgColor = CONFIG.DARK_BG,
    textColor = CONFIG.TEXT_COLOR,
    accentColor = CONFIG.ACCENT
}
getgenv().NexusChatSettings = savedSettings

-- ==================== CREATE GUI ====================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = CONFIG.GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- ==================== LOADING SCREEN ====================
local loadingFrame = Instance.new("Frame")
loadingFrame.Size = UDim2.new(1, 0, 1, 0)
loadingFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
loadingFrame.BorderSizePixel = 0
loadingFrame.Parent = screenGui

local loadingCorner = Instance.new("UICorner")
loadingCorner.CornerRadius = UDim.new(0, 0)
loadingCorner.Parent = loadingFrame

local loadingTitle = Instance.new("TextLabel")
loadingTitle.Size = UDim2.new(0.6, 0, 0.15, 0)
loadingTitle.Position = UDim2.new(0.2, 0, 0.25, 0)
loadingTitle.BackgroundTransparency = 1
loadingTitle.Text = "NEXUS CHAT"
loadingTitle.TextColor3 = CONFIG.ACCENT
loadingTitle.TextScaled = true
loadingTitle.Font = Enum.Font.GothamBold
loadingTitle.Parent = loadingFrame

local loadingSubtitle = Instance.new("TextLabel")
loadingSubtitle.Size = UDim2.new(0.6, 0, 0.08, 0)
loadingSubtitle.Position = UDim2.new(0.2, 0, 0.38, 0)
loadingSubtitle.BackgroundTransparency = 1
loadingSubtitle.Text = "Đang kết nối không gian chat..."
loadingSubtitle.TextColor3 = Color3.fromRGB(180, 180, 255)
loadingSubtitle.TextScaled = true
loadingSubtitle.Font = Enum.Font.Gotham
loadingSubtitle.Parent = loadingFrame

local progressBg = Instance.new("Frame")
progressBg.Size = UDim2.new(0.5, 0, 0.02, 0)
progressBg.Position = UDim2.new(0.25, 0, 0.6, 0)
progressBg.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
progressBg.Parent = loadingFrame

local progressCorner = Instance.new("UICorner")
progressCorner.CornerRadius = UDim.new(1, 0)
progressCorner.Parent = progressBg

local progressBar = Instance.new("Frame")
progressBar.Size = UDim2.new(0, 0, 1, 0)
progressBar.BackgroundColor3 = CONFIG.ACCENT
progressBar.Parent = progressBg

local progressBarCorner = Instance.new("UICorner")
progressBarCorner.CornerRadius = UDim.new(1, 0)
progressBarCorner.Parent = progressBar

local percentText = Instance.new("TextLabel")
percentText.Size = UDim2.new(0.5, 0, 0.1, 0)
percentText.Position = UDim2.new(0.25, 0, 0.65, 0)
percentText.BackgroundTransparency = 1
percentText.Text = "0%"
percentText.TextColor3 = Color3.fromRGB(200, 200, 255)
percentText.TextScaled = true
percentText.Font = Enum.Font.GothamSemibold
percentText.Parent = loadingFrame

-- Animate loading
local function startLoading()
    local tweenInfo = TweenInfo.new(CONFIG.LOADING_TIME, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    
    -- Progress bar
    TweenService:Create(progressBar, tweenInfo, {Size = UDim2.new(1, 0, 1, 0)}):Play()
    
    -- Percent text
    spawn(function()
        for i = 0, 100 do
            percentText.Text = i .. "%"
            task.wait(CONFIG.LOADING_TIME / 100)
        end
    end)
    
    -- Fade out loading
    task.delay(CONFIG.LOADING_TIME + 0.3, function()
        local fadeOut = TweenService:Create(loadingFrame, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundTransparency = 1})
        fadeOut:Play()
        
        for _, child in ipairs(loadingFrame:GetChildren()) do
            if child:IsA("TextLabel") then
                TweenService:Create(child, TweenInfo.new(0.6), {TextTransparency = 1}):Play()
            elseif child:IsA("Frame") then
                TweenService:Create(child, TweenInfo.new(0.6), {BackgroundTransparency = 1}):Play()
            end
        end
        
        fadeOut.Completed:Connect(function()
            loadingFrame:Destroy()
            mainFrame.Visible = true
            TweenService:Create(mainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 820, 0, 520)}):Play()
        end)
    end)
end

-- ==================== MAIN GUI ====================
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 0, 0, 0) -- start small for animation
mainFrame.Position = UDim2.new(0.5, -410, 0.5, -260)
mainFrame.BackgroundColor3 = savedSettings.bgColor
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 16)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = savedSettings.accentColor
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

local mainGradient = Instance.new("UIGradient")
mainGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(30,30,45)),
    ColorSequenceKeypoint.new(1, savedSettings.bgColor)
}
mainGradient.Parent = mainFrame

-- Title bar
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 50)
titleBar.BackgroundTransparency = 1
titleBar.Parent = mainFrame

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(0.7, 0, 1, 0)
titleText.Position = UDim2.new(0, 20, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "NEXUS CHAT"
titleText.TextColor3 = savedSettings.accentColor
titleText.TextScaled = true
titleText.Font = Enum.Font.GothamBold
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

local versionText = Instance.new("TextLabel")
versionText.Size = UDim2.new(0.2, 0, 1, 0)
versionText.Position = UDim2.new(0.75, 0, 0, 0)
versionText.BackgroundTransparency = 1
versionText.Text = "v" .. CONFIG.VERSION
versionText.TextColor3 = Color3.fromRGB(120, 120, 140)
versionText.TextScaled = true
versionText.Font = Enum.Font.Gotham
versionText.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 40, 0, 40)
closeBtn.Position = UDim2.new(1, -50, 0, 5)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = titleBar

-- Toggle button (luôn hiển thị)
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 50, 0, 50)
toggleBtn.Position = UDim2.new(0, 20, 1, -70)
toggleBtn.BackgroundColor3 = savedSettings.accentColor
toggleBtn.Text = "💬"
toggleBtn.TextColor3 = Color3.fromRGB(10, 10, 15)
toggleBtn.TextScaled = true
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Parent = screenGui

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(1, 0)
toggleCorner.Parent = toggleBtn

-- Tab system
local tabFrame = Instance.new("Frame")
tabFrame.Size = UDim2.new(1, 0, 0, 50)
tabFrame.Position = UDim2.new(0, 0, 0, 50)
tabFrame.BackgroundTransparency = 1
tabFrame.Parent = mainFrame

local tabServer = Instance.new("TextButton")
tabServer.Size = UDim2.new(0.5, 0, 1, 0)
tabServer.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
tabServer.Text = "📡 Chat Server"
tabServer.TextColor3 = savedSettings.textColor
tabServer.TextScaled = true
tabServer.Font = Enum.Font.GothamSem
