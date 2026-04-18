-- =============================================
-- NEXUS CHAT ADVANCED - Full Roblox Lua Script
-- GUI hiện đại, animation mượt, chat nâng cao hoàn chỉnh
-- Dành cho Codex Executor & tương tự
-- =============================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ==================== CONFIG ====================
local CONFIG = {
	GUI_NAME = "NEXUS_CHAT_ADVANCED",
	VERSION = "3.0",
	DARK_BG = Color3.fromRGB(18, 18, 24),
	ACCENT = Color3.fromRGB(0, 255, 200),
	TEXT_COLOR = Color3.fromRGB(230, 230, 255),
	LOADING_TIME = 3
}

local savedSettings = getgenv().NexusChatAdvancedSettings or {
	bgColor = CONFIG.DARK_BG,
	accentColor = CONFIG.ACCENT,
	textColor = CONFIG.TEXT_COLOR
}
getgenv().NexusChatAdvancedSettings = savedSettings

-- ==================== SCREEN GUI ====================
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

local loadingTitle = Instance.new("TextLabel")
loadingTitle.Size = UDim2.new(0.8, 0, 0.2, 0)
loadingTitle.Position = UDim2.new(0.1, 0, 0.25, 0)
loadingTitle.BackgroundTransparency = 1
loadingTitle.Text = "NEXUS CHAT"
loadingTitle.TextColor3 = savedSettings.accentColor
loadingTitle.TextScaled = true
loadingTitle.Font = Enum.Font.GothamBold
loadingTitle.Parent = loadingFrame

local loadingSubtitle = Instance.new("TextLabel")
loadingSubtitle.Size = UDim2.new(0.6, 0, 0.1, 0)
loadingSubtitle.Position = UDim2.new(0.2, 0, 0.45, 0)
loadingSubtitle.BackgroundTransparency = 1
loadingSubtitle.Text = "Đang kết nối không gian chat futuristic..."
loadingSubtitle.TextColor3 = Color3.fromRGB(180, 180, 255)
loadingSubtitle.TextScaled = true
loadingSubtitle.Font = Enum.Font.Gotham
loadingSubtitle.Parent = loadingFrame

local progressBg = Instance.new("Frame")
progressBg.Size = UDim2.new(0.6, 0, 0.02, 0)
progressBg.Position = UDim2.new(0.2, 0, 0.65, 0)
progressBg.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
progressBg.Parent = loadingFrame

local progressCorner = Instance.new("UICorner")
progressCorner.CornerRadius = UDim.new(1, 0)
progressCorner.Parent = progressBg

local progressBar = Instance.new("Frame")
progressBar.Size = UDim2.new(0, 0, 1, 0)
progressBar.BackgroundColor3 = savedSettings.accentColor
progressBar.Parent = progressBg

local progressBarCorner = Instance.new("UICorner")
progressBarCorner.CornerRadius = UDim.new(1, 0)
progressBarCorner.Parent = progressBar

local percentText = Instance.new("TextLabel")
percentText.Size = UDim2.new(0.6, 0, 0.1, 0)
percentText.Position = UDim2.new(0.2, 0, 0.7, 0)
percentText.BackgroundTransparency = 1
percentText.Text = "0%"
percentText.TextColor3 = Color3.fromRGB(200, 200, 255)
percentText.TextScaled = true
percentText.Font = Enum.Font.GothamSemibold
percentText.Parent = loadingFrame

