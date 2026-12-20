--[[
	Crow UI Library
	Usage:
		local Crow = loadstring(game:HttpGet("YOUR_RAW_LINK"))()
		local Window = Crow:CreateWindow({Title = "Crow Scriptz", Subtitle = "My hub", Icon = 7120937379})
		local Tab = Window:AddTab({Name = "Home", Icon = "home"})
		Tab:AddToggle({Name = "Esempio", Default = false, Callback = function(v) print(v) end})
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local LocalPlayer = Players.LocalPlayer

local Crow = {}
Crow.__index = Crow
Crow.Windows = {}

local Theme = {
	Background = Color3.fromRGB(20, 20, 22),
	Sidebar = Color3.fromRGB(24, 24, 26),
	Divider = Color3.fromRGB(45, 45, 48),
	Card = Color3.fromRGB(28, 28, 31),
	CardBorder = Color3.fromRGB(48, 48, 52),
	TabActive = Color3.fromRGB(44, 44, 47),
	Text = Color3.fromRGB(240, 240, 240),
	SubText = Color3.fromRGB(150, 150, 155),
	Accent = Color3.fromRGB(155, 225, 165),
}
Crow.Theme = Theme

-- ICONS -------------------------------------------------------------
-- Only the IDs from the original script are included here.
-- To add more: Crow:AddIcons({name = id}) or Crow:LoadIcons(url)
local Icons = {
	["home"] = 10723407389,
	["sword"] = 10734975692,
	["search"] = 10734943674,
	["minimize"] = 10734896206,
	["chevron-right"] = 10709791437,
}

function Crow:AddIcons(tbl)
	for name, id in pairs(tbl) do
		Icons[string.lower(name)] = id
	end
end

-- Loads an icon set from a link that returns a Lua table { ["name"] = id, ... }
function Crow:LoadIcons(url)
	local ok, result = pcall(function()
		return loadstring(game:HttpGet(url))()
	end)
	if ok and type(result) == "table" then
		self:AddIcons(result)
		return true
	end
	return false
end

-- Accepts: name ("home"), number (123456), "rbxassetid://..." or "rbxthumb://..."
function Crow:GetIcon(icon)
	if type(icon) == "number" then
		return "rbxassetid://" .. icon
	end
	if type(icon) == "string" then
		if icon:find("rbx") then
			return icon
		end
		local id = Icons[string.lower(icon)]
		if id then
			return type(id) == "number" and ("rbxassetid://" .. id) or id
		end
	end
	return ""
end

-- HELPERS -----------------------------------------------------------
local function New(class, props, parent)
	local obj = Instance.new(class)
	for k, v in pairs(props or {}) do
		obj[k] = v
	end
	if parent then
		obj.Parent = parent
	end
	return obj
end

local function Corner(obj, r)
	return New("UICorner", {CornerRadius = UDim.new(0, r)}, obj)
end

local function Stroke(obj, color, th)
	return New("UIStroke", {
		Color = color or Theme.CardBorder,
		Thickness = th or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, obj)
end

local function Tween(obj, props, t)
	TweenService:Create(obj, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quad), props):Play()
end

local function Label(parent, text, size, font, color, align)
	return New("TextLabel", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = text,
		TextSize = size or 12,
		Font = font or Enum.Font.Gotham,
		TextColor3 = color or Theme.Text,
		TextXAlignment = align or Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 7,
	}, parent)
end

-- Drag with scale correction (works well on mobile too)
local function MakeDraggable(frame, handle, scale)
	local dragging, dragStart, startPos
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local s = scale and scale.Scale or 1
			local d = (input.Position - dragStart) / s
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

local function GetGuiParent()
	local ok, ui = pcall(function()
		return gethui and gethui()
	end)
	if ok and ui then
		return ui
	end
	local ok2 = pcall(function()
		return game:GetService("CoreGui"):GetChildren()
	end)
	if ok2 then
		return game:GetService("CoreGui")
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

-- NOTIFICATIONS ---------------------------------------------------------
local NotifyHolder
function Crow:Notify(cfg)
	cfg = cfg or {}
	if not NotifyHolder or not NotifyHolder.Parent then
		return
	end
	local card = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Card,
		BorderSizePixel = 0,
		ZIndex = 120,
	}, NotifyHolder)
	Corner(card, 10)
	Stroke(card)
	New("UIPadding", {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}, card)
	New("UIListLayout", {Padding = UDim.new(0, 2)}, card)
	local t = Label(card, cfg.Title or "Notification", 13, Enum.Font.GothamBold)
	t.Size = UDim2.new(1, 0, 0, 16)
	t.ZIndex = 121
	if cfg.Content then
		local c = Label(card, cfg.Content, 11, Enum.Font.Gotham, Theme.SubText)
		c.Size = UDim2.new(1, 0, 0, 14)
		c.TextWrapped = true
		c.TextTruncate = Enum.TextTruncate.None
		c.AutomaticSize = Enum.AutomaticSize.Y
		c.ZIndex = 121
	end
	task.delay(cfg.Duration or 4, function()
		if card then
			card:Destroy()
		end
	end)
