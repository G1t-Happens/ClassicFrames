-- =============================================================================
-- TargetFrame.lua
-- =============================================================================

-- Cached globals
local CreateFrame           = CreateFrame
local UnitIsPlayer          = UnitIsPlayer
local UnitIsConnected       = UnitIsConnected
local UnitClassBase         = UnitClassBase
local UnitPlayerControlled  = UnitPlayerControlled
local UnitIsTapDenied       = UnitIsTapDenied
local UnitReaction          = UnitReaction
local UnitIsUnit            = UnitIsUnit
local IsInInstance          = IsInInstance
local GetSpecDisplayInfo    = UnitFrameUtil and UnitFrameUtil.GetArenaOpponentSpecDisplayInfo
local GetClassColor         = C_ClassColor.GetClassColor
local FACTION_BAR_COLORS    = FACTION_BAR_COLORS
local hooksecurefunc        = hooksecurefunc
local SetStatusBarColor     = TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar.SetStatusBarColor
local SetVertexColor        = TargetFrame.TargetFrameContainer.FrameTexture.SetVertexColor

-- Cached texture paths
local STATUSBAR_TEX = "Interface\\AddOns\\ClassicFrames\\textures\\UI-StatusBar"
local STATUSBAR_FILEID = GetFileIDFromPath(STATUSBAR_TEX)
local TEX_NOLEVEL   = "Interface\\AddOns\\ClassicFrames\\textures\\UI-TargetingFrameNoLevel"
local TEX_TOT       = "Interface\\AddOns\\ClassicFrames\\textures\\UI-TargetofTargetFrame"
local TEX_LEADER    = "Interface\\GroupFrame\\UI-Group-LeaderIcon"
local TEX_GUIDE     = "Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES"
local TEX_QUEST     = "Interface\\TargetingFrame\\PortraitQuestBadge"
local FONT_FRIZ     = "Fonts\\FRIZQT__.TTF"

-- Arena spec state
local inArena     = false  -- refreshed once per zone, never per target change
local labelResets = {}

