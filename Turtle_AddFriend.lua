UnitPopupButtons["UNITFRAME_ADD_FRIEND"] = {
    text = ADD_FRIEND,
    dist = 0,
}

local targetMenus = {
    "PLAYER",
    "TARGET",
    "PARTY",
    "RAID_PLAYER",
    "RAID",
    "FRIEND",
}

local function InsertButtonIntoMenu(menu)
    local t = UnitPopupMenus[menu]
    if not t then return end

    -- already added?
    for _, v in ipairs(t) do
        if v == "UNITFRAME_ADD_FRIEND" then
            return
        end
    end
    
    local cancelIndex
    for i, v in ipairs(t) do
        if v == "CANCEL" then
            cancelIndex = i
            break
        end
    end

    if cancelIndex then
        table.insert(t, cancelIndex, "UNITFRAME_ADD_FRIEND")
    else
        table.insert(t, "UNITFRAME_ADD_FRIEND")
    end
end

local function SetupMenus()
    for _, menu in ipairs(targetMenus) do
        InsertButtonIntoMenu(menu)
    end
end

local function GetCurrentDropdown()
    local frame = UIDROPDOWNMENU_INIT_MENU or UIDROPDOWNMENU_OPEN_MENU
    if type(frame) == "string" then
        frame = _G[frame]
    end
    return frame
end

local function CleanName(raw)
    if type(raw) ~= "string" then
        return nil
    end

    if raw == "" then
        return nil
    end

    -- Remove color coding
    raw = string.gsub(raw, "|c%x%x%x%x%x%x%x%x", "")
    raw = string.gsub(raw, "|r", "")

    
    raw = string.gsub(raw, "^%s+", "")
    raw = string.gsub(raw, "%s+$", "")

    
    local start, finish, last = string.find(raw, "([^%s]+)%s*$")
    if last then
        raw = last
    end

    if raw == "" then
        return nil
    end

    return raw
end



local function GetNameFromDropdown(dropdown)
    if not dropdown then return nil end

    local name

    
    if dropdown.unit and UnitExists(dropdown.unit) and UnitIsPlayer(dropdown.unit)
       and not UnitIsUnit(dropdown.unit, "player") then
        name = UnitName(dropdown.unit)
    end

    
    if (not name or name == "") and dropdown.name then
        name = dropdown.name
    end

    name = CleanName(name)
    return name
end

local function AddMenuUnitToFriends()
    local dropdown = GetCurrentDropdown()
    local name = GetNameFromDropdown(dropdown)

    if not name then
        if DEFAULT_CHAT_FRAME then
            DEFAULT_CHAT_FRAME:AddMessage("|cffff6666[UnitFrameAddFriend]|r couldn't determine that player's name.")
        end
        return
    end

    -- Avoid spamming if they're already listed.
    local num = GetNumFriends()
    if num and num > 0 then
        for i = 1, num do
            local friendName = GetFriendInfo(i)
            if friendName == name then
                if DEFAULT_CHAT_FRAME then
                    DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99[UnitFrameAddFriend]|r "..name.." is already on your friends list.")
                end
                return
            end
        end
    end

    AddFriend(name)


    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99[UnitFrameAddFriend]|r "..name.." added to friends.")

    end
end

local hookedFunctions = {}

-- Lightweight hook helper 
local function SafeHook(funcName, handler)
    if hookedFunctions[funcName] then
        return
    end

    if type(hooksecurefunc) == "function" then
        hooksecurefunc(funcName, handler)
        hookedFunctions[funcName] = true
        return
    end

    local orig = _G[funcName]
    if type(orig) ~= "function" then
        return
    end

    _G[funcName] = function(a1, a2, a3, a4, a5)
        orig(a1, a2, a3, a4, a5)
        handler(a1, a2, a3, a4, a5)
    end

    hookedFunctions[funcName] = true
end



local function SetupHooks()
    SetupMenus()

    
    SafeHook("UnitPopup_ShowMenu", function()
        SetupMenus()
    end)

  

SafeHook("UnitPopup_OnClick", function()
    if not (type(this) == "table" and this.value == "UNITFRAME_ADD_FRIEND") then
        return
    end

    AddMenuUnitToFriends()
end)
end

SetupHooks()

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
    SetupHooks()
end)
