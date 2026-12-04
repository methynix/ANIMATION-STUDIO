-- **************************************************
-- BEFORE THE CODE - Reset Selected Rig to Rest Pose
-- **************************************************

ScriptName = "BTC_ResetPose"

BTC_ResetPose = {}

function BTC_ResetPose:Name()
	return "Reset Rig Pose"
end

function BTC_ResetPose:Version()
	return "1.0"
end

function BTC_ResetPose:Description()
	return "Resets all bones on the selected Bone Layer back to their Frame 0 rest pose at the current frame."
end

function BTC_ResetPose:Creator()
	return "BEFORE THE CODE Pipeline"
end

function BTC_ResetPose:UILabel()
	return "Reset Rig Pose (Frame 0)"
end

function BTC_ResetPose:IsEnabled(moho)
	if (moho.layer == nil or not moho.layer:IsBoneType()) then
		return false
	end
	if (moho.layer:CurrentAction() ~= "") then
		return false
	end
	return true
end

function BTC_ResetPose:Run(moho)
	local skel = moho:Skeleton()
	if (skel == nil) then
		return
	end

	moho.document:PrepUndo(moho.layer)
	moho.document:SetDirty()

	local f = moho.layerFrame
	for i = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		bone.fAnimPos:SetValue(f, bone.fAnimPos:GetValue(0))
		bone.fAnimAngle:SetValue(f, bone.fAnimAngle:GetValue(0))
		bone.fAnimScale:SetValue(f, bone.fAnimScale:GetValue(0))
	end

	moho:NewKeyframeAnimating()
	moho:UpdateUI()
end
