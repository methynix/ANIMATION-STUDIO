-- **************************************************
-- BEFORE THE CODE - Episode 04 Environment & Visual Setup
-- Configures 9:16 (1080x1920) vertical framing, 3-plane depth
-- (Background z=-0.35, Midground z=0.0, Foreground z=0.16),
-- and grounded handheld camera breathing for Episode 04.
-- **************************************************

ScriptName = "BTC_Ep04EnvSetup"

BTC_Ep04EnvSetup = {}

function BTC_Ep04EnvSetup:Name()
	return "Episode 04 Env & Depth Setup"
end

function BTC_Ep04EnvSetup:Version()
	return "1.0"
end

function BTC_Ep04EnvSetup:Description()
	return "Configures 9:16 (1080x1920, 24fps) project dimensions and layered Z-depth (Background, Midground, Props, Foreground) for Episode 04."
end

function BTC_Ep04EnvSetup:Creator()
	return "BEFORE THE CODE Pipeline"
end

function BTC_Ep04EnvSetup:UILabel()
	return "Episode 04: Apply 9:16 Depth Setup"
end

function BTC_Ep04EnvSetup:IsEnabled(moho)
	return (moho.document ~= nil)
end

function BTC_Ep04EnvSetup:Run(moho)
	local doc = moho.document
	if (doc == nil) then
		return
	end

	doc:PrepUndo(nil)
	doc:SetDirty()

	-- Enforce 9:16 vertical 1080x1920 @ 24 fps
	doc:SetShape(1080, 1920)
	doc:SetFps(24)

	local depthMap = {
		["Background"] = -0.35,
		["Midground"] = 0.0,
		["Desk_Laptop_Music"] = 0.01,
		["Second_Laptop_Prop"] = 0.03,
		["ayman_young"] = 0.04,
		["gasper"] = 0.02,
		["Foreground"] = 0.16,
	}

	local count = doc:CountLayers()
	for i = 0, count - 1 do
		local layer = doc:Layer(i)
		local name = layer:Name()
		if (depthMap[name] ~= nil) then
			local pos = layer.fTranslation:GetValue(0)
			pos.z = depthMap[name]
			layer.fTranslation:SetValue(0, pos)
		end
	end

	-- Reset camera to standard 9:16 framing at frame 0 (Z = 1.73205, zoom = 60 deg)
	local camPos = LM.Vector3:new_local()
	camPos:Set(0.0, 0.0, 1.7320508)
	doc.fCameraTrack:SetValue(0, camPos)
	doc.fCameraZoom:SetValue(0, 60.0)

	moho:UpdateUI()
end