local function startLoading()
	local tweenInfo = TweenInfo.new(CONFIG.LOADING_TIME, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	TweenService:Create(progressBar, tweenInfo, {Size = UDim2.new(1, 0, 1, 0)}):Play()

	spawn(function()
		for i = 0, 100 do
			percentText.Text = i .. "%"
			task.wait(CONFIG.LOADING_TIME / 100)
		end
	end)

	task.delay(CONFIG.LOADING_TIME, function()
		local fadeInfo = TweenInfo.new(0.8, Enum.EasingStyle.Quint)
		TweenService:Create(loadingFrame, fadeInfo, {BackgroundTransparency = 1}):Play()
		for _, child in ipairs(loadingFrame:GetChildren()) do
			if child:IsA("TextLabel") then
				TweenService:Create(child, fadeInfo, {TextTransparency = 1}):Play()
			elseif child:IsA("Frame") and child \~= progressBg then
				TweenService:Create(child, fadeInfo, {BackgroundTransparency = 1}):Play()
			end
		end
		task.wait(0.9)
		loadingFrame:Destroy()

		mainFrame.Visible = true
		TweenService:Create(mainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 900, 0, 580)}):Play()
	end)
end

-- ==================== MAIN GUI ====================
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 0, 0, 0)
mainFrame.Position = UDim2.new(0.5, -450, 0.5, -290)
mainFrame.BackgroundColor3 = savedSettings.bgColor
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 20)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = savedSettings.accentColor
mainStroke.Thickness = 2.5
mainStroke.Parent = mainFrame

local mainGradient = Instance.new("UIGradient")
mainGradient.Color = ColorSequence.new{
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25,25,35)),
	ColorSequenceKeypoint.new(1, savedSettings.bgColor)
}
mainGradient.Parent = mainFrame

-- Draggable
local dragging, dragInput, dragStart, startPos
mainFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
	end
end)
mainFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and dragInput then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- Title bar
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 60)
titleBar.BackgroundTransparency = 1
titleBar.Parent = mainFrame

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(0.65, 0, 1, 0)
titleText.Position = UDim2.new(0, 30, 0, 0)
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
versionText.Text = "v" .. CONFIG.VERSION .. " • FUTURISTIC"
versionText.TextColor3 = Color3.fromRGB(120, 120, 140)
versionText.TextScaled = true
versionText.Font = Enum.Font.Gotham
versionText.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 50, 0, 50)
closeBtn.Position = UDim2.new(1, -60, 0, 5)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = titleBar
closeBtn.MouseButton1Click:Connect(function() mainFrame.Visible = false end)

-- Toggle button (luôn hiển thị)
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 70, 0, 70)
toggleBtn.Position = UDim2.new(0, 30, 1, -100)
toggleBtn.BackgroundColor3 = savedSettings.accentColor
toggleBtn.Text = "💬"
toggleBtn.TextColor3 = Color3.fromRGB(10, 10, 20)
toggleBtn.TextScaled = true
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Parent = screenGui

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(1, 0)
toggleCorner.Parent = toggleBtn

toggleBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = not mainFrame.Visible
	if mainFrame.Visible then
		TweenService:Create(mainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 900, 0, 580)}):Play()
	end
end)

-- Tab bar
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, 0, 0, 60)
tabBar.Position = UDim2.new(0, 0, 0, 60)
tabBar.BackgroundTransparency = 1
tabBar.Parent = mainFrame

local tabServerBtn = Instance.new("TextButton")
tabServerBtn.Size = UDim2.new(0.5, 0, 1, 0)
tabServerBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
tabServerBtn.Text = "🌐 SERVER CHAT"
tabServerBtn.TextColor3 = savedSettings.textColor
tabServerBtn.TextScaled = true
tabServerBtn.Font = Enum.Font.GothamSemibold
tabServerBtn.Parent = tabBar

local tabPrivateBtn = Instance.new("TextButton")
tabPrivateBtn.Size = UDim2.new(0.5, 0, 1, 0)
tabPrivateBtn.Position = UDim2.new(0.5, 0, 0, 0)
tabPrivateBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
tabPrivateBtn.Text = "🔒 SCRIPT USERS CHAT"
tabPrivateBtn.TextColor3 = savedSettings.textColor
tabPrivateBtn.TextScaled = true
tabPrivateBtn.Font = Enum.Font.GothamSemibold
tabPrivateBtn.Parent = tabBar

