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

local totOverlays = {}
local SetTexColor
do
    local tots = { TargetFrame.totFrame, FocusFrame.totFrame }
    for i = 1, #tots do
        local bar     = tots[i].ManaBar
        local fill    = bar:GetStatusBarTexture()
        local overlay = bar:CreateTexture()
        overlay:SetDrawLayer(fill:GetDrawLayer())
        overlay:SetTexture(STATUSBAR_TEX)
        overlay:SetAllPoints(fill)
        overlay:AddMaskTexture(bar.ManaBarMask)
        fill:SetAlpha(0)
        totOverlays[bar] = overlay
        SetTexColor = overlay.SetVertexColor
    end
end

hooksecurefunc("UnitFrameManaBar_UpdateType", function(manaBar)
    local overlay = totOverlays[manaBar]
    if overlay then
        local info = PowerBarColor[manaBar.powerToken]
        if info then
            SetTexColor(overlay, info.r, info.g, info.b)
        else
            local powerType, _, altR, altG, altB = UnitPowerType(manaBar.unit)
            if altR then
                SetTexColor(overlay, altR, altG, altB)
            else
                info = PowerBarColor[powerType] or fallbackMana
                SetTexColor(overlay, info.r, info.g, info.b)
            end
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
