--[[
	副本难度
	同时显示当前角色的 5 人副本难度和团队副本难度。

	未组队：两个都是自己的设置。
	5 人小队：5 人副本难度跟随队长，团队副本难度仍是自己的设置。
	团队：团队副本难度跟随团长，5 人副本难度仍是自己的设置。
	离开队伍或转换队伍类型后，会回到上面对应的规则。
	同一行末尾显示战斗状态。/gd map 隐藏或恢复其他插件的小地图按钮。
]]

local frame = CreateFrame("Frame", "GroupDifficultyFrame", UIParent, "BackdropTemplate")
frame:SetSize(160, 22)
frame:SetFrameStrata("HIGH")
frame:SetFrameLevel(50)
frame:SetClampedToScreen(true)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:Hide()

local dungeonText = frame:CreateFontString(nil, "OVERLAY")
local raidText = frame:CreateFontString(nil, "OVERLAY")
local combatText = frame:CreateFontString(nil, "OVERLAY")

local fontStrings = { dungeonText, raidText, combatText }
for i = 1, #fontStrings do
	fontStrings[i]:SetJustifyH("LEFT")
	fontStrings[i]:SetWordWrap(false)
end

local dungeonIcon = CreateAtlasMarkup and CreateAtlasMarkup("Dungeon", 14, 14) or ""
local raidIcon = CreateAtlasMarkup and CreateAtlasMarkup("Raid", 14, 14) or ""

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
	dungeonKept = "The game left dungeon difficulty on a scenario. Showing your last 5-player difficulty.",
	dungeonKeptUnknown = "The game left dungeon difficulty on a scenario. That is not a 5-player difficulty.",
	youArePartyLeader = "You are the party leader",
	youAreRaidLeader = "You are the raid leader",
	followPartyLeader = "Following party leader: %s",
	followRaidLeader = "Following raid leader: %s",
	followPartyLeaderAnon = "Following the party leader",
	followRaidLeaderAnon = "Following the raid leader",
	partyLeaderTag = "Leader",
	raidLeaderTag = "Leader",
	inCombat = "In Combat",
	outOfCombat = "Not in Combat",
	dragHint = "Drag with the left mouse button to move.",
	resetHint = "/gd reset — reset position",
	resetDone = "Position reset.",
	mapHidden = "Addon minimap buttons hidden.",
	mapShown = "Addon minimap buttons shown.",
	mapHint = "/gd map — show or hide addon minimap buttons",
	chatHint = "Drag the panel to move it. /gd reset resets the position. /gd map toggles addon minimap buttons.",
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
	L.dungeonKept = "游戏仍把5人副本难度停在场景战役，这里显示上次的5人副本难度。"
	L.dungeonKeptUnknown = "游戏仍把5人副本难度停在场景战役，这不是5人副本难度。"
	L.youArePartyLeader = "你是队长，全队使用这个5人副本难度"
	L.youAreRaidLeader = "你是团长，全团使用这个团队副本难度"
	L.followPartyLeader = "跟随队长：%s"
	L.followRaidLeader = "跟随团长：%s"
	L.followPartyLeaderAnon = "跟随队长"
	L.followRaidLeaderAnon = "跟随团长"
	L.partyLeaderTag = "队长"
	L.raidLeaderTag = "团长"
	L.inCombat = "战斗中"
	L.outOfCombat = "未进战斗"
	L.dragHint = "左键拖动可移动位置"
	L.resetHint = "/gd reset 重置位置"
	L.resetDone = "位置已重置。"
	L.mapHidden = "已隐藏其他插件的小地图按钮。"
	L.mapShown = "已显示其他插件的小地图按钮。"
	L.mapHint = "/gd map 显示或隐藏其他插件的小地图按钮"
	L.chatHint = "左键拖动面板移动位置。/gd reset 重置位置。/gd map 切换小地图按钮。"
