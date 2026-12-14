-- =============================================================================
-- UnitFrame.lua
-- =============================================================================

-- Cache global lookups
local hooksecurefunc = hooksecurefunc
local UnitPowerType  = UnitPowerType
local PowerBarColor  = PowerBarColor

-- Default status bar texture
local STATUSBAR_TEX = GetFileIDFromPath("Interface\\AddOns\\ClassicFrames\\textures\\UI-StatusBar")
local fallbackMana = PowerBarColor.MANA

local probe         = PetFrameManaBar or CreateFrame("StatusBar")
local SetBarTexture = probe.SetStatusBarTexture
local SetBarColor   = probe.SetStatusBarColor

local tBar        = TargetFrame.totFrame.ManaBar
local fBar        = FocusFrame.totFrame.ManaBar
local tOverlay    = tBar:CreateTexture()
local fOverlay    = fBar:CreateTexture()
local SetTexColor = tOverlay.SetVertexColor
local tR, tG, tB, fR, fG, fB
local tInfo, fInfo

do
    local fill = tBar:GetStatusBarTexture()
    tOverlay:SetDrawLayer(fill:GetDrawLayer())
    tOverlay:SetTexture(STATUSBAR_TEX)
    tOverlay:SetAllPoints(fill)
    tOverlay:AddMaskTexture(tBar.ManaBarMask)
    fill:SetAlpha(0)
end

do
    local fill = fBar:GetStatusBarTexture()
    fOverlay:SetDrawLayer(fill:GetDrawLayer())
    fOverlay:SetTexture(STATUSBAR_TEX)
    fOverlay:SetAllPoints(fill)
    fOverlay:AddMaskTexture(fBar.ManaBarMask)
    fill:SetAlpha(0)
end

hooksecurefunc("UnitFrameManaBar_UpdateType", function(manaBar)
    if manaBar == tBar then
        local info = PowerBarColor[manaBar.powerToken]
        if info then
            if info == tInfo then return end
            tInfo = info
            local r, g, b = info.r, info.g, info.b
            if r ~= tR or g ~= tG or b ~= tB then
                tR = r
                tG = g
                tB = b
                SetTexColor(tOverlay, r, g, b)
            end
            return
        end
        do
            local powerType, _, altR, altG, altB = UnitPowerType(manaBar.unit)
            if altR then
                if altR ~= tR or altG ~= tG or altB ~= tB then
                    tInfo = info
                    tR = altR
                    tG = altG
                    tB = altB
                    SetTexColor(tOverlay, altR, altG, altB)
                end
                return
            end
            info = PowerBarColor[powerType] or fallbackMana
        end
        local r, g, b = info.r, info.g, info.b
        if r ~= tR or g ~= tG or b ~= tB then
            tInfo = info
            tR = r
            tG = g
            tB = b
            SetTexColor(tOverlay, r, g, b)
        end
        return
    end

    if manaBar == fBar then
        local info = PowerBarColor[manaBar.powerToken]
        if info then
            if info == fInfo then return end
            fInfo = info
            local r, g, b = info.r, info.g, info.b
            if r ~= fR or g ~= fG or b ~= fB then
                fR = r
                fG = g
                fB = b
                SetTexColor(fOverlay, r, g, b)
            end
            return
        end
        do
            local powerType, _, altR, altG, altB = UnitPowerType(manaBar.unit)
            if altR then
                if altR ~= fR or altG ~= fG or altB ~= fB then
                    fInfo = info
                    fR = altR
                    fG = altG
                    fB = altB
                    SetTexColor(fOverlay, altR, altG, altB)
                end
                return
            end
            info = PowerBarColor[powerType] or fallbackMana
        end
        local r, g, b = info.r, info.g, info.b
        if r ~= fR or g ~= fG or b ~= fB then
            fInfo = info
            fR = r
            fG = g
            fB = b
            SetTexColor(fOverlay, r, g, b)
        end
        return
    end

    if not manaBar then return end

    SetBarTexture(manaBar, STATUSBAR_TEX)

    local info = PowerBarColor[manaBar.powerToken]
    if info then
        SetBarColor(manaBar, info.r, info.g, info.b)
    else
        local powerType, _, altR, altG, altB = UnitPowerType(manaBar.unit)
        if altR then
            SetBarColor(manaBar, altR, altG, altB)
        else
            info = PowerBarColor[powerType] or fallbackMana
            SetBarColor(manaBar, info.r, info.g, info.b)
        end
    end
end)
