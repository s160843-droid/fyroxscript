this i should paste this there? loadstring([[local player = game:GetService("Players").LocalPlayer
local UIS = game:GetService("UserInputService")

local BG = Color3.fromRGB(22, 8, 12)
local CARD = Color3.fromRGB(42, 15, 22)
local RED = Color3.fromRGB(235, 45, 70)
local GOLD = Color3.fromRGB(255, 185, 60)
local WHITE = Color3.new(1, 1, 1)

local gui = Instance.new("ScreenGui")
gui.Name = "FyroxScript"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local function make(class, parent, x, y, w, h, color)
	local o = Instance.new(class)
	o.Position = UDim2.fromOffset(x, y)
	o.Size = UDim2.fromOffset(w, h)
	o.BackgroundColor3 = color or CARD
	o.BorderSizePixel = 0
	o.Parent = parent
	Instance.new("UICorner", o).CornerRadius = UDim.new(0, 10)
	return o
end

local function text(class, parent, str, x, y, w, h, color, size)
	local o = make(class, parent, x, y, w, h, color)
	o.Text = str
	o.TextColor3 = WHITE
	o.Font = Enum.Font.GothamBold
	o.TextSize = size or 14
	return o
end

local function outline(o, color)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = 2
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = o
	return s
end

local main = make("Frame", gui, 0, 0, 480, 364, BG)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.Active = true
outline(main, RED)

local header = text("TextLabel", main, "FYROX SCRIPT", 12, 10, 410, 34, CARD, 20)
header.TextColor3 = GOLD
header.Active = true
local close = text("TextButton", main, "X", 432, 10, 36, 34, RED)

local names = {"Yellow", "Red", "Blue", "Purple", "Orange", "Green"}
local colors = {
	Color3.fromRGB(255, 215, 0), Color3.fromRGB(230, 50, 50), Color3.fromRGB(50, 120, 230),
	Color3.fromRGB(160, 80, 200), Color3.fromRGB(255, 140, 30), Color3.fromRGB(60, 200, 80),
}

local strokes = {}
for i, name in ipairs(names) do
	local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
	local tile = make("Frame", main, 12 + col * 88, 56 + row * 80, 80, 72)
	local dot = make("Frame", tile, 24, 8, 32, 32, colors[i])
	dot.UICorner.CornerRadius = UDim.new(1, 0)
	local label = text("TextLabel", tile, name, 0, 46, 80, 20, CARD, 12)
	label.BackgroundTransparency = 1
	strokes[i] = outline(tile, BG)
end

local card = make("Frame", main, 282, 56, 186, 152)
local bigDot = make("Frame", card, 63, 20, 60, 60, BG)
bigDot.UICorner.CornerRadius = UDim.new(1, 0)
local result = text("TextLabel", card, "Ready", 0, 92, 186, 28, CARD, 20)

local roll = text("TextButton", main, "ROLL", 12, 218, 256, 40, RED, 18)
local history = text("TextLabel", main, "History: none yet", 12, 266, 456, 24, CARD, 12)

local TweenService = game:GetService("TweenService")

bigDot.AnchorPoint = Vector2.new(0.5, 0.5)
bigDot.Position = UDim2.fromOffset(93, 50)
local pop = Instance.new("UIScale", bigDot)

local function tween(obj, time, props, style)
	local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad), props)
	t:Play()
	return t
end

local function confetti(color)
	for i = 1, 24 do
		local p = make("Frame", main, 375, 106, 8, 8, i % 2 == 0 and color or GOLD)
		p.ZIndex = 5
		local a = i / 24 * math.pi * 2
		local far = math.random(50, 100)
		tween(p, 0.7, {
			Position = UDim2.fromOffset(375 + math.cos(a) * far, 106 + math.sin(a) * far),
			Rotation = math.random(-360, 360),
			BackgroundTransparency = 1,
		})
		game:GetService("Debris"):AddItem(p, 0.8)
	end
end

-- bouncing tiles, shaking card and landing flash
local tileScales = {}
for i, st in ipairs(strokes) do
	tileScales[i] = Instance.new("UIScale", st.Parent)
end
local cardHome = card.Position

local function bounce(i)
	tileScales[i].Scale = 1.18
	tween(tileScales[i], 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
end

local function shake()
	for _ = 1, 8 do
		card.Position = cardHome + UDim2.fromOffset(math.random(-6, 6), math.random(-5, 5))
		task.wait(0.03)
	end
	card.Position = cardHome
end

local function flash(color)
	local f = make("Frame", main, 0, 0, 480, 364, color)
	f.ZIndex = 4
	f.BackgroundTransparency = 0.5
	tween(f, 0.5, { BackgroundTransparency = 1 })
	game:GetService("Debris"):AddItem(f, 0.6)
end

local past, busy = {}, false
roll.Activated:Connect(function()
	if busy then return end
	busy = true
	local final = math.random(#names)
	local steps = 24
	for step = 1, steps do
		local i = (final - steps + step - 1) % #names + 1
		bigDot.BackgroundColor3 = colors[i]
		result.Text = names[i]
		for n, st in ipairs(strokes) do
			st.Color = n == i and GOLD or BG
			st.Thickness = n == i and 4 or 2
		end
		bounce(i)
		pop.Scale = 1.2
		tween(pop, 0.1, { Scale = 1 })
		task.wait(0.03 + (step / steps) ^ 3 * 0.25)
	end
	shake()
	flash(colors[final])
	bounce(final)
	pop.Scale = 0.4
	tween(pop, 0.6, { Scale = 1 }, Enum.EasingStyle.Elastic)
	result.TextColor3 = colors[final]
	confetti(colors[final])
	table.insert(past, 1, names[final])
	past[7] = nil
	history.Text = "History: " .. table.concat(past, ", ")
	busy = false
end)

close.Activated:Connect(function()
	gui:Destroy()
end)

-- drag by the title bar (mouse and touch)
local dragging, startInput, startPos
header.InputBegan:Connect(function(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
		dragging, startInput, startPos = true, input.Position, main.Position
	end
end)
UIS.InputChanged:Connect(function(input)
	local t = input.UserInputType
	if dragging and (t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch) then
		local d = input.Position - startInput
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)
UIS.InputEnded:Connect(function(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- anime night scene drawn with frames (no image upload needed)
local art = make("Frame", main, 0, 0, 480, 364, WHITE)
art.ZIndex = 0
art.ClipsDescendants = true
local sky = Instance.new("UIGradient", art)
sky.Rotation = 90
sky.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 8, 40)),
	ColorSequenceKeypoint.new(0.6, Color3.fromRGB(110, 35, 100)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 120, 120)),
})

local function shape(x, y, w, h, color, round, angle)
	local f = make("Frame", art, x, y, w, h, color)
	f.UICorner.CornerRadius = UDim.new(round or 0, 0)
	f.Rotation = angle or 0
	return f
end

local rng = Random.new(7)
for _ = 1, 60 do -- stars
	shape(rng:NextInteger(0, 478), rng:NextInteger(0, 200), 2, 2, WHITE, 1)
end
shape(295, 65, 120, 120, Color3.fromRGB(255, 232, 215), 1) -- moon
for i = 0, 11 do -- city
	local h = rng:NextInteger(30, 90)
	shape(i * 40, 364 - h, 37, h, Color3.fromRGB(40, 14, 52))
end

local dark = Color3.fromRGB(14, 5, 26)
shape(338, 130, 17, 17, dark, 0, 20) -- cat ears
shape(372, 130, 17, 17, dark, 0, 70)
shape(337, 133, 53, 55, dark, 0.5) -- head
shape(330, 170, 66, 110, dark, 0.3, 5) -- long hair
shape(318, 250, 90, 100, dark, 0.2) -- body

for _ = 1, 35 do -- sakura petals
	shape(rng:NextInteger(0, 470), rng:NextInteger(0, 330), 9, 5,
		Color3.fromRGB(255, 170, 205), 1, rng:NextInteger(0, 180))
end

-- see-through cards so the art shows
for _, o in ipairs(main:GetDescendants()) do
	if o:IsA("GuiObject") and o.BackgroundColor3 == CARD and o.BackgroundTransparency == 0 then
		o.BackgroundTransparency = 0.25
	end
end

local function neon(o)
	o.BackgroundColor3 = WHITE
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(RED, Color3.fromRGB(190, 60, 255))
	g.Parent = o
	-- the gradient also tints text, so draw the text on a child label
	local label = text("TextLabel", o, o.Text, 0, 0, 0, 0, CARD, o.TextSize)
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	o.TextTransparency = 1
end
neon(roll)
neon(close)

-- moving bars along the bottom
local bars = {}
for i = 1, 38 do
	local b = make("Frame", main, 6 + i * 12, 354, 7, 8, Color3.fromHSV((0.83 + i / 200) % 1, 0.75, 1))
	b.AnchorPoint = Vector2.new(0, 1)
	bars[i] = b
end

task.spawn(function()
	while gui.Parent do
		for i, b in ipairs(bars) do
			b.Size = UDim2.fromOffset(7, 8 + math.abs(math.sin(os.clock() * 3 + i * 0.6)) * 26)
		end
		task.wait(0.05)
	end
end)

local counts, total = {}, 0
history.Size = UDim2.fromOffset(456, 20)
local stats = text("TextLabel", main, "Stats: roll to start", 12, 290, 456, 20, CARD, 11)
stats.BackgroundTransparency = 0.25

history:GetPropertyChangedSignal("Text"):Connect(function()
	local name = past[1]
	counts[name] = (counts[name] or 0) + 1
	total += 1
	local parts = {}
	for _, n in ipairs(names) do
		table.insert(parts, n .. " " .. (counts[n] or 0))
	end
	stats.Text = total .. " rolls: " .. table.concat(parts, " | ")
end)]])()