elseif locale == "zhTW" then
	L.title = "副本難度"
	L.dungeon = "5人副本"
	L.raid = "團隊副本"
	L.unknown = "未知"
	L.solo = "未組隊"
	L.party = "5人小隊"
	L.raidGroup = "團隊"
	L.selfSetting = "個人設定"
	L.dungeonKept = "遊戲仍把5人副本難度停在場景戰役，這裡顯示上次的5人副本難度。"
	L.dungeonKeptUnknown = "遊戲仍把5人副本難度停在場景戰役，這不是5人副本難度。"
	L.youArePartyLeader = "你是隊長，全隊使用這個5人副本難度"
	L.youAreRaidLeader = "你是團長，全團使用這個團隊副本難度"
	L.followPartyLeader = "跟隨隊長：%s"
	L.followRaidLeader = "跟隨團長：%s"
	L.followPartyLeaderAnon = "跟隨隊長"
	L.followRaidLeaderAnon = "跟隨團長"
	L.partyLeaderTag = "隊長"
	L.raidLeaderTag = "團長"
	L.inCombat = "戰鬥中"
	L.outOfCombat = "未進戰鬥"
	L.dragHint = "左鍵拖曳可移動位置"
	L.resetHint = "/gd reset 重置位置"
	L.resetDone = "位置已重置。"
	L.mapHidden = "已隱藏其他插件的小地圖按鈕。"
	L.mapShown = "已顯示其他插件的小地圖按鈕。"
	L.mapHint = "/gd map 顯示或隱藏其他插件的小地圖按鈕"
	L.chatHint = "左鍵拖曳面板移動位置。/gd reset 重置位置。/gd map 切換小地圖按鈕。"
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
	if type(db.hideMinimapButtons) ~= "boolean" then
		db.hideMinimapButtons = true
	end
	if type(db.lastPartyDifficulty) ~= "number" or db.lastPartyDifficulty <= 0 then
		db.lastPartyDifficulty = nil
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
		fontStrings[i]:SetFont(font, 13, "OUTLINE")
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

local function ApplySkin()
	local skinned = false
	if C_AddOns.IsAddOnLoaded("ElvUI") then
		local E = unpack(ElvUI)
		if frame.SetTemplate then
			frame:SetTemplate("Transparent")
			skinned = true
		end
		if dungeonText.FontTemplate then
			local style = E.db and E.db.general and E.db.general.fontStyle or nil
			for i = 1, #fontStrings do
				fontStrings[i]:FontTemplate(nil, 13, style)
			end
		else
			ApplyFallbackFont()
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

local function DifficultyGroupType(difficultyID)
	if not difficultyID or difficultyID <= 0 then
		return nil
	end
	local _, groupType = GetDifficultyInfo(difficultyID)
	if type(groupType) ~= "string" or groupType == "" then
		return nil
	end
	return groupType
end

local function RememberPartyDifficulty(difficultyID)
	if GetGroupMode() == "party" and not UnitIsGroupLeader("player") then
		return
	end
	if type(GroupDifficultyDB) == "table" then
		GroupDifficultyDB.lastPartyDifficulty = difficultyID
	end
end

-- Scenarios overwrite the dungeon difficulty setting and often leave it there after you exit.
local function DungeonDifficultyForDisplay()
	local id = GetDungeonDifficultyID()
	local groupType = DifficultyGroupType(id)
	if groupType == nil or groupType == "party" then
		if groupType == "party" then
			RememberPartyDifficulty(id)
		end
		return id
	end

	local saved = GroupDifficultyDB and GroupDifficultyDB.lastPartyDifficulty
	if DifficultyGroupType(saved) == "party" then
		return saved, L.dungeonKept
	end
	return nil, L.dungeonKeptUnknown
end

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

local function PaintDifficulty(fs, icon, name, hex, tag)
	local text = WithIcon(icon, "|c" .. hex .. name .. "|r")
	if tag then
		text = text .. " |cff9a9a9a" .. tag .. "|r"
	end
	fs:SetText(text)
end

-- Lockdown begins after PLAYER_REGEN_DISABLED and ends before PLAYER_REGEN_ENABLED.
-- InCombatLockdown() is still the previous state while those events are running.
local inCombat = false

local function PaintCombat()
	if inCombat then
		combatText:SetText(L.inCombat)
		combatText:SetTextColor(1, 0.18, 0.18)
	else
		combatText:SetText(L.outOfCombat)
		combatText:SetTextColor(0.2, 0.9, 0.28)
	end
