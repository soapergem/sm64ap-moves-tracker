-- Auto-run by PopTracker when the pack loads.
-- PopTracker does NOT use manifest's loadItems/loadLayout (those are EmoTracker
-- fields); items and layouts must be loaded explicitly here.
Tracker:AddItems("items/moves.json")
Tracker:AddLayouts("layouts/layout.json")

if Archipelago then          -- present in PopTracker (not in EmoTracker)
    ScriptHost:LoadScript("scripts/autotracking.lua")
else
    print("SM64 Moves Tracker: no Archipelago interface; manual tracking only.")
end
