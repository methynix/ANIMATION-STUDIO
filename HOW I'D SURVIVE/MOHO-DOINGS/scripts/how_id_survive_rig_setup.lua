-- **************************************************
-- How I'd Survive — Main Character Rig Helper (Moho 14 Pro)
-- Install path (Custom Content Folder):
--   Scripts/Menu/HowIdSurvive/how_id_survive_rig_setup.lua
-- Reload scripts in Moho: Ctrl+Alt+Shift+L
-- **************************************************

ScriptName = "HS_MCRigHelper"

HS_MCRigHelper = {}

function HS_MCRigHelper:Name()
	return "How I'd Survive MC Rig Helper"
end

function HS_MCRigHelper:Version()
	return "14.0"
end

function HS_MCRigHelper:Description()
	return "Validates the HowIdSurvive_MC rig, toggles the survival backpack, sets 360-degree body turn angles, and inserts reusable episode actions."
end

function HS_MCRigHelper:Creator()
	return "Methynix Animation Studio"
end

function HS_MCRigHelper:UILabel()
	return "How I'd Survive: MC Rig Helper..."
end

-- Persistent dialog options
HS_MCRigHelper.turnAngleDeg = 0
HS_MCRigHelper.showBackpack = true
HS_MCRigHelper.selectedAction = "idle_breathing"

HS_MCRigHelper.ACTIONS = {
	"idle_breathing",
	"walk_cycle",
	"run_sneak_cycle",
	"talk_lip_flap",
	"head_turn_34",
	"gesture_action",
	"body_turn_360",
	"survival_crouch_inspect",
}

HS_MCRigHelper.REQUIRED_BONES = {
	"Root", "Pelvis", "Torso_Lower", "Torso_Upper", "Neck", "Head",
	"UpperArm_L", "Forearm_L", "Hand_L",
	"UpperArm_R", "Forearm_R", "Hand_R",
	"Thigh_L", "Shin_L", "Boot_L",
	"Thigh_R", "Shin_R", "Boot_R",
	"Target_Foot_L", "Target_Foot_R", "Target_Hand_L", "Target_Hand_R",
	"SB_Body_Turn", "SB_Head_Turn", "SB_Blink", "SB_Expression",
	"SB_Eye_LR", "SB_Eye_UD", "SB_Backpack_Toggle",
}

-- **************************************************
-- Dialog
-- **************************************************

local HS_MCRigDialog = {}

function HS_MCRigDialog:new(moho)
	local d = LM.GUI.SimpleDialog("How I'd Survive — MC Rig Helper", HS_MCRigDialog)
	local l = d:GetLayout()
	d.moho = moho

	l:AddChild(LM.GUI.StaticText("Quick Rig Controls (Current Frame):"), LM.GUI.ALIGN_LEFT)

	l:PushH()
		l:AddChild(LM.GUI.StaticText("Body Turn (-180..+180 deg):"), LM.GUI.ALIGN_LEFT)
		d.turnInput = LM.GUI.TextControl(0, "0000", 0, LM.GUI.FIELD_INT)
		l:AddChild(d.turnInput)
	l:Pop()

	d.packCheck = LM.GUI.CheckBox("Show Survival Backpack")
	l:AddChild(d.packCheck, LM.GUI.ALIGN_LEFT)

	l:PushH()
		l:AddChild(LM.GUI.StaticText("Insert Reusable Action:"), LM.GUI.ALIGN_LEFT)
		d.actionMenu = LM.GUI.Menu("Action")
		for i, actName in ipairs(HS_MCRigHelper.ACTIONS) do
			d.actionMenu:AddItem(actName, 0, LM.GUI.MSG_BASE + i)
		end
		d.actionPopup = LM.GUI.PopupMenu(180, false)
		d.actionPopup:SetMenu(d.actionMenu)
		l:AddChild(d.actionPopup)
	l:Pop()

	d.insertActionCheck = LM.GUI.CheckBox("Insert selected Action at current frame")
	l:AddChild(d.insertActionCheck, LM.GUI.ALIGN_LEFT)

	d.validateOnlyCheck = LM.GUI.CheckBox("Validate rig bones & Smart Bone actions")
	l:AddChild(d.validateOnlyCheck, LM.GUI.ALIGN_LEFT)

	return d
end

function HS_MCRigDialog:UpdateWidgets()
	self.turnInput:SetValue(HS_MCRigHelper.turnAngleDeg)
	self.packCheck:SetValue(HS_MCRigHelper.showBackpack)
	self.insertActionCheck:SetValue(false)
	self.validateOnlyCheck:SetValue(true)
	for i, actName in ipairs(HS_MCRigHelper.ACTIONS) do
		if actName == HS_MCRigHelper.selectedAction then
			self.actionMenu:SetChecked(LM.GUI.MSG_BASE + i, true)
			break
		end
	end
end

function HS_MCRigDialog:OnValidate()
	return self:Validate(self.turnInput, -180, 180)
end

function HS_MCRigDialog:OnOK()
	HS_MCRigHelper.turnAngleDeg = self.turnInput:IntValue()
	HS_MCRigHelper.showBackpack = self.packCheck:Value()
	HS_MCRigHelper.doInsertAction = self.insertActionCheck:Value()
	HS_MCRigHelper.doValidate = self.validateOnlyCheck:Value()

	for i, actName in ipairs(HS_MCRigHelper.ACTIONS) do
		if self.actionMenu:IsChecked(LM.GUI.MSG_BASE + i) then
			HS_MCRigHelper.selectedAction = actName
			break
		end
	end
end

-- **************************************************
-- Helpers
-- **************************************************

