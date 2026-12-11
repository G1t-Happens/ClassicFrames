-- =============================================================================
-- CompactRaidFrameManager.lua
-- =============================================================================

local mgr = CompactRaidFrameManager
if mgr then
    mgr:HookScript("OnShow", mgr.Hide)
    mgr:Hide()

    mgr:UnregisterEvent("UNIT_FLAGS")
    mgr:UnregisterEvent("PLAYER_FLAGS_CHANGED")
    mgr:UnregisterEvent("PLAYER_TARGET_CHANGED")
    mgr:UnregisterEvent("RAID_TARGET_UPDATE")
    mgr:UnregisterEvent("PARTY_LEADER_CHANGED")
    mgr:UnregisterEvent("PLAYER_DIFFICULTY_CHANGED")
    mgr:UnregisterEvent("PLAYER_ROLES_ASSIGNED")
    mgr:UnregisterEvent("CURRENT_SPELL_CAST_CHANGED")

    local display = mgr.displayFrame
    local assist  = display and display.everyoneIsAssistButton
    if assist then assist:UnregisterAllEvents() end
end

if PartyFrame then
    local muted

    hooksecurefunc(PartyFrame, "UpdatePartyFrames", function(self)
        local raidStyle = self:GetSettingValueBool(Enum.EditModeUnitFrameSetting.UseRaidStylePartyFrames)
        if not raidStyle and not muted then return end
        muted = raidStyle

        for frame in self.PartyMemberFramePool:EnumerateActive() do
            local mana = frame.ManaBar
            if raidStyle then
                mana:UnregisterEvent("UNIT_POWER_UPDATE")
                frame:UnregisterEvent("UNIT_FLAGS")
                frame:UnregisterEvent("UNIT_AURA")
                frame:UnregisterEvent("UNIT_HEAL_PREDICTION")
                frame:UnregisterEvent("UNIT_ABSORB_AMOUNT_CHANGED")
            else
                mana:RegisterUnitEvent("UNIT_POWER_UPDATE", mana.unit)
                frame:RegisterEvent("UNIT_FLAGS")
                frame:RegisterUnitEvent("UNIT_AURA", frame.unitToken, frame.petUnitToken)
                frame:RegisterUnitEvent("UNIT_HEAL_PREDICTION", frame.unit)
                frame:RegisterUnitEvent("UNIT_ABSORB_AMOUNT_CHANGED", frame.unit)
            end
        end
    end)
end
