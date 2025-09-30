local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")

local originalDescription = Humanoid:GetAppliedDescription()

local function getHumanoid()
	local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
	return char:WaitForChild("Humanoid"), char
end

local originalR6Sizes = {}
local originalR6Motors = {}

local function captureR6Originals(char)
	originalR6Sizes = {}
	originalR6Motors = {}
	local parts = {"Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg"}
	for _,name in ipairs(parts) do
		local p = char:FindFirstChild(name)
		if p and p:IsA("BasePart") then
			originalR6Sizes[name] = p.Size
		end
	end
	for _,obj in ipairs(char:GetDescendants()) do
		if obj:IsA("Motor6D") then
			originalR6Motors[obj.Name .. tostring(obj)] = {C0 = obj.C0, C1 = obj.C1}
		end
	end
end

local function scaleCFrame(cf, m)
	local px, py, pz = cf.X, cf.Y, cf.Z
	local rx, ry, rz = cf:ToEulerAnglesXYZ()
	return CFrame.new(px * m, py * m, pz * m) * CFrame.Angles(rx, ry, rz)
end

local function scaleR6(char, m)
	if not char then return end
	local parts = {"Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg"}
	if m == 1 then
		for _,name in ipairs(parts) do
			local p = char:FindFirstChild(name)
			if p and p:IsA("BasePart") and originalR6Sizes[name] then
				p.Size = originalR6Sizes[name]
			end
		end
		for _,obj in ipairs(char:GetDescendants()) do
			if obj:IsA("Motor6D") then
				local key = obj.Name .. tostring(obj)
				if originalR6Motors[key] then
					obj.C0 = originalR6Motors[key].C0
					obj.C1 = originalR6Motors[key].C1
				end
			end
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp and char:FindFirstChild("Torso") then
			hrp.CFrame = CFrame.new(char.Torso.Position)
		end
		return
	end
	for _, name in ipairs(parts) do
		local part = char:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			part.Size = part.Size * m
		end
	end
	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("Motor6D") then
			obj.C0 = scaleCFrame(obj.C0, m)
			obj.C1 = scaleCFrame(obj.C1, m)
		end
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
	if hrp and torso then
		hrp.CFrame = CFrame.new(torso.Position) * CFrame.new(0, 0.5 * m, 0)
	end
end

local function setScale(multiplier)
	local hum, char = getHumanoid()
	if not hum or not char then return end
	if hum.RigType == Enum.HumanoidRigType.R6 then
		if next(originalR6Sizes) == nil then
			captureR6Originals(char)
		end
		scaleR6(char, multiplier)
	else
		local function getOrCreate(name, default)
			local s = hum:FindFirstChild(name)
			if not s then
				s = Instance.new("NumberValue")
				s.Name = name
				s.Value = default
				s.Parent = hum
			end
			return s
		end
		getOrCreate("BodyHeightScale", 1).Value = multiplier
		getOrCreate("BodyWidthScale", 1).Value = multiplier
		getOrCreate("BodyDepthScale", 1).Value = multiplier
		getOrCreate("HeadScale", 1).Value = multiplier
	end
end

local screenGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
screenGui.ResetOnSpawn = false

local frame = Instance.new("Frame", screenGui)
frame.Size = UDim2.new(0, 250, 0, 250)
frame.Position = UDim2.new(0.35, 0, 0.1, 0)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.Active = true
frame.Draggable = true
frame.BorderSizePixel = 0

local mainTitle = Instance.new("TextLabel", frame)
mainTitle.Size = UDim2.new(1, 0, 0, 40)
mainTitle.BackgroundTransparency = 1
mainTitle.Text = "KING BERLIAN 👑"
mainTitle.TextColor3 = Color3.fromRGB(0, 170, 255)
mainTitle.Font = Enum.Font.SourceSansBold
mainTitle.TextSize = 28
mainTitle.TextStrokeTransparency = 0.2
mainTitle.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)

local subTitle = Instance.new("TextLabel", frame)
subTitle.Size = UDim2.new(1, 0, 0, 30)
subTitle.Position = UDim2.new(0, 0, 0, 40)
subTitle.BackgroundTransparency = 1
subTitle.Text = "👑GIANT MODE 😎"
subTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
subTitle.Font = Enum.Font.SourceSansBold
subTitle.TextSize = 20

local function createButton(text, posY, multiplier)
	local btn = Instance.new("TextButton", frame)
	btn.Size = UDim2.new(1, -20, 0, 30)
	btn.Position = UDim2.new(0, 10, 0, posY)
	btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.SourceSansBold
	btn.TextSize = 18
	btn.MouseButton1Click:Connect(function()
		if multiplier then
			setScale(multiplier)
		else
			setScale(1)
		end
	end)
end

createButton("Normal (1x)", 80, nil)
createButton("x2", 115, 2)
createButton("x5", 150, 5)
createButton("x10", 185, 10)
createButton("x20", 220, 20)
