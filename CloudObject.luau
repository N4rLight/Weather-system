local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local weatherSettingsModule = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Configuration"):WaitForChild("WeatherSettings"))
local cloudSettingsModule = require(ReplicatedStorage.Shared.Configuration:WaitForChild("CloudSettings"))
local cloudSettings = cloudSettingsModule.new()
local weatherSettings = weatherSettingsModule.new()

local function generateSecondParts(mainPart : Part, seed : number)
	local RNG = Random.new(seed)
	local parts = {}
	
	for i = 1, cloudSettings.SECOND_PARTS_AMOUNT do 
		local part = Instance.new("Part")
		part.Size = Vector3.new(
			RNG:NextInteger(cloudSettings.MIN_SIZE_SECOND.X, cloudSettings.MAX_SIZE_SECOND.X),
			RNG:NextInteger(cloudSettings.MIN_SIZE_SECOND.Y, cloudSettings.MAX_SIZE_SECOND.Y),
			RNG:NextInteger(cloudSettings.MIN_SIZE_SECOND.Z, cloudSettings.MAX_SIZE_SECOND.Z))
		
		part.CanCollide = false
		part.CanTouch = false
		part.CastShadow = false
		part.CanQuery = false
		part.Transparency = .1
		part.Color = Color3.fromRGB(255, 255, 255)
		part.Material = Enum.Material.Glass
	
		local offset
		local half = mainPart.Size / 2
		local side = ((i - 1) % 5) + 1

		if side == 1 then -- +X
			offset = CFrame.new(
				mainPart.Size.X/2,
				RNG:NextNumber(-mainPart.Size.Y/2, mainPart.Size.Y/2),
				RNG:NextNumber(-mainPart.Size.Z/2, mainPart.Size.Z/2)
			)

		elseif side == 2 then -- -X
			offset = CFrame.new(
				-(mainPart.Size.X/2),
				RNG:NextNumber(-mainPart.Size.Y/2, mainPart.Size.Y/2),
				RNG:NextNumber(-mainPart.Size.Z/2, mainPart.Size.Z/2)
			)
			
		elseif side == 3 or side == 6 then -- -Y (bottom)
			offset = CFrame.new(
				RNG:NextNumber(-mainPart.Size.X/2, mainPart.Size.X/2),
				-(mainPart.Size.Y/2),
				RNG:NextNumber(-mainPart.Size.Z/2, mainPart.Size.Z/2)
			)

		elseif side == 4 then -- +Z
			offset = CFrame.new(
				RNG:NextNumber(-mainPart.Size.X/2, mainPart.Size.X/2),
				RNG:NextNumber(-mainPart.Size.Y/2, mainPart.Size.Y/2),
				mainPart.Size.Z/2
			)

		else -- -Z
			offset = CFrame.new(
				RNG:NextNumber(-mainPart.Size.X/2, mainPart.Size.X/2),
				RNG:NextNumber(-mainPart.Size.Y/2, mainPart.Size.Y/2),
				-(mainPart.Size.Z/2)
			)
		end

		part.CFrame = mainPart.CFrame * offset
		
		local weld = Instance.new("WeldConstraint")
		weld.Parent = part
		
		weld.Part0 = part
		weld.Part1 = mainPart

		table.insert(parts, part)
	end
	
	return parts
end

local function generateMainPart(seed : number, direction)
	local RNG = Random.new(seed)
	
	local part = Instance.new("Part")
	part.Size = Vector3.new(
		RNG:NextInteger(cloudSettings.MIN_SIZE_MAIN.X, cloudSettings.MAX_SIZE_MAIN.X),
		RNG:NextInteger(cloudSettings.MIN_SIZE_MAIN.Y, cloudSettings.MAX_SIZE_MAIN.Y),
		RNG:NextInteger(cloudSettings.MIN_SIZE_MAIN.Z, cloudSettings.MAX_SIZE_MAIN.Z))
	
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Transparency = .1
	part.Color = Color3.fromRGB(255, 255, 255)
	part.Material = Enum.Material.Glass
	
	part.CFrame *= CFrame.lookAlong(part.Position, direction).Rotation
	
	return part	
end

local function generateCloud(seed : number, cframe : CFrame, direction : Vector3)	
	local mainPart = generateMainPart(seed, direction)
	mainPart.Parent = workspace
	
	local secondParts = generateSecondParts(mainPart, seed)
	
	local model = Instance.new("Model")
	model.Name = "Cloud"
	
	for _, part in pairs(secondParts) do
		part.Parent = model
	end
	
	mainPart.Parent = model
	
	model.PrimaryPart = mainPart
	model.Parent = cloudSettings.CLOUDS_FOLDER
	model:PivotTo(cframe * CFrame.lookAlong(cframe.Position, direction).Rotation)
	
	return model
end

local CloudObject = {}

CloudObject.__index = CloudObject

function CloudObject.new(seed : number, cframe : CFrame)
	local cloud = {}
	
	cloud.Seed = seed :: number
	cloud.CFrame = cframe :: CFrame
	cloud.Created = workspace:GetServerTimeNow()
	
	setmetatable(cloud, CloudObject)
	return cloud
end

function CloudObject:Generate(cloud, direction)
	return generateCloud(cloud.Seed, cloud.CFrame, direction)
end

function CloudObject:Move(newCF : CFrame, part : Part)
	local distance

	local travelTime
	
	if RunService:IsClient() then
		distance = (newCF.Position - part.CFrame.Position).Magnitude
		travelTime = distance/weatherSettings.CLOUD_SPEED
		
		local tweenInfo = TweenInfo.new(
			travelTime,
			Enum.EasingStyle.Linear
		)
		
		local tween = TweenService:Create(part, tweenInfo, {["CFrame"] = newCF})
		tween:Play()

		return tween
	elseif RunService:IsServer() then
		distance = (newCF.Position - self.CFrame.Position).Magnitude
		travelTime = distance/weatherSettings.CLOUD_SPEED

		local elapsed = 0
		local origin = self.CFrame
		
		repeat
			local alpha = math.clamp(elapsed / travelTime, 0, 1)
			local cf = origin:Lerp(newCF, TweenService:GetValue(alpha, Enum.EasingStyle.Linear, Enum.EasingDirection.Out))
			if part then
				part.CFrame = cf
			else
				self.CFrame = cf
			end
			
			elapsed += task.wait()
		until alpha == 1
	end
end

function CloudObject:Place(newCF : CFrame)
	self.CFrame = newCF
end

return CloudObject
