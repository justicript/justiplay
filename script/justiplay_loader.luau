-- justiplay loader — auto-detect the game and load the matching justiplay script.
-- Plain readable router (not obfuscated by design). Runs from any executor.

-- Immediate singleton loading overlay (auto-dismissed by Router.CreateWindow, legacy ScreenGui watcher, or 35s safety timeout)
local setLoadingStatus
do
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    if type(env.__JUSTIPLAY_DISMISS_LOADING) == "function" then
        pcall(env.__JUSTIPLAY_DISMISS_LOADING)
    end
    local prevGui = rawget(env, "__JUSTIPLAY_LOADING_GUI")
    if typeof(prevGui) == "Instance" then
        pcall(function()
            prevGui.Enabled = false
            prevGui:Destroy()
        end)
    end
    env.__JUSTIPLAY_LOADING_GUI = nil

    local TweenService = game:GetService("TweenService")
    local CoreGui = game:GetService("CoreGui")
    local Players = game:GetService("Players")

    local splashAlive = true
    local splashToken = (tonumber(rawget(env, "__JUSTIPLAY_LOADING_TOKEN")) or 0) + 1
    env.__JUSTIPLAY_LOADING_TOKEN = splashToken

    local gui = Instance.new("ScreenGui")
    gui.Name = "__JUSTIPLAY_LOADING_GUI"
    gui.DisplayOrder = 2147483647
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local parented = false
    if typeof(gethui) == "function" then
        local okH, hui = pcall(gethui)
        if okH and typeof(hui) == "Instance" then
            local okP = pcall(function() gui.Parent = hui end)
            if okP and gui.Parent then parented = true end
        end
    end
    if not parented then
        local okC = pcall(function() gui.Parent = CoreGui end)
        if okC and gui.Parent then parented = true end
    end
    if not parented then
        local lp = Players.LocalPlayer
        local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
        if pg then
            pcall(function() gui.Parent = pg end)
        end
    end

    local card = Instance.new("Frame")
    card.Name = "Card"
    card.Size = UDim2.fromOffset(290, 74)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.BackgroundColor3 = Color3.fromRGB(17, 18, 22)
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(45, 48, 58)
    stroke.Thickness = 1
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = card

    local topAccent = Instance.new("Frame")
    topAccent.Name = "AccentBar"
    topAccent.Size = UDim2.new(1, 0, 0, 2)
    topAccent.Position = UDim2.fromOffset(0, 0)
    topAccent.BackgroundColor3 = Color3.fromRGB(255, 42, 42)
    topAccent.BorderSizePixel = 0
    topAccent.Parent = card

    local title = Instance.new("TextLabel")
    title.Name = "Brand"
    title.Size = UDim2.new(1, -24, 0, 30)
    title.Position = UDim2.fromOffset(12, 10)
    title.BackgroundTransparency = 1
    title.RichText = true
    title.Text = '<font color="#FFFFFF">justi</font><font color="#FF2A2A">play</font>'
    title.Font = Enum.Font.Kalam
    title.TextSize = 26
    title.TextXAlignment = Enum.TextXAlignment.Center
    title.TextYAlignment = Enum.TextYAlignment.Center
    title.Parent = card

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "Status"
    statusLabel.Size = UDim2.new(1, -24, 0, 18)
    statusLabel.Position = UDim2.fromOffset(12, 42)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Loading script..."
    statusLabel.Font = Enum.Font.GothamMedium
    statusLabel.TextSize = 13
    statusLabel.TextColor3 = Color3.fromRGB(185, 190, 205)
    statusLabel.TextXAlignment = Enum.TextXAlignment.Center
    statusLabel.TextYAlignment = Enum.TextYAlignment.Center
    statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
    statusLabel.Parent = card

    local track = Instance.new("Frame")
    track.Name = "ProgressTrack"
    track.Size = UDim2.new(1, -28, 0, 2)
    track.Position = UDim2.new(0, 14, 1, -7)
    track.BackgroundColor3 = Color3.fromRGB(34, 37, 46)
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.Parent = card

    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = track

    local fill = Instance.new("Frame")
    fill.Name = "ProgressFill"
    fill.Size = UDim2.new(0.35, 0, 1, 0)
    fill.Position = UDim2.fromScale(-0.35, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 42, 42)
    fill.BorderSizePixel = 0
    fill.Parent = track

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    env.__JUSTIPLAY_LOADING_GUI = gui

    local activeTween = nil
    local childConns = {}
    task.spawn(function()
        while splashAlive and gui.Parent and rawget(env, "__JUSTIPLAY_LOADING_TOKEN") == splashToken do
            fill.Position = UDim2.fromScale(-0.35, 0)
            local okT, tw = pcall(function()
                return TweenService:Create(
                    fill,
                    TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    { Position = UDim2.fromScale(1.0, 0) }
                )
            end)
            if okT and tw then
                activeTween = tw
                tw:Play()
                tw.Completed:Wait()
            else
                task.wait(0.25)
            end
        end
    end)

    setLoadingStatus = function(msg)
        if splashAlive and statusLabel and statusLabel.Parent then
            pcall(function()
                statusLabel.Text = tostring(msg or "")
            end)
        end
    end
    env.__JUSTIPLAY_SET_LOADING_STATUS = setLoadingStatus

    env.__JUSTIPLAY_DISMISS_LOADING = function()
        if not splashAlive then return end
        splashAlive = false
        for i = #childConns, 1, -1 do
            pcall(function() childConns[i]:Disconnect() end)
            childConns[i] = nil
        end
        if activeTween then
            pcall(function() activeTween:Cancel() end)
            activeTween = nil
        end
        if rawget(env, "__JUSTIPLAY_LOADING_GUI") == gui then
            env.__JUSTIPLAY_LOADING_GUI = nil
        end
        if typeof(gui) == "Instance" and gui.Parent then
            pcall(function()
                gui.Enabled = false
                gui:Destroy()
            end)
        end
    end

    -- Auto-dismiss if a legacy (non-router) script opens its own ScreenGui
    local watchRoots = { CoreGui }
    if typeof(gethui) == "function" then
        local okH, hui = pcall(gethui)
        if okH and typeof(hui) == "Instance" and hui ~= CoreGui then
            table.insert(watchRoots, hui)
        end
    end
    for _, root in ipairs(watchRoots) do
        local okC, conn = pcall(function()
            return root.ChildAdded:Connect(function(child)
                if not splashAlive or child == gui or not child:IsA("ScreenGui") then return end
                local n = tostring(child.Name)
                if n == "__JUSTIPLAY_LOADING_GUI" or n == "JustiplayCursorOverlay" then return end
                if child:GetAttribute("__justiplayOwned") == true
                    or n:find("WindUI", 1, true)
                    or n:find("Rayfield", 1, true)
                    or n:find("Obsidian", 1, true)
                    or n:find("Linoria", 1, true)
                    or n:find("JUSTIPLAY", 1, true) then
                    task.delay(0.25, function()
                        if splashAlive and rawget(env, "__JUSTIPLAY_LOADING_TOKEN") == splashToken then
                            if type(env.__JUSTIPLAY_DISMISS_LOADING) == "function" then
                                pcall(env.__JUSTIPLAY_DISMISS_LOADING)
                            end
                        end
                    end)
                end
            end)
        end)
        if okC and conn then
            table.insert(childConns, conn)
        end
    end

    task.delay(35, function()
        if splashAlive and rawget(env, "__JUSTIPLAY_LOADING_TOKEN") == splashToken then
            if type(setLoadingStatus) == "function" then
                setLoadingStatus("Loading timed out — re-run script")
            end
            task.delay(2.5, function()
                if splashAlive and rawget(env, "__JUSTIPLAY_LOADING_TOKEN") == splashToken then
                    if type(env.__JUSTIPLAY_DISMISS_LOADING) == "function" then
                        pcall(env.__JUSTIPLAY_DISMISS_LOADING)
                    end
                end
            end)
        end
    end)
