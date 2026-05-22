local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local sendCloudsDataRemote = remotesFolder:WaitForChild("SendCloudsData")
local changeWeatherRemote = remotesFolder:WaitForChild("ChangeWeather")

local CloudObject = require(ReplicatedStorage:WaitForChild("Objects"):WaitForChild("CloudObject"))

local weatherSettingsModule = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Configuration"):WaitForChild("WeatherSettings"))
local cloudSettingModule = require(ReplicatedStorage.Shared.Configuration:WaitForChild("CloudSettings"))
local weatherSettings = weatherSettingsModule.new()
local cloudSettings = cloudSettingModule.new()

local currentWeather = table.clone(cloudSettings.WEATHERS[1])

local clouds = {}

local function ChangeCloudsColor(newColor : Color3)
	local duration = 1.5
	local startTime = os.clock()

	local startColors = {}
	
	for _, cloudInfo in pairs(clouds) do
		local model = cloudInfo[1]
		local parts = model:GetChildren()
		
		startColors[model] = {}
		for _, part in pairs(parts) do
			startColors[model][part] = part.Color
		end
	end

	local con
	con = RunService.Heartbeat:Connect(function()
		local alpha = math.clamp((os.clock() - startTime) / duration, 0, 1)

		for model, parts in pairs(startColors) do
			for part, color in pairs(parts) do
				part.Color = color:Lerp(newColor, alpha)
			end
		end

		if alpha == 1 then
			con:Disconnect()
		end
	end)
end

local function calculateCloudPosition(cloud, model : Model)
	local DISTANCE = (weatherSettings.END_POS - cloud.CFrame.Position).Magnitude

	local endPos = cloud.CFrame.Position + weatherSettings.CLOUDS_DIRECTION * DISTANCE
	local endCf = CFrame.new(
		math.clamp(endPos.X, weatherSettings.MIN_X, weatherSettings.MAX_X),
		cloud.CFrame.Position.Y,
		math.clamp(endPos.Z, weatherSettings.MIN_Z, weatherSettings.MAX_Z)
	)

	local startOffset = (cloud.CFrame.Position - weatherSettings.START_POS):Dot(weatherSettings.CLOUDS_DIRECTION)
	local lateralOffset = 
		cloud.CFrame.Position - (weatherSettings.START_POS + weatherSettings.CLOUDS_DIRECTION * startOffset)

	local loopDistance = (weatherSettings.END_POS - weatherSettings.START_POS).Magnitude

	local timePassed = workspace:GetServerTimeNow() - cloud.Created
	local distanceTraveled = weatherSettings.CLOUD_SPEED * timePassed

	local distanceOnPath = (startOffset + distanceTraveled) % loopDistance

	local pos = weatherSettings.START_POS + weatherSettings.CLOUDS_DIRECTION * distanceOnPath + lateralOffset
	local cf = CFrame.new(
		pos.X,
		cloud.CFrame.Y,
		pos.Z
	)

	model:PivotTo(cf)
end

local function startMovingClouds()
	for _, cloud in pairs(clouds) do
		task.spawn(function()
			local tween
			local model = cloud[1] :: Model
			local absDistance = (weatherSettings.END_POS - weatherSettings.START_POS).Magnitude
			
			calculateCloudPosition(cloud[2], model)
			
			while model do
				local currentCf = model:GetPivot()

				local DISTANCE = (weatherSettings.END_POS - currentCf.Position).Magnitude

				local endPos = currentCf.Position + weatherSettings.CLOUDS_DIRECTION * DISTANCE
				local endCf = CFrame.new(
					math.clamp(endPos.X, weatherSettings.MIN_X, weatherSettings.MAX_X),
					currentCf.Position.Y,
					math.clamp(endPos.Z, weatherSettings.MIN_Z, weatherSettings.MAX_Z)
				)

				tween = CloudObject:Move(endCf, model.PrimaryPart) :: Tween
				
				if tween.PlaybackState ~= Enum.PlaybackState.Completed then
					tween.Completed:Wait()
				end
				
				local newCf = CFrame.new(endCf.Position + -weatherSettings.CLOUDS_DIRECTION * absDistance)

				model:PivotTo(newCf)
				
				tween:Destroy()
			end
		end)
	end
end

local function onWeatherChangingRemote(weatherData)
	print(weatherData)
	
	if currentWeather.name == weatherData.name then return end
	currentWeather = weatherData
	
	local reqColor = weatherData.color
	if not reqColor then return end
	
	ChangeCloudsColor(reqColor)
	
	for _, info in pairs(cloudSettings.WEATHERS) do
		if info.name == weatherData.name then
			info.f()
			break
		end
	end
end

local function onCloudsDataRemote(data, weather)
	for _, cloud in pairs(data) do
		local model = CloudObject:Generate(cloud, weatherSettings.CLOUDS_DIRECTION)

		table.insert(clouds, {model, cloud})
	end

	onWeatherChangingRemote(weather)
	startMovingClouds()
end

local WeatherRenderingModule = {}

function WeatherRenderingModule:Init()
	sendCloudsDataRemote.OnClientEvent:Connect(onCloudsDataRemote)
	changeWeatherRemote.OnClientEvent:Connect(onWeatherChangingRemote)
end

return WeatherRenderingModule