-- Tab contents
local serverChatFrame = Instance.new("Frame")
serverChatFrame.Size = UDim2.new(1, 0, 1, -180)
serverChatFrame.Position = UDim2.new(0, 0, 0, 120)
serverChatFrame.BackgroundTransparency = 1
serverChatFrame.Visible = true
serverChatFrame.Parent = mainFrame

local privateChatFrame = Instance.new("Frame")
privateChatFrame.Size = UDim2.new(1, 0, 1, -180)
privateChatFrame.Position = UDim2.new(0, 0, 0, 120)
privateChatFrame.BackgroundTransparency = 1
privateChatFrame.Visible = false
privateChatFrame.Parent = mainFrame

-- Server chat scroll
local serverScroll = Instance.new("ScrollingFrame")
serverScroll.Size = UDim2.new(1, -20, 1, -20)
serverScroll.Position = UDim2.new(0, 10, 0, 10)
serverScroll.BackgroundTransparency = 1
serverScroll.ScrollBarThickness = 6
serverScroll.Parent = serverChatFrame

local serverList = Instance.new("UIListLayout")
serverList.SortOrder = Enum.SortOrder.LayoutOrder
serverList.Padding = UDim.new(0, 8)
serverList.Parent = serverScroll

-- Private chat scroll
local privateScroll = Instance.new("ScrollingFrame")
privateScroll.Size = UDim2.new(1, -20, 1, -20)
privateScroll.Position = UDim2.new(0, 10, 0, 10)
privateScroll.BackgroundTransparency = 1
privateScroll.ScrollBarThickness = 6
privateScroll.Parent = privateChatFrame

local privateList = Instance.new("UIListLayout")
privateList.SortOrder = Enum.SortOrder.LayoutOrder
privateList.Padding = UDim.new(0, 8)
privateList.Parent = privateScroll

-- Chat input (dùng cho tab Script Users)
local inputFrame = Instance.new("Frame")
inputFrame.Size = UDim2.new(1, -20, 0, 60)
inputFrame.Position = UDim2.new(0, 10, 1, -80)
inputFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
inputFrame.Parent = mainFrame

local inputCorner = Instance.new("UICorner")
inputCorner.CornerRadius = UDim.new(0, 12)
inputCorner.Parent = inputFrame

local chatBox = Instance.new("TextBox")
chatBox.Size = UDim2.new(0.75, 0, 1, -10)
chatBox.Position = UDim2.new(0, 10, 0, 5)
chatBox.BackgroundTransparency = 1
chatBox.PlaceholderText = "Nhập tin nhắn cho Script Users..."
chatBox.Text = ""
chatBox.TextColor3 = savedSettings.textColor
chatBox.TextSize = 18
chatBox.Font = Enum.Font.Gotham
chatBox.TextXAlignment = Enum.TextXAlignment.Left
chatBox.Parent = inputFrame

local sendBtn = Instance.new("TextButton")
sendBtn.Size = UDim2.new(0, 130, 1, -10)
sendBtn.Position = UDim2.new(0.78, 0, 0, 5)
sendBtn.BackgroundColor3 = savedSettings.accentColor
sendBtn.Text = "GỬI"
sendBtn.TextColor3 = Color3.fromRGB(10, 10, 20)
sendBtn.TextScaled = true
sendBtn.Font = Enum.Font.GothamBold
sendBtn.Parent = inputFrame

local sendCorner = Instance.new("UICorner")
sendCorner.CornerRadius = UDim.new(0, 12)
sendCorner.Parent = sendBtn

-- Private messages storage (đồng bộ qua getgenv)
local privateMessages = getgenv().NexusPrivateMessages or {}
getgenv().NexusPrivateMessages = privateMessages

