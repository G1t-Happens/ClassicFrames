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
