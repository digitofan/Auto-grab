-- Services
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

-- ScreenGui Setup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AutoBuyGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

-- Helper Function: Make UI Elements Draggable
local function makeDraggable(guiElement, dragHandle)
	dragHandle = dragHandle or guiElement
	local dragging, dragInput, dragStart, startPos

	local function update(input)
		local delta = input.Position - dragStart
		guiElement.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = guiElement.Position
			
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			update(input)
		end
	end)
end

----------------------------------------------------
-- MAIN FRAME
----------------------------------------------------
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 420, 0, 280)
MainFrame.Position = UDim2.new(0.5, -210, 0.5, -140)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 25, 40)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local MainUICorner = Instance.new("UICorner", MainFrame)
MainUICorner.CornerRadius = UDim.new(0, 8)

-- Header Bar (Blue Theme)
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 35)
Header.BackgroundColor3 = Color3.fromRGB(0, 110, 220)
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner", Header)
HeaderCorner.CornerRadius = UDim.new(0, 8)

-- Title Text
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "auto buy"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 16
Title.Font = Enum.Font.SourceSansBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Close Button (X)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 35, 1, 0)
CloseBtn.Position = UDim2.new(1, -35, 0, 0)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 16
CloseBtn.Font = Enum.Font.SourceSansBold
CloseBtn.Parent = Header

makeDraggable(MainFrame, Header)

----------------------------------------------------
-- "OPEN" RECTANGLE BUTTON (Shown when Main is closed)
----------------------------------------------------
local OpenBtn = Instance.new("TextButton")
OpenBtn.Name = "OpenButton"
OpenBtn.Size = UDim2.new(0, 100, 0, 35)
OpenBtn.Position = UDim2.new(0.05, 0, 0.1, 0)
OpenBtn.BackgroundColor3 = Color3.fromRGB(0, 110, 220)
OpenBtn.Text = "Open"
OpenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenBtn.TextSize = 14
OpenBtn.Font = Enum.Font.SourceSansBold
OpenBtn.Visible = false
OpenBtn.Parent = ScreenGui

local OpenCorner = Instance.new("UICorner", OpenBtn)
OpenCorner.CornerRadius = UDim.new(0, 6)

makeDraggable(OpenBtn)

----------------------------------------------------
-- TAB SIDEBAR
----------------------------------------------------
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 110, 1, -35)
Sidebar.Position = UDim2.new(0, 0, 0, 35)
Sidebar.BackgroundColor3 = Color3.fromRGB(10, 18, 30)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame

local SidebarList = Instance.new("UIListLayout", Sidebar)
SidebarList.SortOrder = Enum.SortOrder.LayoutOrder
SidebarList.Padding = UDim.new(0, 5)

-- Container for Tab Pages
local PageContainer = Instance.new("Frame")
PageContainer.Size = UDim2.new(1, -120, 1, -45)
PageContainer.Position = UDim2.new(0, 115, 0, 40)
PageContainer.BackgroundTransparency = 1
PageContainer.Parent = MainFrame

local pages = {}

local function createTab(name)
	local tabBtn = Instance.new("TextButton")
	tabBtn.Size = UDim2.new(1, 0, 0, 30)
	tabBtn.BackgroundColor3 = Color3.fromRGB(0, 80, 160)
	tabBtn.BackgroundTransparency = 0.5
	tabBtn.Text = name
	tabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	tabBtn.Font = Enum.Font.SourceSans
	tabBtn.TextSize = 14
	tabBtn.Parent = Sidebar

	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.Visible = false
	page.ScrollBarThickness = 4
	page.Parent = PageContainer

	local list = Instance.new("UIListLayout", page)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 6)

	pages[name] = page

	tabBtn.MouseButton1Click:Connect(function()
		for _, p in pairs(pages) do p.Visible = false end
		for _, b in pairs(Sidebar:GetChildren()) do
			if b:IsA("TextButton") then b.BackgroundTransparency = 0.5 end
		end
		page.Visible = true
		tabBtn.BackgroundTransparency = 0
	end)

	return page
end

-- Create Sections
local mainPage = createTab("Main")
local miscPage = createTab("Misc")
local espPage  = createTab("ESP")

-- Set Default Active Tab
mainPage.Visible = true
Sidebar:FindFirstChildOfClass("TextButton").BackgroundTransparency = 0

----------------------------------------------------
-- HELPER: ADD FEATURE BUTTON
----------------------------------------------------
local function addButton(page, text, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -10, 0, 30)
	btn.BackgroundColor3 = Color3.fromRGB(0, 110, 220)
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.SourceSans
	btn.TextSize = 14
	btn.Parent = page

	local corner = Instance.new("UICorner", btn)
	corner.CornerRadius = UDim.new(0, 4)

	btn.MouseButton1Click:Connect(callback)
end

----------------------------------------------------
-- CONTENT & TOGGLES
----------------------------------------------------

-- Main Section
addButton(mainPage, "Car Mods", function()
	print("Car Mods Triggered!")
	-- Insert your car mods code here
end)

-- Misc Section
addButton(miscPage, "TP to Car", function()
	print("Teleporting to Car...")
	-- Insert your TP to car code here
end)

-- ESP Section
addButton(espPage, "Enable ESP", function()
	print("ESP Toggled!")
	-- Insert your ESP code here
end)

----------------------------------------------------
-- OPEN / CLOSE LOGIC
----------------------------------------------------
CloseBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
	OpenBtn.Visible = true
end)

OpenBtn.MouseButton1Click:Connect(function()
	OpenBtn.Visible = false
	MainFrame.Visible = true
end)
