--[[
	副本难度
	同时显示当前角色的 5 人副本难度和团队副本难度。

	未组队：两个都是自己的设置。
	5 人小队：5 人副本难度跟随队长，团队副本难度仍是自己的设置。
	团队：团队副本难度跟随团长，5 人副本难度仍是自己的设置。
	离开队伍或转换队伍类型后，会回到上面对应的规则。
]]

local ADDON_NAME = "GroupDifficulty"

local frame = CreateFrame("Frame", "GroupDifficultyFrame", UIParent, "BackdropTemplate")
frame:SetSize(180, 46)
frame:SetFrameStrata("HIGH")
frame:SetFrameLevel(50)
frame:SetClampedToScreen(true)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:Hide()

local dungeonLabel = frame:CreateFontString(nil, "OVERLAY")
local dungeonValue = frame:CreateFontString(nil, "OVERLAY")
local raidLabel = frame:CreateFontString(nil, "OVERLAY")
local raidValue = frame:CreateFontString(nil, "OVERLAY")

local fontStrings = { dungeonLabel, dungeonValue, raidLabel, raidValue }
for i = 1, #fontStrings do
	fontStrings[i]:SetJustifyH("LEFT")
	fontStrings[i]:SetWordWrap(false)
end

dungeonLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -8)
raidLabel:SetPoint("TOPLEFT", dungeonLabel, "BOTTOMLEFT", 0, -4)

local dungeonIcon = CreateAtlasMarkup and CreateAtlasMarkup("Dungeon", 16, 16) or ""
local raidIcon = CreateAtlasMarkup and CreateAtlasMarkup("Raid", 16, 16) or ""

local locale = GetLocale()
local L = {
	title = "Difficulty",
	dungeon = "Dungeon",
	raid = "Raid",
	unknown = "Unknown",
	solo = "Not in a group",
	party = "5-player party",
	raidGroup = "Raid group",
	selfSetting = "Your own setting",
	youArePartyLeader = "You are the party leader",
	youAreRaidLeader = "You are the raid leader",
	followPartyLeader = "Following party leader: %s",
	followRaidLeader = "Following raid leader: %s",
	followPartyLeaderAnon = "Following the party leader",
	followRaidLeaderAnon = "Following the raid leader",
	partyLeaderTag = "Leader",
	raidLeaderTag = "Leader",
	dragHint = "Drag with the left mouse button to move.",
	resetHint = "/gd reset — reset position",
	resetDone = "Position reset.",
	chatHint = "Drag the panel to move it. /gd reset resets the position.",
}

if locale == "zhCN" then
	L.title = "副本难度"
	L.dungeon = "5人副本"
	L.raid = "团队副本"
	L.unknown = "未知"
	L.solo = "未组队"
	L.party = "5人小队"
	L.raidGroup = "团队"
	L.selfSetting = "个人设置"
	L.youArePartyLeader = "你是队长，全队使用这个5人副本难度"
	L.youAreRaidLeader = "你是团长，全团使用这个团队副本难度"
	L.followPartyLeader = "跟随队长：%s"
	L.followRaidLeader = "跟随团长：%s"
	L.followPartyLeaderAnon = "跟随队长"
	L.followRaidLeaderAnon = "跟随团长"
	L.partyLeaderTag = "队长"
	L.raidLeaderTag = "团长"
	L.dragHint = "左键拖动可移动位置"
	L.resetHint = "/gd reset 重置位置"
	L.resetDone = "位置已重置。"
	L.chatHint = "左键拖动面板移动位置。/gd reset 重置位置。"
elseif locale == "zhTW" then
	L.title = "副本難度"
	L.dungeon = "5人副本"
	L.raid = "團隊副本"
	L.unknown = "未知"
	L.solo = "未組隊"
	L.party = "5人小隊"
	L.raidGroup = "團隊"
	L.selfSetting = "個人設定"
	L.youArePartyLeader = "你是隊長，全隊使用這個5人副本難度"
	L.youAreRaidLeader = "你是團長，全團使用這個團隊副本難度"
	L.followPartyLeader = "跟隨隊長：%s"
	L.followRaidLeader = "跟隨團長：%s"
	L.followPartyLeaderAnon = "跟隨隊長"
	L.followRaidLeaderAnon = "跟隨團長"
	L.partyLeaderTag = "隊長"
	L.raidLeaderTag = "團長"
	L.dragHint = "左鍵拖曳可移動位置"
	L.resetHint = "/gd reset 重置位置"
	L.resetDone = "位置已重置。"
	L.chatHint = "左鍵拖曳面板移動位置。/gd reset 重置位置。"
end

local VALID_POINTS = {
	CENTER = true,
	TOP = true,
	BOTTOM = true,
	LEFT = true,
	RIGHT = true,
	TOPLEFT = true,
	TOPRIGHT = true,
	BOTTOMLEFT = true,
	BOTTOMRIGHT = true,
}

