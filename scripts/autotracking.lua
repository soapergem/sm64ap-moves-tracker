-- Archipelago auto-tracking for the SM64 moves.
--
-- AP tells the tracker which *items* you've received; we map each move item
-- to its tracker code and flip the icon to "discovered". No game-memory reading
-- is involved -- PopTracker handles the server connection, this just reacts.

local ALL_CODES = {
    "double_jump", "triple_jump", "long_jump", "backflip", "side_flip",
    "wall_kick", "dive", "ground_pound", "kick", "climb", "ledge_grab",
}

-- normalise a name so "Triple Jump" / "triple jump" / "TripleJump" all match
local function norm(s)
    return (tostring(s):lower():gsub("[^%a%d]", ""))
end

-- map: normalised AP item name -> tracker code.
-- Aliases are included in case your AP world spells a move differently.
local NAME_TO_CODE = {}
local function alias(code, ...)
    for _, n in ipairs({...}) do NAME_TO_CODE[norm(n)] = code end
end
alias("double_jump",  "Double Jump")
alias("triple_jump",  "Triple Jump")
alias("long_jump",    "Long Jump")
alias("backflip",     "Backflip", "Back Flip", "Backward Somersault")
alias("side_flip",    "Side Flip", "Side Somersault", "Sideflip")
alias("wall_kick",    "Wall Kick", "Wall Jump", "Wallkick")
alias("dive",         "Dive")
alias("ground_pound", "Ground Pound", "Groundpound")
alias("kick",         "Kick")
alias("climb",        "Climb", "Climbing")
alias("ledge_grab",   "Ledge Grab", "Ledgegrab", "Grab Ledge")

local function setMove(code, active)
    local obj = Tracker:FindObjectForCode(code)
    if obj then
        obj.Active = active and true or false
    else
        print("SM64 Moves Tracker: no tracker item for code '" .. code .. "'")
    end
end

-- Called when AP (re)connects / clears state. Reset, then AP replays items.
function onClear(slot_data)
    for _, code in ipairs(ALL_CODES) do
        setMove(code, false)
    end
end

-- Called for each received item (including the backlog on connect).
function onItem(index, item_id, item_name, player_number)
    local code = NAME_TO_CODE[norm(item_name)]
    if code then
        setMove(code, true)
    else
        -- Not one of our moves: log it so you can add the exact name above.
        print("SM64 Moves Tracker: unmapped item '" .. tostring(item_name) ..
              "' (id " .. tostring(item_id) .. ")")
    end
end

Archipelago:AddClearHandler("sm64 moves clear", onClear)
Archipelago:AddItemHandler("sm64 moves item", onItem)
