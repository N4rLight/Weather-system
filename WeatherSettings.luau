local WeatherSettings = {}
WeatherSettings.__index = WeatherSettings

local startPart = workspace:WaitForChild("CloudsMarks"):WaitForChild("StartPart")
local endPart = workspace.CloudsMarks:WaitForChild("EndPart")

function WeatherSettings.new()
	local settings = {}
	
	settings.HEIGHT = 250

	settings.MAX_X = 1024
	settings.MIN_X = -1024

	settings.MAX_Z = 1024
	settings.MIN_Z = -1024
	
	settings.START_POS = startPart.Position
	settings.END_POS = endPart.Position

	settings.CLOUDS_DIRECTION = (endPart.Position - startPart.Position).Unit
	settings.CLOUD_SPEED = 10 --Stunds in second

	settings.CLOUDS_AMOUNT = 100
	
	settings.WEATHER_CHANGE_CHANCE = 100 --Percent (0 - 100)
	settings.WEATHER_CHANGE_INTERVAL = 10 --Time between changing weather in seconds
	
	return settings
end

return WeatherSettings
