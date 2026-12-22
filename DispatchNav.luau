-- Dispatch Life 4.3.0 / optional navigation for VISE 0.9.1, story free roam only.
-- Install this file in scripts/ with vise-luau.asi and scripts/lib/world_nav.luau.
-- Hold F6 and tap a digit on the number row. Pick up the shift on foot with Y
-- or D-pad Right. F4 still belongs to Dispatch Life. No shift or save is edited.
-- F6 + 1 taxi, 2 pizza, 3 mail, 4 truck, 5 car delivery, 9 next, 0 clear.
-- Для маршрута удерживайте F6 и нажмите цифру. Для начала смены подойдите пешком.
-- F6 + 1 такси, 2 пицца, 3 почта, 4 груз, 5 перегон, 9 другой адрес, 0 сброс.

local Nav = require("world_nav")
local tracker = Nav.BlipTracker.new()
local SLOT = 37 -- dedicated non-player GPS slot, change if another script uses it
local ARRIVAL = 6
local labels = {"Taxi / Такси", "Pizza / Пицца", "Mail / Почта", "Truck / Груз", "Cars / Перегон"}
-- Street entrances. Distances are measured in the XY plane, not by road.
local stops = {
    {
        {"VCIA Central Terminal", -2337.45, -763.49, 10.1},
        {"Banner Hotel & Spa", -734.61, -461.9, 3.7},
        {"The High Life Hotel", 1963.64, -270.38, 8.1},
        {"Boardwalk Hotel", 1915.8, 574.8, 3.5},
    },
    {
        {"Pizza Pete", -602.74, 672.64, 3.14},
        {"Homeslice - West Ocean Beach", 1420.06, 1271.78, 3.01},
        {"Homeslice - Ocean Beach", 1727.49, 1048.31, 4.88},
        {"Marzoli Italian Cafe", 1677.28, 1314.45, 3.07},
        {"Chez Lovelie Restaurant", -1255.33, 1186.26, 4.98},
        {"Perkins Deli", -393.34, 1540.2, 3.05},
        {"Kowaachobee Cafe & Bar", -1050.43, 1597.43, 4.61},
        {"Promenade Bistro", 1742.41, 545.29, 4.15},
        {"Grassrivers Cafe & Deli", -2658.76, -4725.68, 2.7},
        {"Carla's Pantry", -4868.99, -3427.09, 7.26},
        {"Lola's Cantina", -3194.8, 4269.07, 28.39},
    },
    {
        {"Vice City Hall", -971.54, -2165.63, 3.7},
        {"Goliath Global", -4803.49, -307.97, 3.1},
        {"Grassrivers Center", -2531.32, -4598.61, 2.7},
        {"Sixth & Harper Shopping Mall", 1564.53, 216.9, 3.1},
    },
    {
        {"Waste Services (Vehicle Fence)", -2374.6, 2514.8, 11.1},
        {"Watkins Auto Parts", -6450.79, 3273.36, 4.5},
        {"Buddy's Auto Scrap", -2502.01, 606.79, 4.04},
        {"Wyman's Auto Salvage", -5982.31, -177.12, 3.62},
    },
    {
        {"Rideout Customs", -863.61, 964.4, 4.31},
        {"Vice Auto Customs", -1621.2, 412.14, 3.5},
        {"Euroform Automotive", -1166.26, -135.32, 2.0},
        {"Capri Classic", -6637.52, -148.55, 11.07},
    },
}

local active, held, message, remaining = nil, false, "", 0
local elapsed, lost = 0, 0
local lastJob, lastIndex
local function notice(text)
    message, remaining = text, 5
    vise.log("DispatchNav: " .. text)
end

local function clear()
    tracker:cleanup()
    active, elapsed, lost = nil, 0, 0
end

local function nearest(job, x, y)
    local best, distance = 1, math.huge
    for i, place in ipairs(stops[job]) do
        local d = Nav.dist2d(x, y, place[2], place[3])
        if d < distance then best, distance = i, d end
    end
    return best