local DEFAULTS = {
	point = "TOP",
	relPoint = "TOP",
	x = 0,
	y = -140,
}

local ready = false
local UpdateDisplay
local snapshot = {
	dungeonName = L.unknown,
	dungeonHex = "ff9d9d9d",
	dungeonSource = L.selfSetting,
	raidName = L.unknown,
	raidHex = "ff9d9d9d",
	raidSource = L.selfSetting,
}

local function Print(msg)
	print("|cff1784d1" .. L.title .. "|r " .. msg)
end

local function InitDB()
	if type(GroupDifficultyDB) ~= "table" then
		GroupDifficultyDB = {}
	end

	local db = GroupDifficultyDB
	if not VALID_POINTS[db.point] then
		db.point = DEFAULTS.point
	end
	if not VALID_POINTS[db.relPoint] then
		db.relPoint = DEFAULTS.relPoint
	end
	if type(db.x) ~= "number" then
		db.x = DEFAULTS.x
	end
	if type(db.y) ~= "number" then
		db.y = DEFAULTS.y
	end
end

local function ApplyPosition()
	local db = GroupDifficultyDB
	frame:ClearAllPoints()
	frame:SetPoint(db.point, UIParent, db.relPoint, db.x, db.y)
	frame:SetUserPlaced(false)
end

local function SavePosition()
	if type(GroupDifficultyDB) ~= "table" then
		return
	end

	local point, _, relPoint, x, y = frame:GetPoint(1)
	if not VALID_POINTS[point] or not VALID_POINTS[relPoint] or type(x) ~= "number" or type(y) ~= "number" then
		return
	end

	GroupDifficultyDB.point = point
	GroupDifficultyDB.relPoint = relPoint
	GroupDifficultyDB.x = x
	GroupDifficultyDB.y = y

	frame:ClearAllPoints()
	frame:SetPoint(point, UIParent, relPoint, x, y)
	frame:SetUserPlaced(false)
end

local function ResetPosition()
	GroupDifficultyDB.point = DEFAULTS.point
	GroupDifficultyDB.relPoint = DEFAULTS.relPoint
	GroupDifficultyDB.x = DEFAULTS.x
	GroupDifficultyDB.y = DEFAULTS.y
	ApplyPosition()
	Print(L.resetDone)
end

local function ApplyFallbackFont()
	local font = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
	for i = 1, #fontStrings do
		fontStrings[i]:SetFont(font, 14, "OUTLINE")
	end
end

local function ApplyFallbackSkin()
	frame:SetBackdrop({
		bgFile = "Interface\\Buttons\\WHITE8X8",
		edgeFile = "Interface\\Buttons\\WHITE8X8",
		edgeSize = 1,
	})
	frame:SetBackdropColor(0.05, 0.05, 0.05, 0.78)
	frame:SetBackdropBorderColor(0, 0, 0, 1)
	ApplyFallbackFont()
end

local function LabelColorCode()
	if C_AddOns.IsAddOnLoaded("ElvUI") then
		local E = unpack(ElvUI)
		local hex = E and E.media and E.media.hexvaluecolor
		if type(hex) == "string" and hex ~= "" then
			if string.sub(hex, 1, 2) == "|c" then
				return hex
			end
			return "|c" .. hex
		end
	end
	return "|cff1784d1"
end

local function ApplySkin()
	local skinned = false
	if C_AddOns.IsAddOnLoaded("ElvUI") then
		local E = unpack(ElvUI)
		if frame.SetTemplate then
			frame:SetTemplate("Transparent")
			skinned = true
		end
		if dungeonLabel.FontTemplate then
			local style = E.db and E.db.general and E.db.general.fontStyle or nil
			for i = 1, #fontStrings do
				fontStrings[i]:FontTemplate(nil, 14, style)
			end
		else
			ApplyFallbackFont()
		end
		if E.valueColorUpdateFuncs then
			E.valueColorUpdateFuncs[ADDON_NAME] = function()
				if ready then
					UpdateDisplay()
				end
			end
		end
	end

	if not skinned then
		ApplyFallbackSkin()
	end
end

local function GetGroupMode()
	if IsInRaid() then
		return "raid"
	end
	if IsInGroup() then
		return "party"
	end
	return "solo"
end

local function GroupStateText()
	local mode = GetGroupMode()
	if mode == "raid" then
		return L.raidGroup
	end
	if mode == "party" then
		return L.party
	end
	return L.solo
end