function HS_MCRigHelper:FindBoneByName(skel, name)
	for i = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		if bone:Name() == name then
			return bone, i
		end
	end
	return nil, -1
end

function HS_MCRigHelper:CopyChannelAction(moho, rawCh, typedCh, actionName, startFrame, castKind)
	for aid = 0, rawCh:CountActions() - 1 do
		local actRaw = rawCh:Action(aid)
		if actRaw ~= nil and rawCh:ActionName(aid) == actionName then
			local act = nil
			if castKind == "val" then
				act = moho:ChannelAsAnimVal(actRaw)
			elseif castKind == "vec2" then
				act = moho:ChannelAsAnimVec2(actRaw)
			elseif castKind == "str" then
				act = moho:ChannelAsAnimString(actRaw)
			end
			if act ~= nil then
				for k = 0, act:CountKeys() - 1 do
					local kf = act:GetKeyWhen(k)
					typedCh:SetValue(startFrame + kf, act:GetValue(kf))
				end
			end
		end
	end
end

function HS_MCRigHelper:ApplyActionKeys(moho, layer, skel, actionName, startFrame)
	for i = 0, skel:CountBones() - 1 do
		local bone = skel:Bone(i)
		self:CopyChannelAction(moho, bone.fAnimAngle, bone.fAnimAngle, actionName, startFrame, "val")
		self:CopyChannelAction(moho, bone.fAnimPos, bone.fAnimPos, actionName, startFrame, "vec2")
		self:CopyChannelAction(moho, bone.fAnimScale, bone.fAnimScale, actionName, startFrame, "val")
	end
	local group = moho:LayerAsGroup(layer)
	if group ~= nil then
		self:ApplyActionToSwitchLayers(moho, group, actionName, startFrame)
	end
end

function HS_MCRigHelper:ApplyActionToSwitchLayers(moho, group, actionName, startFrame)
	for i = 0, group:CountLayers() - 1 do
		local sub = group:Layer(i)
		if sub:LayerType() == MOHO.LT_SWITCH then
			local sw = moho:LayerAsSwitch(sub)
			local swCh = sw:SwitchValues()
			self:CopyChannelAction(moho, swCh, swCh, actionName, startFrame, "str")
		elseif sub:IsGroupType() then
			local subGrp = moho:LayerAsGroup(sub)
			if subGrp ~= nil then
				self:ApplyActionToSwitchLayers(moho, subGrp, actionName, startFrame)
			end
		end
	end
end

function HS_MCRigHelper:ValidateRig(moho, layer, skel)
	local missingBones = {}
	for _, bname in ipairs(self.REQUIRED_BONES) do
		if self:FindBoneByName(skel, bname) == nil then
			table.insert(missingBones, bname)
		end
	end

	local missingActions = {}
	for _, aname in ipairs(self.ACTIONS) do
		if not layer:HasAction(aname) then
			table.insert(missingActions, aname)
		end
	end
	for _, sb in ipairs({"SB_Body_Turn", "SB_Body_Turn 2", "SB_Head_Turn", "SB_Head_Turn 2", "SB_Blink", "SB_Backpack_Toggle"}) do
		if not layer:HasAction(sb) then
			table.insert(missingActions, sb)
		end
	end

	local msg = "HowIdSurvive_MC Rig Validation:\n"
	if #missingBones == 0 then
		msg = msg .. "- All " .. #self.REQUIRED_BONES .. " required bones present.\n"
	else
		msg = msg .. "- Missing bones: " .. table.concat(missingBones, ", ") .. "\n"
	end
	if #missingActions == 0 then
		msg = msg .. "- All Smart Bone & reusable Actions present."
	else
		msg = msg .. "- Missing actions: " .. table.concat(missingActions, ", ")
	end
	LM.GUI.Alert(LM.GUI.ALERT_INFO, msg, nil, nil, "OK", nil, nil)
end

-- **************************************************
-- Entry Point
-- **************************************************

function HS_MCRigHelper:IsEnabled(moho)
	if moho.layer == nil then
		return false
	end
	return moho.layer:IsBoneType()
end

function HS_MCRigHelper:Run(moho)
	local skel = moho:Skeleton()
	if skel == nil then
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Select the HowIdSurvive_MC Bone Layer first.", nil, nil, "OK", nil, nil)
		return
	end

	local dlog = HS_MCRigDialog:new(moho)
	if dlog:DoModal() == LM.GUI.MSG_CANCEL then
		return
	end

	local layer = moho.layer
	local frame = moho.layerFrame

	moho.document:PrepUndo(layer, true)
	moho.document:SetDirty()

	-- 1) Apply 360-degree body turn angle to SB_Body_Turn dial (rest angle = 90 deg)
	if frame > 0 then
		local turnBone = self:FindBoneByName(skel, "SB_Body_Turn")
		if turnBone ~= nil then
			local targetRad = math.rad(90.0 - self.turnAngleDeg)
			turnBone.fAnimAngle:SetValue(frame, targetRad)
		end

		-- 2) Apply survival backpack toggle via SB_Backpack_Toggle (90 deg = ON, 0 deg = OFF)
		local packBone = self:FindBoneByName(skel, "SB_Backpack_Toggle")
		if packBone ~= nil then
			local packRad = self.showBackpack and math.rad(90.0) or 0.0
			packBone.fAnimAngle:SetValue(frame, packRad)
		end

		-- 3) Copy reusable action keyframes onto mainline at current frame
		if self.doInsertAction and layer:HasAction(self.selectedAction) then
			self:ApplyActionKeys(moho, layer, skel, self.selectedAction, frame)
		end
	end

	if self.doValidate then
		self:ValidateRig(moho, layer, skel)
	end

	moho:UpdateUI()
end
