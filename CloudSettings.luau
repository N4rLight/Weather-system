local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TweenService = game:GetService("TweenService")

local atmosphere = Lighting:WaitForChild("Atmosphere")

local utilFolder = ReplicatedStorage:WaitForChild("Util")

local rainModule = require(utilFolder:WaitForChild("Rain"))

local CloudSettings = {}

function CloudSettings.new()
	local settings = {}
	
	settings.WEATHERS = {
		--Clear weather
		{
			name = "Clear";
			color = Color3.new(1, 1, 1);
			transparency = .1;
			f = function()
				rainModule:Disable(TweenInfo.new(2.5))
				
				local tween = TweenService:Create(atmosphere, TweenInfo.new(2.5), {["Haze"] = 0})
				tween:Play()
				
				tween.Completed:Wait()

				tween = TweenService:Create(Lighting, TweenInfo.new(2.5), {Brightness = 3})
				tween:Play()

				tween.Completed:Once(function()
					tween:Destroy()
				end)
				
				rainModule:Disable()
				
				return true
			end;
		};
		
		--Rain weather
		{
			name = "Rain";
			color = Color3.new(0.211765, 0.211765, 0.211765);
			transparency = 0;
			f = function()
				local tween = TweenService:Create(atmosphere, TweenInfo.new(2.5), {["Haze"] = 10})
				tween:Play()

				tween.Completed:Wait()
				
				tween = TweenService:Create(Lighting, TweenInfo.new(2.5), {Brightness = 0})
				tween:Play()
				
				tween.Completed:Once(function()
					tween:Destroy()
				end)
				
				rainModule:Enable(TweenInfo.new(2.5))
				
				return true
			end;
		};
	}

	--Clouds settings
	settings.MIN_SIZE_MAIN = Vector3.new(80, 20, 120)
	settings.MAX_SIZE_MAIN = Vector3.new(160, 40, 240)

	settings.MIN_SIZE_SECOND = Vector3.new(40, 10, 60)
	settings.MAX_SIZE_SECOND = Vector3.new(70, 20, 90)

	settings.SECOND_PARTS_AMOUNT = 4

	settings.CLOUDS_FOLDER = workspace:WaitForChild("Clouds")

	setmetatable(settings, CloudSettings)
	return settings
end

return CloudSettings