local function GetGroupLeaderName()
	if IsInRaid() then
		for i = 1, GetNumGroupMembers() do
			local name, rank = GetRaidRosterInfo(i)
			if rank == 2 and name then
				return Ambiguate(name, "short")
			end
		end
		return nil
	end

	if UnitIsGroupLeader("player") then
		return UnitName("player")
	end

	for i = 1, 4 do
		local unit = "party" .. i
		if UnitExists(unit) and UnitIsGroupLeader(unit) then
			local name = GetUnitName and GetUnitName(unit, true) or UnitName(unit)
			if name then
				return Ambiguate(name, "short")
			end
		end
	end
end

local function DifficultySource(kind)
	local mode = GetGroupMode()
	local followsLeader = (kind == "dungeon" and mode == "party") or (kind == "raid" and mode == "raid")
	if not followsLeader then
		return L.selfSetting
	end

	if UnitIsGroupLeader("player") then
		if mode == "raid" then
			return L.youAreRaidLeader
		end
		return L.youArePartyLeader
	end

	local leader = GetGroupLeaderName()
	if mode == "raid" then
		if leader then
			return string.format(L.followRaidLeader, leader)
		end
		return L.followRaidLeaderAnon
	end
	if leader then
		return string.format(L.followPartyLeader, leader)
	end
	return L.followPartyLeaderAnon
end

local function FollowerTag(kind)
	local mode = GetGroupMode()
	if kind == "dungeon" and mode == "party" then
		return L.partyLeaderTag
	end
	if kind == "raid" and mode == "raid" then
		return L.raidLeaderTag
	end
end

local TIMEWALKING = {
	[24] = true,
	[33] = true,
	[151] = true,
}

local function DescribeDifficulty(difficultyID)
	if not difficultyID or difficultyID <= 0 then
		return L.unknown, "ff9d9d9d"
	end

	local name, _, isHeroic, isChallengeMode, _, displayMythic, _, isLFR = GetDifficultyInfo(difficultyID)
	if not name or name == "" then
		return L.unknown, "ff9d9d9d"
	end

	local hex = "ffffffff"
	if isLFR then
		hex = "ff1eff00"
	elseif isChallengeMode or difficultyID == 8 then
		hex = "ffff8000"
	elseif TIMEWALKING[difficultyID] then
		hex = "ff4dd2ff"
	elseif displayMythic then
		hex = "ffa335ee"
	elseif isHeroic then
		hex = "ff0070dd"
	end

	return name, hex
end

local function WithIcon(icon, text)
	if icon and icon ~= "" then
		return icon .. " " .. text
	end
	return text
end

local function PaintLabel(fs, icon, text)
	fs:SetText(WithIcon(icon, LabelColorCode() .. text .. "|r"))
end

local function PaintValue(fs, name, hex, tag)
	local text = "|c" .. hex .. name .. "|r"
	if tag then
		text = text .. "  |cff9a9a9a" .. tag .. "|r"
	end
	fs:SetText(text)
end

local function TextWidth(fs)
	local width = fs:GetStringWidth() or 0
	if width < 1 then
		width = 48
	end
	return width
end

local function TextHeight(fs)
	local height = fs:GetStringHeight() or 0
	if height < 1 then
		height = 16
	end
	return height
end

local function Layout()
	local labelWidth = math.max(TextWidth(dungeonLabel), TextWidth(raidLabel))
	local valueWidth = math.max(TextWidth(dungeonValue), TextWidth(raidValue))
	local gap = 12

	dungeonValue:ClearAllPoints()
	dungeonValue:SetPoint("LEFT", dungeonLabel, "LEFT", labelWidth + gap, 0)
	raidValue:ClearAllPoints()
	raidValue:SetPoint("LEFT", raidLabel, "LEFT", labelWidth + gap, 0)

	local width = 8 + labelWidth + gap + valueWidth + 10
	local height = 8 + TextHeight(dungeonLabel) + 4 + TextHeight(raidLabel) + 8
	frame:SetSize(math.max(width, 120), math.max(height, 36))
end

UpdateDisplay = function()
	local dungeonName, dungeonHex = DescribeDifficulty(GetDungeonDifficultyID())
	local raidName, raidHex = DescribeDifficulty(GetRaidDifficultyID())

	snapshot.dungeonName = dungeonName
	snapshot.dungeonHex = dungeonHex
	snapshot.dungeonSource = DifficultySource("dungeon")
	snapshot.raidName = raidName
	snapshot.raidHex = raidHex
	snapshot.raidSource = DifficultySource("raid")

	PaintLabel(dungeonLabel, dungeonIcon, L.dungeon)
	PaintLabel(raidLabel, raidIcon, L.raid)
	PaintValue(dungeonValue, dungeonName, dungeonHex, FollowerTag("dungeon"))
	PaintValue(raidValue, raidName, raidHex, FollowerTag("raid"))
	Layout()
end