end

local function AdoptLockdown()
	if InCombatLockdown() then
		inCombat = true
	end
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
	local gap = 8
	local padX = 6
	local padY = 3

	dungeonText:ClearAllPoints()
	dungeonText:SetPoint("LEFT", frame, "LEFT", padX, 0)
	raidText:ClearAllPoints()
	raidText:SetPoint("LEFT", dungeonText, "RIGHT", gap, 0)
	combatText:ClearAllPoints()
	combatText:SetPoint("LEFT", raidText, "RIGHT", gap, 0)

	local width = padX + TextWidth(dungeonText) + gap + TextWidth(raidText) + gap + TextWidth(combatText) + padX
	local height = padY + math.max(TextHeight(dungeonText), TextHeight(raidText), TextHeight(combatText)) + padY
	frame:SetSize(math.max(width, 40), math.max(height, 18))
end

UpdateDisplay = function()
	local dungeonID, dungeonNote = DungeonDifficultyForDisplay()
	local dungeonName, dungeonHex = DescribeDifficulty(dungeonID)
	local raidName, raidHex = DescribeDifficulty(GetRaidDifficultyID())
	local dungeonSource = dungeonNote or DifficultySource("dungeon")
	local raidSource = DifficultySource("raid")
	local dungeonTag = FollowerTag("dungeon")
	local raidTag = FollowerTag("raid")

	if snapshot.dungeonName == dungeonName
		and snapshot.dungeonHex == dungeonHex
		and snapshot.dungeonSource == dungeonSource
		and snapshot.dungeonTag == dungeonTag
		and snapshot.raidName == raidName
		and snapshot.raidHex == raidHex
		and snapshot.raidSource == raidSource
		and snapshot.raidTag == raidTag
		and snapshot.inCombat == inCombat then
		return
	end

	snapshot.dungeonName = dungeonName
	snapshot.dungeonHex = dungeonHex
	snapshot.dungeonSource = dungeonSource
	snapshot.dungeonTag = dungeonTag
	snapshot.raidName = raidName
	snapshot.raidHex = raidHex
	snapshot.raidSource = raidSource
	snapshot.raidTag = raidTag
	snapshot.inCombat = inCombat

	PaintDifficulty(dungeonText, dungeonIcon, dungeonName, dungeonHex, dungeonTag)
	PaintDifficulty(raidText, raidIcon, raidName, raidHex, raidTag)
	PaintCombat()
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

	if not inCombat then
		AdoptLockdown()
		if inCombat then
			PaintCombat()
			Layout()
		end
	end

	GameTooltip:SetOwner(frame, TooltipAnchor(frame))
	GameTooltip:ClearLines()
	GameTooltip:SetText(L.title, 1, 1, 1)
	GameTooltip:AddLine(GroupStateText(), 0.65, 0.8, 1)
	if inCombat then
		GameTooltip:AddLine(L.inCombat, 1, 0.18, 0.18)
	else
		GameTooltip:AddLine(L.outOfCombat, 0.2, 0.9, 0.28)
	end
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
	GameTooltip:AddLine(L.mapHint, 0.45, 0.75, 1, true)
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

-- Launcher buttons sit on the minimap rim, including Blizzard's addon compartment.
-- Pins, mail, and the queue eye stay put.
local watchedButtons = {}
local dbIconHooked = false
local minimapTicker

local IGNORE_EXACT = {
	ExpansionLandingPageMinimapButton = true,
	GarrisonLandingPageMinimapButton = true,
	QueueStatusMinimapButton = true,
	QueueStatusButton = true,
	ElvUI_MinimapHolder = true,
	ElvUI_MinimapClickHandler = true,
	ElvUI_MinimapClusterHolder = true,
	ElvUI_MinimapClusterBackdrop = true,
	MinimapPanel = true,
}