end

-- WINDOW ------------------------------------------------------------
function Crow:CreateWindow(cfg)
	cfg = cfg or {}
	local Window = {Tabs = {}, Current = nil}

	for _, container in ipairs({game:GetService("CoreGui"), LocalPlayer:WaitForChild("PlayerGui")}) do
		pcall(function()
			local old = container:FindFirstChild("CrowUI_" .. (cfg.Title or "Window"))
			if old then
				old:Destroy()
			end
		end)
	end

	local Gui = New("ScreenGui", {
		Name = "CrowUI_" .. (cfg.Title or "Window"),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	Gui.Parent = GetGuiParent()
	Window.Gui = Gui

	NotifyHolder = New("Frame", {
		Size = UDim2.new(0, 260, 1, -20),
		Position = UDim2.new(1, -270, 0, 10),
		BackgroundTransparency = 1,
		ZIndex = 120,
	}, Gui)
	New("UIListLayout", {Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom}, NotifyHolder)

	local device = cfg.Device or "Auto"
	if device == "Auto" then
		device = (UIS.TouchEnabled and not UIS.KeyboardEnabled) and "Mobile" or "PC"
	end
	local baseW, baseH = 620, 390
	if device == "PC" then
		baseW, baseH = 760, 470
	end

	local Main = New("Frame", {
		Name = "Main",
		Size = UDim2.new(0, baseW, 0, baseH),
		Position = UDim2.new(0.5, -baseW / 2, 0.5, -baseH / 2),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, Gui)
	Corner(Main, 14)
	Stroke(Main, Theme.CardBorder, 1.2)
	Window.Main = Main

	local Scale = New("UIScale", {}, Main)
	local function UpdateScale()
		if device == "PC" then
			Scale.Scale = 1
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		Scale.Scale = math.clamp(math.min((vp.X - 24) / baseW, (vp.Y - 24) / baseH), 0.48, 1)
	end
	UpdateScale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
	end

	-- Sidebar
	local Sidebar = New("Frame", {Size = UDim2.new(0, 196, 1, 0), BackgroundColor3 = Theme.Sidebar, BorderSizePixel = 0, ZIndex = 3}, Main)
	Corner(Sidebar, 14)
	New("Frame", {Size = UDim2.new(0, 14, 1, 0), Position = UDim2.new(1, -14, 0, 0), BackgroundColor3 = Theme.Sidebar, BorderSizePixel = 0, ZIndex = 3}, Sidebar)
	New("Frame", {Size = UDim2.new(0, 1, 1, -2), Position = UDim2.new(0, 196, 0, 1), BackgroundColor3 = Theme.Divider, BorderSizePixel = 0, ZIndex = 4}, Main)

	local Header = New("Frame", {Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, ZIndex = 5}, Sidebar)
	MakeDraggable(Main, Header, Scale)

	local hasIcon = cfg.Icon ~= nil
	if hasIcon then
		local ic = New("ImageLabel", {
			Size = UDim2.new(0, 26, 0, 26),
			Position = UDim2.new(0, 12, 0.5, -13),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			Image = Crow:GetIcon(cfg.Icon),
			ZIndex = 6,
		}, Header)
		Corner(ic, 6)
	end
	local tx = hasIcon and 44 or 14
	local Title = Label(Header, cfg.Title or "Crow UI", 13, Enum.Font.GothamBold)
	Title.Size = UDim2.new(1, -tx - 8, 0, 18)
	Title.Position = UDim2.new(0, tx, 0, 13)
	Title.ZIndex = 6
	local Sub = Label(Header, cfg.Subtitle or "", 11, Enum.Font.Gotham, Theme.SubText)
	Sub.Size = UDim2.new(1, -tx - 8, 0, 14)
	Sub.Position = UDim2.new(0, tx, 0, 31)
	Sub.ZIndex = 6

	local TabList = New("ScrollingFrame", {
		Size = UDim2.new(1, -16, 1, -138),
		Position = UDim2.new(0, 8, 0, 64),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 5,
	}, Sidebar)
	New("UIListLayout", {Padding = UDim.new(0, 4)}, TabList)

	-- Profile
	local Profile = New("Frame", {Size = UDim2.new(1, -16, 0, 54), Position = UDim2.new(0, 8, 1, -62), BackgroundColor3 = Theme.Card, BorderSizePixel = 0, ZIndex = 5}, Sidebar)
	Corner(Profile, 10)
	local Avatar = New("ImageLabel", {Size = UDim2.new(0, 34, 0, 34), Position = UDim2.new(0, 10, 0.5, -17), BackgroundColor3 = Theme.TabActive, BorderSizePixel = 0, ZIndex = 6}, Profile)
	Corner(Avatar, 999)
	pcall(function()
		Avatar.Image = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
	end)
	local Dot = New("Frame", {Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(0, 35, 0.5, 8), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ZIndex = 7}, Profile)
	Corner(Dot, 999)
	local Uname = Label(Profile, LocalPlayer.Name, 11, Enum.Font.GothamBold)
	Uname.Size = UDim2.new(1, -62, 0, 16)
	Uname.Position = UDim2.new(0, 52, 0, 12)
	Uname.ZIndex = 6
	local Gname = Label(Profile, cfg.Game or cfg.Subtitle or "", 10, Enum.Font.Gotham, Theme.SubText)
	Gname.Size = UDim2.new(1, -62, 0, 14)
	Gname.Position = UDim2.new(0, 52, 0, 28)
	Gname.ZIndex = 6

	-- Content
	local Content = New("Frame", {Size = UDim2.new(1, -197, 1, 0), Position = UDim2.new(0, 197, 0, 0), BackgroundTransparency = 1, ZIndex = 3}, Main)
	local TopBar = New("Frame", {Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, ZIndex = 5}, Content)
	MakeDraggable(Main, TopBar, Scale)

	local PageIcon = New("ImageLabel", {Size = UDim2.new(0, 20, 0, 20), Position = UDim2.new(0, 20, 0.5, -10), BackgroundTransparency = 1, ImageColor3 = Theme.Text, ZIndex = 6}, TopBar)
	local PageTitle = Label(TopBar, "", 16, Enum.Font.GothamBold)
	PageTitle.Size = UDim2.new(0, 140, 1, 0)
	PageTitle.Position = UDim2.new(0, 48, 0, 0)
	PageTitle.ZIndex = 6

	local SearchFrame = New("Frame", {Size = UDim2.new(0, 150, 0, 30), Position = UDim2.new(1, -195, 0.5, -15), BackgroundColor3 = Theme.Card, BorderSizePixel = 0, ZIndex = 6}, TopBar)
	Corner(SearchFrame, 8)
	New("ImageLabel", {Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, 10, 0.5, -7), BackgroundTransparency = 1, Image = Crow:GetIcon("search"), ImageColor3 = Theme.SubText, ZIndex = 7}, SearchFrame)
	local SearchBox = New("TextBox", {
		Size = UDim2.new(1, -34, 1, 0),
		Position = UDim2.new(0, 30, 0, 0),
		BackgroundTransparency = 1,
		PlaceholderText = "Search",
		PlaceholderColor3 = Theme.SubText,
		Text = "",
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 7,
	}, SearchFrame)

	local MinBtn = New("ImageButton", {Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(1, -32, 0.5, -9), BackgroundTransparency = 1, Image = Crow:GetIcon("minimize"), ImageColor3 = Theme.SubText, ZIndex = 7}, TopBar)

	-- Floating button (mobile)
	local Float = New("TextButton", {
		Size = UDim2.new(0, 50, 0, 50),
		Position = UDim2.new(0, 16, 0.5, -25),
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		Text = cfg.Icon and "" or "C",
		Font = Enum.Font.GothamBold,
		TextSize = 20,
		TextColor3 = Theme.Text,
		Visible = false,
		ZIndex = 50,
	}, Gui)
	Corner(Float, 999)
	Stroke(Float, Theme.CardBorder, 1.2)
	if cfg.Icon then
		local fi = New("ImageLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = Crow:GetIcon(cfg.Icon), ZIndex = 51}, Float)
		Corner(fi, 999)
	end
	MakeDraggable(Float, Float, nil)

	function Window:SetVisible(v)
		Main.Visible = v
		Float.Visible = (not v) and device == "Mobile"
	end
	function Window:Toggle()
		self:SetVisible(not Main.Visible)
	end
	function Window:Destroy()
		Gui:Destroy()
	end
	MinBtn.MouseButton1Click:Connect(function()
		Window:SetVisible(false)
	end)
	Float.MouseButton1Click:Connect(function()
		Window:SetVisible(true)
	end)
	if device == "PC" then
		local key = cfg.ToggleKey or Enum.KeyCode.RightShift
		UIS.InputBegan:Connect(function(input, processed)
			if not processed and input.KeyCode == key then
				Window:Toggle()
			end
		end)
	end

	-- Search
	SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local tab = Window.Current
		if not tab then
			return
		end
		local q = string.lower(SearchBox.Text)
		for _, item in ipairs(tab.Items) do
			item.Frame.Visible = (q == "") or (string.find(item.Name, q, 1, true) ~= nil)
		end
	end)

	-- TABS ----------------------------------------------------------
	local function SelectTab(tab)
		SearchBox.Text = ""
		for _, t in ipairs(Window.Tabs) do
			local active = (t == tab)
			t.Page.Visible = active
			t.Button.BackgroundTransparency = active and 0 or 1
			t.Icon.ImageColor3 = active and Theme.Text or Theme.SubText
			t.Label.TextColor3 = active and Theme.Text or Theme.SubText
			t.Label.Font = active and Enum.Font.GothamMedium or Enum.Font.Gotham
			for _, item in ipairs(t.Items) do
				item.Frame.Visible = true
			end
		end
		Window.Current = tab
		PageIcon.Image = tab.IconImage
		PageTitle.Text = tab.Name
	end
	Window.SelectTab = function(_, tab)
		SelectTab(tab)
	end

	function Window:AddTab(tcfg)
		tcfg = tcfg or {}
		local Tab = {Name = tcfg.Name or "Tab", Items = {}}
		Tab.IconImage = Crow:GetIcon(tcfg.Icon)

		local btn = New("TextButton", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.TabActive, BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 6}, TabList)
		Corner(btn, 8)
		local ico = New("ImageLabel", {Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0, 10, 0.5, -8), BackgroundTransparency = 1, Image = Tab.IconImage, ImageColor3 = Theme.SubText, ZIndex = 7}, btn)
		local lbl = Label(btn, Tab.Name, 12, Enum.Font.Gotham, Theme.SubText)
		lbl.Size = UDim2.new(1, -38, 1, 0)
		lbl.Position = UDim2.new(0, 34, 0, 0)
		Tab.Button, Tab.Icon, Tab.Label = btn, ico, lbl

		local page = New("ScrollingFrame", {
			Size = UDim2.new(1, -40, 1, -68),
			Position = UDim2.new(0, 20, 0, 58),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 2,
			ScrollBarImageColor3 = Theme.CardBorder,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
			ZIndex = 5,
		}, Content)
		New("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, page)
		Tab.Page = page

		btn.MouseButton1Click:Connect(function()
			SelectTab(Tab)
		end)

		local function Row(name, height)
			local row = New("Frame", {Size = UDim2.new(1, 0, 0, height or 38), BackgroundColor3 = Theme.Card, BorderSizePixel = 0, ZIndex = 6}, page)
			Corner(row, 8)
			Stroke(row)
			table.insert(Tab.Items, {Frame = row, Name = string.lower(name)})
			return row
		end
		local function RowTitle(row, text)
			local l = Label(row, text, 12, Enum.Font.Gotham)
			l.Size = UDim2.new(1, -90, 0, 38)
			l.Position = UDim2.new(0, 12, 0, 0)
			return l
		end

		function Tab:AddSection(name)
			local l = Label(page, name, 11, Enum.Font.GothamBold, Theme.SubText)
			l.Size = UDim2.new(1, 0, 0, 20)
			l.ZIndex = 6
			table.insert(Tab.Items, {Frame = l, Name = string.lower(name)})
			return l
		end

		function Tab:AddLabel(text)
			local row = Row(text, 32)
			local l = RowTitle(row, text)
			l.Size = UDim2.new(1, -24, 1, 0)
			return {Set = function(_, t) l.Text = t end}
		end

		function Tab:AddButton(c)
			local row = Row(c.Name, 38)
			local b = New("TextButton", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 8}, row)
			local l = RowTitle(row, c.Name)
			l.Size = UDim2.new(1, -24, 1, 0)
			b.MouseButton1Click:Connect(function()
				Tween(row, {BackgroundColor3 = Theme.TabActive}, 0.08)
				task.delay(0.12, function()
					Tween(row, {BackgroundColor3 = Theme.Card}, 0.15)
				end)
				if c.Callback then
					task.spawn(c.Callback)
				end
			end)
		end

		function Tab:AddToggle(c)
			local state = c.Default == true
			local row = Row(c.Name, 38)
			RowTitle(row, c.Name)
			local sw = New("Frame", {Size = UDim2.new(0, 36, 0, 18), Position = UDim2.new(1, -48, 0.5, -9), BackgroundColor3 = state and Theme.Accent or Theme.TabActive, BorderSizePixel = 0, ZIndex = 7}, row)
			Corner(sw, 999)
			local knob = New("Frame", {Size = UDim2.new(0, 14, 0, 14), Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Theme.Text, BorderSizePixel = 0, ZIndex = 8}, sw)
			Corner(knob, 999)
			local obj = {}
			function obj:Set(v, silent)
				state = v and true or false
				Tween(sw, {BackgroundColor3 = state and Theme.Accent or Theme.TabActive})
				Tween(knob, {Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)})
				if not silent and c.Callback then
					task.spawn(c.Callback, state)
				end
			end
			function obj:Get()
				return state
			end
			local b = New("TextButton", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 9}, row)
			b.MouseButton1Click:Connect(function()
				obj:Set(not state)
			end)
			if state and c.Callback then
				task.spawn(c.Callback, state)
			end
			return obj
		end

		function Tab:AddSlider(c)
			local min, max, inc = c.Min or 0, c.Max or 100, c.Increment or 1
			local value = math.clamp(c.Default or min, min, max)
			local row = Row(c.Name, 52)
			local t = RowTitle(row, c.Name)
			t.Size = UDim2.new(1, -90, 0, 30)
			local vl = Label(row, "", 12, Enum.Font.GothamBold, Theme.SubText, Enum.TextXAlignment.Right)
			vl.Size = UDim2.new(0, 70, 0, 30)
			vl.Position = UDim2.new(1, -82, 0, 0)
			local bar = New("Frame", {Size = UDim2.new(1, -24, 0, 6), Position = UDim2.new(0, 12, 0, 36), BackgroundColor3 = Theme.TabActive, BorderSizePixel = 0, ZIndex = 7}, row)
			Corner(bar, 999)
			local fill = New("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ZIndex = 8}, bar)
			Corner(fill, 999)
			local obj = {}
			local function render()
				local a = (max == min) and 0 or (value - min) / (max - min)
				fill.Size = UDim2.new(a, 0, 1, 0)
				vl.Text = tostring(value) .. (c.Suffix or "")
			end
			function obj:Set(v, silent)
				v = math.clamp(math.floor((v - min) / inc + 0.5) * inc + min, min, max)
				v = tonumber(string.format("%.4f", v))
				if v == value and not silent then
					return
				end
				value = v
				render()
				if not silent and c.Callback then
					task.spawn(c.Callback, value)
				end
			end
			function obj:Get()
				return value
			end
			render()
			local dragging = false
			local function update(x)
				local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
				obj:Set(min + (max - min) * a)
			end
			local hit = New("TextButton", {Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 1, -26), BackgroundTransparency = 1, Text = "", ZIndex = 9}, row)
			hit.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					update(input.Position.X)
				end
			end)
			UIS.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					update(input.Position.X)
				end
			end)
			UIS.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end)
			return obj
		end

		function Tab:AddInput(c)
			local row = Row(c.Name, 38)
			RowTitle(row, c.Name)
			local boxBg = New("Frame", {Size = UDim2.new(0, 110, 0, 24), Position = UDim2.new(1, -122, 0.5, -12), BackgroundColor3 = Theme.TabActive, BorderSizePixel = 0, ZIndex = 7}, row)
			Corner(boxBg, 6)
			local box = New("TextBox", {
				Size = UDim2.new(1, -10, 1, 0),
				Position = UDim2.new(0, 5, 0, 0),
				BackgroundTransparency = 1,
				Text = c.Default or "",
				PlaceholderText = c.Placeholder or "...",
				PlaceholderColor3 = Theme.SubText,
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextColor3 = Theme.Text,
				ClearTextOnFocus = false,
				ZIndex = 8,
			}, boxBg)
			box.FocusLost:Connect(function()
				if c.Callback then
					task.spawn(c.Callback, box.Text)
				end
			end)
			return {Set = function(_, v) box.Text = v end, Get = function() return box.Text end}
		end

		function Tab:AddDropdown(c)
			local options = c.Options or {}
			local current = c.Default
			local open = false
			local row = Row(c.Name, 38)
			row.AutomaticSize = Enum.AutomaticSize.Y
			row.Size = UDim2.new(1, 0, 0, 38)
			New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, row)
			local head = New("TextButton", {Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, Text = "", LayoutOrder = 1, ZIndex = 8}, row)
			local t = Label(head, c.Name, 12, Enum.Font.Gotham)
			t.Size = UDim2.new(0.5, -12, 1, 0)
			t.Position = UDim2.new(0, 12, 0, 0)
			local sel = Label(head, tostring(current or "Select"), 12, Enum.Font.GothamBold, Theme.SubText, Enum.TextXAlignment.Right)
			sel.Size = UDim2.new(0.5, -28, 1, 0)
			sel.Position = UDim2.new(0.5, 0, 0, 0)
			local arrow = New("ImageLabel", {Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(1, -22, 0.5, -7), BackgroundTransparency = 1, Image = Crow:GetIcon("chevron-right"), ImageColor3 = Theme.SubText, ZIndex = 8}, head)
			local list = New("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false, LayoutOrder = 2, ZIndex = 8}, row)
			New("UIListLayout", {}, list)
			New("UIPadding", {PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, list)
			local obj = {}
			function obj:Set(v, silent)
				current = v
				sel.Text = tostring(v)
				if not silent and c.Callback then
					task.spawn(c.Callback, v)
				end
			end
			function obj:Get()
				return current
			end
			for _, opt in ipairs(options) do
				local ob = New("TextButton", {Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = tostring(opt), Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Theme.SubText, ZIndex = 9}, list)
				ob.MouseButton1Click:Connect(function()
					obj:Set(opt)
					open = false
					list.Visible = false
					Tween(arrow, {Rotation = 0})
				end)
			end
			head.MouseButton1Click:Connect(function()
				open = not open
				list.Visible = open
				Tween(arrow, {Rotation = open and 90 or 0})
			end)
			return obj
		end

		function Tab:AddKeybind(c)
			local key = c.Default
			local listening = false
			local row = Row(c.Name, 38)
			RowTitle(row, c.Name)
			local kb = New("TextButton", {Size = UDim2.new(0, 80, 0, 24), Position = UDim2.new(1, -92, 0.5, -12), BackgroundColor3 = Theme.TabActive, BorderSizePixel = 0, Text = key and key.Name or "None", Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Theme.Text, ZIndex = 8}, row)
			Corner(kb, 6)
			kb.MouseButton1Click:Connect(function()
				listening = true
				kb.Text = "..."
			end)
			UIS.InputBegan:Connect(function(input, processed)
				if listening and input.UserInputType == Enum.UserInputType.Keyboard then
					listening = false
					key = input.KeyCode
					kb.Text = key.Name
				elseif not processed and key and input.KeyCode == key and c.Callback then
					task.spawn(c.Callback, key)
				end
			end)
		end

		table.insert(Window.Tabs, Tab)
		if #Window.Tabs == 1 then
			SelectTab(Tab)
		end
		return Tab
	end

	if device == "PC" then
		Crow:Notify({Title = cfg.Title or "Crow UI", Content = "Press RightShift to open/close", Duration = 4})
	end

	table.insert(Crow.Windows, Window)
	return Window
end

return Crow
