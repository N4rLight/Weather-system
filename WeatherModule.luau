local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local RunService = game:GetService("RunService")

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local sendCloudsRemote = remotesFolder:WaitForChild("SendCloudsData")
local changeWeatherRemote = remotesFolder:WaitForChild("ChangeWeather")

local cloudObjectModule = require(ReplicatedStorage:WaitForChild("Objects"):WaitForChild("CloudObject"))

local clouds = {}

--Settings
local weatherSettingsModule = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Configuration"):WaitForChild("WeatherSettings"))
local cloudSettingModule = require(ReplicatedStorage.Shared.Configuration:WaitForChild("CloudSettings"))
local weatherSettings = weatherSettingsModule.new()
local cloudSettings = cloudSettingModule.new()

local currentWeather = table.clone(cloudSettings.WEATHERS[1])

local function createCloud()
	for i = 1, weatherSettings.CLOUDS_AMOUNT do
		local tick = tick() + i
		
		local cloud = cloudObjectModule.new(tick, CFrame.new(0, weatherSettings.HEIGHT, 0))
		table.insert(clouds, cloud)
	end
end

local function startWeatherLoop()
	local timer = 0
	
	RunService.Heartbeat:Connect(function(dt)
		timer += dt
		
		if timer >= weatherSettings.WEATHER_CHANGE_INTERVAL then
			timer %= weatherSettings.WEATHER_CHANGE_INTERVAL
			
			local shouldChangeWeather = math.random(1, 100) <= weatherSettings.WEATHER_CHANGE_CHANCE
			
			if shouldChangeWeather then
				local availableWeathers = {unpack(cloudSettings.WEATHERS)}
				
				for i, weather in pairs(availableWeathers) do
					local currentWeatherName = currentWeather.name
					
					if weather.name == currentWeatherName then
						table.remove(availableWeathers, i)
						break
					end
				end
				
				local index = math.random(1, #availableWeathers)
				local newWeather = availableWeathers[index]
				
				currentWeather = newWeather
				changeWeatherRemote:FireAllClients(newWeather)
				
				availableWeathers = nil
			end
		end
	end)
end

local function start()
	for _, cloud in pairs(clouds) do		
		local randCF = CFrame.new(
			math.random(weatherSettings.MIN_X, weatherSettings.MAX_X),
			weatherSettings.HEIGHT - math.random(-5, 5),
			math.random(weatherSettings.MIN_Z, weatherSettings.MAX_Z))
		
		cloud:Place(randCF)
	end
	
	startWeatherLoop()
end

local function onPlayerJoining(player : Player)
	print(currentWeather)
	sendCloudsRemote:FireClient(player, clouds, currentWeather)
end

local WeatherModule = {}

function WeatherModule:Init()
	createCloud()
	
	Players.PlayerAdded:Connect(onPlayerJoining)
	
	start()
end

return WeatherModule