local function IsIgnoredName(name)
	if not name or name == "" then
		return false
	end
	if IGNORE_EXACT[name] then
		return true
	end
	if string.sub(name, 1, 7) == "MiniMap" then
		return true
	end
	if string.sub(name, 1, 15) == "TTMinimapButton" then
		return true
	end
	if string.sub(name, 1, 13) == "HandyNotesPin" then
		return true
	end
	if string.sub(name, 1, 12) == "GatherMatePin" or string.sub(name, 1, 10) == "GatherNote" then
		return true
	end
	if string.find(name, "Pin", 1, true) or string.find(name, "POI", 1, true) then
		return true
	end
	return false
end

local function IsLauncher(button, name)
	if name == "AddonCompartmentFrame" then
		return true
	end
	if name and string.sub(name, 1, 12) == "LibDBIcon10_" then
		return true
	end
	if name and IsIgnoredName(name) then
		return false
	end
	if name then
		if string.find(name, "MinimapButton", 1, true) then
			return true
		end
		if string.sub(name, -8) == "-Minimap" then
			return true
		end
		return false
	end
	if not button.IsObjectType or not button:IsObjectType("Button") then
		return false
	end
	if button:GetParent() ~= Minimap then
		return false
	end
	local w, h = button:GetSize()
	if not w or not h or w < 16 or h < 16 or w > 48 or h > 48 or math.abs(w - h) > 8 then
		return false
	end
	return button:GetScript("OnClick") ~= nil or button:GetScript("OnMouseUp") ~= nil
end

local function ApplyButtonHidden(button)
	if not GroupDifficultyDB or not GroupDifficultyDB.hideMinimapButtons then
		return
	end
	if button.__gdAllow then
		return
	end
	if button.__gdWasShown == nil then
		button.__gdWasShown = button:IsShown() and true or false
	end
	if not button.__gdHooked then
		button.__gdHooked = true
		hooksecurefunc(button, "Show", function(self)
			if not GroupDifficultyDB or not GroupDifficultyDB.hideMinimapButtons or self.__gdAllow or self.__gdHiding then
				return
			end
			self.__gdHiding = true
			self:Hide()
			self.__gdHiding = false
		end)
	end
	if button:IsShown() then
		button:Hide()
	end
	watchedButtons[button] = true
end

local function ConsiderButton(button)
	if type(button) ~= "table" or not button.GetObjectType then
		return
	end
	if button.IsForbidden and button:IsForbidden() then
		return
	end
	if button.IsProtected and button:IsProtected() then
		return
	end
	local name = button.GetName and button:GetName() or nil
	if not IsLauncher(button, name) then
		return
	end
	ApplyButtonHidden(button)
end

local function GetDBIcon()
	if not LibStub then
		return nil
	end
	local ok, lib = pcall(LibStub, "LibDBIcon-1.0", true)
	if ok then
		return lib
	end
end

local function HookDBIcon()
	if dbIconHooked then
		return
	end
	local lib = GetDBIcon()
	if not lib or type(lib.Register) ~= "function" then
		return
	end
	dbIconHooked = true
	hooksecurefunc(lib, "Register", function(_, name)
		local button = lib.GetMinimapButton and lib:GetMinimapButton(name)
		if button then
			pcall(ConsiderButton, button)
		end
	end)
end

local function ScanChildren(parent)
	if not parent or not parent.GetChildren then
		return
	end
	local children = { parent:GetChildren() }
	for i = 1, #children do
		pcall(ConsiderButton, children[i])
	end
end

local function ScanMinimapButtons()
	if not GroupDifficultyDB or not GroupDifficultyDB.hideMinimapButtons then
		return
	end
	HookDBIcon()
	local lib = GetDBIcon()
	if lib and type(lib.objects) == "table" then
		for _, button in pairs(lib.objects) do
			pcall(ConsiderButton, button)
		end
	end
	if Minimap then
		ScanChildren(Minimap)
	end
	if MinimapBackdrop then
		ScanChildren(MinimapBackdrop)
	end
	if MinimapCluster then
		ScanChildren(MinimapCluster)
	end
	if AddonCompartmentFrame then
		pcall(ConsiderButton, AddonCompartmentFrame)
	end
end

local function RestoreMinimapButtons()
	for button in pairs(watchedButtons) do
		local leaveHidden = button.db and button.db.hide
		if button.__gdWasShown and not leaveHidden then
			button.__gdAllow = true
			pcall(button.Show, button)
			button.__gdAllow = false
		end
	end