local function HexToRGB(hex)
	hex = string.gsub(hex or "", "|c", "")
	if string.len(hex) >= 8 then
		hex = string.sub(hex, 3, 8)
	end
	local r = tonumber(string.sub(hex, 1, 2), 16) or 255
	local g = tonumber(string.sub(hex, 3, 4), 16) or 255
	local b = tonumber(string.sub(hex, 5, 6), 16) or 255
	return r / 255, g / 255, b / 255
end

local function TooltipAnchor(owner)
	local _, cy = owner:GetCenter()
	local _, uy = UIParent:GetCenter()
	if cy and uy and cy < uy then
		return "ANCHOR_TOP"
	end
	return "ANCHOR_BOTTOM"
end

local function ShowTooltip()
	if not ready then
		return
	end

	GameTooltip:SetOwner(frame, TooltipAnchor(frame))
	GameTooltip:ClearLines()
	GameTooltip:SetText(L.title, 1, 1, 1)
	GameTooltip:AddLine(GroupStateText(), 0.65, 0.8, 1)
	GameTooltip:AddLine(" ")

	local dr, dg, db = HexToRGB(snapshot.dungeonHex)
	GameTooltip:AddDoubleLine(L.dungeon, snapshot.dungeonName, 0.9, 0.9, 0.9, dr, dg, db)
	GameTooltip:AddLine(snapshot.dungeonSource, 0.65, 0.65, 0.65, true)

	local rr, rg, rb = HexToRGB(snapshot.raidHex)
	GameTooltip:AddDoubleLine(L.raid, snapshot.raidName, 0.9, 0.9, 0.9, rr, rg, rb)
	GameTooltip:AddLine(snapshot.raidSource, 0.65, 0.65, 0.65, true)

	GameTooltip:AddLine(" ")
	GameTooltip:AddLine(L.dragHint, 0.45, 0.75, 1, true)
	GameTooltip:AddLine(L.resetHint, 0.45, 0.75, 1, true)
	GameTooltip:Show()
end

local function HideTooltip()
	if GameTooltip:IsOwned(frame) then
		GameTooltip:Hide()
	end
end

frame:SetScript("OnEnter", ShowTooltip)
frame:SetScript("OnLeave", HideTooltip)

frame:SetScript("OnDragStart", function(self)
	if not ready then
		return
	end
	HideTooltip()
	self:StartMoving()
	self:SetAlpha(0.75)
end)

frame:SetScript("OnDragStop", function(self)
	self:StopMovingOrSizing()
	self:SetAlpha(1)
	SavePosition()
end)

local function Initialize()
	if ready then
		return
	end

	InitDB()
	if not pcall(ApplySkin) then
		pcall(ApplyFallbackSkin)
	end
	ApplyPosition()
	UpdateDisplay()
	ready = true
	frame:Show()
	C_Timer.After(0, UpdateDisplay)
end

local pendingTimer

local function ScheduleUpdate(delay)
	if pendingTimer then
		pendingTimer:Cancel()
	end
	pendingTimer = C_Timer.NewTimer(delay or 0.1, function()
		pendingTimer = nil
		if ready then
			UpdateDisplay()
		end
	end)
end

local function ScheduleGroupSync()
	UpdateDisplay()
	C_Timer.After(0.6, function()
		if ready then
			UpdateDisplay()
		end
	end)
	C_Timer.After(1.5, function()
		if ready then
			UpdateDisplay()
		end
	end)
end

frame:SetScript("OnEvent", function(_, event)
	if event == "PLAYER_LOGIN" then
		Initialize()
		return
	end
	if not ready then
		return
	end
	if event == "PLAYER_DIFFICULTY_CHANGED" then
		UpdateDisplay()
		return
	end
	if event == "GROUP_JOINED" or event == "GROUP_LEFT" or event == "PARTY_LEADER_CHANGED" then
		ScheduleGroupSync()
		return
	end
	ScheduleUpdate(0.15)
end)

frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_DIFFICULTY_CHANGED")
frame:RegisterEvent("LOADING_SCREEN_DISABLED")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
frame:RegisterEvent("GROUP_JOINED")
frame:RegisterEvent("GROUP_LEFT")
frame:RegisterEvent("PARTY_LEADER_CHANGED")

SLASH_GROUPDIFFICULTY1 = "/gd"
SLASH_GROUPDIFFICULTY2 = "/groupdifficulty"
SlashCmdList.GROUPDIFFICULTY = function(msg)
	if not ready then
		return
	end

	msg = strtrim(msg or "")
	if msg == "重置" or string.lower(msg) == "reset" then
		ResetPosition()
		return
	end

	UpdateDisplay()
	Print(GroupStateText())
	Print(string.format("%s：%s（%s）", L.dungeon, snapshot.dungeonName, snapshot.dungeonSource))
	Print(string.format("%s：%s（%s）", L.raid, snapshot.raidName, snapshot.raidSource))
	Print(L.chatHint)
end