end

local function route(job, nextStop)
    local ready, x, y, z = Nav.player_coords()
    if not ready then
        notice("Waiting for player / Дождитесь загрузки персонажа")
        return
    end
    local places = stops[job]
    local index = nextStop or nearest(job, x, y)
    local target = places[index]
    lastJob, lastIndex = job, index
    clear()
    local d = Nav.dist2d(x, y, target[2], target[3])
    if d <= ARRIVAL and math.abs(z - target[4]) <= 5 then
        notice(target[1] .. "  |  On foot / Пешком: Y / D-pad Right")
        return
    end
    local pin = tracker:add_coord_blip(target[2], target[3], target[4],
        {color = Nav.COLORS.OBJECTIVE, scale = 1.0})
    local gps = tracker:start_gps_route(SLOT, target[2], target[3], target[4],
        {color = Nav.COLORS.OBJECTIVE})
    if not pin and not gps then
        notice("GPS unavailable / Проверьте vise.log")
        return
    end
    -- Keep the map uncluttered until a job is selected. White pins are alternatives.
    if pin then
        for i, place in ipairs(places) do
            if i ~= index then
                tracker:add_coord_blip(place[2], place[3], place[4],
                    {color = Nav.COLORS.WHITE, scale = 0.65})
            end
        end
    end
    active = {job = job, index = index, place = target, distance = d}
    notice(string.format("%s  |  %s  |  GPS %s  |  Pins %d", labels[job], target[1],
        gps and "requested" or "unavailable", tracker:count()))
end

local function pollKeys()
    held = vise.input.is_down(0x75) -- F6
    if not held then return end
    if vise.input.just_pressed(0x30) then
        clear()
        lastJob, lastIndex = nil, nil
        notice("Route cleared / Маршрут снят")
        return
    end
    for job = 1, #stops do
        if vise.input.just_pressed(0x30 + job) then
            route(job)
            return
        end
    end
    if lastJob and vise.input.just_pressed(0x39) then
        route(lastJob, lastIndex % #stops[lastJob] + 1)
    end
end

vise.on_tick(function(dt)
    tracker:tick()
    remaining = math.max(0, remaining - dt)
    pollKeys()
    if not active then return end
    elapsed += dt
    if elapsed < 0.25 then return end
    elapsed = 0
    local ok, x, y, z = Nav.player_coords()
    if not ok then
        lost += 1
        if lost >= 8 then clear() end
        return
    end
    lost = 0
    local p = active.place
    active.distance = Nav.dist2d(x, y, p[2], p[3])
    if active.distance <= ARRIVAL and math.abs(z - p[4]) <= 5 then
        clear()
        notice(p[1] .. "  |  On foot / Пешком: Y / D-pad Right")
    end
end)

-- The native map works even on a runner that does not render Luau HUD callbacks.
if vise.ui and vise.ui.on_hud then
    vise.ui.on_hud(function()
        if not held and remaining <= 0 and not active then return end
        local title = "Dispatch Life   /   F6"
        local hint = message
        if held then
            title = "F6  +  1 Taxi    2 Pizza    3 Mail    4 Truck    5 Cars"
            hint = "1 Такси   2 Пицца   3 Почта   4 Груз   5 Перегон    |    9 Next    0 Clear"
        elseif active then
            title = string.format("%s   /   %s   /   %.0f m", labels[active.job],
                active.place[1], active.distance)
            hint = "F6 + 9 другой адрес    F6 + 0 снять    |    Пешком: Y / D-pad Right"
        end
        vise.ui.draw_rect(24, 110, 560, 62, 0.04, 0.055, 0.095, 0.91, 6)
        vise.ui.draw_text(38, 120, title, 1, 0.7, 0.84, 1)
        vise.ui.draw_text(38, 144, hint, 0.95, 0.96, 1, 1)
    end)
end
vise.log("DispatchNav: ready. Hold F6 and press 1-5 for a job, 9 for next, 0 to clear.")
