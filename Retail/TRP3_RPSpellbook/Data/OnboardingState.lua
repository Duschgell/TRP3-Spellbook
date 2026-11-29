local _, addon = ...
addon.OnboardingState = {}
local state = addon.OnboardingState
local known = { spellbook = true, gameMasterPlayer = true, gameMaster = true, npc = true }
local RESET_REVISION = 1

local cachedSettings, cachedRecord
local function getRecord()
    local database = addon.Database and addon.Database.GetDB()
    if type(database) ~= "table" then return nil end
    if type(database.settings) ~= "table" then database.settings = {} end
    local settings = database.settings
    if settings ~= cachedSettings or settings.onboarding ~= cachedRecord then
        cachedRecord = addon.Schema.NormalizeOnboarding(settings)
        if cachedRecord.revision ~= RESET_REVISION then
            cachedRecord.completed, cachedRecord.progress, cachedRecord.checkpoints = {}, {}, {}
            cachedRecord.revision = RESET_REVISION
        end
        cachedSettings = settings
    end
    return cachedRecord
end

function state.IsComplete(id)
    if not known[id] then return false end
    local saved = getRecord()
    return saved ~= nil and saved.completed[id] == true
end

function state.GetProgress(id)
    local saved = known[id] and getRecord()
    if saved then return saved.progress[id], saved.checkpoints[id] end
end

function state.SetProgress(id, step, checkpoint)
    if not known[id] or type(step) ~= "string" or #step > 64 or not step:match("^[%w_]+$") then return false end
    if checkpoint ~= nil and type(checkpoint) ~= "table" then return false end
    local saved = getRecord()
    if not saved then return false end
    saved.progress[id], saved.checkpoints[id] = step, checkpoint
    return true
end

function state.Complete(id)
    if not known[id] then return false end
    local saved = getRecord()
    if not saved then return false end
    saved.completed[id], saved.progress[id], saved.checkpoints[id] = true, nil, nil
    return true
end