-- Function add message
local function addMessageToScroll(scroll, sender, text, timestamp, isPrivate)
	local msgFrame = Instance.new("Frame")
	msgFrame.Size = UDim2.new(1, -10, 0, 68)
	msgFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
	msgFrame.Parent = scroll

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = msgFrame

	local senderLabel = Instance.new("TextLabel")
	senderLabel.Size = UDim2.new(0.35, 0, 0, 22)
	senderLabel.Position = UDim2.new(0, 12, 0, 8)
	senderLabel.BackgroundTransparency = 1
	senderLabel.Text = sender
	senderLabel.TextColor3 = isPrivate and Color3.fromRGB(0, 255, 200) or Color3.fromRGB(140, 200, 255)
	senderLabel.TextScaled = true
	senderLabel.Font = Enum.Font.GothamSemibold
	senderLabel.TextXAlignment = Enum.TextXAlignment.Left
	senderLabel.Parent = msgFrame

	local timeLabel = Instance.new("TextLabel")
	timeLabel.Size = UDim2.new(0.3, 0, 0, 22)
	timeLabel.Position = UDim2.new(0.65, 0, 0, 8)
	timeLabel.BackgroundTransparency = 1
	timeLabel.Text = timestamp or os.date("%H:%M")
	timeLabel.TextColor3 = Color3.fromRGB(110, 110, 130)
	timeLabel.TextScaled = true
	timeLabel.Font = Enum.Font.Gotham
	timeLabel.TextXAlignment = Enum.TextXAlignment.Right
	timeLabel.Parent = msgFrame

	local content = Instance.new("TextLabel")
	content.Size = UDim2.new(1, -24, 0, 32)
	content.Position = UDim2.new(0, 12, 0, 32)
	content.BackgroundTransparency = 1
	content.Text = text
	content.TextColor3 = savedSettings.textColor
	content.TextScaled = true
	content.TextWrapped = true
	content.Font = Enum.Font.Gotham
	content.TextXAlignment = Enum.TextXAlignment.Left
	content.Parent = msgFrame

	-- Auto scroll xuống dưới
	if scroll == serverScroll then
		serverScroll.CanvasSize = UDim2.new(0, 0, 0, serverList.AbsoluteContentSize.Y + 30)
		serverScroll.CanvasPosition = Vector2.new(0, serverList.AbsoluteContentSize.Y)
	else
		privateScroll.CanvasSize = UDim2.new(0, 0, 0, privateList.AbsoluteContentSize.Y + 30)
		privateScroll.CanvasPosition = Vector2.new(0, privateList.AbsoluteContentSize.Y)
	end
end

-- Server chat realtime
TextChatService.MessageReceived:Connect(function(message)
	if message.TextSource then
		local sender = Players:GetPlayerByUserId(message.TextSource.UserId)
		local senderName = sender and sender.Name or "Unknown"
		addMessageToScroll(serverScroll, senderName, message.Text, os.date("%H:%M"), false)
		showNotification(senderName, message.Text)
	end
end)

-- Private chat send (đồng bộ local + lưu getgenv)
local function sendPrivate()
	local msg = chatBox.Text
	if msg == "" then return end

	local timestamp = os.date("%H:%M")
	table.insert(privateMessages, {
		sender = player.Name,
		text = msg,
		time = timestamp
	})

	addMessageToScroll(privateScroll, player.Name, msg, timestamp, true)
	chatBox.Text = ""

	showNotification(player.Name, msg)
end

sendBtn.MouseButton1Click:Connect(sendPrivate)
chatBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then sendPrivate() end
end)

-- Load tin nhắn private cũ
for _, data in ipairs(privateMessages) do
	addMessageToScroll(privateScroll, data.sender, data.text, data.time, true)
end

-- Tab switch animation
local function switchTab(toServer)
	if toServer then
		serverChatFrame.Visible = true
		privateChatFrame.Visible = false
		tabServerBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
		tabPrivateBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
	else
		serverChatFrame.Visible = false
		privateChatFrame.Visible = true
		tabServerBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
		tabPrivateBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
	end
end