end

-- Wait (bounded) if executed before the game finishes loading, while splash already gives feedback
if not game:IsLoaded() then
    if type(setLoadingStatus) == "function" then
        setLoadingStatus("Waiting for game...")
    end
    local loadDeadline = os.clock() + 20
    while not game:IsLoaded() and os.clock() < loadDeadline do
        task.wait(0.1)
    end
end

-- Clear single-instance guard keys so re-executing in the same session re-opens the UI
pcall(function()
    if typeof(getgenv) == "function" then
        for k in pairs(getgenv()) do
            if type(k) == "string" and k:find("^__HHG_") then
                getgenv()[k] = nil
            end
        end
    end
end)

-- Pre-bind game module upvalues if needed
pcall(function()
    local RS = game:GetService("ReplicatedStorage")
    local sl = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Shared") and RS.Modules.Shared:FindFirstChild("SwordLevels")
    local ss = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Shared") and RS.Modules.Shared:FindFirstChild("SwordStats")
    if sl and ss and type(debug) == "table" and type(debug.setupvalue) == "function" then
        local slMod = require(sl)
        local ssMod = require(ss)
        if type(slMod) == "table" then
            if type(slMod.MoneyPrice) == "function" then debug.setupvalue(slMod.MoneyPrice, 1, ssMod) end
            if type(slMod.StatRank) == "function" then debug.setupvalue(slMod.StatRank, 1, ssMod) end
        end
    end
end)