-- SkinFrame (called once per frame: TargetFrame, FocusFrame)
local function SkinFrame(frame)
    local unit        = frame.unit
    local ctx         = frame.TargetFrameContent.TargetFrameContentContextual
    local contentMain = frame.TargetFrameContent.TargetFrameContentMain
    local container   = frame.TargetFrameContainer
    local hbContainer = contentMain.HealthBarsContainer
    local hb          = hbContainer.HealthBar
    local mb          = contentMain.ManaBar

    local overlay = CreateFrame("Frame", nil, frame)
    overlay:SetSize(232, 100)
    overlay:SetPoint("TOPLEFT", 20, -8)

    local overlayBg = overlay:CreateTexture(nil, "BACKGROUND")
    overlayBg:SetSize(120, 41)
    overlayBg:SetPoint("BOTTOMLEFT", 6, 35)
    overlayBg:SetColorTexture(0, 0, 0, 0.5)

    -- Strata
    ctx:SetFrameStrata("MEDIUM")
    container:SetFrameStrata("MEDIUM")

    container.Flash:Hide()
    container.Flash:SetAlpha(0)

    -- Portrait
    local portrait = container.Portrait
    portrait:SetSize(64, 64)
    portrait:ClearAllPoints()
    portrait:SetPoint("TOPRIGHT", -22, -20)

    -- Threat indicator
    ctx.NumericalThreat:SetParent(frame)
    ctx.NumericalThreat:ClearAllPoints()
    ctx.NumericalThreat:SetPoint("BOTTOM", frame, "TOP", -30, -30)

    -- Raid target icon
    ctx.RaidTargetIcon:ClearAllPoints()
    ctx.RaidTargetIcon:SetPoint("CENTER", portrait, "TOP", 1, -2)

    -- Name text
    local name = contentMain.Name
    name:SetParent(ctx)
    name:SetWidth(100)
    name:ClearAllPoints()
    name:SetPoint("TOPLEFT", 37, -34)
    name:SetJustifyH("CENTER")
    name:SetFont(FONT_FRIZ, 11, "OUTLINE")

    local specLabel = ctx:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    specLabel:SetSize(100, 12)
    specLabel:SetPoint("TOPLEFT", 37, -34)
    specLabel:SetJustifyH("CENTER")
    specLabel:SetFont(FONT_FRIZ, 11, "OUTLINE")
    specLabel:SetAlpha(0)

    -- Over-absorb glow
    local oag = hb.OverAbsorbGlow
    oag:SetParent(ctx)
    oag:RemoveMaskTexture(hbContainer.HealthBarMask)
    oag:ClearAllPoints()
    oag:SetPoint("TOPLEFT", hb, "TOPRIGHT", -10, -9)
    oag:SetPoint("BOTTOMLEFT", hb, "BOTTOMRIGHT", -10, -1)

    -- Health bar text re-parenting
    hb.TextString:SetParent(container)
    hbContainer.RightText:SetParent(container)
    hbContainer.LeftText:SetParent(container)
    hbContainer.DeadText:SetParent(container)
    hbContainer.UnconsciousText:SetParent(container)

    hb.TextString:SetPoint("CENTER", hb, "CENTER", 0, -5)
    hbContainer.LeftText:SetPoint("LEFT", hb, "LEFT", 4, -5)
    hbContainer.RightText:SetPoint("RIGHT", hb, "RIGHT", -4, -5)
    hbContainer.DeadText:SetPoint("CENTER", hb, "CENTER", 0, -5)
    hbContainer.UnconsciousText:SetPoint("CENTER", hb, "CENTER", 0, -5)

    -- Mana bar
    mb:SetWidth(121)
    mb:SetPoint("TOPRIGHT", hbContainer, "BOTTOMRIGHT", -2, -1)

    local mbSpark = mb.Spark
    if mbSpark then mbSpark:SetAlpha(0) end

    mb.TextString:SetParent(container)
    mb.RightText:SetParent(container)
    mb.LeftText:SetParent(container)

    mb.TextString:SetPoint("CENTER", mb, "CENTER", 0, -1)
    mb.LeftText:SetPoint("LEFT", mb, "LEFT", 1, -1)
    mb.RightText:SetPoint("RIGHT", mb, "RIGHT", -2, -1)

    contentMain.ReputationColor:Hide()

    -- Leader icon
    local li = ctx.LeaderIcon
    li:SetSize(16, 16)
    li:SetTexture(TEX_LEADER)
    li:ClearAllPoints()
    li:SetPoint("TOPRIGHT", -20, -16)

    -- Guide icon
    local gi = ctx.GuideIcon
    gi:SetSize(19, 19)
    gi:SetTexture(TEX_GUIDE)
    gi:SetTexCoord(0, 0.296875, 0.015625, 0.3125)
    gi:ClearAllPoints()
    gi:SetPoint("TOPRIGHT", -20, -18)

    -- Quest icon
    local qi = ctx.QuestIcon
    qi:SetSize(32, 32)
    qi:SetTexture(TEX_QUEST)
    qi:ClearAllPoints()
    qi:SetPoint("TOP", 32, -20)

    -- Combo points (classic)
    if ComboFrame then
        ComboFrame:ClearAllPoints()
        ComboFrame:SetPoint("TOPRIGHT", TargetFrame, "TOPRIGHT", -24, -17)
    end

    local setLabelText  = specLabel.SetText
    local alphaFromBool = specLabel.SetAlphaFromBoolean
    local labelOn       = false

    labelResets[#labelResets + 1] = function()
        if labelOn then
            labelOn = false
            specLabel:SetAlpha(0)
            name:SetAlpha(1)
        end
    end

    local ft   = container.FrameTexture
    local mask = hbContainer.HealthBarMask

    ft:SetAlpha(0)
    ft:ClearAllPoints()
    ft:SetPoint("TOPLEFT",     container, "TOPLEFT", 22.5, -8)
    ft:SetPoint("BOTTOMRIGHT", container, "TOPLEFT", 255,  -85)

    if not container.cfFrameArt then
        -- BACKGROUND / subLevel 2 = exactly the layer and sublevel of Blizzard's FrameTexture
        local art = container:CreateTexture(nil, "BACKGROUND", nil, 2)
        art:SetTexture(TEX_NOLEVEL)
        art:SetTexCoord(0.09375, 1, 0, 0.78125)
        art:SetSize(235, 100)
        art:SetPoint("TOPLEFT", 20, -8)
        container.cfFrameArt = art
    end

    mask:ClearAllPoints()
    mask:SetPoint("TOPLEFT", hb, "TOPLEFT", 0, -5)
    mask:SetPoint("BOTTOMRIGHT", hb, "BOTTOMRIGHT", 2, -4)

    container.BossPortraitFrameTexture:SetAlpha(0)
    ctx.BossIcon:SetAlpha(0)

    contentMain.LevelText:SetAlpha(0)
    ctx.HighLevelTexture:SetAlpha(0)
    ctx.PvpIcon:SetAlpha(0)
    ctx.PrestigePortrait:SetAlpha(0)
    ctx.PrestigeBadge:SetAlpha(0)

    local nameBg = container:CreateTexture(nil, "BACKGROUND")
    nameBg:SetSize(120, 19)
    nameBg:SetPoint("TOPRIGHT", contentMain, "TOPRIGHT", -85, -31)
    nameBg:SetTexture(STATUSBAR_TEX)

    local setHbTexture     = hb.SetStatusBarTexture
    local setHbColor       = hb.SetStatusBarColor
    local setMaskPoint     = mask.SetPoint

    -- Hook: CheckClassification
    hooksecurefunc(frame, "CheckClassification", function()
        setHbTexture(hb, STATUSBAR_FILEID)
        setHbColor(hb, 0, 1, 0)
        setMaskPoint(mask, "TOPLEFT", hb, "TOPLEFT", 0, -5)

        if inArena then
            local idx, sfx
            if UnitIsUnit(unit, "arena1") then       idx, sfx = 1, " 1"
            elseif UnitIsUnit(unit, "arena2") then   idx, sfx = 2, " 2"
            elseif UnitIsUnit(unit, "arena3") then   idx, sfx = 3, " 3"
            end

            if idx then
                local info    = GetSpecDisplayInfo(idx)
                local hasSpec = info.hasSpec
                setLabelText(specLabel, info.specName .. sfx)
                alphaFromBool(specLabel, hasSpec, 1, 0)
                alphaFromBool(name, hasSpec, 0, 1)
                labelOn = true
            elseif labelOn then
                labelOn = false
                specLabel:SetAlpha(0)
                name:SetAlpha(1)
            end
        end
    end)

    -- Hook: CheckFaction
    local nC
    hooksecurefunc(frame, "CheckFaction", function()
        if UnitIsPlayer(unit) then
            if UnitIsConnected(unit) then
                local class = UnitClassBase(unit)
                local color = class and GetClassColor(class)
                if color then
                    nC = nil
                    SetVertexColor(nameBg, color.r, color.g, color.b)
                end
            elseif nC ~= true then
                nC = true
                SetVertexColor(nameBg, .5, .5, .5)
            end
        elseif UnitIsTapDenied(unit) then
            if nC ~= true and not UnitPlayerControlled(unit) then
                nC = true
                SetVertexColor(nameBg, .5, .5, .5)
            end
        else
            local color = FACTION_BAR_COLORS[UnitReaction(unit, "player")]
            if color and color ~= nC then
                nC = color
                SetVertexColor(nameBg, color.r, color.g, color.b)
            end
        end
    end)

    -- Target-of-Target
    local tot = frame.totFrame
    if not tot then return end

    local totHB = tot.HealthBar

    tot:SetFrameStrata("HIGH")
    tot:ClearAllPoints()
    tot:SetPoint("TOPLEFT", frame, "BOTTOMRIGHT", -87, 23)

    if not tot.Background then
        local bg = totHB:CreateTexture(nil, "BACKGROUND")
        bg:SetSize(46, 15)
        bg:SetColorTexture(0, 0, 0, 0.5)
        bg:ClearAllPoints()
        bg:SetPoint("BOTTOMLEFT", tot, "BOTTOMLEFT", 45, 20)
        tot.Background = bg
    end

    local totFT = tot.FrameTexture
    totFT:SetTexture(TEX_TOT)
    totFT:SetTexCoord(0.015625, 0.7265625, 0, 0.703125)
    totFT:SetSize(93, 45)
    totFT:ClearAllPoints()
    totFT:SetPoint("TOPLEFT", 0, 0)

    tot.Portrait:SetSize(37, 37)
    tot.Portrait:ClearAllPoints()
    tot.Portrait:SetPoint("TOPLEFT", tot, "TOPLEFT", 4, -4)

    tot.Name:Hide()
    tot.name = nil
    tot.frameType = nil
    tot:UnregisterEvent("UNIT_NAME_UPDATE")

    totHB:SetStatusBarTexture(STATUSBAR_TEX)
    totHB:SetSize(47, 8)
    totHB:ClearAllPoints()
    totHB:SetPoint("BOTTOMRIGHT", tot, "TOPLEFT", 91, -22)
    totHB:SetFrameLevel(1)

    local totDead = totHB.DeadText
    totDead:SetParent(tot)
    totDead:ClearAllPoints()
    totDead:SetPoint("LEFT", 57, 7)
    totDead:SetFont(FONT_FRIZ, 8, "OUTLINE")

    local totUnc = totHB.UnconsciousText
    totUnc:SetParent(tot)
    totUnc:ClearAllPoints()
    totUnc:SetPoint("LEFT", 45, 7)
    totUnc:SetFont(FONT_FRIZ, 8, "OUTLINE")

    local totMB = tot.ManaBar
    totMB:SetSize(47, 8)
    totMB:ClearAllPoints()
    totMB:SetPoint("BOTTOMRIGHT", tot, "TOPLEFT", 90, -31)
    totMB:SetFrameLevel(1)

    local totSpark = totMB.Spark
    if totSpark then totSpark:SetAlpha(0) end

    local prefix = tot:GetName() .. "Debuff"
    for i = 1, 4 do
        local icon = _G[prefix .. i]
        if icon then
            icon:ClearAllPoints()
            icon:Hide()
        end
    end
end

-- Apply to TargetFrame & FocusFrame
SkinFrame(TargetFrame)
SkinFrame(FocusFrame)

-- Boss frames get no skin, but they inherit TargetFrameTemplate and so carry the same mana bar spark
for i = 1, 5 do
    local boss = _G["Boss" .. i .. "TargetFrame"]
    local bossMB = boss and boss.manabar
    local bossSpark = bossMB and bossMB.Spark
    if bossSpark then bossSpark:SetAlpha(0) end
end

if TargetFrame.SetOnUpdateMode and TargetFrame.GetOnUpdateMode and Enum.OnUpdateMode then
    local frames = { TargetFrame, FocusFrame }
    for i = 1, 5 do
        frames[#frames + 1] = _G["Boss" .. i .. "TargetFrame"]
    end

    local modes = {}
    for i = 1, #frames do
        modes[i] = frames[i]:GetOnUpdateMode()
    end

    local DISABLED = Enum.OnUpdateMode.Disabled
    local GetCVar  = C_CVar.GetCVar
    local threatOff

    local function SyncThreatUpdates()
        local off = GetCVar("threatWarning") == "0"
        if off == threatOff then return end
        threatOff = off
        for i = 1, #frames do
            frames[i]:SetOnUpdateMode(off and DISABLED or modes[i])
        end
    end

    SyncThreatUpdates()

    local f = CreateFrame("Frame")
    f:RegisterEvent("CVAR_UPDATE")
    f:RegisterEvent("VARIABLES_LOADED")
    f:RegisterEvent("PLAYER_ENTERING_WORLD")
    f:SetScript("OnEvent", SyncThreatUpdates)
end

-- ToT recolor drivers. Zero per-frame work!
do
    local tTot = TargetFrame.totFrame
    local fTot = FocusFrame.totFrame
    if tTot and fTot then
        local tHB, fHB = tTot.HealthBar, fTot.HealthBar
        local tVis, fVis = tTot:IsVisible(), fTot:IsVisible()

        local function tPaint()
            if UnitIsPlayer("targettarget") then
                if UnitIsConnected("targettarget") then
                    local class = UnitClassBase("targettarget")
                    local color = class and GetClassColor(class)
                    if color then
                        SetStatusBarColor(tHB, color.r, color.g, color.b)
                    end
                else
                    SetStatusBarColor(tHB, .5, .5, .5)
                end
            elseif UnitIsTapDenied("targettarget") then
                if not UnitPlayerControlled("targettarget") then
                    SetStatusBarColor(tHB, .5, .5, .5)
                end
            else
                local color = FACTION_BAR_COLORS[UnitReaction("targettarget", "player")]
                if color then
                    SetStatusBarColor(tHB, color.r, color.g, color.b)
                end
            end
        end

        local function fPaint()
            if UnitIsPlayer("focustarget") then
                if UnitIsConnected("focustarget") then
                    local class = UnitClassBase("focustarget")
                    local color = class and GetClassColor(class)
                    if color then
                        SetStatusBarColor(fHB, color.r, color.g, color.b)
                    end
                else
                    SetStatusBarColor(fHB, .5, .5, .5)
                end
            elseif UnitIsTapDenied("focustarget") then
                if not UnitPlayerControlled("focustarget") then
                    SetStatusBarColor(fHB, .5, .5, .5)
                end
            else
                local color = FACTION_BAR_COLORS[UnitReaction("focustarget", "player")]
                if color then
                    SetStatusBarColor(fHB, color.r, color.g, color.b)
                end
            end
        end

        tTot:HookScript("OnShow", function()
            tVis = true
            if UnitIsPlayer("targettarget") then
                if UnitIsConnected("targettarget") then
                    local class = UnitClassBase("targettarget")
                    local color = class and GetClassColor(class)
                    if color then
                        SetStatusBarColor(tHB, color.r, color.g, color.b)
                    end
                else
                    SetStatusBarColor(tHB, .5, .5, .5)
                end
            elseif UnitIsTapDenied("targettarget") then
                if not UnitPlayerControlled("targettarget") then
                    SetStatusBarColor(tHB, .5, .5, .5)
                end
            else
                local color = FACTION_BAR_COLORS[UnitReaction("targettarget", "player")]
                if color then
                    SetStatusBarColor(tHB, color.r, color.g, color.b)
                end
            end
        end)
        tTot:HookScript("OnHide", function() tVis = false end)

        fTot:HookScript("OnShow", function()
            fVis = true
            if UnitIsPlayer("focustarget") then
                if UnitIsConnected("focustarget") then
                    local class = UnitClassBase("focustarget")
                    local color = class and GetClassColor(class)
                    if color then
                        SetStatusBarColor(fHB, color.r, color.g, color.b)
                    end
                else
                    SetStatusBarColor(fHB, .5, .5, .5)
                end
            elseif UnitIsTapDenied("focustarget") then
                if not UnitPlayerControlled("focustarget") then
                    SetStatusBarColor(fHB, .5, .5, .5)
                end
            else
                local color = FACTION_BAR_COLORS[UnitReaction("focustarget", "player")]
                if color then
                    SetStatusBarColor(fHB, color.r, color.g, color.b)
                end
            end
        end)
        fTot:HookScript("OnHide", function() fVis = false end)

        local tWatcher = CreateFrame("Frame")
        tWatcher:RegisterEvent("PLAYER_TARGET_CHANGED")
        tWatcher:RegisterUnitEvent("UNIT_TARGET", "target")
        tWatcher:SetScript("OnEvent", function()
            if tVis then tPaint() end
        end)

        local fWatcher = CreateFrame("Frame")
        fWatcher:RegisterEvent("PLAYER_FOCUS_CHANGED")
        fWatcher:RegisterUnitEvent("UNIT_TARGET", "focus")
        fWatcher:SetScript("OnEvent", function()
            if fVis then fPaint() end
        end)
    end
end

-- Arena state
do
    local f = CreateFrame("Frame")
    f:RegisterEvent("PLAYER_ENTERING_WORLD")
    f:SetScript("OnEvent", function()
        local _, instanceType = IsInInstance()
        inArena = (GetSpecDisplayInfo ~= nil) and instanceType == "arena"
        if not inArena then
            for i = 1, #labelResets do labelResets[i]() end
        end
    end)
end

do
    local tots = { TargetFrame.totFrame, FocusFrame.totFrame }
    for i = 1, #tots do
        local hb, mb = tots[i].HealthBar, tots[i].ManaBar
        hb:SetScript("OnValueChanged", nil)
        hb:UnregisterEvent("VARIABLES_LOADED")
        mb:UnregisterEvent("VARIABLES_LOADED")
        hb:SetScript("OnUpdate", nil)
        mb:SetScript("OnUpdate", nil)
    end

    local frames = { PlayerFrame, PetFrame, TargetFrame, FocusFrame }
    for i = 1, 5 do
        frames[#frames + 1] = _G["Boss" .. i .. "TargetFrame"]
    end
    for i = 1, #frames do
        frames[i].healthbar:SetScript("OnValueChanged", nil)
        frames[i].manabar:SetScript("OnValueChanged", nil)
    end

    for i = 1, #tots do
        local hb, mb = tots[i].HealthBar, tots[i].ManaBar
        hb:SetScript("OnMinMaxChanged", nil)
        mb:SetScript("OnMinMaxChanged", nil)
        mb:SetScript("OnValueChanged", nil)
    end
end

do
    local frames = { TargetFrame, FocusFrame }
    for i = 1, 5 do
        frames[#frames + 1] = _G["Boss" .. i .. "TargetFrame"]
    end
    for i = 1, #frames do
        local f = frames[i]
        f:UnregisterEvent("UNIT_HEALTH")
        f:RegisterUnitEvent("UNIT_HEALTH", f.unit)
    end
end

do
    local frames = { PlayerFrame, PetFrame, TargetFrame, FocusFrame }
    for i = 1, 5 do
        frames[#frames + 1] = _G["Boss" .. i .. "TargetFrame"]
    end
    for i = 1, #frames do
        local f = frames[i]
        f:UnregisterEvent("UNIT_THREAT_SITUATION_UPDATE")
        f:RegisterUnitEvent("UNIT_THREAT_SITUATION_UPDATE", f.threatIndicator.feedbackUnit)
    end
end

do
    local frames = { PlayerFrame, PetFrame, TargetFrame, FocusFrame }
    for i = 1, 5 do
        frames[#frames + 1] = _G["Boss" .. i .. "TargetFrame"]
    end
    local UnregisterEvent   = PlayerFrame.UnregisterEvent
    local RegisterUnitEvent = PlayerFrame.RegisterUnitEvent
    local GetCVar           = C_CVar.GetCVar
    local isSecret          = issecretvalue
    local muted             = false

    local function SyncThreatEvents()
        local off = GetCVar("threatWarning") == "0"
        if off == muted then return end
        if off then
            for i = 1, #frames do
                local f = frames[i]
                local shown = f.threatIndicator:IsShown()
                if isSecret(shown) or shown then return end
                local n = f.threatNumericIndicator
                if n then
                    shown = n:IsShown()
                    if isSecret(shown) or shown then return end
                end
            end
            for i = 1, #frames do
                UnregisterEvent(frames[i], "UNIT_THREAT_SITUATION_UPDATE")
            end
        else
            for i = 1, #frames do
                local f = frames[i]
                RegisterUnitEvent(f, "UNIT_THREAT_SITUATION_UPDATE", f.threatIndicator.feedbackUnit)
            end
        end
        muted = off
    end

    SyncThreatEvents()

    local watcher = CreateFrame("Frame")
    watcher:RegisterEvent("CVAR_UPDATE")
    watcher:RegisterEvent("VARIABLES_LOADED")
    watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
    watcher:SetScript("OnEvent", SyncThreatEvents)
end