end

local function SetMinimapButtonsHidden(hidden)
	GroupDifficultyDB.hideMinimapButtons = hidden and true or false
	if GroupDifficultyDB.hideMinimapButtons then
		ScanMinimapButtons()
		Print(L.mapHidden)
	else
		RestoreMinimapButtons()
		Print(L.mapShown)
	end
end

local function StartMinimapSweep()
	ScanMinimapButtons()
	if minimapTicker then
		return
	end
	minimapTicker = C_Timer.NewTicker(3, ScanMinimapButtons)
end

local function Initialize()
	if ready then
		return
	end

	InitDB()
	inCombat = InCombatLockdown() and true or false
	if not pcall(ApplySkin) then
		pcall(ApplyFallbackSkin)
	end
	ApplyPosition()
	UpdateDisplay()
	ready = true
	lastGroupMode = GetGroupMode()
	frame:Show()
	C_Timer.After(0, UpdateDisplay)
	StartMinimapSweep()
end

local pendingTimer
local groupFollowUp
local lastGroupMode

local function ScheduleUpdate(delay)
	if pendingTimer then
		pendingTimer:Cancel()
	end
	pendingTimer = C_Timer.NewTimer(delay or 0.1, function()
		pendingTimer = nil
		if ready then
			AdoptLockdown()
			UpdateDisplay()
		end
	end)
end

-- One later read. The game often applies the new difficulty after the join or leave event.
local function RefreshSoon()
	UpdateDisplay()
	if groupFollowUp then
		groupFollowUp:Cancel()
		groupFollowUp = nil
	end
	groupFollowUp = C_Timer.NewTimer(1, function()
		groupFollowUp = nil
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
	if event == "GROUP_JOINED" or event == "GROUP_LEFT" then
		lastGroupMode = GetGroupMode()
		RefreshSoon()
		return
	end
	if event == "GROUP_ROSTER_UPDATE" or event == "PARTY_LEADER_CHANGED" then
		local mode = GetGroupMode()
		local changed = lastGroupMode ~= mode
		lastGroupMode = mode
		if changed or event == "PARTY_LEADER_CHANGED" then
			RefreshSoon()
		end
		return
	end
	if event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" or event == "LOADING_SCREEN_DISABLED" then
		UpdateDisplay()
		return
	end
	if event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
		inCombat = event == "PLAYER_REGEN_DISABLED"
		UpdateDisplay()
		return
	end
	if event == "ADDON_LOADED" then
		ScanMinimapButtons()
		return
	end
	ScheduleUpdate(0.15)
end)

frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_DIFFICULTY_CHANGED")
frame:RegisterEvent("LOADING_SCREEN_DISABLED")
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
frame:RegisterEvent("GROUP_JOINED")
frame:RegisterEvent("GROUP_LEFT")
frame:RegisterEvent("PARTY_LEADER_CHANGED")
frame:RegisterEvent("PLAYER_REGEN_DISABLED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterEvent("ADDON_LOADED")

SLASH_GROUPDIFFICULTY1 = "/gd"
SLASH_GROUPDIFFICULTY2 = "/groupdifficulty"
SlashCmdList.GROUPDIFFICULTY = function(msg)
	if not ready then
		return
	end

	msg = strtrim(msg or "")
	local lower = string.lower(msg)
	if msg == "重置" or lower == "reset" then
		ResetPosition()
		return
	end
	if lower == "map" or lower == "minimap" or lower == "buttons" or msg == "小地图" or msg == "按钮" then
		SetMinimapButtonsHidden(not GroupDifficultyDB.hideMinimapButtons)
		return
	end

	UpdateDisplay()
	Print(GroupStateText())
	if inCombat then
		Print("|cffff2e2e" .. L.inCombat .. "|r")
	else
		Print("|cff33e647" .. L.outOfCombat .. "|r")
	end
	Print(string.format("%s：%s（%s）", L.dungeon, snapshot.dungeonName, snapshot.dungeonSource))
	Print(string.format("%s：%s（%s）", L.raid, snapshot.raidName, snapshot.raidSource))
	Print(L.chatHint)
end