local BASE_GITHUB = "https://raw.githubusercontent.com/justicript/justiplay/main/script/"
local BASE_JSDELIVR = "https://cdn.jsdelivr.net/gh/justicript/justiplay@main/script/"
local BASE_CDN = "https://justiplay-cdn.sigmundprivate.workers.dev/script/"
local BASES = {
    BASE_GITHUB,
    BASE_JSDELIVR,
    BASE_CDN,
}
local WINDUI_URLS = {
    "https://raw.githubusercontent.com/justicript/justiplay/main/vendor/windui.lua",
    "https://cdn.jsdelivr.net/gh/justicript/justiplay@main/vendor/windui.lua",
    "https://justiplay-cdn.sigmundprivate.workers.dev/vendor/windui.lua",
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
}
do
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    local override = rawget(env, "__JUSTIPLAY_BASES")
    if type(override) == "table" and #override > 0 then
        BASES = override
    end
end
local BASE = BASES[1]

-- UI Router config: flip `provider` here (e.g. "WindUI" or a new adapter) to switch ALL migrated scripts!
pcall(function()
    if typeof(getgenv) == "function" then
        local routerUrl = BASE .. "justiplay_ui_router.obf.luau"
        if rawget(getgenv(), "__JUSTIPLAY_UI_ROUTER_URL") ~= routerUrl then
            getgenv().__JUSTIPLAY_UI_ROUTER_MOD = nil
            getgenv().__JUSTIPLAY_UI_ROUTER_URL = routerUrl
        end
        local function urlsFor(rel)
            local out = {}
            for _, b in ipairs(BASES) do
                table.insert(out, b .. rel)
            end
            return out
        end
        getgenv().__JUSTIPLAY_UI_CONFIG = {
            provider = "WindUI",
            fallbackProvider = "Rayfield",
            theme = "Dark",
            routerUrl = routerUrl,
            routerUrls = urlsFor("justiplay_ui_router.obf.luau"),
            winduiUrls = WINDUI_URLS,
            adapters = {
                WindUI   = BASE .. "ui_adapter_windui.obf.luau",
                Rayfield = BASE .. "ui_adapter_rayfield.obf.luau",
            },
            adapterFallbacks = {
                WindUI   = urlsFor("ui_adapter_windui.obf.luau"),
                Rayfield = urlsFor("ui_adapter_rayfield.obf.luau"),
            },
        }
    end
end)

