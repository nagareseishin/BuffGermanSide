-- German Side 0.23.5. Change the initial CBT calculation only.
local G = rawget(_G, "germanSide")
if not (G and G.rollSkill and G.alliedSkillRoll and G.GROUPS and G.JOB_SKILL) then
    print("[Buff German Side] Missing German Side recruitment API. Check version and load order.")
    return
end
if G.buffGermanSide then return end
G.buffGermanSide = true

-- Relative to the standard US recruit. Classic's attackers keep their
-- special-unit adjustments on top of alliedSkillRoll (script_hardMode).
local bonus = { wehr=0, volks=0, vg=0, feld=0, luft=-1, jager=5, fj=5, ss=10, brand=12 }
local groupFor = {}
for _, group in ipairs(G.GROUPS) do
    -- Look up the actual range object, since some units share both endpoints.
    if group.skill then groupFor[group.skill] = group.id end
end

local roll = G.rollSkill
function G.rollSkill(range, job)
    if not (player and player.gameType == 1 and player.mnb2SubGame ~= 8 and G.active and G.active()) then
        return roll(range, job)
    end
    local id = (not range or range == G.PLAIN_SKILL) and "wehr" or groupFor[range]
    if bonus[id] == nil then return roll(range, job) end
    local skill = G.alliedSkillRoll() + bonus[id]
    local j = G.JOB_SKILL[job]
    if j and j.x then skill = math.floor(skill * j.x + 0.5) end
    if j and j.add then skill = skill + j.add end
    return math.max(1, skill)
end

-- Campaign uses a separate recruit template (normally 30 CBT). Its
-- enlistSquad checks gsGroup before applying the modifier once per recruit.
-- Leave the base recruit, existing saves, mission difficulty and XP alone.
local units = G.war and G.war.UNIT
if units then
    for id, delta in pairs(bonus) do
        local unit = units[id]
        if unit and unit.change then unit.skill = delta end
    end
end
print("[Buff German Side] US-equivalent recruitment CBT enabled.")