tabServerBtn.MouseButton1Click:Connect(function() switchTab(true) end)
tabPrivateBtn.MouseButton1Click:Connect(function() switchTab(false) end)

-- ==================== NOTIFICATION SYSTEM ====================
local notifQueue = {}
local showingNotif = false

local function showNotification(sender, text)
	table.insert(notifQueue, {sender = sender, text = text})
	if not showingNotif then processNotif() end
end

function processNotif()
	if #notifQueue == 0 then
		showingNotif = false
		return
	end
	showingNotif = true
	local data = table.remove(notifQueue, 1)

	local notif = Instance.new("Frame")
	notif.Size = UDim2.new(0, 340, 0, 82)
	notif.Position = UDim2.new(1, 40, 0.75, 0)
	notif.BackgroundColor3 = savedSettings.bgColor
	notif.Parent = screenGui

	local nCorner = Instance.new("UICorner")
	nCorner.CornerRadius = UDim.new(0, 14)
	nCorner.Parent = notif

	local nStroke = Instance.new("UIStroke")
	nStroke.Color = savedSettings.accentColor
	nStroke.Thickness = 2
	nStroke.Parent = notif

	local nSender = Instance.new("TextLabel")
	nSender.Size = UDim2.new(1, -20, 0, 26)
	nSender.Position = UDim2.new(0, 12, 0, 8)
	nSender.BackgroundTransparency = 1
	nSender.Text = "💬 " .. data.sender
	nSender.TextColor3 = savedSettings.accentColor
	nSender.TextScaled = true
	nSender.Font = Enum.Font.GothamBold
	nSender.TextXAlignment = Enum.TextXAlignment.Left
	nSender.Parent = notif

	local nText = Instance.new("TextLabel")
	nText.Size = UDim2.new(1, -20, 0, 40)
	nText.Position = UDim2.new(0, 12, 0, 34)
	nText.BackgroundTransparency = 1
	nText.Text = data.text
	nText.TextColor3 = savedSettings.textColor
	nText.TextScaled = true
	nText.TextWrapped = true
	nText.Font = Enum.Font.Gotham
	nText.TextXAlignment = Enum.TextXAlignment.Left
	nText.Parent = notif

	-- Slide in
	TweenService:Create(notif, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Position = UDim2.new(1, -360, 0.75, 0)}):Play()

	task.delay(4.5, function()
		TweenService:Create(notif, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Position = UDim2.new(1, 40, 0.75, 0)}):Play()
		task.wait(0.6)
		notif:Destroy()
		processNotif()
	end)
end

-- ==================== SETTINGS (có thể mở rộng) ====================
local settingsBtn = Instance.new("TextButton")
settingsBtn.Size = UDim2.new(0, 50, 0, 50)
settingsBtn.Position = UDim2.new(1, -120, 0, 5)
settingsBtn.BackgroundTransparency = 1
settingsBtn.Text = "⚙️"
settingsBtn.TextColor3 = savedSettings.accentColor
settingsBtn.TextScaled = true
settingsBtn.Font = Enum.Font.GothamBold
settingsBtn.Parent = titleBar

settingsBtn.MouseButton1Click:Connect(function()
	-- Đổi màu accent ví dụ (bạn có thể chỉnh getgenv().NexusChatAdvancedSettings rồi inject lại)
	savedSettings.accentColor = Color3.fromRGB(120, 200, 255)
	mainStroke.Color = savedSettings.accentColor
	StarterGui:SetCore("SendNotification", {Title = "NEXUS SETTINGS", Text = "Đã áp dụng preset mới! Inject lại để lưu vĩnh viễn.", Duration = 4})
end)

-- ==================== START ====================
startLoading()

print("✅ NEXUS CHAT ADVANCED v3.0 injected thành công!")
StarterGui:SetCore("SendNotification", {
	Title = "NEXUS CHAT",
	Text = "GUI hiện đại + chat server & script users đã sẵn sàng 🔥",
	Duration = 10
})