local games = {
    [106920577206536] = "quietplace_deadzone_esp.obf.luau",      -- A Quiet Place: Deadzone
    [74715051081844]  = "cafe_dishwasher.obf.luau",              -- Cafe
    [128736949265057] = "gakuran_auto_defense.obf.luau",         -- (学乱) Gakuran
    [89907728898683]  = "garden_cleaner_autofarm.obf.luau",      -- Garden Cleaner Evolution
    [79537026564122]  = "heavenly_cultivation_autofarm.obf.luau", -- Heavenly Cultivation RNG
    [128784467030899] = "merge_nuke_autogui.obf.luau",           -- Merge a Nuke!
    [93028168925975]  = "myflowershop_autofarm.obf.luau",        -- My Flower Shop
    [135741623561779] = "backroomsscripthohohub.obf.luau",       -- The Backrooms
    [136848130917777] = "compshop_obsidian.obf.luau", -- Compshop
    [120491560796071] = "hohohub-truck.obf.luau",                -- [NEW] Load The Truck!
    [83038462357724] = "dig_and_clean_autofarm.obf.luau",        -- Dig & Clean
    [116497287371701] = "karinderya_autofarm.obf.luau",          -- [2H] Karinderya!
    [101670277171204] = "automate_restaurant_hub.obf.luau",        -- Automate a Restaurant
    [108628039999641] = "farmhouse_hub.obf.luau",        -- Chapter 1 FARMHOUSE
    [96179204081384] = "cultivation_evermortal_hub.obf.luau",        -- Cultivation Evermortal
    [115915240028498] = "iheardittoo_esp.obf.luau",        -- I Heard It Too Remastered
    [124293095895786] = "cheese_pull_collab_accept.obf.luau",        -- Stream A Cheese Pull
    [118607766743302] = "vaporwave_upgrade_tree_autofarm.obf.luau",        -- Vaporwave Upgrade Tree
    [139186643787547] = "dropshipping_obsidian.obf.luau",        -- Dropshipping Tycoon
    [102255204927572] = "pull_a_sword_autofarm.obf.luau",        -- [MIDAS] Pull A Sword
    [125866884667103] = "sell_a_million_sushi_autofarm.obf.luau",        -- Sell a Million Sushi
    [104178853788462] = "sari_sari_store.obf.luau",              -- Run a Sari-Sari Store!
    [88188124447968] = "december/roburbia_autofarm.obf.luau", -- [⛄] Roburbia [WINTER UPDATE]
    [93898234979111] = "net_a_fish_autofarm.obf.luau",        -- Net a Fish
    [8304191830] = "anime_adventures_autofarm.obf.luau",        -- Anime Adventures
    [107573139811370] = "anime_crusaders_x_autofarm.obf.luau",        -- Anime Crusaders X
    [78515283254292] = "animal_hospital_anomaly_autofarm.obf.luau",        -- Animal Hospital (Anomaly)
    [104522435597696] = "animal_hospital_anomaly_autofarm.obf.luau",        -- Animal Hospital (Anomaly)
    [120413462077800] = "steal_with_spider_arms_autofarm.obf.luau",        -- Steal with Spider Arms
    [112669139957148] = "thrift_empire_autofarm.obf.luau",        -- Thrift Empire
    [132183479688792] = "fixing_rojek_simulator_autofarm.obf.luau",        -- [FIXING] Rojek Simulator 🛵
    [128223803884544] = "my_kpop_shop_autofarm.obf.luau",        -- My KPOP Shop
    [127888232241302] = "anime_pixel_legends_autofarm.obf.luau",        -- Anime Pixel Legends
    [111880846218408] = "run_a_dry_cleaner_autofarm.obf.luau",        -- Run a Dry Cleaner!
    [86473586185495] = "december/chop_a_tree_and_grow_an_egg_autofarm.obf.luau",        -- Chop a Tree and Grow an Egg
}

local universes = {
    [3183403065] = "anime_adventures_autofarm.obf.luau",        -- Anime Adventures (all sub-places)
    [7660436108] = "anime_crusaders_x_autofarm.obf.luau",        -- Anime Crusaders X (all sub-places)
    [10148749921] = "animal_hospital_anomaly_autofarm.obf.luau",        -- Animal Hospital (Anomaly) (all sub-places)
    [10776408857] = "steal_with_spider_arms_autofarm.obf.luau",        -- Steal with Spider Arms (all sub-places)
    [10126644530] = "sari_sari_store.obf.luau",        -- [🛒] Run a Sari-Sari Store! (all sub-places)
    [10323282681] = "december/roburbia_autofarm.obf.luau",        -- [🛒] Roburbia [GROCERY] (all sub-places)
    [10772223560] = "thrift_empire_autofarm.obf.luau",        -- Thrift Empire (all sub-places)
    [10772459222] = "my_kpop_shop_autofarm.obf.luau",        -- My KPOP Shop (all sub-places)
    [10773797495] = "fixing_rojek_simulator_autofarm.obf.luau",        -- [FIXING] Rojek Simulator 🛵 (all sub-places)
    [10774649708] = "december/chop_a_tree_and_grow_an_egg_autofarm.obf.luau",        -- Chop a Tree and Grow an Egg (all sub-places)
}

local function isHttpErrorBody(body)
    if type(body) ~= "string" or #body <= 32 then return true end
    local head = string.lower(string.sub(body, 1, 512))
    if string.find(head, "<!doctype html", 1, true) or string.find(head, "<html", 1, true) or string.find(head, "<head", 1, true) then return true end
    if string.find(head, "404 not found", 1, true) or string.find(head, "page not found", 1, true) then return true end
    if string.find(head, "too many requests", 1, true) or string.find(head, "retry later", 1, true) or string.find(head, "rate limit exceeded", 1, true) then return true end
    return false
