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
    local applied
    local f1, f2, f3, f4, u1, u2, u3, u4
    local setting = Enum.EditModeUnitFrameSetting.UseRaidStylePartyFrames

    hooksecurefunc(PartyFrame, "InitializePartyMemberFrames", function()
        applied = nil
    end)

    hooksecurefunc(PartyFrame, "UpdatePartyFrames", function(self)
        local raidStyle
        do
            local s = self.settingMap
            s = s and s[setting]
            raidStyle = (s and (s.displayValue or s.value)) == 1
        end
        if raidStyle == applied then
            if f4 then
                local unit = f1.unit
                if unit ~= u1 then
                    u1 = unit
                    f1.ManaBar:UnregisterEvent("UNIT_POWER_UPDATE")
                    f1:UnregisterEvent("UNIT_HEAL_PREDICTION")
                    f1:UnregisterEvent("UNIT_ABSORB_AMOUNT_CHANGED")
                end
                unit = f2.unit
                if unit ~= u2 then
                    u2 = unit
                    f2.ManaBar:UnregisterEvent("UNIT_POWER_UPDATE")
                    f2:UnregisterEvent("UNIT_HEAL_PREDICTION")
                    f2:UnregisterEvent("UNIT_ABSORB_AMOUNT_CHANGED")
                end
                unit = f3.unit
                if unit ~= u3 then
                    u3 = unit
                    f3.ManaBar:UnregisterEvent("UNIT_POWER_UPDATE")
                    f3:UnregisterEvent("UNIT_HEAL_PREDICTION")
                    f3:UnregisterEvent("UNIT_ABSORB_AMOUNT_CHANGED")
                end
                unit = f4.unit
                if unit ~= u4 then
                    u4 = unit
                    f4.ManaBar:UnregisterEvent("UNIT_POWER_UPDATE")
                    f4:UnregisterEvent("UNIT_HEAL_PREDICTION")
                    f4:UnregisterEvent("UNIT_ABSORB_AMOUNT_CHANGED")
                end
            end
            return
        end

        if not raidStyle and not muted then
            for frame in self.PartyMemberFramePool:EnumerateActive() do
                local pet = frame.PetFrame
                frame:UnregisterEvent("UNIT_THREAT_SITUATION_UPDATE")
                frame:RegisterUnitEvent("UNIT_THREAT_SITUATION_UPDATE", frame.threatIndicator.feedbackUnit)
                pet:UnregisterEvent("UNIT_THREAT_SITUATION_UPDATE")
                pet:RegisterUnitEvent("UNIT_THREAT_SITUATION_UPDATE", pet.threatIndicator.feedbackUnit)
            end
            applied = false
            return
        end
        muted = raidStyle
        applied = raidStyle
        f4 = nil
        local n = 0

        for frame in self.PartyMemberFramePool:EnumerateActive() do
            local mana = frame.ManaBar
            if raidStyle then
                n = n + 1
                if n == 1 then
                    f1, u1 = frame, frame.unit
                elseif n == 2 then
                    f2, u2 = frame, frame.unit
                elseif n == 3 then
                    f3, u3 = frame, frame.unit
                elseif n == 4 then
                    f4, u4 = frame, frame.unit
                end
                mana:UnregisterEvent("UNIT_POWER_UPDATE")
                frame:UnregisterEvent("UNIT_FLAGS")
                frame:UnregisterEvent("UNIT_AURA")
                frame:UnregisterEvent("UNIT_HEAL_PREDICTION")
                frame:UnregisterEvent("UNIT_ABSORB_AMOUNT_CHANGED")
                frame:UnregisterEvent("UNIT_THREAT_SITUATION_UPDATE")
                frame.PetFrame:UnregisterEvent("UNIT_THREAT_SITUATION_UPDATE")
            else
                mana:RegisterUnitEvent("UNIT_POWER_UPDATE", mana.unit)
                frame:RegisterEvent("UNIT_FLAGS")
                frame:RegisterUnitEvent("UNIT_AURA", frame.unitToken, frame.petUnitToken)
                frame:RegisterUnitEvent("UNIT_HEAL_PREDICTION", frame.unit)
                frame:RegisterUnitEvent("UNIT_ABSORB_AMOUNT_CHANGED", frame.unit)
                local pet = frame.PetFrame
                frame:UnregisterEvent("UNIT_THREAT_SITUATION_UPDATE")
                frame:RegisterUnitEvent("UNIT_THREAT_SITUATION_UPDATE", frame.threatIndicator.feedbackUnit)
                pet:UnregisterEvent("UNIT_THREAT_SITUATION_UPDATE")
                pet:RegisterUnitEvent("UNIT_THREAT_SITUATION_UPDATE", pet.threatIndicator.feedbackUnit)
            end
        end
    end)
end