end

local function isXenoExecutor()
    if type(identifyexecutor) ~= "function" then return false end
    local ok, name = pcall(identifyexecutor)
    return ok and type(name) == "string" and string.find(string.lower(name), "xeno", 1, true) ~= nil
end

local function headerValue(headers, key)
    if type(headers) ~= "table" then return nil end
    local want = string.lower(key)
    for k, v in pairs(headers) do
        if type(k) == "string" and string.lower(k) == want then return v end
    end
    return nil
end

local function fetchXenoRange(url, reqFn)
    if type(reqFn) ~= "function" then return nil end
    local chunkSize = 32768
    local ok1, first = pcall(reqFn, {
        Url = url,
        Method = "GET",
        Headers = { Range = "bytes=0-" .. tostring(chunkSize - 1), ["Accept-Encoding"] = "identity" },
    })
    if not ok1 or type(first) ~= "table" or first.StatusCode ~= 206 or type(first.Body) ~= "string" then return nil end
    local cr = headerValue(first.Headers, "content-range")
    local total = type(cr) == "string" and tonumber(string.match(cr, "/(%d+)$")) or nil
    if not total or total <= 0 then return nil end
    local parts = { first.Body }
    local received = #first.Body
    while received < total do
        local last = math.min(received + chunkSize - 1, total - 1)
        local okN, r = pcall(reqFn, {
            Url = url,
            Method = "GET",
            Headers = { Range = "bytes=" .. tostring(received) .. "-" .. tostring(last), ["Accept-Encoding"] = "identity" },
        })
        if not okN or type(r) ~= "table" or r.StatusCode ~= 206 or type(r.Body) ~= "string" or #r.Body == 0 then return nil end
        parts[#parts + 1] = r.Body
        received = received + #r.Body
    end
    local body = table.concat(parts)
    if #body ~= total or isHttpErrorBody(body) then return nil end
    return body
end

local function getUrlHost(url)
    return type(url) == "string" and string.match(url, "^https?://([^/]+)") or nil
end

local function orderUrlsByGoodHost(urls)
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    local good = rawget(env, "__JUSTIPLAY_GOOD_HOST")
    if type(good) ~= "string" or good == "" then return urls end
    local out = {}
    for _, u in ipairs(urls) do
        if getUrlHost(u) == good then table.insert(out, u) end
    end
    for _, u in ipairs(urls) do
        if getUrlHost(u) ~= good then table.insert(out, u) end
    end
    return out
end

-- Non-blocking hedged parallel failover: starts Origin #1, and if silent/slow after 2s
-- (e.g. ISP blackholing workers.dev), launches the next mirror in parallel without waiting
-- for the hung socket. First valid non-error response wins and becomes sticky for the session.
local function httpGetFromBases(relPath, maxPasses)
    local passes = maxPasses or 2
    local reqFn = (type(request) == "function" and request)
        or (type(http_request) == "function" and http_request)
        or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
        or (type(http) == "table" and type(http.request) == "function" and http.request)
        or nil
    local rawUrls = {}
    for _, baseUrl in ipairs(BASES) do
        local norm = baseUrl:sub(-1) == "/" and baseUrl or (baseUrl .. "/")
        table.insert(rawUrls, norm .. relPath)
    end
    local xeno = isXenoExecutor()
    local lastErr = "no origins responded"
    for pass = 1, passes do
        local ordered = orderUrlsByGoodHost(rawUrls)
        if pass > 1 and type(setLoadingStatus) == "function" then
            setLoadingStatus("Retrying download (" .. tostring(pass) .. "/" .. tostring(passes) .. ")...")
        end
        local winner, winnerUrl = nil, nil
        local launched, finished = 0, 0
        local startAt = os.clock()
        local nextLaunchAt = startAt
        local stagger = xeno and 4.0 or 2.0
        local passDeadline = startAt + (xeno and 25 or 14)

        local function tryOne(u)
            if xeno and reqFn then
                local ranged = fetchXenoRange(u, reqFn)
                if type(ranged) == "string" then
                    if not winner then winner, winnerUrl = ranged, u end
                    finished = finished + 1
                    return
                end
            end
            local t0 = os.clock()
            local ok, res = pcall(function() return game:HttpGet(u) end)
            if winner then finished = finished + 1; return end
            if ok and type(res) == "string" and not isHttpErrorBody(res) then
                winner, winnerUrl = res, u
                finished = finished + 1
                return
            end
            local err = (ok and type(res) == "string") and "invalid HTTP body" or tostring(res)
            if reqFn and not winner and (pass > 1 or (os.clock() - t0) < 4) then
                local okR, r = pcall(reqFn, { Url = u, Method = "GET" })
                if winner then finished = finished + 1; return end
                if okR and type(r) == "table" and type(r.Body) == "string" and not isHttpErrorBody(r.Body) and (r.StatusCode == nil or r.StatusCode == 200) then
                    winner, winnerUrl = r.Body, u
                    finished = finished + 1
                    return
                end
                if okR and type(r) == "table" then err = "HTTP " .. tostring(r.StatusCode) end
            end
            lastErr = err
            finished = finished + 1
        end

        while not winner and os.clock() < passDeadline do
            local now = os.clock()
            if launched < #ordered and (launched == 0 or finished >= launched or now >= nextLaunchAt) then
                launched = launched + 1
                local u = ordered[launched]
                if launched > 1 and type(setLoadingStatus) == "function" then
                    setLoadingStatus("Switching mirror (" .. tostring(launched) .. "/" .. tostring(#ordered) .. ")...")
                end
                nextLaunchAt = now + stagger
                task.spawn(tryOne, u)
            end
            if launched >= #ordered and finished >= launched then break end
            task.wait(0.05)
        end

        if winner then
            local env = (typeof(getgenv) == "function" and getgenv()) or _G
            local h = getUrlHost(winnerUrl)
            if h then env.__JUSTIPLAY_GOOD_HOST = h end
            return true, winner, winnerUrl
        end
        if pass < passes then task.wait(0.4) end
    end
    return false, lastErr, nil
end

local file = games[game.PlaceId] or universes[game.GameId]
if file then
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    local loaderToken = (tonumber(rawget(env, "__JUSTIPLAY_LOADER_TOKEN")) or 0) + 1
    env.__JUSTIPLAY_LOADER_TOKEN = loaderToken
    task.wait(0.05)
    if rawget(env, "__JUSTIPLAY_LOADER_TOKEN") ~= loaderToken then return end
    if type(setLoadingStatus) == "function" then
        setLoadingStatus("Loading menu...")
    end
    local okHttp, src = httpGetFromBases(file, 2)
    if rawget(env, "__JUSTIPLAY_LOADER_TOKEN") ~= loaderToken then return end
    if okHttp and type(src) == "string" then
        local fn, loadErr = loadstring(src)
        if type(fn) == "function" then
            local okRun, runErr = xpcall(fn, debug.traceback)
            if not okRun then
                env.__JUSTIPLAY_LAST_ERR = tostring(runErr)
                if type(setLoadingStatus) == "function" then
                    setLoadingStatus("Load failed — retry")
                end
                task.delay(2.5, function()
                    if type(env.__JUSTIPLAY_DISMISS_LOADING) == "function" then
                        pcall(env.__JUSTIPLAY_DISMISS_LOADING)
                    end
                end)
            end
        else
            env.__JUSTIPLAY_LAST_ERR = tostring(loadErr)
            if type(setLoadingStatus) == "function" then
                setLoadingStatus("Compile error — retry")
            end
            task.delay(2.5, function()
                if type(env.__JUSTIPLAY_DISMISS_LOADING) == "function" then
                    pcall(env.__JUSTIPLAY_DISMISS_LOADING)
                end
            end)
        end
    else
        env.__JUSTIPLAY_LAST_ERR = tostring(src)
        if type(setLoadingStatus) == "function" then
            setLoadingStatus("Network error — retry")
        end
        task.delay(2.5, function()
            if type(env.__JUSTIPLAY_DISMISS_LOADING) == "function" then
                pcall(env.__JUSTIPLAY_DISMISS_LOADING)
            end
        end)
    end
else
    if type(setLoadingStatus) == "function" then
        setLoadingStatus("Game not supported (PlaceId " .. tostring(game.PlaceId) .. ")")
    end
    task.wait(2.5)
    local env = (typeof(getgenv) == "function" and getgenv()) or _G
    if type(env.__JUSTIPLAY_DISMISS_LOADING) == "function" then
        pcall(env.__JUSTIPLAY_DISMISS_LOADING)
    end
end
