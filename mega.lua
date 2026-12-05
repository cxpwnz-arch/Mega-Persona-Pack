-- [Q:SAFE] [AC:HYPERION-LOW] [GAME-AC:LOW]
-- [EXEC:DELTA] [PLATFORM:MOBILE-ANDROID] [ZONA:2] [API-VER:2026-09]
-- [ADAPTIVE:yes] [FALLBACK:WorkspaceFolderCache->MemoryOnly, NonBlockingCatalogSync, PlayerGuiFallback]

local cleanup, S, UI, Fn = {}, {}, {}, {}
S.Players = game:GetService("Players")
S.HttpService = game:GetService("HttpService")
S.UserInputService = game:GetService("UserInputService")
S.TweenService = game:GetService("TweenService")
S.RunService = game:GetService("RunService")
S.ReplicatedStorage = game:GetService("ReplicatedStorage")
S.PathfindingService = game:GetService("PathfindingService")
S.Workspace = game:GetService("Workspace")
S.CoreGui = game:GetService("CoreGui")
S.LocalPlayer = S.Players.LocalPlayer
S.PlayerGui = S.LocalPlayer:WaitForChild("PlayerGui")

function Fn.safe(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then warn("[zpost-Q] " .. tostring(err)) end
    return ok, err
end

function Fn.cleanupAll()
    for _, f in ipairs(cleanup) do Fn.safe(f) end
    cleanup = {}
end

local httpRequest = (syn and syn.request) or http_request or request or (http and http.request) or (fluxus and fluxus.request)
local makefolder = makefolder or (syn and syn.make_folder)
local isfolder = isfolder or (syn and syn.is_folder)
local writefile = writefile or (syn and syn.write_file)
local readfile = readfile or (syn and syn.read_file)
local isfile = isfile or (syn and syn.is_file)
local hasFS = (makefolder and isfolder and writefile and readfile and isfile) ~= nil

local FOLDER_NAME = "zpost_EmoteStudio"
local EMOTE_CACHE_FILE = FOLDER_NAME .. "/catalog_cache_v2.json"
local PACK_CACHE_FILE = FOLDER_NAME .. "/anim_packs_cache_v2.json"
local RESOLVED_FILE = FOLDER_NAME .. "/resolved_ids.json"
local PACK_RESOLVED_FILE = FOLDER_NAME .. "/resolved_packs.json"
local FAVORITES_FILE = FOLDER_NAME .. "/favorites.json"
local ACTIVE_PACK_FILE = FOLDER_NAME .. "/active_pack.json"
local UI_PREFS_FILE = FOLDER_NAME .. "/ui_prefs.json"

local SEED_EMOTES = {
    { id = 3576686446, name = "Hello", source = "Official", isDirect = false },
    { id = 3360686498, name = "Stadium", source = "Official", isDirect = false },
    { id = 3360692915, name = "Tilt", source = "Official", isDirect = false },
    { id = 3576968026, name = "Shrug", source = "Official", isDirect = false },
    { id = 3360689775, name = "Salute", source = "Official", isDirect = false },
    { id = 3576719440, name = "Agree", source = "Official", isDirect = false },
    { id = 3576721660, name = "Disagree", source = "Official", isDirect = false },
    { id = 3576745472, name = "Power Blast", source = "Official", isDirect = false },
    { id = 3360695865, name = "Godlike", source = "Official", isDirect = false },
    { id = 3934984583, name = "T Pose", source = "Official", isDirect = false },
    { id = 3934986896, name = "Twirl", source = "Official", isDirect = false },
    { id = 3333499508, name = "Line Dance", source = "Official", isDirect = false },
    { id = 3333387824, name = "Floss Dance", source = "Official", isDirect = false },
    { id = 3333432454, name = "Monkey", source = "Official", isDirect = false },
    { id = 3333136415, name = "Robot", source = "Official", isDirect = false },
    { id = 4049646104, name = "Dab", source = "Official", isDirect = false },
    { id = 4555808220, name = "Hype Dance", source = "Official", isDirect = false },
    { id = 4555782893, name = "Laugh", source = "Official", isDirect = false },
    { id = 4849497510, name = "Baby Dance", source = "Official", isDirect = false },
    { id = 5917570207, name = "Floss Classic", source = "Offsale", isDirect = false },
    { id = 5915779043, name = "Applaud", source = "Official", isDirect = false },
    { id = 5915781665, name = "Bored", source = "Official", isDirect = false },
    { id = 6865011755, name = "Cha-Cha", source = "Official", isDirect = false },
    { id = 6865013133, name = "Idol", source = "Offsale", isDirect = false },
    { id = 7466046574, name = "Panini", source = "Offsale", isDirect = false },
    { id = 7466047572, name = "Holiday Dance", source = "Offsale", isDirect = false },
    { id = 7942896991, name = "24kGoldn Mood", source = "Offsale", isDirect = false },
    { id = 8526702371, name = "Twice Feel Special", source = "Offsale", isDirect = false },
    { id = 9408617181, name = "Tommy Hilfiger", source = "Offsale", isDirect = false },
    { id = 10214406616, name = "Elton John Rocket", source = "Offsale", isDirect = false },
    { id = 10714340543, name = "Sturdy / Griddy", source = "Official", isDirect = false },
    { id = 10714372526, name = "Louder", source = "Official", isDirect = false },
    { id = 10714392151, name = "Rock On", source = "Official", isDirect = false },
    { id = 11309255148, name = "Swag Walk", source = "Official", isDirect = false },
    { id = 11309263077, name = "Celebrate", source = "Official", isDirect = false },
    { id = 13001889394, name = "Cartwheel", source = "Official", isDirect = false },
    { id = 14352343065, name = "Breakdance", source = "Official", isDirect = false },
    { id = 15693621070, name = "Boogie Down", source = "Official", isDirect = false },
    { id = 16553163212, name = "Slickback", source = "Official", isDirect = false },
    { id = 507770239, name = "Wave (R15)", source = "Default", isDirect = true },
    { id = 507770453, name = "Point (R15)", source = "Default", isDirect = true },
    { id = 507771019, name = "Dance 1 (R15)", source = "Default", isDirect = true },
    { id = 507776043, name = "Dance 2 (R15)", source = "Default", isDirect = true },
    { id = 507777268, name = "Dance 3 (R15)", source = "Default", isDirect = true },
    { id = 507770818, name = "Laugh (R15)", source = "Default", isDirect = true }
}

local SEED_ANIM_PACKS = {
    { id = 782847020, name = "Toy", source = "Bundle", isBundle = true, tracks = { idle1="782841498", idle2="782845736", walk="782843345", run="782842708", jump="782847020", climb="782843869", fall="782846423" } },
    { id = 656117400, name = "Ninja", source = "Bundle", isBundle = true, tracks = { idle1="656117400", idle2="656118341", walk="656121766", run="656118852", jump="656117878", climb="656114359", fall="656115606" } },
    { id = 616158929, name = "Zombie", source = "Bundle", isBundle = true, tracks = { idle1="616158929", idle2="616160636", walk="616168032", run="616163682", jump="616161997", climb="616156119", fall="616157476" } },
    { id = 891621366, name = "Astronaut", source = "Bundle", isBundle = true, tracks = { idle1="891621366", idle2="891633237", walk="891667138", run="891636393", jump="891627522", climb="891609353", fall="891617961" } },
    { id = 1083445855, name = "Vampire", source = "Bundle", isBundle = true, tracks = { idle1="1083445855", idle2="1083450166", walk="1083473930", run="1083462077", jump="1083455352", climb="1083439238", fall="1083443587" } },
    { id = 707742142, name = "Mage", source = "Bundle", isBundle = true, tracks = { idle1="707742142", idle2="707855907", walk="707897309", run="707861613", jump="707853694", climb="707826056", fall="707829716" } },
    { id = 742637544, name = "Cartoony", source = "Bundle", isBundle = true, tracks = { idle1="742637544", idle2="742638445", walk="742640026", run="742638842", jump="742637942", climb="742636889", fall="742637151" } },
    { id = 616006778, name = "Levitation", source = "Bundle", isBundle = true, tracks = { idle1="616006778", idle2="616008087", walk="616013216", run="616010382", jump="616008936", climb="616003713", fall="616005863" } },
    { id = 5319828216, name = "Oldschool", source = "Bundle", isBundle = true, tracks = { idle1="5319828216", idle2="5319831086", walk="5319847204", run="5319844329", jump="5319841935", climb="5319816584", fall="5319839762" } },
    { id = 616136790, name = "Stylish", source = "Bundle", isBundle = true, tracks = { idle1="616136790", idle2="616138447", walk="616146177", run="616140816", jump="616139451", climb="616133594", fall="616134815" } },
    { id = 910004836, name = "Bubbly", source = "Bundle", isBundle = true, tracks = { idle1="910004836", idle2="910009958", walk="910034870", run="910025107", jump="910016857", climb="909997997", fall="910001910" } },
    { id = 845397899, name = "Elder", source = "Bundle", isBundle = true, tracks = { idle1="845397899", idle2="845400520", walk="845403856", run="845386501", jump="845398858", climb="845392038", fall="845396048" } },
    { id = 1083195517, name = "Werewolf", source = "Bundle", isBundle = true, tracks = { idle1="1083195517", idle2="1083214717", walk="1083178339", run="1083216690", jump="1083218792", climb="1083182000", fall="1083189019" } },
    { id = 616088211, name = "Robot", source = "Bundle", isBundle = true, tracks = { idle1="616088211", idle2="616089559", walk="616095330", run="616091570", jump="616090535", climb="616086039", fall="616087089" } },
    { id = 750781874, name = "Pirate", source = "Bundle", isBundle = true, tracks = { idle1="750781874", idle2="750782770", walk="750785693", run="750783738", jump="750782230", climb="750779899", fall="750780242" } },
    { id = 657595757, name = "Knight", source = "Bundle", isBundle = true, tracks = { idle1="657595757", idle2="657568135", walk="657552124", run="657564596", jump="658409194", climb="658360781", fall="657600338" } },
    { id = 2510196951, name = "Rthro", source = "Bundle", isBundle = true, tracks = { idle1="2510196951", idle2="2510197257", walk="2510202577", run="2510198475", jump="2510197830", climb="2510192778", fall="2510195892" } },
    { id = 10921071918, name = "Bold (UGC Style)", source = "UGC", isBundle = true, tracks = { idle1="16738333868", idle2="16738334710", walk="16738340646", run="16738337225", jump="16738336650", climb="16738332169", fall="16738333171" } },
    { id = 11424731604, name = "Adidas / Athletic (Offsale)", source = "Offsale", isBundle = true, tracks = { idle1="11424731604", idle2="11424732944", walk="11424736401", run="11424734955", jump="11424733997", climb="11424730288", fall="11424731015" } },
    { id = 10921230744, name = "NFL / Pro Sports (Offsale)", source = "Offsale", isBundle = true, tracks = { idle1="10921230744", idle2="10921232093", walk="10921244891", run="10921240218", jump="10921242013", climb="10921229866", fall="10921241244" } }
}

local DEFAULT_LOCOMOTION_IDS = {
    ["507766388"]=true,["507766666"]=true,["507766951"]=true,["507777826"]=true,["507767714"]=true,["507765000"]=true,
    ["507767968"]=true,["507765644"]=true,["507784897"]=true,["507785072"]=true,["2506281703"]=true,["913402848"]=true,
    ["913376220"]=true,["125750702"]=true,["180435571"]=true,["180435792"]=true,["180426354"]=true,["180436148"]=true
}

local SIZE_PRESETS = {
    { key = "Tiny", label = "Tiny", w = 248, h = 285 },
    { key = "Compact", label = "Compact", w = 294, h = 342 },
    { key = "Standard", label = "Standard", w = 344, h = 398 },
    { key = "Wide", label = "Wide", w = 426, h = 436 }
}

local ALL_FORMATIONS = {
    "Circle", "Back", "Back Scatter", "Line", "V-Wing", "Semi-Circle", "Diamond", "Grid",
    "Double Ring", "Spiral", "Phalanx", "Wedge", "Halo", "Cross", "Stairs", "Orbit Wave"
}

local ALL_MOVE_MODES = {
    { key = "Formation", label = "Sync Form" }, { key = "Follow", label = "Path Follow" },
    { key = "Build", label = "Build Mode" }, { key = "Stay", label = "Stay Freeze" },
    { key = "Mirror", label = "Mirror Walk" }, { key = "Wander", label = "Wander" }
}

local State = {
    ActiveTab = "Emotes", SettingsOpen = false, DockW = 294, DockH = 342, CornerResizeEnabled = true,
    GridCols = 2, CardHeight = 96, RowHeight = 102, AllEmotes = {}, SeenEmoteIds = {}, AllPacks = {}, SeenPackIds = {},
    FilteredItems = {}, Favorites = { Emote = {}, Pack = {} }, ResolvedAnimCache = {}, ResolvedPackCache = {},
    ActiveEmoteId = nil, ActiveEmoteContentId = nil, ActivePackEntry = nil, PersistPackOnDeath = true, DefaultAnimBackup = nil,
    SyncTargetPlayer = nil, SyncMirroredTracks = {}, SyncTargetConn = nil, SyncTargetCharConn = nil, SyncLoopRunning = false,
    Clones = {}, BuildProps = {}, CloneFolder = nil, CloneMoveMode = "Formation", CloneFormation = "Circle", CloneCircleOrbit = false,
    ClonePhysicsEnabled = true, CloneSpacing = 6.0, CloneSyncEmotes = true, CloneApplyTarget = "Both", PlayerTrail = {}, MaxTrailPoints = 2500,
    BuildTool = "Move", BuildSubTab = "Avatar", SelectedTarget = nil, BuildMoveSnap = 0.5, BuildRotSnapDeg = 15,
    HandleDragBaseCF = nil, SavedGameBuilds = {}, SavedGameProps = {},
    BuildModeActive = false, BuildSavedCharCF = nil, BuildSavedWalkSpeed = 16, BuildSavedJumpPower = 50,
    FreeCamCF = nil, FreeCamYaw = 0, FreeCamPitch = 0, FreeCamSpeed = 32, FreeCamInput = Vector3.zero,
    AdvancedAntiFling = false, LastSafeCharCF = nil,
    RadiusRingPart = nil, RadiusBackPart = nil, RadiusPreviewUntil = 0, RadiusAlwaysVisible = false,
    CurrentTrack = nil, CurrentAnimObj = nil, LoopEmote = true, Uninterrupted = false, Speed = 1.0,
    IsEdgeDocked = false, DockedSide = "Right", CloseArmed = false, CloseToken = 0, IsScanning = false, SearchDebounce = 0,
    LastRenderedStartRow = -1, Conns = {}, Modules = {}
}

-- CACHE, STORAGE & RESOLVERS
do
    local function getGameBuildSavePath() return FOLDER_NAME .. "/builds_place_" .. tostring(game.PlaceId or 0) .. ".json" end
    local function ensureCacheFolder()
        if not hasFS then return false end
        return pcall(function() if not isfolder(FOLDER_NAME) then makefolder(FOLDER_NAME) end end)
    end
    function Fn.getSafeUiParent()
        if gethui then local ok, res = pcall(gethui); if ok and res then return res, false end end
        if syn and syn.protect_gui then
            local sg = Instance.new("ScreenGui"); pcall(syn.protect_gui, sg)
            if pcall(function() sg.Parent = S.CoreGui end) and sg.Parent then return sg, true end
            pcall(function() sg:Destroy() end)
        end
        if pcall(function() local _ = S.CoreGui.Name end) then return S.CoreGui, false end
        return S.PlayerGui, false
    end
    function Fn.addEmoteEntry(id, name, source, isDirect)
        local numId = tonumber(tostring(id):match("%d+"))
        if not numId or numId <= 0 or State.SeenEmoteIds[numId] then return false end
        State.SeenEmoteIds[numId] = true
        State.AllEmotes[#State.AllEmotes + 1] = { id = numId, name = (name and name ~= "") and tostring(name) or ("Emote_" .. tostring(numId)), source = source or "UGC", isDirect = isDirect == true, kind = "Emote" }
        return true
    end
    function Fn.addPackEntry(id, name, source, isBundle, tracks)
        local numId = tonumber(tostring(id):match("%d+"))
        if not numId or numId <= 0 or State.SeenPackIds[numId] then return false end
        State.SeenPackIds[numId] = true
        State.AllPacks[#State.AllPacks + 1] = { id = numId, name = (name and name ~= "") and tostring(name) or ("Pack_" .. tostring(numId)), source = source or "UGC", isBundle = isBundle ~= false, tracks = tracks, kind = "Pack" }
        return true
    end
    function Fn.isItemFavorited(item)
        if not item then return false end
        local b = State.Favorites[item.kind]
        return b and (b[tostring(item.id)] == true) or false
    end
    function Fn.toggleItemFavorite(item)
        if not item then return false end
        State.Favorites[item.kind] = State.Favorites[item.kind] or {}
        local b, k = State.Favorites[item.kind], tostring(item.id)
        b[k] = (not b[k]) and true or nil
        if ensureCacheFolder() then Fn.safe(function() writefile(FAVORITES_FILE, S.HttpService:JSONEncode(State.Favorites)) end) end
        return b[k] == true
    end
    function Fn.saveUiPrefsToDisk()
        if ensureCacheFolder() then Fn.safe(function() writefile(UI_PREFS_FILE, S.HttpService:JSONEncode({ dockW = State.DockW, dockH = State.DockH, cornerResize = State.CornerResizeEnabled, antiFling = State.AdvancedAntiFling })) end) end
    end
    function Fn.savePersistentPackState()
        if ensureCacheFolder() then Fn.safe(function() writefile(ACTIVE_PACK_FILE, S.HttpService:JSONEncode({ persistOnDeath = State.PersistPackOnDeath, pack = (State.PersistPackOnDeath and State.ActivePackEntry) or nil })) end) end
    end
    function Fn.saveAllCachesToDisk()
        if ensureCacheFolder() then Fn.safe(function() writefile(EMOTE_CACHE_FILE, S.HttpService:JSONEncode(State.AllEmotes)); writefile(PACK_CACHE_FILE, S.HttpService:JSONEncode(State.AllPacks)) end) end
    end
    function Fn.saveResolvedMapsToDisk()
        if ensureCacheFolder() then Fn.safe(function() writefile(RESOLVED_FILE, S.HttpService:JSONEncode(State.ResolvedAnimCache)); writefile(PACK_RESOLVED_FILE, S.HttpService:JSONEncode(State.ResolvedPackCache)) end) end
    end
    function Fn.saveGameBuildsToDisk()
        if ensureCacheFolder() then Fn.safe(function() writefile(getGameBuildSavePath(), S.HttpService:JSONEncode({ placeId = game.PlaceId, gameId = game.GameId, builds = State.SavedGameBuilds, props = State.SavedGameProps })) end) end
    end
    function Fn.loadGameBuildsFromDisk()
        State.SavedGameBuilds, State.SavedGameProps = {}, {}
        if not hasFS then return end
        Fn.safe(function()
            local path = getGameBuildSavePath()
            if isfile(path) then
                local dec = S.HttpService:JSONDecode(readfile(path))
                if type(dec) == "table" and tonumber(dec.placeId) == tonumber(game.PlaceId) then
                    if type(dec.builds) == "table" then State.SavedGameBuilds = dec.builds end
                    if type(dec.props) == "table" then State.SavedGameProps = dec.props end
                end
            end
        end)
    end
    function Fn.loadCachesFromDisk()
        Fn.loadGameBuildsFromDisk()
        if not hasFS then return false end
        local okEmotes = false
        Fn.safe(function()
            if isfile(UI_PREFS_FILE) then
                local d = S.HttpService:JSONDecode(readfile(UI_PREFS_FILE))
                if type(d) == "table" then
                    if tonumber(d.dockW) then State.DockW = math.clamp(tonumber(d.dockW), 236, 520) end
                    if tonumber(d.dockH) then State.DockH = math.clamp(tonumber(d.dockH), 260, 560) end
                    if d.cornerResize ~= nil then State.CornerResizeEnabled = d.cornerResize == true end
                    if d.antiFling ~= nil then State.AdvancedAntiFling = d.antiFling == true end
                end
            end
            if isfile(FAVORITES_FILE) then
                local d = S.HttpService:JSONDecode(readfile(FAVORITES_FILE))
                if type(d) == "table" then State.Favorites.Emote = type(d.Emote) == "table" and d.Emote or {}; State.Favorites.Pack = type(d.Pack) == "table" and d.Pack or {} end
            end
            if isfile(RESOLVED_FILE) then local d = S.HttpService:JSONDecode(readfile(RESOLVED_FILE)); if type(d) == "table" then State.ResolvedAnimCache = d end end
            if isfile(PACK_RESOLVED_FILE) then local d = S.HttpService:JSONDecode(readfile(PACK_RESOLVED_FILE)); if type(d) == "table" then State.ResolvedPackCache = d end end
            if isfile(ACTIVE_PACK_FILE) then
                local d = S.HttpService:JSONDecode(readfile(ACTIVE_PACK_FILE))
                if type(d) == "table" then
                    if d.persistOnDeath ~= nil then State.PersistPackOnDeath = d.persistOnDeath == true end
                    if State.PersistPackOnDeath and type(d.pack) == "table" and d.pack.id then State.ActivePackEntry = d.pack end
                end
            end
        end)
        Fn.safe(function()
            if isfile(EMOTE_CACHE_FILE) then
                local dec = S.HttpService:JSONDecode(readfile(EMOTE_CACHE_FILE))
                if type(dec) == "table" and #dec > 0 then
                    for _, item in ipairs(dec) do if item.id and item.name then Fn.addEmoteEntry(item.id, item.name, item.source or "UGC", item.isDirect) end end
                    okEmotes = (#State.AllEmotes > 0)
                end
            end
            if isfile(PACK_CACHE_FILE) then
                local dec = S.HttpService:JSONDecode(readfile(PACK_CACHE_FILE))
                if type(dec) == "table" and #dec > 0 then
                    for _, item in ipairs(dec) do if item.id and item.name then Fn.addPackEntry(item.id, item.name, item.source or "UGC", item.isBundle, item.tracks) end end
                end
            end
        end)
        return okEmotes
    end
    for _, item in ipairs(SEED_EMOTES) do Fn.addEmoteEntry(item.id, item.name, item.source, item.isDirect) end
    for _, pack in ipairs(SEED_ANIM_PACKS) do Fn.addPackEntry(pack.id, pack.name, pack.source, pack.isBundle, pack.tracks) end
end

-- ASSET RESOLVERS & R15 ANIMATE PACKS
do
    function Fn.resolvePlayableAnimationId(rawId, isDirect)
        local numId = tonumber(tostring(rawId):match("%d+"))
        if not numId then return nil end
        if isDirect then return "rbxassetid://" .. tostring(numId) end
        local key = tostring(numId)
        if State.ResolvedAnimCache[key] then return State.ResolvedAnimCache[key] end
        local extractedId = nil
        local okObj, objs = pcall(function() return game:GetObjects("rbxassetid://" .. key) end)
        if okObj and type(objs) == "table" and objs[1] then
            local root = objs[1]
            local anim = root:IsA("Animation") and root or root:FindFirstChildWhichIsA("Animation", true)
            if anim and anim.AnimationId ~= "" then extractedId = anim.AnimationId end
            pcall(function() root:Destroy() end)
        end
        if not extractedId and httpRequest then
            local okReq, res = pcall(function() return httpRequest({ Url = "https://assetdelivery.roproxy.com/v1/asset/?id=" .. key, Method = "GET" }) end)
            if okReq and res and res.Body then
                local innerNum = res.Body:match("rbxassetid://(%d+)") or res.Body:match("id=(%d+)")
                if innerNum and tonumber(innerNum) ~= numId then extractedId = "rbxassetid://" .. tostring(innerNum) end
            end
        end
        local finalId = extractedId or ("rbxassetid://" .. key)
        State.ResolvedAnimCache[key] = finalId; Fn.saveResolvedMapsToDisk()
        return finalId
    end

    function Fn.resolveAnimPackTracks(packEntry)
        if packEntry.tracks and next(packEntry.tracks) ~= nil then return packEntry.tracks end
        local key = tostring(packEntry.id)
        if State.ResolvedPackCache[key] then packEntry.tracks = State.ResolvedPackCache[key]; return packEntry.tracks end
        local trackMap = {}
        local function extractFromAssetId(assetNum)
            local okObj, objs = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(assetNum)) end)
            if not okObj or type(objs) ~= "table" or not objs[1] then return end
            local root = objs[1]
            for _, desc in ipairs(root:GetDescendants()) do
                if desc:IsA("Animation") and desc.AnimationId ~= "" then
                    local animIdNum = desc.AnimationId:match("%d+")
                    local parentName = desc.Parent and desc.Parent.Name:lower() or ""
                    local animName = desc.Name:lower()
                    if animIdNum then
                        if parentName:find("idle") then if animName:find("2") or trackMap.idle1 then trackMap.idle2 = trackMap.idle2 or animIdNum else trackMap.idle1 = animIdNum end
                        elseif parentName:find("walk") then trackMap.walk = animIdNum
                        elseif parentName:find("run") then trackMap.run = animIdNum
                        elseif parentName:find("jump") then trackMap.jump = animIdNum
                        elseif parentName:find("fall") then trackMap.fall = animIdNum
                        elseif parentName:find("climb") then trackMap.climb = animIdNum
                        elseif parentName:find("swim") then trackMap.swim = animIdNum
                        elseif not trackMap.idle1 then trackMap.idle1 = animIdNum end
                    end
                end
            end
            pcall(function() root:Destroy() end)
        end
        if packEntry.isBundle and httpRequest then
            local okB, resB = pcall(function() return httpRequest({ Url = "https://catalog.roproxy.com/v1/bundles/" .. key .. "/details", Method = "GET" }) end)
            if okB and resB and resB.StatusCode == 200 and resB.Body then
                local okJ, bData = pcall(function() return S.HttpService:JSONDecode(resB.Body) end)
                if okJ and bData and type(bData.items) == "table" then
                    for _, bItem in ipairs(bData.items) do if bItem.id and bItem.type == "Asset" then extractFromAssetId(bItem.id) end end
                end
            end
        end
        if next(trackMap) == nil then extractFromAssetId(packEntry.id) end
        if next(trackMap) ~= nil then packEntry.tracks = trackMap; State.ResolvedPackCache[key] = trackMap; Fn.saveResolvedMapsToDisk() end
        return trackMap
    end

    function Fn.applyTracksToCharacter(char, trackMap)
        if not char or not trackMap then return false end
        local animate, hum = char:FindFirstChild("Animate"), char:FindFirstChildOfClass("Humanoid")
        if not animate or not hum then return false end
        if not State.DefaultAnimBackup then
            local backup = {}
            for _, folder in ipairs(animate:GetChildren()) do
                if folder:IsA("StringValue") then
                    backup[folder.Name] = {}
                    for _, anim in ipairs(folder:GetChildren()) do if anim:IsA("Animation") then backup[folder.Name][anim.Name] = anim.AnimationId end end
                end
            end
            State.DefaultAnimBackup = backup
        end
        local animator = hum:FindFirstChildOfClass("Animator")
        if animator then for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do if tr ~= State.CurrentTrack then Fn.safe(function() tr:Stop(0.1) end) end end end
        local function setSlot(folderName, animName, idStr)
            if not idStr then return end
            local folder = animate:FindFirstChild(folderName)
            local animObj = folder and (folder:FindFirstChild(animName) or folder:FindFirstChildWhichIsA("Animation"))
            if animObj and animObj:IsA("Animation") then animObj.AnimationId = "rbxassetid://" .. tostring(idStr):match("%d+") end
        end
        setSlot("idle", "Animation1", trackMap.idle1); setSlot("idle", "Animation2", trackMap.idle2 or trackMap.idle1)
        setSlot("walk", "WalkAnim", trackMap.walk or trackMap.run or trackMap.idle1); setSlot("run", "RunAnim", trackMap.run or trackMap.walk or trackMap.idle1)
        setSlot("jump", "JumpAnim", trackMap.jump); setSlot("fall", "FallAnim", trackMap.fall); setSlot("climb", "ClimbAnim", trackMap.climb)
        setSlot("swim", "Swim", trackMap.swim); setSlot("swimidle", "SwimIdle", trackMap.swim or trackMap.idle1)
        Fn.safe(function() animate.Disabled = true; task.wait(); animate.Disabled = false; hum:ChangeState(Enum.HumanoidStateType.Landed) end)
        return true
    end

    function Fn.restoreDefaultCharacterAnims()
        State.ActivePackEntry = nil; Fn.savePersistentPackState()
        local char = S.LocalPlayer.Character; local animate = char and char:FindFirstChild("Animate"); local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not animate or not State.DefaultAnimBackup then return end
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if animator then for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do if tr ~= State.CurrentTrack then Fn.safe(function() tr:Stop(0.1) end) end end end
        for folderName, anims in pairs(State.DefaultAnimBackup) do
            local folder = animate:FindFirstChild(folderName)
            if folder then for animName, oldId in pairs(anims) do local a = folder:FindFirstChild(animName); if a and a:IsA("Animation") then a.AnimationId = oldId end end end
        end
        Fn.safe(function() animate.Disabled = true; task.wait(); animate.Disabled = false end)
    end
end

-- CLONES, 3D MODELS/PROPS, GROUNDING, RADIUS RING & 16 FORMATIONS
do
    function Fn.ensureCloneFolder()
        if State.CloneFolder and State.CloneFolder.Parent then return State.CloneFolder end
        local f = Instance.new("Folder"); f.Name = "zpost_ClientClones"; f.Parent = S.Workspace; State.CloneFolder = f; return f
    end
    function Fn.buildGroundRayParams()
        local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude
        local ex = {}; if S.LocalPlayer.Character then ex[#ex + 1] = S.LocalPlayer.Character end
        if State.CloneFolder then ex[#ex + 1] = State.CloneFolder end
        p.FilterDescendantsInstances = ex; p.IgnoreWater = false; return p
    end
    function Fn.findGroundedCFrame(candidateCF, footHeightOffset, maxDropStuds)
        local hit = S.Workspace:Raycast(candidateCF.Position + Vector3.new(0, 4.5, 0), Vector3.new(0, -(maxDropStuds or 36), 0), Fn.buildGroundRayParams())
        if hit and hit.Instance and hit.Instance.CanCollide then
            return CFrame.new(candidateCF.Position.X, hit.Position.Y + (footHeightOffset or 3.0), candidateCF.Position.Z) * (candidateCF - candidateCF.Position), true
        end
        return candidateCF, false
    end
    function Fn.triggerRadiusVisual(durationSec)
        State.RadiusPreviewUntil = os.clock() + (durationSec or 2.4)
        local folder = Fn.ensureCloneFolder()
        if not State.RadiusRingPart or not State.RadiusRingPart.Parent then
            local r = Instance.new("Part"); r.Name = "zpost_RadiusRing"; r.Shape = Enum.PartType.Cylinder; r.Anchored = true; r.CanCollide = false; r.CanQuery = false; r.CanTouch = false; r.Material = Enum.Material.Neon; r.Color = Color3.fromRGB(0, 195, 255); r.Transparency = 0.65; r.Parent = folder; State.RadiusRingPart = r
        end
        if not State.RadiusBackPart or not State.RadiusBackPart.Parent then
            local b = Instance.new("Part"); b.Name = "zpost_BackZoneMarker"; b.Shape = Enum.PartType.Block; b.Anchored = true; b.CanCollide = false; b.CanQuery = false; b.CanTouch = false; b.Material = Enum.Material.Neon; b.Color = Color3.fromRGB(165, 95, 255); b.Transparency = 0.6; b.Parent = folder; State.RadiusBackPart = b
        end
    end
    function Fn.updateRadiusVisualFrame()
        if not (State.RadiusAlwaysVisible or os.clock() < State.RadiusPreviewUntil) then
            if State.RadiusRingPart then State.RadiusRingPart.Transparency = 1 end
            if State.RadiusBackPart then State.RadiusBackPart.Transparency = 1 end
            return
        end
        local char = S.LocalPlayer.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end
        local footOffset, radius = (hum.HipHeight + (hrp.Size.Y * 0.5)) - 0.05, State.CloneSpacing
        local diameter = radius * 2
        if State.RadiusRingPart and State.RadiusRingPart.Parent then
            State.RadiusRingPart.Size = Vector3.new(0.08, diameter, diameter)
            State.RadiusRingPart.CFrame = CFrame.new(hrp.Position - Vector3.new(0, footOffset, 0)) * CFrame.Angles(0, 0, math.rad(90))
            State.RadiusRingPart.Color = (State.CloneFormation == "Back Scatter") and Color3.fromRGB(175, 105, 255) or Color3.fromRGB(0, 195, 255)
            State.RadiusRingPart.Transparency = 0.68
        end
        if State.RadiusBackPart and State.RadiusBackPart.Parent then
            local look = hrp.CFrame.LookVector; local flatLook = Vector3.new(look.X, 0, look.Z)
            flatLook = (flatLook.Magnitude > 0.01) and flatLook.Unit or Vector3.new(0, 0, -1)
            local baseCF = CFrame.lookAt(hrp.Position - Vector3.new(0, footOffset - 0.03, 0), hrp.Position - Vector3.new(0, footOffset - 0.03, 0) + flatLook)
            if State.CloneFormation == "Back Scatter" or State.CloneFormation == "Back" then
                State.RadiusBackPart.Size = Vector3.new(diameter * 0.95, 0.09, radius); State.RadiusBackPart.CFrame = baseCF * CFrame.new(0, 0, radius * 0.5); State.RadiusBackPart.Transparency = 0.62
            else State.RadiusBackPart.Transparency = 1 end
        end
    end

    local function loadCloneTrack(animator, animIdStr, priority, looped)
        if not animator or not animIdStr or animIdStr == "" then return nil, nil end
        local num = tostring(animIdStr):match("%d+"); if not num then return nil, nil end
        local anim = Instance.new("Animation"); anim.AnimationId = "rbxassetid://" .. num
        local ok, tr = pcall(function() return animator:LoadAnimation(anim) end)
        if ok and tr then tr.Priority = priority or Enum.AnimationPriority.Core; tr.Looped = looped == true; return tr, anim end
        anim:Destroy(); return nil, nil
    end
    function Fn.applyLocomotionToClone(cloneData, trackMap)
        if not cloneData or not cloneData.animator then return end
        local isR15 = cloneData.hum and (cloneData.hum.RigType == Enum.HumanoidRigType.R15)
        local idleId = (trackMap and trackMap.idle1) or (isR15 and "507766388" or "180435571")
        local walkId = (trackMap and (trackMap.run or trackMap.walk)) or (isR15 and "507767714" or "180426354")
        local jumpId = (trackMap and trackMap.jump) or (isR15 and "507765000" or "125750702")
        local wasWalking = cloneData.isMovingState == true
        for _, k in ipairs({ "idleTrack", "walkTrack", "jumpTrack" }) do if cloneData[k] then Fn.safe(function() cloneData[k]:Stop(0.1); cloneData[k]:Destroy() end) end end
        for _, k in ipairs({ "idleAnim", "walkAnim", "jumpAnim" }) do if cloneData[k] then Fn.safe(function() cloneData[k]:Destroy() end) end end
        cloneData.idleTrack, cloneData.idleAnim = loadCloneTrack(cloneData.animator, idleId, Enum.AnimationPriority.Idle, true)
        cloneData.walkTrack, cloneData.walkAnim = loadCloneTrack(cloneData.animator, walkId, Enum.AnimationPriority.Movement, true)
        cloneData.jumpTrack, cloneData.jumpAnim = loadCloneTrack(cloneData.animator, jumpId, Enum.AnimationPriority.Action, false)
        if wasWalking and cloneData.walkTrack then cloneData.walkTrack:Play(0.1) elseif cloneData.idleTrack then cloneData.idleTrack:Play(0.1) end
    end
    function Fn.stopEmoteOnClone(c)
        if not c then return end
        if c.emoteTrack then Fn.safe(function() c.emoteTrack:Stop(0.15); c.emoteTrack:Destroy() end); c.emoteTrack = nil end
        if c.emoteAnim then Fn.safe(function() c.emoteAnim:Destroy() end); c.emoteAnim = nil end
        c.emoteId = nil
    end
    function Fn.playEmoteOnClone(c, animContentId, speed, looped, timePos)
        if not c or not c.animator or not animContentId then return end
        local num = tostring(animContentId):match("%d+"); if not num then return end
        if c.emoteTrack and c.emoteTrack.IsPlaying and c.emoteId == num then
            Fn.safe(function() c.emoteTrack:AdjustSpeed(speed or State.Speed); c.emoteTrack.Looped = (looped ~= nil) and looped or State.LoopEmote; if timePos and math.abs(c.emoteTrack.TimePosition - timePos) > 0.14 then c.emoteTrack.TimePosition = timePos end end)
            return
        end
        Fn.stopEmoteOnClone(c)
        local anim = Instance.new("Animation"); anim.Name = "zpost_CloneEmote"; anim.AnimationId = "rbxassetid://" .. num
        local ok, tr = pcall(function() return c.animator:LoadAnimation(anim) end)
        if ok and tr then tr.Priority = Enum.AnimationPriority.Action4; tr.Looped = (looped ~= nil) and looped or State.LoopEmote; tr:Play(0.12, 1, speed or State.Speed); if timePos then Fn.safe(function() tr.TimePosition = timePos end) end; c.emoteTrack, c.emoteAnim, c.emoteId = tr, anim, num
        else anim:Destroy() end
    end
    function Fn.stopEmoteOnAllClones() for _, c in ipairs(State.Clones) do Fn.stopEmoteOnClone(c) end end
    function Fn.playEmoteOnAllClones(a, s, l, t) for _, c in ipairs(State.Clones) do Fn.playEmoteOnClone(c, a, s, l, t) end end
    function Fn.applyPackToAllClones(tm) for _, c in ipairs(State.Clones) do Fn.applyLocomotionToClone(c, tm) end end

    function Fn.generateBackScatterOffset(radius)
        local r = math.max(2.5, radius); local theta = (math.random() * 2 - 1) * math.rad(80); local dist = 2.2 + (math.sqrt(math.random()) * math.max(0.5, r - 2.2))
        return Vector3.new(math.sin(theta) * dist, 0, math.cos(theta) * dist)
    end
    function Fn.findSafeGroundedSpawnCF(flatCharCF, footHeight, preferBackScatter)
        local cand = flatCharCF * CFrame.new(preferBackScatter and Fn.generateBackScatterOffset(State.CloneSpacing) or Vector3.new(0, 0, 3.5))
        if not State.ClonePhysicsEnabled then return cand end
        local g, hit = Fn.findGroundedCFrame(cand, footHeight, 40); if hit then return g end
        for a = 1, 10 do local ang, dist = (a / 10) * math.pi * 2 + math.random(), 2.5 + (a * 0.45); local gCF, ok = Fn.findGroundedCFrame(flatCharCF * CFrame.new(math.cos(ang) * dist, 0, math.sin(ang) * dist), footHeight, 40); if ok then return gCF end end
        local pG, okS = Fn.findGroundedCFrame(flatCharCF, footHeight, 40); return okS and pG or flatCharCF
    end
    function Fn.applyPhysicsStateToAllClones()
        for _, c in ipairs(State.Clones) do
            if c.hrp and c.hrp.Parent and c.hum then
                local sa = true
                if State.CloneMoveMode == "Stay" or State.CloneMoveMode == "Build" then sa = true; c.buildCFrame = c.hrp.CFrame; c.frozenCFrame = c.hrp.CFrame
                elseif State.CloneMoveMode == "Follow" or State.CloneMoveMode == "Mirror" or State.CloneMoveMode == "Wander" then sa = not State.ClonePhysicsEnabled
                elseif State.CloneMoveMode == "Formation" then sa = not (State.CloneFormation == "Back Scatter" and State.ClonePhysicsEnabled) end
                c.hrp.Anchored = sa; c.hum.AutoRotate = not sa
                if not sa then c.hrp.AssemblyLinearVelocity = Vector3.zero; c.hrp.AssemblyAngularVelocity = Vector3.zero end
            end
        end
    end

    function Fn.spawnClientClone(customUserId, overrideCFrame)
        local char = S.LocalPlayer.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local myHum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hrp then return false, "No Character" end
        local clonedModel, importedName = nil, nil
        if customUserId and tonumber(customUserId) then
            local uid = tonumber(customUserId); local okN, un = pcall(function() return S.Players:GetNameFromUserIdAsync(uid) end)
            importedName = (okN and un) or ("User_" .. tostring(uid))
            local okM, rig = pcall(function() return S.Players:CreateHumanoidModelFromUserId(uid) end); if okM and rig then clonedModel = rig end
        end
        if not clonedModel then local prev = char.Archivable; char.Archivable = true; local okC, copy = pcall(function() return char:Clone() end); char.Archivable = prev; if okC and copy then clonedModel = copy end end
        if not clonedModel then return false, "Clone/Avatar Failed" end
        for _, d in ipairs(clonedModel:GetDescendants()) do if d:IsA("BaseScript") or d:IsA("ForceField") then d:Destroy() elseif d:IsA("BasePart") then d.CanCollide = false; d.Massless = true end end
        local cHrp, cHum = clonedModel:FindFirstChild("HumanoidRootPart"), clonedModel:FindFirstChildOfClass("Humanoid")
        if not cHrp or not cHum then clonedModel:Destroy(); return false, "Missing RootPart/Humanoid" end
        cHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None; cHum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff; cHum.PlatformStand = false
        cHum.WalkSpeed = myHum and myHum.WalkSpeed or 16; cHum.JumpPower = myHum and myHum.JumpPower or 50
        local cAnim = cHum:FindFirstChildOfClass("Animator") or Instance.new("Animator", cHum)
        local idx = #State.Clones + 1; local fl = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
        local flatCharCF = CFrame.lookAt(hrp.Position, hrp.Position + ((fl.Magnitude > 0.01) and fl.Unit or Vector3.new(0, 0, -1)))
        local footHeight = cHum.HipHeight + (cHrp.Size.Y * 0.5)
        local spawnCF = overrideCFrame or Fn.findSafeGroundedSpawnCF(flatCharCF, footHeight, true)
        clonedModel.Name = "zpost_Clone_" .. tostring(idx); clonedModel:PivotTo(spawnCF); clonedModel.Parent = Fn.ensureCloneFolder()
        local cloneData = {
            model = clonedModel, hrp = cHrp, hum = cHum, animator = cAnim, customUserId = customUserId and tonumber(customUserId) or nil,
            displayName = importedName or ("Clone #" .. tostring(idx)), footHeight = footHeight, isMovingState = false,
            frozenCFrame = spawnCF, buildCFrame = spawnCF, scatterOffset = Fn.generateBackScatterOffset(State.CloneSpacing),
            wanderTarget = nil, wanderNextTick = 0, lastJumpTick = 0, pathWaypoints = nil, pathWaypointIdx = 1, lastPathCompute = 0, stuckTimer = 0
        }
        Fn.applyLocomotionToClone(cloneData, (State.ActivePackEntry and State.ActivePackEntry.tracks) or nil)
        if State.CloneApplyTarget ~= "Me" and State.CloneSyncEmotes and State.CurrentTrack and State.CurrentTrack.IsPlaying and State.ActiveEmoteContentId then
            Fn.playEmoteOnClone(cloneData, State.ActiveEmoteContentId, State.CurrentTrack.Speed, State.CurrentTrack.Looped, State.CurrentTrack.TimePosition)
        end
        State.Clones[idx] = cloneData; Fn.applyPhysicsStateToAllClones()
        if State.CloneMoveMode == "Build" and Fn.selectTargetForBuild then Fn.selectTargetForBuild(cloneData) end
        if Fn.updateCloneStatusUI then Fn.updateCloneStatusUI() end
        return true, cloneData
    end

    -- Spawn 3D Model by Asset ID OR Primitive Prop ("Box"|"Ball"|"Wedge"|"Neon")
    function Fn.spawnBuildModel(assetIdOrShape, overrideCF)
        local cam = S.Workspace.CurrentCamera
        local basePos = (cam and (cam.CFrame.Position + cam.CFrame.LookVector * 12)) or Vector3.new(0, 10, 0)
        local spawnCF = overrideCF or CFrame.new(basePos)
        local propModel, rootPart, propName, footH = nil, nil, "Prop", 2.0
        local numId = tonumber(tostring(assetIdOrShape):match("%d+"))

        if numId then
            local okObj, objs = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(numId)) end)
            if not okObj or type(objs) ~= "table" or not objs[1] then return false, "Failed Model ID" end
            local inst = objs[1]
            if inst:IsA("Model") then propModel = inst else propModel = Instance.new("Model"); inst.Parent = propModel end
            propName = "Model_" .. tostring(numId)
            for _, d in ipairs(propModel:GetDescendants()) do
                if d:IsA("BaseScript") then d:Destroy()
                elseif d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; if not rootPart then rootPart = d end end
            end
            if not rootPart then propModel:Destroy(); return false, "No BaseParts in Model" end
            propModel.PrimaryPart = propModel.PrimaryPart or rootPart
            rootPart = propModel.PrimaryPart
            local _, sz = propModel:GetBoundingBox(); footH = sz.Y * 0.5
        else
            local shape = tostring(assetIdOrShape or "Box")
            propModel = Instance.new("Model"); propName = shape .. " #" .. tostring(#State.BuildProps + 1)
            local p = Instance.new("Part", propModel); p.Name = "Root"; p.Anchored = true; p.CanCollide = false; p.Size = Vector3.new(4, 4, 4)
            if shape == "Ball" then p.Shape = Enum.PartType.Ball; p.Color = Color3.fromRGB(0, 185, 255)
            elseif shape == "Wedge" then p:Destroy(); p = Instance.new("WedgePart", propModel); p.Name = "Root"; p.Anchored = true; p.CanCollide = false; p.Size = Vector3.new(4, 4, 4); p.Color = Color3.fromRGB(255, 165, 45)
            elseif shape == "Neon" then p.Material = Enum.Material.Neon; p.Color = Color3.fromRGB(165, 95, 255); p.Size = Vector3.new(4, 1, 4); footH = 0.5
            else p.Color = Color3.fromRGB(130, 145, 170) end
            propModel.PrimaryPart = p; rootPart = p; if shape ~= "Neon" then footH = 2.0 end
        end

        propModel.Name = "zpost_Prop_" .. tostring(#State.BuildProps + 1)
        propModel:PivotTo(spawnCF)
        propModel.Parent = Fn.ensureCloneFolder()

        local propData = {
            isProp = true, model = propModel, hrp = rootPart, displayName = propName,
            assetId = numId, shape = (not numId) and tostring(assetIdOrShape) or nil,
            footHeight = footH, buildCFrame = rootPart.CFrame, frozenCFrame = rootPart.CFrame
        }
        State.BuildProps[#State.BuildProps + 1] = propData
        if State.CloneMoveMode == "Build" and Fn.selectTargetForBuild then Fn.selectTargetForBuild(propData) end
        return true, propData
    end

    function Fn.spawnMultipleClones(count)
        local n, spawned = math.clamp(math.floor(tonumber(count) or 1), 1, 50), 0
        for _ = 1, n do if Fn.spawnClientClone(nil, nil) then spawned += 1 end end
        if State.CloneFormation == "Back Scatter" and State.CloneMoveMode == "Formation" then Fn.triggerRadiusVisual(2.2) end
        return spawned
    end
    function Fn.rerollBackScatterOffsets()
        local char = S.LocalPlayer.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local flatCharCF = nil
        if hrp then local fl = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z); flatCharCF = CFrame.lookAt(hrp.Position, hrp.Position + ((fl.Magnitude > 0.01) and fl.Unit or Vector3.new(0, 0, -1))) end
        for _, c in ipairs(State.Clones) do
            c.scatterOffset = Fn.generateBackScatterOffset(State.CloneSpacing)
            if State.CloneFormation == "Back Scatter" and State.ClonePhysicsEnabled and c.hrp and c.hrp.Parent and flatCharCF then
                c.hrp.AssemblyLinearVelocity = Vector3.zero; c.model:PivotTo(Fn.findSafeGroundedSpawnCF(flatCharCF, c.footHeight or 3.0, true))
            end
        end
    end
    function Fn.removeSpecificTarget(t)
        if not t then return end
        if State.SelectedTarget == t and Fn.selectTargetForBuild then Fn.selectTargetForBuild(nil) end
        local list = t.isProp and State.BuildProps or State.Clones
        for i = #list, 1, -1 do if list[i] == t then table.remove(list, i); break end end
        if t.model then Fn.safe(function() t.model:Destroy() end) end
        if Fn.updateCloneStatusUI then Fn.updateCloneStatusUI() end
    end
    function Fn.removeLastClone() if #State.Clones > 0 then Fn.removeSpecificTarget(State.Clones[#State.Clones]) end end
    function Fn.clearAllClones()
        if Fn.selectTargetForBuild then Fn.selectTargetForBuild(nil) end
        for i = #State.Clones, 1, -1 do local c = State.Clones[i]; State.Clones[i] = nil; if c and c.model then Fn.safe(function() c.model:Destroy() end) end end
        for i = #State.BuildProps, 1, -1 do local p = State.BuildProps[i]; State.BuildProps[i] = nil; if p and p.model then Fn.safe(function() p.model:Destroy() end) end end
        if State.CloneFolder and State.CloneFolder.Parent then for _, ch in ipairs(State.CloneFolder:GetChildren()) do if ch:IsA("Model") then Fn.safe(function() ch:Destroy() end) end end end
        if Fn.updateCloneStatusUI then Fn.updateCloneStatusUI() end
    end
    function Fn.freezeAllClonesAtCurrentSpot()
        State.CloneMoveMode = "Stay"
        if Fn.exitBuildMode then Fn.exitBuildMode() end
        for _, c in ipairs(State.Clones) do
            if c.hrp and c.hrp.Parent then
                c.hrp.Anchored = true; c.hrp.AssemblyLinearVelocity = Vector3.zero; c.frozenCFrame = c.hrp.CFrame; c.buildCFrame = c.hrp.CFrame
                if c.hum then c.hum:Move(Vector3.zero, false) end
                if c.isMovingState then c.isMovingState = false; if c.walkTrack then Fn.safe(function() c.walkTrack:Stop(0.15) end) end; if c.idleTrack and not c.idleTrack.IsPlaying then Fn.safe(function() c.idleTrack:Play(0.15) end) end end
            end
        end
        if Fn.updateBuildDockVisibility then Fn.updateBuildDockVisibility() end
        if Fn.updateCloneStatusUI then Fn.updateCloneStatusUI() end
    end

    function Fn.computeFormationCFrame(hrpCF, i, total, formation, spacing, elapsed, cloneData)
        local pos, look = hrpCF.Position, hrpCF.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z); flatLook = (flatLook.Magnitude < 0.01) and Vector3.new(0, 0, -1) or flatLook.Unit
        local baseCF = CFrame.lookAt(pos, pos + flatLook)
        if formation == "Back" then local cols = math.min(4, total); local row = math.floor((i - 1) / cols) + 1; local colIdx = (i - 1) % cols; local rc = math.min(cols, total - ((row - 1) * cols)); return baseCF * CFrame.new((colIdx - (rc - 1) / 2) * (spacing * 0.75), 0, row * (spacing * 0.85))
        elseif formation == "Back Scatter" then local off = (cloneData and cloneData.scatterOffset) or Vector3.new(0, 0, spacing); return baseCF * CFrame.new(off.X, 0, off.Z)
        elseif formation == "Line" then return baseCF * CFrame.new(((i % 2 == 1) and -1 or 1) * math.ceil(i / 2) * (spacing * 0.75), 0, 0.4)
        elseif formation == "V-Wing" then local r = math.ceil(i / 2); return baseCF * CFrame.new(((i % 2 == 1) and -1 or 1) * r * (spacing * 0.72), 0, r * (spacing * 0.8))
        elseif formation == "Semi-Circle" then local a = -math.pi * 0.5 + (((total == 1) and 0.5 or ((i - 1) / (total - 1))) * math.pi); return baseCF * CFrame.new(math.sin(a) * spacing, 0, math.cos(a) * spacing)
        elseif formation == "Diamond" then local r = spacing * (math.floor((i - 1) / 4) + 1); local o = { Vector3.new(0,0,-r), Vector3.new(r,0,0), Vector3.new(0,0,r), Vector3.new(-r,0,0) }; return baseCF * CFrame.new(o[((i - 1) % 4) + 1])
        elseif formation == "Grid" then local cols = math.max(2, math.ceil(math.sqrt(total))); return baseCF * CFrame.new((((i - 1) % cols) - (cols - 1) / 2) * (spacing * 0.75), 0, (math.floor((i - 1) / cols) + 1) * (spacing * 0.75))
        elseif formation == "Double Ring" then local isO = (i % 2 == 0) and (total > 2); local rt = isO and math.floor(total / 2) or math.ceil(total / 2); local rad = isO and (spacing * 1.45) or (spacing * 0.85); local ang = ((math.ceil(i / 2) - 1) / math.max(1, rt)) * (math.pi * 2) + (State.CloneCircleOrbit and (elapsed * (isO and -0.45 or 0.55)) or 0); local tp = pos + Vector3.new(math.cos(ang) * rad, 0, math.sin(ang) * rad); return CFrame.lookAt(tp, Vector3.new(pos.X, tp.Y, pos.Z))
        elseif formation == "Spiral" then local r = (spacing * 0.55) * math.sqrt(i); local ang = (i * 2.39996323) + (State.CloneCircleOrbit and (elapsed * 0.5) or 0); local tp = pos + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r); return CFrame.lookAt(tp, Vector3.new(pos.X, tp.Y, pos.Z))
        elseif formation == "Phalanx" then local ri = math.ceil(i / 2); return baseCF * CFrame.new(((ri % 2 == 1) and -1 or 1) * math.floor(ri / 2) * (spacing * 0.65), 0, ((i % 2 == 1) and -1 or 1) * (spacing * 0.75))
        elseif formation == "Wedge" then local r = math.ceil(i / 2); return baseCF * CFrame.new(((i % 2 == 1) and -1 or 1) * r * (spacing * 0.65), 0, -(spacing * 0.5) + r * (spacing * 0.55))
        elseif formation == "Halo" then local rad = math.max(3.5, spacing * 0.8); local ang = ((i - 1) / math.max(1, total)) * (math.pi * 2) + (State.CloneCircleOrbit and (elapsed * 0.8) or 0); local tp = pos + Vector3.new(math.cos(ang) * rad, 6.2, math.sin(ang) * rad); return CFrame.lookAt(tp, Vector3.new(pos.X, tp.Y, pos.Z))
        elseif formation == "Cross" then local d = (math.floor((i - 1) / 4) + 1) * (spacing * 0.75); local dirs = { Vector3.new(0,0,-d), Vector3.new(d,0,0), Vector3.new(0,0,d), Vector3.new(-d,0,0) }; return baseCF * CFrame.new(dirs[((i - 1) % 4) + 1])
        elseif formation == "Stairs" then return baseCF * CFrame.new(((i % 2 == 1) and -1 or 1) * (spacing * 0.45), i * 2.2, i * (spacing * 0.55))
        elseif formation == "Orbit Wave" then local rad = math.max(spacing, (total * (spacing * 0.42)) / (2 * math.pi)); local ang = ((i - 1) / math.max(1, total)) * (math.pi * 2) + (State.CloneCircleOrbit and (elapsed * 0.65) or 0); local tp = pos + Vector3.new(math.cos(ang) * rad, math.sin((elapsed * 2.8) + (i * 0.9)) * 1.4, math.sin(ang) * rad); return CFrame.lookAt(tp, Vector3.new(pos.X, tp.Y, pos.Z))
        else local rad = math.max(spacing, (total * (spacing * 0.42)) / (2 * math.pi)); local ang = ((i - 1) / math.max(1, total)) * (math.pi * 2) + (State.CloneCircleOrbit and (elapsed * 0.65) or 0); local tp = pos + Vector3.new(math.cos(ang) * rad, 0, math.sin(ang) * rad); return CFrame.lookAt(tp, Vector3.new(pos.X, tp.Y, pos.Z)) end
    end
end

-- SCREENGUI, BTOOLS BUILD DOCK & MOBILE FREECAM CONTROLLER
do
    local uiParent, isAlreadyScreenGui = Fn.getSafeUiParent()
    local ScreenGui = isAlreadyScreenGui and uiParent or Instance.new("ScreenGui")
    ScreenGui.Name = "zpost_EmoteAndAnimStudio"; ScreenGui.ResetOnSpawn = false; ScreenGui.IgnoreGuiInset = true; ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    if not isAlreadyScreenGui then
        if not pcall(function() ScreenGui.Parent = uiParent end) or not ScreenGui.Parent then ScreenGui.Parent = S.PlayerGui end
    end
    UI.ScreenGui = ScreenGui

    local BuildDock = Instance.new("Frame", ScreenGui)
    BuildDock.Name = "BToolsCloneBuildDock"; BuildDock.Size = UDim2.new(0, 286, 0, 152); BuildDock.Position = UDim2.new(0.5, -143, 1, -162)
    BuildDock.BackgroundColor3 = Color3.fromRGB(18, 22, 30); BuildDock.BackgroundTransparency = 0.04; BuildDock.BorderSizePixel = 0; BuildDock.Visible = false; BuildDock.Active = true; BuildDock.ZIndex = 30
    Instance.new("UICorner", BuildDock).CornerRadius = UDim.new(0, 12)
    local bStroke = Instance.new("UIStroke", BuildDock); bStroke.Color = Color3.fromRGB(255, 165, 35); bStroke.Thickness = 1.6

    local BuildTopBar = Instance.new("Frame", BuildDock); BuildTopBar.Size = UDim2.new(1, 0, 0, 24); BuildTopBar.BackgroundColor3 = Color3.fromRGB(28, 34, 46); BuildTopBar.BorderSizePixel = 0; BuildTopBar.Active = true; BuildTopBar.ZIndex = 31; Instance.new("UICorner", BuildTopBar).CornerRadius = UDim.new(0, 12)
    local BuildTitleLbl = Instance.new("TextLabel", BuildTopBar); BuildTitleLbl.Size = UDim2.new(1, -66, 1, 0); BuildTitleLbl.Position = UDim2.new(0, 8, 0, 0); BuildTitleLbl.BackgroundTransparency = 1
    BuildTitleLbl.Text = "🔨 BTools Builder • None"; BuildTitleLbl.TextColor3 = Color3.fromRGB(255, 215, 110); BuildTitleLbl.Font = Enum.Font.GothamBold; BuildTitleLbl.TextSize = 10; BuildTitleLbl.TextXAlignment = Enum.TextXAlignment.Left; BuildTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd; BuildTitleLbl.ZIndex = 32
    local ExitBuildBtn = Instance.new("TextButton", BuildTopBar); ExitBuildBtn.Size = UDim2.new(0, 52, 0, 18); ExitBuildBtn.Position = UDim2.new(1, -56, 0, 3); ExitBuildBtn.BackgroundColor3 = Color3.fromRGB(165, 50, 60); ExitBuildBtn.Text = "Exit"; ExitBuildBtn.TextColor3 = Color3.fromRGB(255, 255, 255); ExitBuildBtn.Font = Enum.Font.GothamBold; ExitBuildBtn.TextSize = 9; ExitBuildBtn.ZIndex = 32; Instance.new("UICorner", ExitBuildBtn).CornerRadius = UDim.new(0, 5)

    local bDragInput, bDragStart, bStartPos
    BuildTopBar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then bDragInput = i; bDragStart = i.Position; bStartPos = Vector2.new(BuildDock.AbsolutePosition.X, BuildDock.AbsolutePosition.Y) end end)
    S.UserInputService.InputChanged:Connect(function(i) if bDragInput and i == bDragInput then local d = i.Position - bDragStart; BuildDock.Position = UDim2.fromOffset(bStartPos.X + d.X, bStartPos.Y + d.Y) end end)
    S.UserInputService.InputEnded:Connect(function(i) if bDragInput and i == bDragInput then bDragInput = nil end end)

    local BToolsRow = Instance.new("Frame", BuildDock); BToolsRow.Size = UDim2.new(1, -12, 0, 26); BToolsRow.Position = UDim2.new(0, 6, 0, 28); BToolsRow.BackgroundTransparency = 1; BToolsRow.ZIndex = 31
    local bl = Instance.new("UIListLayout", BToolsRow); bl.FillDirection = Enum.FillDirection.Horizontal; bl.Padding = UDim.new(0, 4)
    UI.BToolButtons = {}
    local function mkBT(k, lbl, ws, bg)
        local b = Instance.new("TextButton", BToolsRow); b.Size = UDim2.new(ws, -3, 1, 0); b.BackgroundColor3 = bg; b.Text = lbl; b.TextColor3 = Color3.fromRGB(255, 255, 255); b.Font = Enum.Font.GothamBold; b.TextSize = 9; b.ZIndex = 32; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6); UI.BToolButtons[k] = b; return b
    end
    local btMoveBtn = mkBT("Move", "✥ Move", 0.21, Color3.fromRGB(0, 135, 225))
    local btRotBtn = mkBT("Rotate", "↻ Rotate", 0.22, Color3.fromRGB(38, 46, 62))
    local btPlaceBtn = mkBT("Place", "📍 Place", 0.21, Color3.fromRGB(38, 46, 62))
    local btDupBtn = mkBT("Dup", "⧉ Clone", 0.19, Color3.fromRGB(115, 65, 195))
    local btDelBtn = mkBT("Del", "🗑 Del", 0.17, Color3.fromRGB(165, 50, 60))

    local BSnapRow = Instance.new("Frame", BuildDock); BSnapRow.Size = UDim2.new(1, -12, 0, 22); BSnapRow.Position = UDim2.new(0, 6, 0, 58); BSnapRow.BackgroundTransparency = 1; BSnapRow.ZIndex = 31
    local SnapCycleBtn = Instance.new("TextButton", BSnapRow); SnapCycleBtn.Size = UDim2.new(0.42, -2, 1, 0); SnapCycleBtn.BackgroundColor3 = Color3.fromRGB(32, 39, 52); SnapCycleBtn.Text = "Snap: 0.5st | 15°"; SnapCycleBtn.TextColor3 = Color3.fromRGB(175, 220, 255); SnapCycleBtn.Font = Enum.Font.GothamBold; SnapCycleBtn.TextSize = 9; SnapCycleBtn.ZIndex = 32; Instance.new("UICorner", SnapCycleBtn).CornerRadius = UDim.new(0, 6)
    local GroundSnapBtn = Instance.new("TextButton", BSnapRow); GroundSnapBtn.Size = UDim2.new(0.30, -2, 1, 0); GroundSnapBtn.Position = UDim2.new(0.42, 2, 0, 0); GroundSnapBtn.BackgroundColor3 = Color3.fromRGB(28, 125, 85); GroundSnapBtn.Text = "⬇ Ground"; GroundSnapBtn.TextColor3 = Color3.fromRGB(255, 255, 255); GroundSnapBtn.Font = Enum.Font.GothamBold; GroundSnapBtn.TextSize = 9; GroundSnapBtn.ZIndex = 32; Instance.new("UICorner", GroundSnapBtn).CornerRadius = UDim.new(0, 6)
    local FaceMeBtn = Instance.new("TextButton", BSnapRow); FaceMeBtn.Size = UDim2.new(0.28, -2, 1, 0); FaceMeBtn.Position = UDim2.new(0.72, 2, 0, 0); FaceMeBtn.BackgroundColor3 = Color3.fromRGB(48, 58, 78); FaceMeBtn.Text = "👁 Face Cam"; FaceMeBtn.TextColor3 = Color3.fromRGB(255, 255, 255); FaceMeBtn.Font = Enum.Font.GothamBold; FaceMeBtn.TextSize = 9; FaceMeBtn.ZIndex = 32; Instance.new("UICorner", FaceMeBtn).CornerRadius = UDim.new(0, 6)

    -- Sub-Tabs inside Build Dock: Avatar | 3D Model | Cam
    local BSubTabRow = Instance.new("Frame", BuildDock); BSubTabRow.Size = UDim2.new(1, -12, 0, 20); BSubTabRow.Position = UDim2.new(0, 6, 0, 84); BSubTabRow.BackgroundColor3 = Color3.fromRGB(24, 29, 40); BSubTabRow.ZIndex = 31; Instance.new("UICorner", BSubTabRow).CornerRadius = UDim.new(0, 6)
    local bstAvatar = Instance.new("TextButton", BSubTabRow); bstAvatar.Size = UDim2.new(0.333, -2, 1, -2); bstAvatar.Position = UDim2.new(0, 1, 0, 1); bstAvatar.BackgroundColor3 = Color3.fromRGB(0, 135, 225); bstAvatar.Text = "Avatar Rig"; bstAvatar.TextColor3 = Color3.fromRGB(255, 255, 255); bstAvatar.Font = Enum.Font.GothamBold; bstAvatar.TextSize = 8; bstAvatar.ZIndex = 32; Instance.new("UICorner", bstAvatar).CornerRadius = UDim.new(0, 5)
    local bstModel = Instance.new("TextButton", BSubTabRow); bstModel.Size = UDim2.new(0.333, -2, 1, -2); bstModel.Position = UDim2.new(0.333, 1, 0, 1); bstModel.BackgroundColor3 = Color3.fromRGB(32, 39, 52); bstModel.Text = "3D Models"; bstModel.TextColor3 = Color3.fromRGB(200, 215, 235); bstModel.Font = Enum.Font.GothamBold; bstModel.TextSize = 8; bstModel.ZIndex = 32; Instance.new("UICorner", bstModel).CornerRadius = UDim.new(0, 5)
    local bstCam = Instance.new("TextButton", BSubTabRow); bstCam.Size = UDim2.new(0.333, -2, 1, -2); bstCam.Position = UDim2.new(0.666, 1, 0, 1); bstCam.BackgroundColor3 = Color3.fromRGB(32, 39, 52); bstCam.Text = "Freecam"; bstCam.TextColor3 = Color3.fromRGB(200, 215, 235); bstCam.Font = Enum.Font.GothamBold; bstCam.TextSize = 8; bstCam.ZIndex = 32; Instance.new("UICorner", bstCam).CornerRadius = UDim.new(0, 5)

    local AvatarPane = Instance.new("Frame", BuildDock); AvatarPane.Size = UDim2.new(1, -12, 0, 26); AvatarPane.Position = UDim2.new(0, 6, 0, 108); AvatarPane.BackgroundTransparency = 1; AvatarPane.ZIndex = 31
    local AvatarInputBox = Instance.new("TextBox", AvatarPane); AvatarInputBox.Size = UDim2.new(0.64, -3, 1, 0); AvatarInputBox.BackgroundColor3 = Color3.fromRGB(26, 32, 44); AvatarInputBox.PlaceholderText = "Import Username or UserId..."; AvatarInputBox.PlaceholderColor3 = Color3.fromRGB(130, 145, 170); AvatarInputBox.Text = ""; AvatarInputBox.TextColor3 = Color3.fromRGB(245, 250, 255); AvatarInputBox.Font = Enum.Font.Gotham; AvatarInputBox.TextSize = 10; AvatarInputBox.ClearTextOnFocus = false; AvatarInputBox.ZIndex = 32; Instance.new("UICorner", AvatarInputBox).CornerRadius = UDim.new(0, 6)
    local ImportAvatarBtn = Instance.new("TextButton", AvatarPane); ImportAvatarBtn.Size = UDim2.new(0.36, -1, 1, 0); ImportAvatarBtn.Position = UDim2.new(0.64, 2, 0, 0); ImportAvatarBtn.BackgroundColor3 = Color3.fromRGB(0, 145, 230); ImportAvatarBtn.Text = "+ Import Rig"; ImportAvatarBtn.TextColor3 = Color3.fromRGB(255, 255, 255); ImportAvatarBtn.Font = Enum.Font.GothamBold; ImportAvatarBtn.TextSize = 9; ImportAvatarBtn.ZIndex = 32; Instance.new("UICorner", ImportAvatarBtn).CornerRadius = UDim.new(0, 6)

    local ModelPane = Instance.new("Frame", BuildDock); ModelPane.Size = UDim2.new(1, -12, 0, 26); ModelPane.Position = UDim2.new(0, 6, 0, 108); ModelPane.BackgroundTransparency = 1; ModelPane.Visible = false; ModelPane.ZIndex = 31
    local ModelIdBox = Instance.new("TextBox", ModelPane); ModelIdBox.Size = UDim2.new(0.36, -2, 1, 0); ModelIdBox.BackgroundColor3 = Color3.fromRGB(26, 32, 44); ModelIdBox.PlaceholderText = "Model ID..."; ModelIdBox.PlaceholderColor3 = Color3.fromRGB(130, 145, 170); ModelIdBox.Text = ""; ModelIdBox.TextColor3 = Color3.fromRGB(245, 250, 255); ModelIdBox.Font = Enum.Font.Gotham; ModelIdBox.TextSize = 9; ModelIdBox.ClearTextOnFocus = false; ModelIdBox.ZIndex = 32; Instance.new("UICorner", ModelIdBox).CornerRadius = UDim.new(0, 6)
    local SpawnIdBtn = Instance.new("TextButton", ModelPane); SpawnIdBtn.Size = UDim2.new(0.20, -2, 1, 0); SpawnIdBtn.Position = UDim2.new(0.36, 1, 0, 0); SpawnIdBtn.BackgroundColor3 = Color3.fromRGB(0, 145, 230); SpawnIdBtn.Text = "+ID"; SpawnIdBtn.TextColor3 = Color3.fromRGB(255, 255, 255); SpawnIdBtn.Font = Enum.Font.GothamBold; SpawnIdBtn.TextSize = 9; SpawnIdBtn.ZIndex = 32; Instance.new("UICorner", SpawnIdBtn).CornerRadius = UDim.new(0, 6)
    for idx, sh in ipairs({ "Box", "Ball", "Wedge", "Neon" }) do
        local pb = Instance.new("TextButton", ModelPane); pb.Size = UDim2.new(0.11, -1, 1, 0); pb.Position = UDim2.new(0.56 + (idx - 1) * 0.11, 1, 0, 0); pb.BackgroundColor3 = Color3.fromRGB(48, 58, 78); pb.Text = sh:sub(1, 3); pb.TextColor3 = Color3.fromRGB(255, 255, 255); pb.Font = Enum.Font.GothamBold; pb.TextSize = 8; pb.ZIndex = 32; Instance.new("UICorner", pb).CornerRadius = UDim.new(0, 5)
        pb.MouseButton1Click:Connect(function() Fn.spawnBuildModel(sh, nil) end)
    end
    SpawnIdBtn.MouseButton1Click:Connect(function()
        local id = ModelIdBox.Text:match("%d+"); if not id then return end
        SpawnIdBtn.Text = "..."; task.spawn(function() local ok = Fn.spawnBuildModel(id, nil); SpawnIdBtn.Text = ok and "✓" or "Err"; task.delay(1.2, function() if SpawnIdBtn and SpawnIdBtn.Parent then SpawnIdBtn.Text = "+ID" end end) end)
    end)

    local CamPane = Instance.new("Frame", BuildDock); CamPane.Size = UDim2.new(1, -12, 0, 26); CamPane.Position = UDim2.new(0, 6, 0, 108); CamPane.BackgroundTransparency = 1; CamPane.Visible = false; CamPane.ZIndex = 31
    local CamSpeedBtn = Instance.new("TextButton", CamPane); CamSpeedBtn.Size = UDim2.new(0.34, -2, 1, 0); CamSpeedBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 155); CamSpeedBtn.Text = "Speed: 1x"; CamSpeedBtn.TextColor3 = Color3.fromRGB(255, 255, 255); CamSpeedBtn.Font = Enum.Font.GothamBold; CamSpeedBtn.TextSize = 9; CamSpeedBtn.ZIndex = 32; Instance.new("UICorner", CamSpeedBtn).CornerRadius = UDim.new(0, 6)
    local ResetCamBtn = Instance.new("TextButton", CamPane); ResetCamBtn.Size = UDim2.new(0.33, -2, 1, 0); ResetCamBtn.Position = UDim2.new(0.34, 1, 0, 0); ResetCamBtn.BackgroundColor3 = Color3.fromRGB(52, 62, 82); ResetCamBtn.Text = "Reset Cam"; ResetCamBtn.TextColor3 = Color3.fromRGB(255, 255, 255); ResetCamBtn.Font = Enum.Font.GothamBold; ResetCamBtn.TextSize = 9; ResetCamBtn.ZIndex = 32; Instance.new("UICorner", ResetCamBtn).CornerRadius = UDim.new(0, 6)
    local TpMeBtn = Instance.new("TextButton", CamPane); TpMeBtn.Size = UDim2.new(0.33, -1, 1, 0); TpMeBtn.Position = UDim2.new(0.67, 1, 0, 0); TpMeBtn.BackgroundColor3 = Color3.fromRGB(28, 130, 85); TpMeBtn.Text = "TP Body Here"; TpMeBtn.TextColor3 = Color3.fromRGB(255, 255, 255); TpMeBtn.Font = Enum.Font.GothamBold; TpMeBtn.TextSize = 8; TpMeBtn.ZIndex = 32; Instance.new("UICorner", TpMeBtn).CornerRadius = UDim.new(0, 6)

    local function switchBSubTab(t)
        State.BuildSubTab = t
        AvatarPane.Visible = (t == "Avatar"); ModelPane.Visible = (t == "Model"); CamPane.Visible = (t == "Cam")
        bstAvatar.BackgroundColor3 = (t == "Avatar") and Color3.fromRGB(0, 135, 225) or Color3.fromRGB(32, 39, 52)
        bstModel.BackgroundColor3 = (t == "Model") and Color3.fromRGB(0, 135, 225) or Color3.fromRGB(32, 39, 52)
        bstCam.BackgroundColor3 = (t == "Cam") and Color3.fromRGB(0, 135, 225) or Color3.fromRGB(32, 39, 52)
    end
    bstAvatar.MouseButton1Click:Connect(function() switchBSubTab("Avatar") end)
    bstModel.MouseButton1Click:Connect(function() switchBSubTab("Model") end)
    bstCam.MouseButton1Click:Connect(function() switchBSubTab("Cam") end)

    local BuildHintLbl = Instance.new("TextLabel", BuildDock); BuildHintLbl.Size = UDim2.new(1, -12, 0, 14); BuildHintLbl.Position = UDim2.new(0, 6, 0, 136); BuildHintLbl.BackgroundTransparency = 1; BuildHintLbl.Text = "Character Frozen + Anti-Fling ON • Drag screen to look • D-Pad to fly"; BuildHintLbl.TextColor3 = Color3.fromRGB(150, 168, 195); BuildHintLbl.Font = Enum.Font.Gotham; BuildHintLbl.TextSize = 8; BuildHintLbl.ZIndex = 32

    -- Mobile Custom Freecam D-Pad Controller (Left Side)
    local FreeCamPad = Instance.new("Frame", ScreenGui); FreeCamPad.Name = "MobileFreeCamPad"; FreeCamPad.Size = UDim2.new(0, 126, 0, 126); FreeCamPad.Position = UDim2.new(0, 16, 1, -148); FreeCamPad.BackgroundColor3 = Color3.fromRGB(16, 20, 28); FreeCamPad.BackgroundTransparency = 0.28; FreeCamPad.Visible = false; FreeCamPad.ZIndex = 28; Instance.new("UICorner", FreeCamPad).CornerRadius = UDim.new(0, 14)
    local fcpStroke = Instance.new("UIStroke", FreeCamPad); fcpStroke.Color = Color3.fromRGB(0, 175, 255); fcpStroke.Thickness = 1.2
    local activeDirs = { f=0, b=0, l=0, r=0, u=0, d=0 }
    local function updateMoveVec() State.FreeCamInput = Vector3.new(activeDirs.r - activeDirs.l, activeDirs.u - activeDirs.d, activeDirs.b - activeDirs.f) end
    local function mkPadBtn(txt, x, y, w, h, key, col)
        local b = Instance.new("TextButton", FreeCamPad); b.Size = UDim2.new(0, w, 0, h); b.Position = UDim2.new(0, x, 0, y); b.BackgroundColor3 = col or Color3.fromRGB(34, 42, 58); b.BackgroundTransparency = 0.15; b.Text = txt; b.TextColor3 = Color3.fromRGB(255, 255, 255); b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.ZIndex = 29; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        b.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then activeDirs[key] = 1; updateMoveVec(); b.BackgroundColor3 = Color3.fromRGB(0, 145, 230) end end)
        b.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then activeDirs[key] = 0; updateMoveVec(); b.BackgroundColor3 = col or Color3.fromRGB(34, 42, 58) end end)
    end
    mkPadBtn("▲", 43, 6, 38, 36, "f"); mkPadBtn("▼", 43, 84, 38, 36, "b"); mkPadBtn("◀", 5, 45, 36, 36, "l"); mkPadBtn("▶", 83, 45, 36, 36, "r")
    mkPadBtn("⬆", 88, 6, 32, 32, "u", Color3.fromRGB(28, 125, 85)); mkPadBtn("⬇", 5, 6, 32, 32, "d", Color3.fromRGB(165, 55, 65))

    local camSpds, csIdx = { 24, 48, 90, 12 }, 1
    CamSpeedBtn.MouseButton1Click:Connect(function() csIdx = (csIdx % #camSpds) + 1; State.FreeCamSpeed = camSpds[csIdx]; CamSpeedBtn.Text = "Speed: " .. (csIdx == 1 and "1x" or csIdx == 2 and "2x" or csIdx == 3 and "4x" or "0.5x") end)
    ResetCamBtn.MouseButton1Click:Connect(function()
        local ch = S.LocalPlayer.Character; local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if hrp then State.FreeCamCF = hrp.CFrame * CFrame.new(0, 4, 10); local rx, ry = State.FreeCamCF:ToEulerAnglesYXZ(); State.FreeCamPitch = rx; State.FreeCamYaw = ry end
    end)
    TpMeBtn.MouseButton1Click:Connect(function()
        local ch = S.LocalPlayer.Character; local hrp = ch and ch:FindFirstChild("HumanoidRootPart"); local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        if hrp and State.FreeCamCF then local g = Fn.findGroundedCFrame(CFrame.new(State.FreeCamCF.Position), hum and (hum.HipHeight + hrp.Size.Y*0.5) or 3, 60); hrp.CFrame = g; State.BuildSavedCharCF = g end
    end)

    function Fn.enterBuildMode()
        if State.BuildModeActive then return end
        State.BuildModeActive = true
        local char = S.LocalPlayer.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hrp and hum then
            State.BuildSavedCharCF = hrp.CFrame; State.BuildSavedWalkSpeed = hum.WalkSpeed; State.BuildSavedJumpPower = hum.JumpPower
            hrp.Anchored = true; hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
            hum.WalkSpeed = 0; hum.JumpPower = 0
        end
        pcall(function() require(S.LocalPlayer.PlayerScripts:WaitForChild("PlayerModule")):GetControls():Disable() end)
        local cam = S.Workspace.CurrentCamera
        if cam then
            State.FreeCamCF = cam.CFrame; local rx, ry = cam.CFrame:ToEulerAnglesYXZ(); State.FreeCamPitch = rx; State.FreeCamYaw = ry
            cam.CameraType = Enum.CameraType.Scriptable
        end
        FreeCamPad.Visible = true
    end

    function Fn.exitBuildMode()
        if not State.BuildModeActive then return end
        State.BuildModeActive = false
        activeDirs = { f=0, b=0, l=0, r=0, u=0, d=0 }; updateMoveVec()
        FreeCamPad.Visible = false
        local char = S.LocalPlayer.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hrp then hrp.Anchored = false; hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero end
        if hum then hum.WalkSpeed = State.BuildSavedWalkSpeed or 16; hum.JumpPower = State.BuildSavedJumpPower or 50 end
        pcall(function() require(S.LocalPlayer.PlayerScripts:WaitForChild("PlayerModule")):GetControls():Enable() end)
        local cam = S.Workspace.CurrentCamera
        if cam then cam.CameraType = Enum.CameraType.Custom; if hum then cam.CameraSubject = hum end end
    end

    local lookTouchInput, lastLookPos = nil, nil
    S.UserInputService.InputBegan:Connect(function(input, gp)
        if gp or not State.BuildModeActive then return end
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton1 then
            if not lookTouchInput then lookTouchInput = input; lastLookPos = input.Position end
        end
    end)
    S.UserInputService.InputChanged:Connect(function(input)
        if State.BuildModeActive and lookTouchInput and input == lookTouchInput then
            local delta = input.Position - lastLookPos; lastLookPos = input.Position
            State.FreeCamYaw -= delta.X * 0.0055; State.FreeCamPitch = math.clamp(State.FreeCamPitch - delta.Y * 0.0055, -1.45, 1.45)
        end
    end)
    S.UserInputService.InputEnded:Connect(function(input) if lookTouchInput and input == lookTouchInput then lookTouchInput = nil end end)

    State.Conns.freeCamConn = S.RunService.RenderStepped:Connect(function(dt)
        if not State.BuildModeActive or not State.FreeCamCF then return end
        local cam = S.Workspace.CurrentCamera; if not cam then return end
        local rotCF = CFrame.fromEulerAnglesYXZ(State.FreeCamPitch, State.FreeCamYaw, 0)
        local moveWorld = rotCF:VectorToWorldSpace(State.FreeCamInput) * (State.FreeCamSpeed * dt)
        State.FreeCamCF = CFrame.new(State.FreeCamCF.Position + moveWorld) * rotCF
        cam.CameraType = Enum.CameraType.Scriptable; cam.CFrame = State.FreeCamCF
    end)

    local SelectionBox3D = Instance.new("SelectionBox", ScreenGui); SelectionBox3D.Name = "zpost_BToolsSelectBox"; SelectionBox3D.Color3 = Color3.fromRGB(255, 185, 45); SelectionBox3D.SurfaceColor3 = Color3.fromRGB(255, 185, 45); SelectionBox3D.SurfaceTransparency = 0.85; SelectionBox3D.LineThickness = 0.05
    local MoveHandles3D = Instance.new("Handles", ScreenGui); MoveHandles3D.Name = "zpost_BToolsMoveHandles"; MoveHandles3D.Style = Enum.HandlesStyle.Movement; MoveHandles3D.Color3 = Color3.fromRGB(0, 195, 255); MoveHandles3D.Visible = false
    local RotateHandles3D = Instance.new("ArcHandles", ScreenGui); RotateHandles3D.Name = "zpost_BToolsRotateHandles"; RotateHandles3D.Color3 = Color3.fromRGB(255, 155, 45); RotateHandles3D.Visible = false

    function Fn.refreshBToolsHandles()
        local sel = (State.CloneMoveMode == "Build") and State.SelectedTarget or nil
        if sel and sel.hrp and sel.hrp.Parent and sel.model and sel.model.Parent then
            SelectionBox3D.Adornee = sel.model; MoveHandles3D.Adornee = sel.hrp; RotateHandles3D.Adornee = sel.hrp
            MoveHandles3D.Visible = (State.BuildTool == "Move"); RotateHandles3D.Visible = (State.BuildTool == "Rotate")
            BuildTitleLbl.Text = "🔨 BTools • " .. tostring(sel.displayName or "Object")
        else
            SelectionBox3D.Adornee = nil; MoveHandles3D.Adornee = nil; RotateHandles3D.Adornee = nil
            MoveHandles3D.Visible = false; RotateHandles3D.Visible = false; BuildTitleLbl.Text = "🔨 BTools Builder • Tap Clone/Model"
        end
        for k, btn in pairs(UI.BToolButtons) do
            if k == "Move" or k == "Rotate" or k == "Place" then btn.BackgroundColor3 = (State.BuildTool == k) and Color3.fromRGB(0, 135, 225) or Color3.fromRGB(38, 46, 62) end
        end
    end
    function Fn.selectTargetForBuild(t) State.SelectedTarget = t; Fn.refreshBToolsHandles() end
    function Fn.updateBuildDockVisibility()
        local isBuild = (State.CloneMoveMode == "Build"); BuildDock.Visible = isBuild
        if isBuild then
            Fn.enterBuildMode()
            if not State.SelectedTarget then State.SelectedTarget = State.Clones[#State.Clones] or State.BuildProps[#State.BuildProps] end
        else
            Fn.exitBuildMode(); State.SelectedTarget = nil
        end
        Fn.refreshBToolsHandles()
    end

    local AxisVectors = { [Enum.NormalId.Right]=Vector3.new(1,0,0), [Enum.NormalId.Left]=Vector3.new(-1,0,0), [Enum.NormalId.Top]=Vector3.new(0,1,0), [Enum.NormalId.Bottom]=Vector3.new(0,-1,0), [Enum.NormalId.Back]=Vector3.new(0,0,1), [Enum.NormalId.Front]=Vector3.new(0,0,-1) }
    MoveHandles3D.MouseButton1Down:Connect(function() if State.SelectedTarget and State.SelectedTarget.hrp then State.HandleDragBaseCF = State.SelectedTarget.hrp.CFrame end end)
    MoveHandles3D.MouseDrag:Connect(function(face, dist)
        local sel = State.SelectedTarget; if not sel or not sel.hrp or not State.HandleDragBaseCF then return end
        local snap = State.BuildMoveSnap; local sd = (snap > 0) and (math.floor((dist / snap) + 0.5) * snap) or dist
        local newCF = State.HandleDragBaseCF * CFrame.new((AxisVectors[face] or Vector3.zero) * sd)
        sel.hrp.Anchored = true; if sel.isProp then sel.model:PivotTo(newCF) else sel.hrp.CFrame = newCF end
        sel.buildCFrame = newCF; sel.frozenCFrame = newCF
    end)
    RotateHandles3D.MouseButton1Down:Connect(function() if State.SelectedTarget and State.SelectedTarget.hrp then State.HandleDragBaseCF = State.SelectedTarget.hrp.CFrame end end)
    RotateHandles3D.MouseDrag:Connect(function(axis, relAng)
        local sel = State.SelectedTarget; if not sel or not sel.hrp or not State.HandleDragBaseCF then return end
        local sr = math.rad(State.BuildRotSnapDeg); local sa = (sr > 0) and (math.floor((relAng / sr) + 0.5) * sr) or relAng
        local rotCF = (axis == Enum.Axis.X and CFrame.Angles(sa,0,0)) or (axis == Enum.Axis.Y and CFrame.Angles(0,sa,0)) or (axis == Enum.Axis.Z and CFrame.Angles(0,0,sa)) or CFrame.identity
        local newCF = State.HandleDragBaseCF * rotCF
        sel.hrp.Anchored = true; if sel.isProp then sel.model:PivotTo(newCF) else sel.hrp.CFrame = newCF end
        sel.buildCFrame = newCF; sel.frozenCFrame = newCF
    end)

    btMoveBtn.MouseButton1Click:Connect(function() State.BuildTool = "Move"; Fn.refreshBToolsHandles() end)
    btRotBtn.MouseButton1Click:Connect(function() State.BuildTool = "Rotate"; Fn.refreshBToolsHandles() end)
    btPlaceBtn.MouseButton1Click:Connect(function() State.BuildTool = "Place"; Fn.refreshBToolsHandles() end)
    btDupBtn.MouseButton1Click:Connect(function()
        local sel = State.SelectedTarget
        if sel and sel.isProp then Fn.spawnBuildModel(sel.assetId or sel.shape, sel.hrp.CFrame * CFrame.new(3,0,0))
        else Fn.spawnClientClone(sel and sel.customUserId or nil, sel and sel.hrp and (sel.hrp.CFrame * CFrame.new(3,0,0)) or nil) end
    end)
    btDelBtn.MouseButton1Click:Connect(function() if State.SelectedTarget then Fn.removeSpecificTarget(State.SelectedTarget) else Fn.removeLastClone() end end)

    local SNAPS = { {m=0.5,r=15,l="Snap: 0.5st | 15°"}, {m=1.0,r=45,l="Snap: 1.0st | 45°"}, {m=2.0,r=90,l="Snap: 2.0st | 90°"}, {m=0,r=0,l="Snap: Free | Free"} }
    local sIdx = 1
    SnapCycleBtn.MouseButton1Click:Connect(function() sIdx = (sIdx % #SNAPS) + 1; local p = SNAPS[sIdx]; State.BuildMoveSnap = p.m; State.BuildRotSnapDeg = p.r; SnapCycleBtn.Text = p.l end)
    GroundSnapBtn.MouseButton1Click:Connect(function()
        local sel = State.SelectedTarget; if not sel or not sel.hrp then return end
        local g, ok = Fn.findGroundedCFrame(sel.hrp.CFrame, sel.footHeight or 3.0, 80)
        if ok then if sel.isProp then sel.model:PivotTo(g) else sel.hrp.CFrame = g end; sel.buildCFrame = g; sel.frozenCFrame = g end
    end)
    FaceMeBtn.MouseButton1Click:Connect(function()
        local sel = State.SelectedTarget; local cam = S.Workspace.CurrentCamera
        if not sel or not sel.hrp or not cam then return end
        local newCF = CFrame.lookAt(sel.hrp.Position, Vector3.new(cam.CFrame.Position.X, sel.hrp.Position.Y, cam.CFrame.Position.Z))
        if sel.isProp then sel.model:PivotTo(newCF) else sel.hrp.CFrame = newCF end; sel.buildCFrame = newCF; sel.frozenCFrame = newCF
    end)
    ExitBuildBtn.MouseButton1Click:Connect(function() Fn.freezeAllClonesAtCurrentSpot() end)

    ImportAvatarBtn.MouseButton1Click:Connect(function()
        local clean = (AvatarInputBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", ""); if clean == "" then return end
        ImportAvatarBtn.Text = "Loading..."
        task.spawn(function()
            local uid = tonumber(clean)
            if not uid then local okId, rId = pcall(function() return S.Players:GetUserIdFromNameAsync(clean) end); if okId and rId then uid = rId end end
            if not uid then ImportAvatarBtn.Text = "Not Found!"; task.delay(1.4, function() if ImportAvatarBtn and ImportAvatarBtn.Parent then ImportAvatarBtn.Text = "+ Import Rig" end end); return end
            local ok, res = Fn.spawnClientClone(uid, nil)
            ImportAvatarBtn.Text = (ok and res) and "✓ Imported" or "Failed"
            task.delay(1.4, function() if ImportAvatarBtn and ImportAvatarBtn.Parent then ImportAvatarBtn.Text = "+ Import Rig" end end)
        end)
    end)

    State.Conns.buildTapConn = S.UserInputService.InputBegan:Connect(function(input, gp)
        if gp or State.CloneMoveMode ~= "Build" then return end
        if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        local cam = S.Workspace.CurrentCamera; if not cam then return end
        local ray = cam:ViewportPointToRay(input.Position.X, input.Position.Y)
        local cp = RaycastParams.new(); cp.FilterType = Enum.RaycastFilterType.Include; cp.FilterDescendantsInstances = { Fn.ensureCloneFolder() }
        local cHit = S.Workspace:Raycast(ray.Origin, ray.Direction * 500, cp)
        if cHit and cHit.Instance then
            for _, c in ipairs(State.Clones) do if c.model and cHit.Instance:IsDescendantOf(c.model) then Fn.selectTargetForBuild(c); return end end
            for _, p in ipairs(State.BuildProps) do if p.model and cHit.Instance:IsDescendantOf(p.model) then Fn.selectTargetForBuild(p); return end end
        end
        if State.BuildTool == "Place" and State.SelectedTarget and State.SelectedTarget.hrp then
            local wHit = S.Workspace:Raycast(ray.Origin, ray.Direction * 500, Fn.buildGroundRayParams())
            if wHit and wHit.Instance then
                local sel = State.SelectedTarget; local snap = State.BuildMoveSnap
                local hx, hy, hz = wHit.Position.X, wHit.Position.Y + (sel.footHeight or 3.0), wHit.Position.Z
                if snap > 0 then hx = math.floor((hx / snap) + 0.5) * snap; hz = math.floor((hz / snap) + 0.5) * snap end
                local pCF = CFrame.new(hx, hy, hz) * (sel.hrp.CFrame - sel.hrp.CFrame.Position)
                sel.hrp.Anchored = true; if sel.isProp then sel.model:PivotTo(pCF) else sel.hrp.CFrame = pCF end; sel.buildCFrame = pCF; sel.frozenCFrame = pCF
            end
        end
    end)

    function Fn.saveCurrentSceneToGameFile()
        if #State.Clones == 0 and #State.BuildProps == 0 then return false, "Nothing to save" end
        local entries, props = {}, {}
        for _, c in ipairs(State.Clones) do if c.hrp and c.hrp.Parent then entries[#entries + 1] = { cf = { c.hrp.CFrame:GetComponents() }, userId = c.customUserId, name = c.displayName } end end
        for _, p in ipairs(State.BuildProps) do if p.hrp and p.hrp.Parent then props[#props + 1] = { cf = { p.hrp.CFrame:GetComponents() }, assetId = p.assetId, shape = p.shape } end end
        State.SavedGameBuilds, State.SavedGameProps = entries, props; Fn.saveGameBuildsToDisk()
        return true, #entries + #props
    end
    function Fn.loadSavedSceneForCurrentGame()
        Fn.loadGameBuildsFromDisk(); if #State.SavedGameBuilds == 0 and #State.SavedGameProps == 0 then return false, "No save for this game" end
        Fn.clearAllClones(); State.CloneMoveMode = "Build"; Fn.updateBuildDockVisibility()
        local loaded = 0
        for _, item in ipairs(State.SavedGameBuilds) do
            if type(item.cf) == "table" and #item.cf == 12 then
                local cf = CFrame.new(unpack(item.cf)); local ok, cObj = Fn.spawnClientClone(item.userId, cf)
                if ok and cObj then loaded += 1; cObj.buildCFrame = cf; cObj.frozenCFrame = cf; if cObj.hrp then cObj.hrp.Anchored = true; cObj.hrp.CFrame = cf end end
            end
        end
        for _, item in ipairs(State.SavedGameProps) do
            if type(item.cf) == "table" and #item.cf == 12 then
                local cf = CFrame.new(unpack(item.cf)); local ok = Fn.spawnBuildModel(item.assetId or item.shape, cf)
                if ok then loaded += 1 end
            end
        end
        if Fn.updateCloneStatusUI then Fn.updateCloneStatusUI() end
        return true, loaded
    end
end

-- MAIN DOCK, LOADER PILL, HEADER, TABS & EDGE DOCKING
do
    local sg = UI.ScreenGui
    local LoaderPill = Instance.new("Frame", sg); LoaderPill.Name = "PreloadPill"; LoaderPill.Size = UDim2.new(0, 260, 0, 48); LoaderPill.Position = UDim2.new(0.5, -130, 0, 14); LoaderPill.BackgroundColor3 = Color3.fromRGB(18, 21, 28); LoaderPill.BackgroundTransparency = 0.04; LoaderPill.BorderSizePixel = 0; LoaderPill.Visible = false; Instance.new("UICorner", LoaderPill).CornerRadius = UDim.new(0, 12)
    local ls = Instance.new("UIStroke", LoaderPill); ls.Color = Color3.fromRGB(0, 175, 255); ls.Thickness = 1.5; UI.LoaderPill = LoaderPill
    local LoaderLabel = Instance.new("TextLabel", LoaderPill); LoaderLabel.Size = UDim2.new(1, -20, 0, 24); LoaderLabel.Position = UDim2.new(0, 10, 0, 4); LoaderLabel.BackgroundTransparency = 1; LoaderLabel.Text = "Indexing Studio..."; LoaderLabel.TextColor3 = Color3.fromRGB(240, 245, 255); LoaderLabel.Font = Enum.Font.GothamBold; LoaderLabel.TextSize = 11; LoaderLabel.TextXAlignment = Enum.TextXAlignment.Left
    local BarBg = Instance.new("Frame", LoaderPill); BarBg.Size = UDim2.new(1, -20, 0, 6); BarBg.Position = UDim2.new(0, 10, 0, 32); BarBg.BackgroundColor3 = Color3.fromRGB(34, 40, 52); BarBg.BorderSizePixel = 0; Instance.new("UICorner", BarBg).CornerRadius = UDim.new(1, 0)
    local BarFill = Instance.new("Frame", BarBg); BarFill.Size = UDim2.new(0.05, 0, 1, 0); BarFill.BackgroundColor3 = Color3.fromRGB(0, 185, 255); BarFill.BorderSizePixel = 0; Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)
    function Fn.setLoaderProgress(pct, text) if LoaderPill and LoaderPill.Parent then LoaderPill.Visible = true; LoaderLabel.Text = text; BarFill.Size = UDim2.new(math.clamp(pct, 0.05, 1), 0, 1, 0) end end

    local MainFrame = Instance.new("Frame", sg); MainFrame.Name = "StudioDock"; MainFrame.Size = UDim2.new(0, State.DockW, 0, State.DockH); MainFrame.Position = UDim2.new(0.5, -(State.DockW/2), 0.5, -(State.DockH/2)); MainFrame.BackgroundColor3 = Color3.fromRGB(16, 19, 25); MainFrame.BackgroundTransparency = 0.04; MainFrame.BorderSizePixel = 0; MainFrame.Visible = false; MainFrame.Active = true; Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 15); UI.MainFrame = MainFrame
    local DockStroke = Instance.new("UIStroke", MainFrame); DockStroke.Color = Color3.fromRGB(0, 165, 255); DockStroke.Thickness = 1.5

    local ResizeHandle = Instance.new("TextButton", MainFrame); ResizeHandle.Name = "CornerResizeGrip"; ResizeHandle.Size = UDim2.new(0, 22, 0, 22); ResizeHandle.Position = UDim2.new(1, -22, 1, -22); ResizeHandle.BackgroundColor3 = Color3.fromRGB(28, 36, 50); ResizeHandle.BackgroundTransparency = 0.15; ResizeHandle.Text = "◢"; ResizeHandle.TextColor3 = Color3.fromRGB(0, 195, 255); ResizeHandle.Font = Enum.Font.GothamBold; ResizeHandle.TextSize = 12; ResizeHandle.ZIndex = 20; ResizeHandle.Visible = State.CornerResizeEnabled; Instance.new("UICorner", ResizeHandle).CornerRadius = UDim.new(0, 7); UI.ResizeHandle = ResizeHandle
    local EdgeTab = Instance.new("TextButton", sg); EdgeTab.Name = "StudioEdgeTab"; EdgeTab.Size = UDim2.new(0, 28, 0, 68); EdgeTab.Position = UDim2.new(1, -28, 0.5, -34); EdgeTab.BackgroundColor3 = Color3.fromRGB(20, 24, 32); EdgeTab.BackgroundTransparency = 0.08; EdgeTab.Text = "◀"; EdgeTab.TextColor3 = Color3.fromRGB(0, 195, 255); EdgeTab.Font = Enum.Font.GothamBold; EdgeTab.TextSize = 15; EdgeTab.Visible = false; Instance.new("UICorner", EdgeTab).CornerRadius = UDim.new(0, 10); local es = Instance.new("UIStroke", EdgeTab); es.Color = Color3.fromRGB(0, 175, 255); es.Thickness = 1.5

    local Header = Instance.new("Frame", MainFrame); Header.Size = UDim2.new(1, 0, 0, 32); Header.BackgroundColor3 = Color3.fromRGB(24, 28, 38); Header.BorderSizePixel = 0; Header.Active = true; Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 15)
    local TitleLbl = Instance.new("TextLabel", Header); TitleLbl.Size = UDim2.new(1, -104, 1, 0); TitleLbl.Position = UDim2.new(0, 10, 0, 0); TitleLbl.BackgroundTransparency = 1; TitleLbl.Text = "Emote & Anim Studio"; TitleLbl.TextColor3 = Color3.fromRGB(240, 245, 255); TitleLbl.Font = Enum.Font.GothamBold; TitleLbl.TextSize = 11; TitleLbl.TextXAlignment = Enum.TextXAlignment.Left; TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd; UI.TitleLbl = TitleLbl
    local SettingsBtn = Instance.new("TextButton", Header); SettingsBtn.Size = UDim2.new(0, 24, 0, 20); SettingsBtn.Position = UDim2.new(1, -56, 0, 6); SettingsBtn.BackgroundColor3 = Color3.fromRGB(38, 46, 62); SettingsBtn.Text = "⚙"; SettingsBtn.TextColor3 = Color3.fromRGB(220, 232, 250); SettingsBtn.Font = Enum.Font.GothamBold; SettingsBtn.TextSize = 12; Instance.new("UICorner", SettingsBtn).CornerRadius = UDim.new(0, 6); UI.SettingsBtn = SettingsBtn
    local KillBtn = Instance.new("TextButton", Header); KillBtn.Size = UDim2.new(0, 24, 0, 20); KillBtn.Position = UDim2.new(1, -28, 0, 6); KillBtn.BackgroundColor3 = Color3.fromRGB(165, 50, 60); KillBtn.Text = "X"; KillBtn.TextColor3 = Color3.fromRGB(255, 255, 255); KillBtn.Font = Enum.Font.GothamBold; KillBtn.TextSize = 10; Instance.new("UICorner", KillBtn).CornerRadius = UDim.new(0, 6)

    local function resetKillButton()
        State.CloseArmed = false; State.CloseToken += 1
        if KillBtn and KillBtn.Parent then
            KillBtn.Text = "X"; KillBtn.BackgroundColor3 = Color3.fromRGB(165, 50, 60)
            S.TweenService:Create(KillBtn, TweenInfo.new(0.15), { Size = UDim2.new(0, 24, 0, 20), Position = UDim2.new(1, -28, 0, 6) }):Play()
            if SettingsBtn and SettingsBtn.Parent then SettingsBtn.Visible = true end
        end
    end
    KillBtn.MouseButton1Click:Connect(function()
        if State.CloseArmed then Fn.cleanupAll(); return end
        State.CloseArmed = true; State.CloseToken += 1; local myToken = State.CloseToken
        if SettingsBtn then SettingsBtn.Visible = false end
        KillBtn.BackgroundColor3 = Color3.fromRGB(220, 45, 55)
        S.TweenService:Create(KillBtn, TweenInfo.new(0.15), { Size = UDim2.new(0, 64, 0, 20), Position = UDim2.new(1, -68, 0, 6) }):Play()
        task.spawn(function()
            for sec = 3, 1, -1 do if not State.CloseArmed or State.CloseToken ~= myToken or not KillBtn or not KillBtn.Parent then return end; KillBtn.Text = "Sure? " .. sec .. "s"; task.wait(1) end
            if State.CloseArmed and State.CloseToken == myToken then resetKillButton() end
        end)
    end)

    function Fn.getViewportSize() local c = S.Workspace.CurrentCamera; return c and c.ViewportSize or Vector2.new(800, 400) end
    local function dockToSide(side, yPixel)
        local vp = Fn.getViewportSize(); local cy = math.clamp(yPixel, 6, math.max(12, vp.Y - 74))
        State.IsEdgeDocked = true; State.DockedSide = side; resetKillButton()
        local tw = S.TweenService:Create(MainFrame, TweenInfo.new(0.22), { Position = UDim2.fromOffset((side == "Left") and (-State.DockW - 12) or (vp.X + 12), cy) })
        tw:Play(); tw.Completed:Once(function()
            if not State.IsEdgeDocked then return end
            MainFrame.Visible = false; EdgeTab.Text = (side == "Left") and "▶" or "◀"
            EdgeTab.Position = (side == "Left") and UDim2.fromOffset(-4, cy) or UDim2.fromOffset(vp.X - 24, cy); EdgeTab.Visible = true
        end)
    end
    EdgeTab.MouseButton1Click:Connect(function()
        local vp = Fn.getViewportSize(); local ty = math.clamp(EdgeTab.AbsolutePosition.Y, 6, math.max(12, vp.Y - State.DockH - 6))
        local tx = (State.DockedSide == "Left") and 14 or math.max(14, vp.X - State.DockW - 14)
        State.IsEdgeDocked = false; EdgeTab.Visible = false; MainFrame.Position = UDim2.fromOffset((State.DockedSide == "Left") and (-State.DockW - 10) or (vp.X + 10), ty); MainFrame.Visible = true
        S.TweenService:Create(MainFrame, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(tx, ty) }):Play()
    end)

    local dIn, dStart, dPos
    Header.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then dIn = i; dStart = i.Position; dPos = Vector2.new(MainFrame.AbsolutePosition.X, MainFrame.AbsolutePosition.Y) end end)
    S.UserInputService.InputChanged:Connect(function(i)
        if dIn and i == dIn then
            local d, vp = i.Position - dStart, Fn.getViewportSize(); local nx = dPos.X + d.X
            MainFrame.Position = UDim2.fromOffset(nx, math.clamp(dPos.Y + d.Y, 4, math.max(10, vp.Y - 40)))
            DockStroke.Color = ((nx < -35) or ((nx + State.DockW) > (vp.X + 35))) and Color3.fromRGB(60, 235, 145) or Color3.fromRGB(0, 165, 255)
        end
    end)
    S.UserInputService.InputEnded:Connect(function(i)
        if dIn and i == dIn then
            dIn = nil; local vp, ap = Fn.getViewportSize(), MainFrame.AbsolutePosition
            if ap.X < -35 then dockToSide("Left", ap.Y) elseif (ap.X + State.DockW) > (vp.X + 35) then dockToSide("Right", ap.Y)
            else S.TweenService:Create(MainFrame, TweenInfo.new(0.16), { Position = UDim2.fromOffset(math.clamp(ap.X, 6, math.max(8, vp.X - State.DockW - 6)), math.clamp(ap.Y, 4, math.max(8, vp.Y - State.DockH - 6))) }):Play(); DockStroke.Color = Color3.fromRGB(0, 165, 255) end
        end
    end)

    local TabBar = Instance.new("Frame", MainFrame); TabBar.Size = UDim2.new(1, -16, 0, 26); TabBar.Position = UDim2.new(0, 8, 0, 36); TabBar.BackgroundColor3 = Color3.fromRGB(22, 26, 35); TabBar.BorderSizePixel = 0; Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0, 8)
    local function mkTab(t, xs, ws, bg, tc) local b = Instance.new("TextButton", TabBar); b.Size = UDim2.new(ws, -2, 1, -4); b.Position = UDim2.new(xs, 1, 0, 2); b.BackgroundColor3 = bg; b.Text = t; b.TextColor3 = tc; b.Font = Enum.Font.GothamBold; b.TextSize = 9; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6); return b end
    UI.EmoteTabBtn = mkTab("Emotes", 0, 0.20, Color3.fromRGB(0, 135, 225), Color3.fromRGB(255, 255, 255))
    UI.PackTabBtn = mkTab("Packs", 0.20, 0.21, Color3.fromRGB(28, 33, 44), Color3.fromRGB(190, 205, 230))
    UI.FavTabBtn = mkTab("★ Favs", 0.41, 0.18, Color3.fromRGB(28, 33, 44), Color3.fromRGB(255, 210, 75))
    UI.SyncTabBtn = mkTab("Sync", 0.59, 0.18, Color3.fromRGB(28, 33, 44), Color3.fromRGB(120, 235, 175))
    UI.ClonesTabBtn = mkTab("Clones (0)", 0.77, 0.23, Color3.fromRGB(28, 33, 44), Color3.fromRGB(195, 155, 255))

    local SearchBox = Instance.new("TextBox", MainFrame); SearchBox.Size = UDim2.new(1, -16, 0, 28); SearchBox.Position = UDim2.new(0, 8, 0, 66); SearchBox.BackgroundColor3 = Color3.fromRGB(26, 31, 42); SearchBox.PlaceholderText = "Search emotes / offsale / UGC or paste ID..."; SearchBox.PlaceholderColor3 = Color3.fromRGB(130, 142, 165); SearchBox.Text = ""; SearchBox.TextColor3 = Color3.fromRGB(245, 250, 255); SearchBox.Font = Enum.Font.Gotham; SearchBox.TextSize = 11; SearchBox.ClearTextOnFocus = false; Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 8); UI.SearchBox = SearchBox
    local BarFrame = Instance.new("Frame", MainFrame); BarFrame.Size = UDim2.new(1, -16, 0, 24); BarFrame.Position = UDim2.new(0, 8, 0, 98); BarFrame.BackgroundTransparency = 1; UI.BarFrame = BarFrame
    local bl2 = Instance.new("UIListLayout", BarFrame); bl2.FillDirection = Enum.FillDirection.Horizontal; bl2.Padding = UDim.new(0, 3)
    local Scroll = Instance.new("ScrollingFrame", MainFrame); Scroll.Size = UDim2.new(1, -16, 1, -132); Scroll.Position = UDim2.new(0, 8, 0, 126); Scroll.BackgroundColor3 = Color3.fromRGB(12, 14, 19); Scroll.BackgroundTransparency = 0.2; Scroll.BorderSizePixel = 0; Scroll.ScrollBarThickness = 4; Scroll.ScrollBarImageColor3 = Color3.fromRGB(0, 175, 255); Scroll.CanvasSize = UDim2.new(0, 0, 0, 0); Instance.new("UICorner", Scroll).CornerRadius = UDim.new(0, 10); UI.Scroll = Scroll
end

-- CLONES STUDIO VIEW
do
    local ClonesView = Instance.new("ScrollingFrame", UI.MainFrame); ClonesView.Name = "ClonesStudioView"; ClonesView.Size = UDim2.new(1, -16, 1, -72); ClonesView.Position = UDim2.new(0, 8, 0, 66); ClonesView.BackgroundColor3 = Color3.fromRGB(12, 14, 19); ClonesView.BackgroundTransparency = 0.2; ClonesView.BorderSizePixel = 0; ClonesView.ScrollBarThickness = 4; ClonesView.ScrollBarImageColor3 = Color3.fromRGB(175, 115, 255); ClonesView.CanvasSize = UDim2.new(0, 0, 0, 560); ClonesView.Visible = false; Instance.new("UICorner", ClonesView).CornerRadius = UDim.new(0, 10); UI.ClonesView = ClonesView

    local cb = Instance.new("Frame", ClonesView); cb.Size = UDim2.new(1, -10, 0, 42); cb.Position = UDim2.new(0, 5, 0, 6); cb.BackgroundColor3 = Color3.fromRGB(24, 29, 40); cb.BorderSizePixel = 0; Instance.new("UICorner", cb).CornerRadius = UDim.new(0, 8)
    local CloneCountLbl = Instance.new("TextLabel", cb); CloneCountLbl.Size = UDim2.new(0.32, 0, 1, 0); CloneCountLbl.Position = UDim2.new(0, 7, 0, 0); CloneCountLbl.BackgroundTransparency = 1; CloneCountLbl.Text = "Clones: 0\nFormation"; CloneCountLbl.TextColor3 = Color3.fromRGB(225, 210, 255); CloneCountLbl.Font = Enum.Font.GothamBold; CloneCountLbl.TextSize = 9; CloneCountLbl.TextXAlignment = Enum.TextXAlignment.Left
    local SpawnQtyBox = Instance.new("TextBox", cb); SpawnQtyBox.Size = UDim2.new(0.14, -2, 0, 28); SpawnQtyBox.Position = UDim2.new(0.32, 0, 0.5, -14); SpawnQtyBox.BackgroundColor3 = Color3.fromRGB(16, 20, 28); SpawnQtyBox.Text = "1"; SpawnQtyBox.PlaceholderText = "#"; SpawnQtyBox.TextColor3 = Color3.fromRGB(255, 255, 255); SpawnQtyBox.Font = Enum.Font.GothamBold; SpawnQtyBox.TextSize = 11; SpawnQtyBox.ClearTextOnFocus = false; Instance.new("UICorner", SpawnQtyBox).CornerRadius = UDim.new(0, 6)
    local SpawnCloneBtn = Instance.new("TextButton", cb); SpawnCloneBtn.Size = UDim2.new(0.22, -2, 0, 28); SpawnCloneBtn.Position = UDim2.new(0.46, 1, 0.5, -14); SpawnCloneBtn.BackgroundColor3 = Color3.fromRGB(125, 65, 215); SpawnCloneBtn.Text = "+ Spawn"; SpawnCloneBtn.TextColor3 = Color3.fromRGB(255, 255, 255); SpawnCloneBtn.Font = Enum.Font.GothamBold; SpawnCloneBtn.TextSize = 9; Instance.new("UICorner", SpawnCloneBtn).CornerRadius = UDim.new(0, 6)
    local RemoveOneBtn = Instance.new("TextButton", cb); RemoveOneBtn.Size = UDim2.new(0.14, -2, 0, 28); RemoveOneBtn.Position = UDim2.new(0.68, 1, 0.5, -14); RemoveOneBtn.BackgroundColor3 = Color3.fromRGB(55, 64, 82); RemoveOneBtn.Text = "-1"; RemoveOneBtn.TextColor3 = Color3.fromRGB(255, 255, 255); RemoveOneBtn.Font = Enum.Font.GothamBold; RemoveOneBtn.TextSize = 10; Instance.new("UICorner", RemoveOneBtn).CornerRadius = UDim.new(0, 6)
    local ClearClonesBtn = Instance.new("TextButton", cb); ClearClonesBtn.Size = UDim2.new(0.18, -4, 0, 28); ClearClonesBtn.Position = UDim2.new(0.82, 1, 0.5, -14); ClearClonesBtn.BackgroundColor3 = Color3.fromRGB(165, 50, 60); ClearClonesBtn.Text = "Clear"; ClearClonesBtn.TextColor3 = Color3.fromRGB(255, 255, 255); ClearClonesBtn.Font = Enum.Font.GothamBold; ClearClonesBtn.TextSize = 9; Instance.new("UICorner", ClearClonesBtn).CornerRadius = UDim.new(0, 6)

    local mmb = Instance.new("Frame", ClonesView); mmb.Size = UDim2.new(1, -10, 0, 68); mmb.Position = UDim2.new(0, 5, 0, 54); mmb.BackgroundColor3 = Color3.fromRGB(24, 29, 40); mmb.BorderSizePixel = 0; Instance.new("UICorner", mmb).CornerRadius = UDim.new(0, 8)
    local mmt = Instance.new("TextLabel", mmb); mmt.Size = UDim2.new(1, -12, 0, 15); mmt.Position = UDim2.new(0, 8, 0, 3); mmt.BackgroundTransparency = 1; mmt.Text = "Movement & Build Mode"; mmt.TextColor3 = Color3.fromRGB(165, 195, 235); mmt.Font = Enum.Font.GothamBold; mmt.TextSize = 9; mmt.TextXAlignment = Enum.TextXAlignment.Left
    local mmg = Instance.new("Frame", mmb); mmg.Size = UDim2.new(1, -12, 0, 46); mmg.Position = UDim2.new(0, 6, 0, 19); mmg.BackgroundTransparency = 1
    local mmgl = Instance.new("UIGridLayout", mmg); mmgl.CellSize = UDim2.new(0.333, -3, 0, 21); mmgl.CellPadding = UDim2.new(0, 4, 0, 3); mmgl.SortOrder = Enum.SortOrder.LayoutOrder
    local ModeButtons = {}
    for idx, mInfo in ipairs(ALL_MOVE_MODES) do
        local mb = Instance.new("TextButton", mmg); mb.LayoutOrder = idx; mb.BackgroundColor3 = Color3.fromRGB(36, 43, 58); mb.Text = mInfo.label; mb.TextColor3 = Color3.fromRGB(245, 250, 255); mb.Font = Enum.Font.GothamBold; mb.TextSize = 9; mb.TextTruncate = Enum.TextTruncate.AtEnd; Instance.new("UICorner", mb).CornerRadius = UDim.new(0, 6)
        mb.MouseButton1Click:Connect(function()
            if mInfo.key == "Stay" then Fn.freezeAllClonesAtCurrentSpot()
            else State.CloneMoveMode = mInfo.key; Fn.applyPhysicsStateToAllClones(); Fn.updateBuildDockVisibility(); if Fn.updateCloneStatusUI then Fn.updateCloneStatusUI() end end
        end)
        ModeButtons[mInfo.key] = mb
    end

    local ptr = Instance.new("Frame", ClonesView); ptr.Size = UDim2.new(1, -10, 0, 28); ptr.Position = UDim2.new(0, 5, 0, 128); ptr.BackgroundTransparency = 1
    local PhysicsToggleBtn = Instance.new("TextButton", ptr); PhysicsToggleBtn.Size = UDim2.new(0.52, -2, 1, 0); PhysicsToggleBtn.BackgroundColor3 = Color3.fromRGB(28, 135, 95); PhysicsToggleBtn.Text = "Clone Physics: ON"; PhysicsToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255); PhysicsToggleBtn.Font = Enum.Font.GothamBold; PhysicsToggleBtn.TextSize = 9; Instance.new("UICorner", PhysicsToggleBtn).CornerRadius = UDim.new(0, 7)
    local CircleOrbitBtn = Instance.new("TextButton", ptr); CircleOrbitBtn.Size = UDim2.new(0.48, -2, 1, 0); CircleOrbitBtn.Position = UDim2.new(0.52, 2, 0, 0); CircleOrbitBtn.BackgroundColor3 = Color3.fromRGB(48, 56, 72); CircleOrbitBtn.Text = "Orbit Spin: OFF"; CircleOrbitBtn.TextColor3 = Color3.fromRGB(255, 255, 255); CircleOrbitBtn.Font = Enum.Font.GothamBold; CircleOrbitBtn.TextSize = 9; Instance.new("UICorner", CircleOrbitBtn).CornerRadius = UDim.new(0, 7)
    PhysicsToggleBtn.MouseButton1Click:Connect(function() State.ClonePhysicsEnabled = not State.ClonePhysicsEnabled; Fn.applyPhysicsStateToAllClones(); if Fn.updateCloneStatusUI then Fn.updateCloneStatusUI() end end)
    CircleOrbitBtn.MouseButton1Click:Connect(function() State.CloneCircleOrbit = not State.CloneCircleOrbit; if Fn.updateCloneStatusUI then Fn.updateCloneStatusUI() end end)

    local sb = Instance.new("Frame", ClonesView); sb.Size = UDim2.new(1, -10, 0, 44); sb.Position = UDim2.new(0, 5, 0, 162); sb.BackgroundColor3 = Color3.fromRGB(24, 29, 40); sb.BorderSizePixel = 0; Instance.new("UICorner", sb).CornerRadius = UDim.new(0, 8)
    local SpacingLbl = Instance.new("TextLabel", sb); SpacingLbl.Size = UDim2.new(0.65, 0, 0, 18); SpacingLbl.Position = UDim2.new(0, 8, 0, 2); SpacingLbl.BackgroundTransparency = 1; SpacingLbl.Text = "Radius: 6.0 studs"; SpacingLbl.TextColor3 = Color3.fromRGB(220, 232, 250); SpacingLbl.Font = Enum.Font.GothamBold; SpacingLbl.TextSize = 9; SpacingLbl.TextXAlignment = Enum.TextXAlignment.Left
    local RingVisBtn = Instance.new("TextButton", sb); RingVisBtn.Size = UDim2.new(0, 46, 0, 16); RingVisBtn.Position = UDim2.new(1, -52, 0, 3); RingVisBtn.BackgroundColor3 = Color3.fromRGB(38, 52, 74); RingVisBtn.Text = "Ring"; RingVisBtn.TextColor3 = Color3.fromRGB(115, 220, 255); RingVisBtn.Font = Enum.Font.GothamBold; RingVisBtn.TextSize = 8; Instance.new("UICorner", RingVisBtn).CornerRadius = UDim.new(0, 5)
    local SliderTrack = Instance.new("TextButton", sb); SliderTrack.Size = UDim2.new(1, -16, 0, 14); SliderTrack.Position = UDim2.new(0, 8, 0, 23); SliderTrack.BackgroundColor3 = Color3.fromRGB(14, 18, 26); SliderTrack.Text = ""; SliderTrack.AutoButtonColor = false; Instance.new("UICorner", SliderTrack).CornerRadius = UDim.new(1, 0)
    local SliderFill = Instance.new("Frame", SliderTrack); SliderFill.Size = UDim2.new((6.0-2.0)/38.0, 0, 1, 0); SliderFill.BackgroundColor3 = Color3.fromRGB(0, 185, 255); SliderFill.BorderSizePixel = 0; Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1, 0)
    local SliderKnob = Instance.new("Frame", SliderTrack); SliderKnob.Size = UDim2.new(0, 14, 0, 14); SliderKnob.AnchorPoint = Vector2.new(0.5, 0.5); SliderKnob.Position = UDim2.new((6.0-2.0)/38.0, 0, 0.5, 0); SliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255); SliderKnob.BorderSizePixel = 0; Instance.new("UICorner", SliderKnob).CornerRadius = UDim.new(1, 0)

    local sDrag = false
    local function handleSlider(sx)
        local c = math.clamp((sx - SliderTrack.AbsolutePosition.X) / math.max(1, SliderTrack.AbsoluteSize.X), 0, 1)
        local nr = math.floor((2.0 + c * 38.0) * 2 + 0.5) / 2; State.CloneSpacing = nr
        local norm = (nr - 2.0) / 38.0; SliderFill.Size = UDim2.new(norm, 0, 1, 0); SliderKnob.Position = UDim2.new(norm, 0, 0.5, 0)
        SpacingLbl.Text = string.format("Radius: %.1f studs", nr); Fn.triggerRadiusVisual(2.2)
        if State.CloneFormation == "Back Scatter" and State.CloneMoveMode == "Formation" then Fn.rerollBackScatterOffsets() end
    end
    SliderTrack.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then sDrag = true; handleSlider(i.Position.X) end end)
    S.UserInputService.InputChanged:Connect(function(i) if sDrag and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then handleSlider(i.Position.X) end end)
    S.UserInputService.InputEnded:Connect(function(i) if sDrag and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) then sDrag = false end end)
    RingVisBtn.MouseButton1Click:Connect(function() State.RadiusAlwaysVisible = not State.RadiusAlwaysVisible; if State.RadiusAlwaysVisible then Fn.triggerRadiusVisual(99999) else State.RadiusPreviewUntil = 0 end; if Fn.updateCloneStatusUI then Fn.updateCloneStatusUI() end end)

    local gsb = Instance.new("Frame", ClonesView); gsb.Size = UDim2.new(1, -10, 0, 46); gsb.Position = UDim2.new(0, 5, 0, 212); gsb.BackgroundColor3 = Color3.fromRGB(24, 29, 40); gsb.BorderSizePixel = 0; Instance.new("UICorner", gsb).CornerRadius = UDim.new(0, 8)
    local GameSaveLbl = Instance.new("TextLabel", gsb); GameSaveLbl.Size = UDim2.new(1, -12, 0, 15); GameSaveLbl.Position = UDim2.new(0, 8, 0, 3); GameSaveLbl.BackgroundTransparency = 1; GameSaveLbl.Text = string.format("Game Build Save (Place %d): 0 Saved", game.PlaceId or 0); GameSaveLbl.TextColor3 = Color3.fromRGB(255, 210, 110); GameSaveLbl.Font = Enum.Font.GothamBold; GameSaveLbl.TextSize = 8; GameSaveLbl.TextXAlignment = Enum.TextXAlignment.Left; GameSaveLbl.TextTruncate = Enum.TextTruncate.AtEnd
    local SaveBuildBtn = Instance.new("TextButton", gsb); SaveBuildBtn.Size = UDim2.new(0.49, -4, 0, 22); SaveBuildBtn.Position = UDim2.new(0, 6, 0, 20); SaveBuildBtn.BackgroundColor3 = Color3.fromRGB(28, 130, 85); SaveBuildBtn.Text = "💾 Save For This Game"; SaveBuildBtn.TextColor3 = Color3.fromRGB(255, 255, 255); SaveBuildBtn.Font = Enum.Font.GothamBold; SaveBuildBtn.TextSize = 9; Instance.new("UICorner", SaveBuildBtn).CornerRadius = UDim.new(0, 6)
    local LoadBuildBtn = Instance.new("TextButton", gsb); LoadBuildBtn.Size = UDim2.new(0.49, -4, 0, 22); LoadBuildBtn.Position = UDim2.new(0.51, 0, 0, 20); LoadBuildBtn.BackgroundColor3 = Color3.fromRGB(0, 125, 210); LoadBuildBtn.Text = "📂 Load Game Build"; LoadBuildBtn.TextColor3 = Color3.fromRGB(255, 255, 255); LoadBuildBtn.Font = Enum.Font.GothamBold; LoadBuildBtn.TextSize = 9; Instance.new("UICorner", LoadBuildBtn).CornerRadius = UDim.new(0, 6)
    SaveBuildBtn.MouseButton1Click:Connect(function() local ok, r = Fn.saveCurrentSceneToGameFile(); UI.TitleLbl.Text = ok and string.format("Saved %d Items for Place %d", r, game.PlaceId or 0) or tostring(r); if Fn.updateCloneStatusUI then Fn.updateCloneStatusUI() end end)
    LoadBuildBtn.MouseButton1Click:Connect(function() local ok, r = Fn.loadSavedSceneForCurrentGame(); UI.TitleLbl.Text = ok and string.format("Loaded %d Items for Place %d", r, game.PlaceId or 0) or tostring(r) end)

    local fbBox = Instance.new("Frame", ClonesView); fbBox.Size = UDim2.new(1, -10, 0, 222); fbBox.Position = UDim2.new(0, 5, 0, 264); fbBox.BackgroundColor3 = Color3.fromRGB(24, 29, 40); fbBox.BorderSizePixel = 0; Instance.new("UICorner", fbBox).CornerRadius = UDim.new(0, 8)
    local ft = Instance.new("TextLabel", fbBox); ft.Size = UDim2.new(0.62, 0, 0, 18); ft.Position = UDim2.new(0, 8, 0, 3); ft.BackgroundTransparency = 1; ft.Text = "Sync Formations (16)"; ft.TextColor3 = Color3.fromRGB(165, 195, 235); ft.Font = Enum.Font.GothamBold; ft.TextSize = 9; ft.TextXAlignment = Enum.TextXAlignment.Left
    local RescatterBtn = Instance.new("TextButton", fbBox); RescatterBtn.Size = UDim2.new(0.35, -6, 0, 16); RescatterBtn.Position = UDim2.new(0.65, 0, 0, 4); RescatterBtn.BackgroundColor3 = Color3.fromRGB(115, 65, 195); RescatterBtn.Text = "↻ Re-Scatter"; RescatterBtn.TextColor3 = Color3.fromRGB(255, 255, 255); RescatterBtn.Font = Enum.Font.GothamBold; RescatterBtn.TextSize = 8; Instance.new("UICorner", RescatterBtn).CornerRadius = UDim.new(0, 5)
    RescatterBtn.MouseButton1Click:Connect(function() State.CloneFormation = "Back Scatter"; State.CloneMoveMode = "Formation"; Fn.rerollBackScatterOffsets(); Fn.applyPhysicsStateToAllClones(); Fn.updateBuildDockVisibility(); Fn.triggerRadiusVisual(2.4); if Fn.updateCloneStatusUI then Fn.updateCloneStatusUI() end end)

    local fgc = Instance.new("Frame", fbBox); fgc.Size = UDim2.new(1, -12, 1, -24); fgc.Position = UDim2.new(0, 6, 0, 22); fgc.BackgroundTransparency = 1
    local fgl = Instance.new("UIGridLayout", fgc); fgl.CellSize = UDim2.new(0.5, -3, 0, 21); fgl.CellPadding = UDim2.new(0, 4, 0, 3); fgl.SortOrder = Enum.SortOrder.LayoutOrder
    local FormButtons = {}
    for idx, fName in ipairs(ALL_FORMATIONS) do
        local fb = Instance.new("TextButton", fgc); fb.LayoutOrder = idx; fb.BackgroundColor3 = Color3.fromRGB(36, 43, 58); fb.Text = fName; fb.TextColor3 = Color3.fromRGB(245, 250, 255); fb.Font = Enum.Font.GothamBold; fb.TextSize = 9; fb.TextTruncate = Enum.TextTruncate.AtEnd; Instance.new("UICorner", fb).CornerRadius = UDim.new(0, 6)
        fb.MouseButton1Click:Connect(function()
            State.CloneFormation = fName; State.CloneMoveMode = "Formation"
            if fName == "Back Scatter" then Fn.rerollBackScatterOffsets(); Fn.triggerRadiusVisual(2.4) end
            Fn.applyPhysicsStateToAllClones(); Fn.updateBuildDockVisibility(); if Fn.updateCloneStatusUI then Fn.updateCloneStatusUI() end
        end)
        FormButtons[fName] = fb
    end

    local cer = Instance.new("Frame", ClonesView); cer.Size = UDim2.new(1, -10, 0, 34); cer.Position = UDim2.new(0, 5, 0, 492); cer.BackgroundTransparency = 1
    local MirrorEmotesBtn = Instance.new("TextButton", cer); MirrorEmotesBtn.Size = UDim2.new(0.62, -3, 1, 0); MirrorEmotesBtn.BackgroundColor3 = Color3.fromRGB(30, 130, 85); MirrorEmotesBtn.Text = "Sync My Emotes: ON"; MirrorEmotesBtn.TextColor3 = Color3.fromRGB(255, 255, 255); MirrorEmotesBtn.Font = Enum.Font.GothamBold; MirrorEmotesBtn.TextSize = 10; Instance.new("UICorner", MirrorEmotesBtn).CornerRadius = UDim.new(0, 7)
    local StopCloneAnimsBtn = Instance.new("TextButton", cer); StopCloneAnimsBtn.Size = UDim2.new(0.38, -2, 1, 0); StopCloneAnimsBtn.Position = UDim2.new(0.62, 2, 0, 0); StopCloneAnimsBtn.BackgroundColor3 = Color3.fromRGB(165, 50, 60); StopCloneAnimsBtn.Text = "Stop Clones"; StopCloneAnimsBtn.TextColor3 = Color3.fromRGB(255, 255, 255); StopCloneAnimsBtn.Font = Enum.Font.GothamBold; StopCloneAnimsBtn.TextSize = 10; Instance.new("UICorner", StopCloneAnimsBtn).CornerRadius = UDim.new(0, 7)
    MirrorEmotesBtn.MouseButton1Click:Connect(function()
        State.CloneSyncEmotes = not State.CloneSyncEmotes
        if State.CloneSyncEmotes and State.CloneApplyTarget ~= "Me" and State.CurrentTrack and State.CurrentTrack.IsPlaying and State.ActiveEmoteContentId then
            Fn.playEmoteOnAllClones(State.ActiveEmoteContentId, State.CurrentTrack.Speed, State.CurrentTrack.Looped, State.CurrentTrack.TimePosition)
        end
        if Fn.updateCloneStatusUI then Fn.updateCloneStatusUI() end
    end)
    StopCloneAnimsBtn.MouseButton1Click:Connect(function() Fn.stopEmoteOnAllClones(); UI.TitleLbl.Text = "Stopped Clone Emotes" end)

    function Fn.updateCloneStatusUI()
        local cnt = #State.Clones
        if UI.ClonesTabBtn and UI.ClonesTabBtn.Parent then UI.ClonesTabBtn.Text = (State.DockW < 305) and ("Clones(" .. cnt .. ")") or ("Clones (" .. cnt .. ")") end
        if CloneCountLbl and CloneCountLbl.Parent then CloneCountLbl.Text = string.format("Clones: %d\n%s", cnt, State.CloneMoveMode) end
        if GameSaveLbl and GameSaveLbl.Parent then GameSaveLbl.Text = string.format("Game Build Save (Place %d): %d Saved", game.PlaceId or 0, #State.SavedGameBuilds + #State.SavedGameProps) end
        if PhysicsToggleBtn and PhysicsToggleBtn.Parent then PhysicsToggleBtn.Text = State.ClonePhysicsEnabled and "Clone Physics: ON" or "Clone Physics: OFF"; PhysicsToggleBtn.BackgroundColor3 = State.ClonePhysicsEnabled and Color3.fromRGB(28, 135, 95) or Color3.fromRGB(52, 60, 76) end
        if CircleOrbitBtn and CircleOrbitBtn.Parent then CircleOrbitBtn.Text = State.CloneCircleOrbit and "Orbit Spin: ON" or "Orbit Spin: OFF"; CircleOrbitBtn.BackgroundColor3 = State.CloneCircleOrbit and Color3.fromRGB(0, 135, 225) or Color3.fromRGB(48, 56, 72) end
        if RingVisBtn and RingVisBtn.Parent then RingVisBtn.BackgroundColor3 = State.RadiusAlwaysVisible and Color3.fromRGB(0, 145, 225) or Color3.fromRGB(38, 52, 74); RingVisBtn.TextColor3 = State.RadiusAlwaysVisible and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(115, 220, 255) end
        if MirrorEmotesBtn and MirrorEmotesBtn.Parent then MirrorEmotesBtn.Text = State.CloneSyncEmotes and "Sync My Emotes: ON" or "Sync My Emotes: OFF"; MirrorEmotesBtn.BackgroundColor3 = State.CloneSyncEmotes and Color3.fromRGB(30, 130, 85) or Color3.fromRGB(52, 60, 76) end
        for k, btn in pairs(ModeButtons) do
            btn.BackgroundColor3 = (State.CloneMoveMode == k) and ((k == "Build" and Color3.fromRGB(220, 135, 20)) or (k == "Stay" and Color3.fromRGB(190, 115, 25)) or Color3.fromRGB(125, 65, 215)) or Color3.fromRGB(36, 43, 58)
        end
        for fName, btn in pairs(FormButtons) do
            btn.BackgroundColor3 = (State.CloneFormation == fName and State.CloneMoveMode == "Formation") and Color3.fromRGB(0, 135, 225) or Color3.fromRGB(36, 43, 58)
        end
    end

    SpawnCloneBtn.MouseButton1Click:Connect(function() local s = Fn.spawnMultipleClones(tonumber(SpawnQtyBox.Text) or 1); UI.TitleLbl.Text = string.format("Spawned +%d (Total: %d)", s, #State.Clones) end)
    RemoveOneBtn.MouseButton1Click:Connect(function() Fn.removeLastClone(); UI.TitleLbl.Text = "Clones: " .. tostring(#State.Clones) end)
    ClearClonesBtn.MouseButton1Click:Connect(function() Fn.clearAllClones(); UI.TitleLbl.Text = "Cleared All Clones" end)
end

-- 1-TO-1 PLAYER EMOTE SYNC VIEW
do
    local SyncView = Instance.new("Frame", UI.MainFrame); SyncView.Name = "PlayerSyncView"; SyncView.Size = UDim2.new(1, -16, 1, -104); SyncView.Position = UDim2.new(0, 8, 0, 98); SyncView.BackgroundColor3 = Color3.fromRGB(12, 14, 19); SyncView.BackgroundTransparency = 0.2; SyncView.BorderSizePixel = 0; SyncView.Visible = false; Instance.new("UICorner", SyncView).CornerRadius = UDim.new(0, 10); UI.SyncView = SyncView
    local ssb = Instance.new("Frame", SyncView); ssb.Size = UDim2.new(1, -10, 0, 36); ssb.Position = UDim2.new(0, 5, 0, 5); ssb.BackgroundColor3 = Color3.fromRGB(24, 30, 42); ssb.BorderSizePixel = 0; Instance.new("UICorner", ssb).CornerRadius = UDim.new(0, 8)
    local SyncStatusLbl = Instance.new("TextLabel", ssb); SyncStatusLbl.Size = UDim2.new(1, -74, 1, 0); SyncStatusLbl.Position = UDim2.new(0, 8, 0, 0); SyncStatusLbl.BackgroundTransparency = 1; SyncStatusLbl.Text = "Sync: Idle (Pick a player below)"; SyncStatusLbl.TextColor3 = Color3.fromRGB(210, 225, 245); SyncStatusLbl.Font = Enum.Font.GothamSemibold; SyncStatusLbl.TextSize = 10; SyncStatusLbl.TextXAlignment = Enum.TextXAlignment.Left; SyncStatusLbl.TextWrapped = true
    local StopSyncBtn = Instance.new("TextButton", ssb); StopSyncBtn.Size = UDim2.new(0, 60, 0, 24); StopSyncBtn.Position = UDim2.new(1, -65, 0.5, -12); StopSyncBtn.BackgroundColor3 = Color3.fromRGB(165, 50, 60); StopSyncBtn.Text = "Stop"; StopSyncBtn.TextColor3 = Color3.fromRGB(255, 255, 255); StopSyncBtn.Font = Enum.Font.GothamBold; StopSyncBtn.TextSize = 10; Instance.new("UICorner", StopSyncBtn).CornerRadius = UDim.new(0, 6)
    local PlayerListScroll = Instance.new("ScrollingFrame", SyncView); PlayerListScroll.Size = UDim2.new(1, -10, 1, -48); PlayerListScroll.Position = UDim2.new(0, 5, 0, 44); PlayerListScroll.BackgroundTransparency = 1; PlayerListScroll.BorderSizePixel = 0; PlayerListScroll.ScrollBarThickness = 4; PlayerListScroll.ScrollBarImageColor3 = Color3.fromRGB(50, 220, 145); PlayerListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    local pll = Instance.new("UIListLayout", PlayerListScroll); pll.Padding = UDim.new(0, 5); pll.SortOrder = Enum.SortOrder.LayoutOrder

    function Fn.clearMirroredTracks()
        for k, pair in pairs(State.SyncMirroredTracks) do
            Fn.safe(function() if pair.track then pair.track:Stop(0.1); pair.track:Destroy() end; if pair.anim then pair.anim:Destroy() end end)
            State.SyncMirroredTracks[k] = nil
        end
    end
    function Fn.stopTargetPlayerSync()
        State.SyncTargetPlayer = nil; State.SyncLoopRunning = false
        if State.SyncTargetConn then State.SyncTargetConn:Disconnect(); State.SyncTargetConn = nil end
        if State.SyncTargetCharConn then State.SyncTargetCharConn:Disconnect(); State.SyncTargetCharConn = nil end
        Fn.clearMirroredTracks()
        if SyncStatusLbl and SyncStatusLbl.Parent then SyncStatusLbl.Text = "Sync: Idle (Pick a player below)"; SyncStatusLbl.TextColor3 = Color3.fromRGB(210, 225, 245) end
        if UI.SyncTabBtn and UI.SyncTabBtn.Parent then UI.SyncTabBtn.Text = "Sync" end
    end
    local function extractNumId(s) return tostring(s or ""):match("%d+") end
    local function isEmoteTrack(tr)
        if not tr or not tr.Animation then return false end
        local n = extractNumId(tr.Animation.AnimationId)
        if not n or DEFAULT_LOCOMOTION_IDS[n] then return false end
        if State.ActivePackEntry and State.ActivePackEntry.tracks then for _, pId in pairs(State.ActivePackEntry.tracks) do if tostring(pId) == n then return false end end end
        return true
    end
    local function mirrorTrack(tr)
        if not isEmoteTrack(tr) then return end
        local myChar = S.LocalPlayer.Character; local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid"); if not myHum then return end
        local myAnim = myHum:FindFirstChildOfClass("Animator") or Instance.new("Animator", myHum)
        local rawId, numId = tr.Animation.AnimationId, extractNumId(tr.Animation.AnimationId); if not numId then return end
        if State.CloneApplyTarget ~= "Me" and State.CloneSyncEmotes and #State.Clones > 0 then Fn.playEmoteOnAllClones(rawId, tr.Speed, tr.Looped, tr.TimePosition) end
        local ex = State.SyncMirroredTracks[numId]
        if ex and ex.track and ex.track.IsPlaying then
            Fn.safe(function() ex.track:AdjustSpeed(tr.Speed); ex.track.Looped = tr.Looped; if math.abs(ex.track.TimePosition - tr.TimePosition) > 0.12 then ex.track.TimePosition = tr.TimePosition end end)
            return
        end
        if ex then Fn.safe(function() if ex.track then ex.track:Destroy() end; if ex.anim then ex.anim:Destroy() end end); State.SyncMirroredTracks[numId] = nil end
        local anim = Instance.new("Animation"); anim.Name = "zpost_SyncMirror_" .. numId; anim.AnimationId = rawId
        local ok, myTr = pcall(function() return myAnim:LoadAnimation(anim) end)
        if ok and myTr then myTr.Priority = Enum.AnimationPriority.Action4; myTr.Looped = tr.Looped; myTr:Play(0.08, 1, tr.Speed); Fn.safe(function() myTr.TimePosition = tr.TimePosition end); State.SyncMirroredTracks[numId] = { track = myTr, anim = anim }
        else anim:Destroy() end
    end
    local function hookTargetAnim(tc)
        if State.SyncTargetConn then State.SyncTargetConn:Disconnect(); State.SyncTargetConn = nil end
        Fn.clearMirroredTracks(); if not tc then return end
        local hum = tc:WaitForChild("Humanoid", 5); local animator = hum and hum:WaitForChild("Animator", 5); if not animator then return end
        for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do mirrorTrack(tr) end
        State.SyncTargetConn = animator.AnimationPlayed:Connect(function(nt) if State.SyncTargetPlayer then mirrorTrack(nt) end end)
    end
    local function startSync(plr)
        if not plr or plr == S.LocalPlayer then return end
        Fn.stopTargetPlayerSync(); State.SyncTargetPlayer = plr; State.SyncLoopRunning = true
        if SyncStatusLbl and SyncStatusLbl.Parent then SyncStatusLbl.Text = "1:1 Synced → " .. plr.DisplayName; SyncStatusLbl.TextColor3 = Color3.fromRGB(70, 240, 155) end
        if UI.SyncTabBtn and UI.SyncTabBtn.Parent then UI.SyncTabBtn.Text = "Sync ●" end
        UI.TitleLbl.Text = "Sync: " .. plr.DisplayName
        if plr.Character then task.spawn(hookTargetAnim, plr.Character) end
        State.SyncTargetCharConn = plr.CharacterAdded:Connect(function(nc) if State.SyncTargetPlayer == plr then hookTargetAnim(nc) end end)
        task.spawn(function()
            while State.SyncLoopRunning and State.SyncTargetPlayer == plr do
                if not plr.Parent then Fn.stopTargetPlayerSync(); if Fn.refreshPlayerSyncList then Fn.refreshPlayerSyncList(UI.SearchBox.Text) end; break end
                local tc = plr.Character; local th = tc and tc:FindFirstChildOfClass("Humanoid"); local ta = th and th:FindFirstChildOfClass("Animator")
                if ta then
                    local act = {}
                    for _, tr in ipairs(ta:GetPlayingAnimationTracks()) do
                        if tr.IsPlaying and isEmoteTrack(tr) then local n = extractNumId(tr.Animation.AnimationId); if n then act[n] = true; mirrorTrack(tr) end end
                    end
                    for n, pair in pairs(State.SyncMirroredTracks) do
                        if not act[n] then Fn.safe(function() if pair.track then pair.track:Stop(0.12); pair.track:Destroy() end; if pair.anim then pair.anim:Destroy() end end); State.SyncMirroredTracks[n] = nil; if State.CloneApplyTarget ~= "Me" and State.CloneSyncEmotes then Fn.stopEmoteOnAllClones() end end
                    end
                end
                task.wait(0.08)
            end
        end)
        if Fn.refreshPlayerSyncList then Fn.refreshPlayerSyncList(UI.SearchBox.Text) end
    end
    StopSyncBtn.MouseButton1Click:Connect(function() Fn.stopTargetPlayerSync(); UI.TitleLbl.Text = "Sync Stopped"; if Fn.refreshPlayerSyncList then Fn.refreshPlayerSyncList(UI.SearchBox.Text) end end)

    function Fn.refreshPlayerSyncList(query)
        for _, ch in ipairs(PlayerListScroll:GetChildren()) do if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end end
        local q = (query or ""):lower():gsub("^%s+", ""):gsub("%s+$", ""); local count = 0
        for _, plr in ipairs(S.Players:GetPlayers()) do
            if plr ~= S.LocalPlayer and (q == "" or plr.DisplayName:lower():find(q, 1, true) or plr.Name:lower():find(q, 1, true)) then
                count += 1; local isT = (State.SyncTargetPlayer == plr)
                local row = Instance.new("TextButton", PlayerListScroll); row.Size = UDim2.new(1, -4, 0, 40); row.BackgroundColor3 = isT and Color3.fromRGB(24, 68, 52) or Color3.fromRGB(24, 29, 39); row.Text = ""; Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
                local rs = Instance.new("UIStroke", row); rs.Color = isT and Color3.fromRGB(55, 235, 140) or Color3.fromRGB(40, 48, 64); rs.Thickness = isT and 1.5 or 1
                local av = Instance.new("ImageLabel", row); av.Size = UDim2.new(0, 30, 0, 30); av.Position = UDim2.new(0, 6, 0.5, -15); av.BackgroundColor3 = Color3.fromRGB(16, 20, 28); av.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(plr.UserId) .. "&w=100&h=100"; Instance.new("UICorner", av).CornerRadius = UDim.new(1, 0)
                local nl = Instance.new("TextLabel", row); nl.Size = UDim2.new(1, -138, 0, 17); nl.Position = UDim2.new(0, 42, 0, 4); nl.BackgroundTransparency = 1; nl.Text = plr.DisplayName; nl.TextColor3 = Color3.fromRGB(240, 245, 255); nl.Font = Enum.Font.GothamBold; nl.TextSize = 11; nl.TextXAlignment = Enum.TextXAlignment.Left; nl.TextTruncate = Enum.TextTruncate.AtEnd
                local ul = Instance.new("TextLabel", row); ul.Size = UDim2.new(1, -138, 0, 13); ul.Position = UDim2.new(0, 42, 0, 21); ul.BackgroundTransparency = 1; ul.Text = "@" .. plr.Name; ul.TextColor3 = Color3.fromRGB(145, 160, 185); ul.Font = Enum.Font.Gotham; ul.TextSize = 9; ul.TextXAlignment = Enum.TextXAlignment.Left; ul.TextTruncate = Enum.TextTruncate.AtEnd
                local cb = Instance.new("TextButton", row); cb.Size = UDim2.new(0, 42, 0, 20); cb.Position = UDim2.new(1, -94, 0.5, -10); cb.BackgroundColor3 = Color3.fromRGB(125, 65, 215); cb.Text = "+Rig"; cb.TextColor3 = Color3.fromRGB(255, 255, 255); cb.Font = Enum.Font.GothamBold; cb.TextSize = 9; Instance.new("UICorner", cb).CornerRadius = UDim.new(0, 6)
                cb.MouseButton1Click:Connect(function() Fn.spawnClientClone(plr.UserId, nil); UI.TitleLbl.Text = "Imported @" .. plr.Name end)
                local at = Instance.new("TextLabel", row); at.Size = UDim2.new(0, 44, 0, 20); at.Position = UDim2.new(1, -48, 0.5, -10); at.BackgroundColor3 = isT and Color3.fromRGB(35, 165, 105) or Color3.fromRGB(0, 125, 210); at.Text = isT and "SYNCED" or "SYNC"; at.TextColor3 = Color3.fromRGB(255, 255, 255); at.Font = Enum.Font.GothamBold; at.TextSize = 8; Instance.new("UICorner", at).CornerRadius = UDim.new(0, 6)
                row.MouseButton1Click:Connect(function() if State.SyncTargetPlayer == plr then Fn.stopTargetPlayerSync(); Fn.refreshPlayerSyncList(UI.SearchBox.Text) else startSync(plr) end end)
            end
        end
        if count == 0 then local em = Instance.new("TextLabel", PlayerListScroll); em.Size = UDim2.new(1, -10, 0, 40); em.BackgroundTransparency = 1; em.Text = "No matching players in server"; em.TextColor3 = Color3.fromRGB(140, 155, 180); em.Font = Enum.Font.Gotham; em.TextSize = 11 end
        PlayerListScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(1, count) * 45 + 6)
    end
    State.Conns.plrAddConn = S.Players.PlayerAdded:Connect(function() if State.ActiveTab == "Sync" then Fn.refreshPlayerSyncList(UI.SearchBox.Text) end end)
    State.Conns.plrRemConn = S.Players.PlayerRemoving:Connect(function(p) if State.SyncTargetPlayer == p then Fn.stopTargetPlayerSync() end; if State.ActiveTab == "Sync" then task.defer(function() Fn.refreshPlayerSyncList(UI.SearchBox.Text) end) end end)
end

-- SETTINGS OVERLAY PANEL (INCLUDES ADVANCED ANTI-FLING)
do
    local sp = Instance.new("ScrollingFrame", UI.MainFrame); sp.Name = "SettingsPanel"; sp.Size = UDim2.new(1, -16, 1, -42); sp.Position = UDim2.new(0, 8, 0, 36); sp.BackgroundColor3 = Color3.fromRGB(18, 22, 30); sp.BorderSizePixel = 0; sp.ScrollBarThickness = 4; sp.ScrollBarImageColor3 = Color3.fromRGB(0, 165, 255); sp.CanvasSize = UDim2.new(0, 0, 0, 412); sp.Visible = false; sp.ZIndex = 15; Instance.new("UICorner", sp).CornerRadius = UDim.new(0, 12); UI.SettingsPanel = sp
    local ss = Instance.new("UIStroke", sp); ss.Color = Color3.fromRGB(0, 155, 240); ss.Thickness = 1.2
    local sh = Instance.new("TextLabel", sp); sh.Size = UDim2.new(1, -16, 0, 22); sh.Position = UDim2.new(0, 10, 0, 6); sh.BackgroundTransparency = 1; sh.Text = "UI Size & Studio Settings"; sh.TextColor3 = Color3.fromRGB(240, 245, 255); sh.Font = Enum.Font.GothamBold; sh.TextSize = 12; sh.TextXAlignment = Enum.TextXAlignment.Left; sh.ZIndex = 16
    local pc = Instance.new("Frame", sp); pc.Size = UDim2.new(1, -16, 0, 50); pc.Position = UDim2.new(0, 8, 0, 30); pc.BackgroundColor3 = Color3.fromRGB(24, 29, 40); pc.BorderSizePixel = 0; pc.ZIndex = 16; Instance.new("UICorner", pc).CornerRadius = UDim.new(0, 8)
    local SizeLabel = Instance.new("TextLabel", pc); SizeLabel.Size = UDim2.new(1, -12, 0, 16); SizeLabel.Position = UDim2.new(0, 8, 0, 3); SizeLabel.BackgroundTransparency = 1; SizeLabel.Text = "Window Size: 294x342 (2 Cols)"; SizeLabel.TextColor3 = Color3.fromRGB(160, 210, 255); SizeLabel.Font = Enum.Font.GothamBold; SizeLabel.TextSize = 10; SizeLabel.TextXAlignment = Enum.TextXAlignment.Left; SizeLabel.ZIndex = 17; UI.SizeLabel = SizeLabel
    local pr = Instance.new("Frame", pc); pr.Size = UDim2.new(1, -12, 0, 24); pr.Position = UDim2.new(0, 6, 0, 21); pr.BackgroundTransparency = 1; pr.ZIndex = 17
    local pl = Instance.new("UIListLayout", pr); pl.FillDirection = Enum.FillDirection.Horizontal; pl.Padding = UDim.new(0, 4)
    UI.PresetButtons = {}
    for _, preset in ipairs(SIZE_PRESETS) do
        local pb = Instance.new("TextButton", pr); pb.Size = UDim2.new(0.25, -3, 1, 0); pb.BackgroundColor3 = Color3.fromRGB(36, 43, 58); pb.Text = preset.label; pb.TextColor3 = Color3.fromRGB(245, 250, 255); pb.Font = Enum.Font.GothamBold; pb.TextSize = 9; pb.ZIndex = 18; Instance.new("UICorner", pb).CornerRadius = UDim.new(0, 6)
        pb.MouseButton1Click:Connect(function() Fn.applyAdaptiveLayout(preset.w, preset.h, false); Fn.saveUiPrefsToDisk() end)
        UI.PresetButtons[#UI.PresetButtons + 1] = { btn = pb, w = preset.w, h = preset.h }
    end
    local CacheStatsLbl = Instance.new("TextLabel", sp); CacheStatsLbl.Size = UDim2.new(1, -16, 0, 42); CacheStatsLbl.Position = UDim2.new(0, 8, 0, 86); CacheStatsLbl.BackgroundColor3 = Color3.fromRGB(24, 29, 40); CacheStatsLbl.Text = "Loading stats..."; CacheStatsLbl.TextColor3 = Color3.fromRGB(190, 205, 230); CacheStatsLbl.Font = Enum.Font.Gotham; CacheStatsLbl.TextSize = 10; CacheStatsLbl.TextWrapped = true; CacheStatsLbl.ZIndex = 16; Instance.new("UICorner", CacheStatsLbl).CornerRadius = UDim.new(0, 8)
    function Fn.updateCacheStatsLabel() CacheStatsLbl.Text = string.format("Emotes: %d | Packs: %d | Clones: %d\nActive Anim Pack: %s", #State.AllEmotes, #State.AllPacks, #State.Clones, State.ActivePackEntry and State.ActivePackEntry.name or "None") end

    local function mkSetBtn(y, t, sub, col, cb)
        local b = Instance.new("TextButton", sp); b.Size = UDim2.new(1, -16, 0, 40); b.Position = UDim2.new(0, 8, 0, y); b.BackgroundColor3 = col; b.Text = ""; b.ZIndex = 16; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        local mt = Instance.new("TextLabel", b); mt.Size = UDim2.new(1, -14, 0, 17); mt.Position = UDim2.new(0, 8, 0, 4); mt.BackgroundTransparency = 1; mt.Text = t; mt.TextColor3 = Color3.fromRGB(255, 255, 255); mt.Font = Enum.Font.GothamBold; mt.TextSize = 10; mt.TextXAlignment = Enum.TextXAlignment.Left; mt.ZIndex = 17
        local st = Instance.new("TextLabel", b); st.Size = UDim2.new(1, -14, 0, 14); st.Position = UDim2.new(0, 8, 0, 21); st.BackgroundTransparency = 1; st.Text = sub; st.TextColor3 = Color3.fromRGB(215, 228, 245); st.Font = Enum.Font.Gotham; st.TextSize = 9; st.TextXAlignment = Enum.TextXAlignment.Left; st.TextTruncate = Enum.TextTruncate.AtEnd; st.ZIndex = 17
        b.MouseButton1Click:Connect(function() Fn.safe(cb, b, mt) end); return b, mt
    end
    local afBtn, afLbl = mkSetBtn(134, "Advanced Anti-Fling: OFF", "Counters telekinesis & high-speed unanchored prop flings", Color3.fromRGB(58, 66, 84), function(b, l)
        State.AdvancedAntiFling = not State.AdvancedAntiFling
        l.Text = State.AdvancedAntiFling and "Advanced Anti-Fling: ON" or "Advanced Anti-Fling: OFF"
        b.BackgroundColor3 = State.AdvancedAntiFling and Color3.fromRGB(28, 135, 95) or Color3.fromRGB(58, 66, 84)
        Fn.saveUiPrefsToDisk()
    end)
    local cBtn, cLbl = mkSetBtn(180, "Corner Drag Resize: ON", "Drag bottom-right ◢ corner to freely resize UI", Color3.fromRGB(0, 115, 195), function(b, l) State.CornerResizeEnabled = not State.CornerResizeEnabled; UI.ResizeHandle.Visible = State.CornerResizeEnabled; l.Text = State.CornerResizeEnabled and "Corner Drag Resize: ON" or "Corner Drag Resize: OFF"; b.BackgroundColor3 = State.CornerResizeEnabled and Color3.fromRGB(0, 115, 195) or Color3.fromRGB(58, 66, 84); Fn.saveUiPrefsToDisk() end)
    local pBtn, pLbl = mkSetBtn(226, "Persist Anim Pack on Death: ON", "Keeps your selected R15 Anim Pack when you die/respawn", Color3.fromRGB(30, 125, 80), function(b, l) State.PersistPackOnDeath = not State.PersistPackOnDeath; l.Text = State.PersistPackOnDeath and "Persist Anim Pack on Death: ON" or "Persist Anim Pack on Death: OFF"; b.BackgroundColor3 = State.PersistPackOnDeath and Color3.fromRGB(30, 125, 80) or Color3.fromRGB(58, 66, 84); Fn.savePersistentPackState() end)
    local _, rLbl = mkSetBtn(272, "Re-Sync Catalog & Offsale", "Re-scans Roblox store including offsale & updates cache", Color3.fromRGB(45, 95, 155), function() Fn.fetchAndCacheStudioData(true) end)
    UI.resyncLabelRef = rLbl
    mkSetBtn(318, "Reset Default Avatar Anims", "Disables current Anim Pack & restores original R15 anims", Color3.fromRGB(52, 62, 82), function() Fn.restoreDefaultCharacterAnims(); Fn.applyPackToAllClones(nil); Fn.refreshCardHighlights(); Fn.updateCacheStatsLabel(); UI.TitleLbl.Text = "Reset Default Anims" end)
    mkSetBtn(364, "Clear Unpacked ID Cache", "Clears resolved_ids.json if an asset failed to load", Color3.fromRGB(145, 55, 65), function(_, l) State.ResolvedAnimCache = {}; State.ResolvedPackCache = {}; Fn.saveResolvedMapsToDisk(); l.Text = "✓ Resolved Cache Cleared"; task.delay(1.5, function() if l and l.Parent then l.Text = "Clear Unpacked ID Cache" end end) end)

    UI.SettingsBtn.MouseButton1Click:Connect(function()
        State.SettingsOpen = not State.SettingsOpen
        if State.SettingsOpen then
            afLbl.Text = State.AdvancedAntiFling and "Advanced Anti-Fling: ON" or "Advanced Anti-Fling: OFF"; afBtn.BackgroundColor3 = State.AdvancedAntiFling and Color3.fromRGB(28, 135, 95) or Color3.fromRGB(58, 66, 84)
            cLbl.Text = State.CornerResizeEnabled and "Corner Drag Resize: ON" or "Corner Drag Resize: OFF"; cBtn.BackgroundColor3 = State.CornerResizeEnabled and Color3.fromRGB(0, 115, 195) or Color3.fromRGB(58, 66, 84)
            pLbl.Text = State.PersistPackOnDeath and "Persist Anim Pack on Death: ON" or "Persist Anim Pack on Death: OFF"; pBtn.BackgroundColor3 = State.PersistPackOnDeath and Color3.fromRGB(30, 125, 80) or Color3.fromRGB(58, 66, 84)
            Fn.updateCacheStatsLabel(); sp.CanvasPosition = Vector2.zero; sp.Visible = true; UI.SettingsBtn.BackgroundColor3 = Color3.fromRGB(0, 135, 225)
        else sp.Visible = false; UI.SettingsBtn.BackgroundColor3 = Color3.fromRGB(38, 46, 62) end
    end)
end

-- CARD POOL, ADAPTIVE LAYOUT, TOOLBAR & NON-BLOCKING CATALOG SYNC
do
    local VISIBLE_ROWS, POOL_SIZE, CardPool, Scroll = 12, 48, {}, UI.Scroll
    function Fn.refreshCardHighlights()
        for _, slot in ipairs(CardPool) do
            if slot.button.Visible and slot.entry then
                local act = (slot.entry.kind == "Emote" and State.ActiveEmoteId == slot.entry.id) or (slot.entry.kind == "Pack" and State.ActivePackEntry and State.ActivePackEntry.id == slot.entry.id)
                slot.stroke.Color = act and Color3.fromRGB(50, 230, 130) or Color3.fromRGB(42, 50, 66); slot.stroke.Thickness = act and 2 or 1
                local st = Fn.isItemFavorited(slot.entry); slot.starBtn.Text = st and "★" or "☆"; slot.starBtn.TextColor3 = st and Color3.fromRGB(255, 210, 55) or Color3.fromRGB(165, 180, 205)
            end
        end
    end
    function Fn.stopCurrentEmote()
        State.ActiveEmoteId = nil; State.ActiveEmoteContentId = nil
        if State.CurrentTrack then Fn.safe(function() State.CurrentTrack:Stop(0.15); State.CurrentTrack:Destroy() end); State.CurrentTrack = nil end
        if State.CurrentAnimObj then Fn.safe(function() State.CurrentAnimObj:Destroy() end); State.CurrentAnimObj = nil end
        if State.CloneApplyTarget ~= "Me" and State.CloneSyncEmotes then Fn.stopEmoteOnAllClones() end
        Fn.refreshCardHighlights()
    end
    local function handleCardSelection(entry)
        local tm = State.CloneApplyTarget
        if entry.kind == "Pack" then
            UI.TitleLbl.Text = "Applying: " .. entry.name .. "..."
            task.spawn(function()
                local tracks = Fn.resolveAnimPackTracks(entry)
                if not tracks or next(tracks) == nil then UI.TitleLbl.Text = "Failed Pack ID: " .. tostring(entry.id); return end
                if tm ~= "Clones" then
                    Fn.stopCurrentEmote()
                    if Fn.applyTracksToCharacter(S.LocalPlayer.Character, tracks) then State.ActivePackEntry = entry; Fn.savePersistentPackState(); Fn.refreshCardHighlights() end
                end
                if tm == "Both" or tm == "Clones" then Fn.applyPackToAllClones(tracks) end
                UI.TitleLbl.Text = "✓ Anim: " .. entry.name
            end)
            return
        end
        UI.TitleLbl.Text = "Loading: " .. entry.name .. "..."
        task.spawn(function()
            local acid = Fn.resolvePlayableAnimationId(entry.id, entry.isDirect)
            if not acid then UI.TitleLbl.Text = "Failed ID: " .. tostring(entry.id); return end
            if tm == "Clones" then
                if #State.Clones == 0 then UI.TitleLbl.Text = "Spawn a Clone first!"; return end
                Fn.playEmoteOnAllClones(acid, State.Speed, State.LoopEmote, 0); UI.TitleLbl.Text = "▶ Clones: " .. entry.name; return
            end
            local char = S.LocalPlayer.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hum then UI.TitleLbl.Text = "No Character"; return end
            Fn.stopCurrentEmote()
            local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
            local anim = Instance.new("Animation"); anim.Name = "zpost_EmoteAnim"; anim.AnimationId = acid
            local okL, track = pcall(function() return animator:LoadAnimation(anim) end)
            if okL and track then
                track.Priority = Enum.AnimationPriority.Action4; track.Looped = State.LoopEmote; track:Play(0.15); track:AdjustSpeed(State.Speed)
                State.ActiveEmoteId = entry.id; State.ActiveEmoteContentId = acid; State.CurrentTrack = track; State.CurrentAnimObj = anim; Fn.refreshCardHighlights()
                if tm == "Both" and State.CloneSyncEmotes and #State.Clones > 0 then Fn.playEmoteOnAllClones(acid, State.Speed, State.LoopEmote, 0) end
                track.Stopped:Once(function()
                    if State.CurrentTrack == track then State.CurrentTrack = nil; State.ActiveEmoteId = nil; State.ActiveEmoteContentId = nil; if State.CloneApplyTarget ~= "Me" and State.CloneSyncEmotes then Fn.stopEmoteOnAllClones() end; Fn.refreshCardHighlights() end
                end)
                UI.TitleLbl.Text = "▶ " .. entry.name
            else anim:Destroy(); UI.TitleLbl.Text = "Unsupported Rig/ID" end
        end)
    end

    for i = 1, POOL_SIZE do
        local card = Instance.new("TextButton", Scroll); card.Size = UDim2.new(0.5, -7, 0, State.CardHeight); card.BackgroundColor3 = Color3.fromRGB(24, 29, 39); card.Text = ""; card.Visible = false; Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
        local cs = Instance.new("UIStroke", card); cs.Color = Color3.fromRGB(42, 50, 66); cs.Thickness = 1
        local tb = Instance.new("Frame", card); tb.Size = UDim2.new(1, -8, 1, -28); tb.Position = UDim2.new(0, 4, 0, 4); tb.BackgroundColor3 = Color3.fromRGB(16, 20, 28); tb.BorderSizePixel = 0; Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 6)
        local fg = Instance.new("TextLabel", tb); fg.Size = UDim2.new(1, 0, 1, 0); fg.BackgroundTransparency = 1; fg.Text = "🕺"; fg.TextColor3 = Color3.fromRGB(90, 110, 145); fg.Font = Enum.Font.GothamBold; fg.TextSize = 20; fg.ZIndex = 1
        local ti = Instance.new("ImageLabel", tb); ti.Size = UDim2.new(1, 0, 1, 0); ti.BackgroundTransparency = 1; ti.ScaleType = Enum.ScaleType.Fit; ti.ZIndex = 2
        local bg = Instance.new("TextLabel", tb); bg.Size = UDim2.new(0, 42, 0, 13); bg.Position = UDim2.new(0, 2, 0, 2); bg.BackgroundColor3 = Color3.fromRGB(14, 18, 26); bg.BackgroundTransparency = 0.25; bg.TextColor3 = Color3.fromRGB(140, 210, 255); bg.Font = Enum.Font.GothamBold; bg.TextSize = 8; bg.ZIndex = 3; Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 4)
        local sb = Instance.new("TextButton", tb); sb.Size = UDim2.new(0, 20, 0, 20); sb.Position = UDim2.new(1, -21, 0, 1); sb.BackgroundColor3 = Color3.fromRGB(14, 18, 26); sb.BackgroundTransparency = 0.2; sb.Text = "☆"; sb.TextColor3 = Color3.fromRGB(165, 180, 205); sb.Font = Enum.Font.GothamBold; sb.TextSize = 13; sb.ZIndex = 4; Instance.new("UICorner", sb).CornerRadius = UDim.new(0, 5)
        local nl = Instance.new("TextLabel", card); nl.Size = UDim2.new(1, -6, 0, 20); nl.Position = UDim2.new(0, 3, 1, -21); nl.BackgroundTransparency = 1; nl.TextColor3 = Color3.fromRGB(235, 240, 250); nl.Font = Enum.Font.GothamSemibold; nl.TextSize = 10; nl.TextTruncate = Enum.TextTruncate.AtEnd
        local slot = { button = card, stroke = cs, thumbImg = ti, glyph = fg, badge = bg, starBtn = sb, nameLbl = nl }
        sb.MouseButton1Click:Connect(function() if not slot.entry then return end; local nf = Fn.toggleItemFavorite(slot.entry); sb.Text = nf and "★" or "☆"; sb.TextColor3 = nf and Color3.fromRGB(255, 210, 55) or Color3.fromRGB(165, 180, 205); if State.ActiveTab == "Favs" and Fn.applySearchFilter then Fn.applySearchFilter(UI.SearchBox.Text) end end)
        card.MouseButton1Click:Connect(function() if slot.entry then handleCardSelection(slot.entry) end end)
        CardPool[i] = slot
    end

    local function renderVirtualWindow(force)
        local cols, rowH = State.GridCols, State.RowHeight; local cardWScale = 1 / cols
        Scroll.CanvasSize = UDim2.new(0, 0, 0, math.ceil(#State.FilteredItems / cols) * rowH + 8)
        local startRow = math.max(0, math.floor(Scroll.CanvasPosition.Y / rowH) - 2)
        if not force and startRow == State.LastRenderedStartRow then return end
        State.LastRenderedStartRow = startRow
        local startIndex, maxRender = (startRow * cols) + 1, math.min(POOL_SIZE, cols * VISIBLE_ROWS)
        for i = 1, POOL_SIZE do
            local slot = CardPool[i]
            if i > maxRender then slot.entry = nil; slot.boundKey = nil; slot.button.Visible = false
            else
                local dataIdx = startIndex + (i - 1); local item = State.FilteredItems[dataIdx]
                if item then
                    local z = dataIdx - 1; local row, col = math.floor(z / cols), z % cols; local uk = item.kind .. "_" .. tostring(item.id)
                    slot.entry = item; slot.button.Size = UDim2.new(cardWScale, -7, 0, State.CardHeight); slot.button.Position = UDim2.new(col * cardWScale, 4, 0, 5 + (row * rowH))
                    if slot.boundKey ~= uk then
                        slot.boundKey = uk; slot.nameLbl.Text = item.name; slot.badge.Text = (State.ActiveTab == "Favs") and item.kind or item.source
                        slot.badge.TextColor3 = (item.source == "Offsale") and Color3.fromRGB(255, 175, 85) or Color3.fromRGB(140, 210, 255)
                        slot.glyph.Text = (item.kind == "Pack") and "🏃" or "🕺"
                        slot.thumbImg.Image = (item.kind == "Pack" and ("rbxthumb://type=" .. (item.isBundle and "BundleThumbnail" or "Asset") .. "&id=" .. item.id .. "&w=150&h=150")) or (not item.isDirect and ("rbxthumb://type=Asset&id=" .. item.id .. "&w=150&h=150")) or ""
                    end
                    local st = Fn.isItemFavorited(item); slot.starBtn.Text = st and "★" or "☆"; slot.starBtn.TextColor3 = st and Color3.fromRGB(255, 210, 55) or Color3.fromRGB(165, 180, 205)
                    local act = (item.kind == "Emote" and State.ActiveEmoteId == item.id) or (item.kind == "Pack" and State.ActivePackEntry and State.ActivePackEntry.id == item.id)
                    slot.stroke.Color = act and Color3.fromRGB(50, 230, 130) or Color3.fromRGB(42, 50, 66); slot.stroke.Thickness = act and 2 or 1; slot.button.Visible = true
                else slot.entry = nil; slot.boundKey = nil; slot.button.Visible = false end
            end
        end
    end
    Scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function() renderVirtualWindow(false) end)

    function Fn.applyAdaptiveLayout(newW, newH, keepPos)
        local vp = Fn.getViewportSize()
        State.DockW = math.clamp(math.floor(newW + 0.5), 236, math.max(244, vp.X - 16))
        State.DockH = math.clamp(math.floor(newH + 0.5), 260, math.max(260, vp.Y - 16))
        if State.DockW < 305 then State.GridCols = 2; State.CardHeight = (State.DockH < 305) and 82 or 94; UI.FavTabBtn.Text = "★Fav"
        elseif State.DockW < 405 then State.GridCols = 3; State.CardHeight = (State.DockH < 340) and 92 or 104; UI.FavTabBtn.Text = "★ Favs"
        else State.GridCols = 4; State.CardHeight = 104; UI.FavTabBtn.Text = "★ Favs" end
        State.RowHeight = State.CardHeight + 6; UI.MainFrame.Size = UDim2.fromOffset(State.DockW, State.DockH)
        if not keepPos and UI.MainFrame.Visible then
            local cp = UI.MainFrame.AbsolutePosition
            UI.MainFrame.Position = UDim2.fromOffset(math.clamp(cp.X, 6, math.max(8, vp.X - State.DockW - 6)), math.clamp(cp.Y, 4, math.max(8, vp.Y - State.DockH - 6)))
        end
        if UI.SizeLabel and UI.SizeLabel.Parent then UI.SizeLabel.Text = string.format("Window Size: %dx%d (%d Cols)", State.DockW, State.DockH, State.GridCols) end
        for _, p in ipairs(UI.PresetButtons) do p.btn.BackgroundColor3 = (math.abs(State.DockW - p.w) <= 6 and math.abs(State.DockH - p.h) <= 6) and Color3.fromRGB(0, 135, 225) or Color3.fromRGB(36, 43, 58) end
        Fn.updateCloneStatusUI(); State.LastRenderedStartRow = -1; renderVirtualWindow(true)
    end

    local rIn, rStart, rSize
    UI.ResizeHandle.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then rIn = i; rStart = i.Position; rSize = Vector2.new(State.DockW, State.DockH) end end)
    S.UserInputService.InputChanged:Connect(function(i) if rIn and i == rIn then local d = i.Position - rStart; Fn.applyAdaptiveLayout(rSize.X + d.X, rSize.Y + d.Y, true) end end)
    S.UserInputService.InputEnded:Connect(function(i) if rIn and i == rIn then rIn = nil; Fn.saveUiPrefsToDisk() end end)

    function Fn.applySearchFilter(query)
        if State.ActiveTab == "Sync" then Fn.refreshPlayerSyncList(query); return elseif State.ActiveTab == "Clones" then return end
        local q = (query or ""):lower():gsub("^%s+", ""):gsub("%s+$", ""); local numQ = tonumber(q); local results = {}
        if State.ActiveTab == "Favs" then
            for _, item in ipairs(State.AllEmotes) do if Fn.isItemFavorited(item) and (q == "" or item.name:lower():find(q, 1, true) or tostring(item.id):find(q, 1, true)) then results[#results + 1] = item end end
            for _, item in ipairs(State.AllPacks) do if Fn.isItemFavorited(item) and (q == "" or item.name:lower():find(q, 1, true) or tostring(item.id):find(q, 1, true)) then results[#results + 1] = item end end
        else
            local src = (State.ActiveTab == "Packs") and State.AllPacks or State.AllEmotes
            local seen = (State.ActiveTab == "Packs") and State.SeenPackIds or State.SeenEmoteIds
            if numQ and numQ > 10000 and not seen[numQ] then
                results[#results + 1] = (State.ActiveTab == "Packs") and { id = numQ, name = "Apply Pack ID " .. numQ, source = "Direct", isBundle = true, kind = "Pack" } or { id = numQ, name = "Play Emote ID " .. numQ, source = "Direct", isDirect = false, kind = "Emote" }
            end
            if q == "" then for i = 1, #src do results[i] = src[i] end
            else for i = 1, #src do local it = src[i]; if it.name:lower():find(q, 1, true) or tostring(it.id):find(q, 1, true) or it.source:lower():find(q, 1, true) then results[#results + 1] = it end end end
        end
        State.FilteredItems = results; State.LastRenderedStartRow = -1; Scroll.CanvasPosition = Vector2.zero; renderVirtualWindow(true)
        if UI.TitleLbl and UI.TitleLbl.Parent then
            UI.TitleLbl.Text = (State.ActiveTab == "Favs" and string.format("★ Favorites (%d)", #results)) or (State.ActiveTab == "Packs" and string.format("Anim Packs (%d)", #State.AllPacks)) or string.format("Emote Studio (%d)", #State.AllEmotes)
        end
    end

    local function switchTab(tn)
        State.ActiveTab = tn; local ib, it = Color3.fromRGB(28, 33, 44), Color3.fromRGB(190, 205, 230)
        UI.EmoteTabBtn.BackgroundColor3 = (tn == "Emotes") and Color3.fromRGB(0, 135, 225) or ib; UI.EmoteTabBtn.TextColor3 = (tn == "Emotes") and Color3.fromRGB(255, 255, 255) or it
        UI.PackTabBtn.BackgroundColor3 = (tn == "Packs") and Color3.fromRGB(0, 135, 225) or ib; UI.PackTabBtn.TextColor3 = (tn == "Packs") and Color3.fromRGB(255, 255, 255) or it
        UI.FavTabBtn.BackgroundColor3 = (tn == "Favs") and Color3.fromRGB(195, 145, 20) or ib; UI.FavTabBtn.TextColor3 = (tn == "Favs") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 210, 75)
        UI.SyncTabBtn.BackgroundColor3 = (tn == "Sync") and Color3.fromRGB(28, 155, 95) or ib; UI.SyncTabBtn.TextColor3 = (tn == "Sync") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 235, 175)
        UI.ClonesTabBtn.BackgroundColor3 = (tn == "Clones") and Color3.fromRGB(125, 65, 215) or ib; UI.ClonesTabBtn.TextColor3 = (tn == "Clones") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(195, 155, 255)
        local isS, isC = (tn == "Sync"), (tn == "Clones"); local isCat = (not isS) and (not isC)
        UI.SearchBox.Visible = not isC; UI.BarFrame.Visible = isCat; Scroll.Visible = isCat; UI.SyncView.Visible = isS; UI.ClonesView.Visible = isC
        if isC then UI.TitleLbl.Text = string.format("Clone Studio (%d Active)", #State.Clones); Fn.updateCloneStatusUI()
        elseif isS then UI.SearchBox.PlaceholderText = "Search player DisplayName or @username..."; UI.TitleLbl.Text = State.SyncTargetPlayer and ("Sync: " .. State.SyncTargetPlayer.DisplayName) or "1:1 Player Emote Sync"; Fn.refreshPlayerSyncList(UI.SearchBox.Text)
        else UI.SearchBox.PlaceholderText = (tn == "Packs" and "Search anim packs / offsale or paste Bundle ID...") or (tn == "Favs" and "Search your starred emotes & packs...") or "Search emotes / offsale / UGC or paste ID..."; Fn.applySearchFilter(UI.SearchBox.Text) end
    end
    UI.EmoteTabBtn.MouseButton1Click:Connect(function() switchTab("Emotes") end)
    UI.PackTabBtn.MouseButton1Click:Connect(function() switchTab("Packs") end)
    UI.FavTabBtn.MouseButton1Click:Connect(function() switchTab("Favs") end)
    UI.SyncTabBtn.MouseButton1Click:Connect(function() switchTab("Sync") end)
    UI.ClonesTabBtn.MouseButton1Click:Connect(function() switchTab("Clones") end)

    local function mkSB(t, ws, col, cb)
        local b = Instance.new("TextButton", UI.BarFrame); b.Size = UDim2.new(ws, -3, 1, 0); b.BackgroundColor3 = col; b.Text = t; b.TextColor3 = Color3.fromRGB(245, 250, 255); b.Font = Enum.Font.GothamBold; b.TextSize = 9; b.TextTruncate = Enum.TextTruncate.AtEnd; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
        b.MouseButton1Click:Connect(function() Fn.safe(cb, b) end); return b
    end
    mkSB("Stop", 0.17, Color3.fromRGB(165, 50, 60), function() Fn.stopCurrentEmote(); UI.TitleLbl.Text = string.format("Emote Studio (%d)", #State.AllEmotes) end)
    mkSB("Loop:ON", 0.21, Color3.fromRGB(35, 130, 85), function(b) State.LoopEmote = not State.LoopEmote; b.Text = State.LoopEmote and "Loop:ON" or "Loop:OFF"; b.BackgroundColor3 = State.LoopEmote and Color3.fromRGB(35, 130, 85) or Color3.fromRGB(48, 56, 72); if State.CurrentTrack then Fn.safe(function() State.CurrentTrack.Looped = State.LoopEmote end) end; for _, c in ipairs(State.Clones) do if c.emoteTrack then Fn.safe(function() c.emoteTrack.Looped = State.LoopEmote end) end end end)
    mkSB("Lock:OFF", 0.21, Color3.fromRGB(48, 56, 72), function(b) State.Uninterrupted = not State.Uninterrupted; b.Text = State.Uninterrupted and "Lock:ON" or "Lock:OFF"; b.BackgroundColor3 = State.Uninterrupted and Color3.fromRGB(205, 130, 20) or Color3.fromRGB(48, 56, 72); if State.CurrentTrack then Fn.safe(function() State.CurrentTrack.Priority = Enum.AnimationPriority.Action4 end) end end)
    local SPEEDS, spIdx = { 1.0, 1.5, 2.0, 0.5 }, 1
    mkSB("1.0x", 0.16, Color3.fromRGB(48, 56, 72), function(b) spIdx = (spIdx % #SPEEDS) + 1; State.Speed = SPEEDS[spIdx]; b.Text = tostring(State.Speed) .. "x"; if State.CurrentTrack then Fn.safe(function() State.CurrentTrack:AdjustSpeed(State.Speed) end) end; for _, c in ipairs(State.Clones) do if c.emoteTrack then Fn.safe(function() c.emoteTrack:AdjustSpeed(State.Speed) end) end end end)
    local TMODES, tIdx = { "Both", "Clones", "Me" }, 1
    mkSB("To:Both", 0.25, Color3.fromRGB(115, 65, 195), function(b) tIdx = (tIdx % #TMODES) + 1; State.CloneApplyTarget = TMODES[tIdx]; b.Text = "To:" .. State.CloneApplyTarget; b.BackgroundColor3 = (State.CloneApplyTarget == "Both" and Color3.fromRGB(115, 65, 195)) or (State.CloneApplyTarget == "Clones" and Color3.fromRGB(165, 75, 225)) or Color3.fromRGB(48, 56, 72) end)

    UI.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        State.SearchDebounce += 1; local tok = State.SearchDebounce
        task.delay(0.15, function() if State.SearchDebounce == tok and UI.SearchBox and UI.SearchBox.Parent then Fn.applySearchFilter(UI.SearchBox.Text) end end)
    end)

    function Fn.fetchAndCacheStudioData(forceNet)
        if State.IsScanning then return end; State.IsScanning = true
        if UI.resyncLabelRef then UI.resyncLabelRef.Text = "Syncing Catalog & Offsale..." end
        local hasCached = (not forceNet) and Fn.loadCachesFromDisk()
        Fn.applyAdaptiveLayout(State.DockW, State.DockH, true)
        local vp = Fn.getViewportSize()
        if not UI.MainFrame.Visible then UI.MainFrame.Position = UDim2.fromOffset(math.floor((vp.X - State.DockW) / 2), math.floor((vp.Y - State.DockH) / 2)) end
        UI.ResizeHandle.Visible = State.CornerResizeEnabled; Fn.applySearchFilter(UI.SearchBox.Text); Fn.updateCacheStatsLabel(); UI.MainFrame.Visible = true
        if State.PersistPackOnDeath and State.ActivePackEntry and S.LocalPlayer.Character then
            task.spawn(function() local tr = Fn.resolveAnimPackTracks(State.ActivePackEntry); if tr then Fn.applyTracksToCharacter(S.LocalPlayer.Character, tr); Fn.refreshCardHighlights() end end)
        end
        if hasCached then State.IsScanning = false; if UI.resyncLabelRef then UI.resyncLabelRef.Text = "Re-Sync Catalog & Offsale" end; return end

        task.spawn(function()
            Fn.setLoaderProgress(0.08, "Scanning server & game animations...")
            for _, plr in ipairs(S.Players:GetPlayers()) do Fn.safe(function() local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid"); local desc = hum and hum:GetAppliedDescription(); if desc then for eN, idL in pairs(desc:GetEmotes()) do if type(idL) == "table" and idL[1] then Fn.addEmoteEntry(idL[1], eN, "Player", false) end end end end) end
            for idx, inst in ipairs(S.ReplicatedStorage:GetDescendants()) do if idx % 500 == 0 then task.wait() end; if inst:IsA("Animation") and inst.AnimationId ~= "" then local n = inst.Name:lower(); if n:find("emote") or n:find("dance") then Fn.addEmoteEntry(inst.AnimationId, inst.Name, "InGame", true) end end end
            Fn.applySearchFilter(UI.SearchBox.Text)
            if httpRequest then
                local hosts = { "https://catalog.roproxy.com/v1/search/items/details", "https://catalog.roblox.com/v1/search/items/details" }
                local eq = { "?Category=12&Subcategory=39&SalesTypeFilter=1&IncludeNotForSale=true&SortType=0&Limit=30", "?Category=12&Subcategory=39&SalesTypeFilter=1&IncludeNotForSale=true&SortType=1&Limit=30", "?Category=12&Subcategory=39&SalesTypeFilter=1&IncludeNotForSale=true&SortType=2&Limit=30", "?Category=12&Subcategory=39&SalesTypeFilter=1&IncludeNotForSale=true&SortType=3&Limit=30" }
                local pq = { "?Category=12&Subcategory=38&SalesTypeFilter=1&IncludeNotForSale=true&SortType=0&Limit=30", "?Category=12&Subcategory=38&SalesTypeFilter=1&IncludeNotForSale=true&SortType=3&Limit=30" }
                local tot, step = (#eq * 10) + (#pq * 8), 0
                for _, host in ipairs(hosts) do
                    local gotAny = false
                    for _, qs in ipairs(eq) do
                        local cur = ""
                        for _ = 1, 10 do
                            step += 1; Fn.setLoaderProgress(0.1 + (step / tot) * 0.55, string.format("Caching Emotes & Offsale (%d)...", #State.AllEmotes))
                            local okR, res = pcall(function() return httpRequest({ Url = host .. qs .. (cur ~= "" and ("&Cursor=" .. S.HttpService:UrlEncode(cur)) or ""), Method = "GET" }) end)
                            if okR and res and res.StatusCode == 200 and res.Body then
                                local okJ, d = pcall(function() return S.HttpService:JSONDecode(res.Body) end)
                                if okJ and d and type(d.data) == "table" then gotAny = true; for _, e in ipairs(d.data) do if e.id and e.name then local off = (e.price == nil and tostring(e.priceStatus or ""):lower():find("off")) or (e.isPurchasable == false); Fn.addEmoteEntry(e.id, e.name, off and "Offsale" or ((tostring(e.creatorTargetId or "") == "1") and "Official" or "UGC"), false) end end; cur = d.nextPageCursor or ""; if cur == "" then break end else break end
                            else break end
                            task.wait(1 / 12 + math.random() * 0.01)
                        end
                    end
                    for _, qs in ipairs(pq) do
                        local cur = ""
                        for _ = 1, 8 do
                            step += 1; Fn.setLoaderProgress(0.65 + (step / tot) * 0.30, string.format("Caching Anim Packs & Offsale (%d)...", #State.AllPacks))
                            local okR, res = pcall(function() return httpRequest({ Url = host .. qs .. (cur ~= "" and ("&Cursor=" .. S.HttpService:UrlEncode(cur)) or ""), Method = "GET" }) end)
                            if okR and res and res.StatusCode == 200 and res.Body then
                                local okJ, d = pcall(function() return S.HttpService:JSONDecode(res.Body) end)
                                if okJ and d and type(d.data) == "table" then gotAny = true; for _, e in ipairs(d.data) do if e.id and e.name then local off = (e.price == nil and tostring(e.priceStatus or ""):lower():find("off")) or (e.isPurchasable == false); Fn.addPackEntry(e.id, e.name, off and "Offsale" or ((tostring(e.creatorTargetId or "") == "1") and "Bundle" or "UGC"), e.itemType == "Bundle", nil) end end; cur = d.nextPageCursor or ""; if cur == "" then break end else break end
                            else break end
                            task.wait(1 / 12 + math.random() * 0.01)
                        end
                    end
                    if gotAny then break end
                end
            end
            Fn.setLoaderProgress(0.98, "Saving cache folder..."); Fn.saveAllCachesToDisk(); Fn.applySearchFilter(UI.SearchBox.Text); Fn.updateCacheStatsLabel()
            State.IsScanning = false; if UI.resyncLabelRef then UI.resyncLabelRef.Text = "Re-Sync Catalog & Offsale" end
            if UI.LoaderPill and UI.LoaderPill.Parent then Fn.setLoaderProgress(1.0, string.format("Ready! %d Emotes | %d Packs", #State.AllEmotes, #State.AllPacks)); task.wait(0.8); if UI.LoaderPill and UI.LoaderPill.Parent then UI.LoaderPill.Visible = false end end
        end)
    end
end

-- HEARTBEAT CLONE LOOP, ADVANCED ANTI-FLING, CHARACTER BINDING, MODULE BRIDGE & BOOT
do
    local elapsedClock, lastTrailPos = 0, nil
    local function computeClonePathToTarget(c, startPos, goalPos)
        c.lastPathCompute = os.clock()
        task.spawn(function()
            local path = S.PathfindingService:CreatePath({ AgentRadius = 2.0, AgentHeight = 5.0, AgentCanJump = true, AgentCanClimb = true, WaypointSpacing = 3.5 })
            if pcall(function() path:ComputeAsync(startPos, goalPos) end) and path.Status == Enum.PathStatus.Success then
                local wps = path:GetWaypoints(); if #wps >= 2 then c.pathWaypoints = wps; c.pathWaypointIdx = 2; return end
            end
            c.pathWaypoints = nil; c.pathWaypointIdx = 1
        end)
    end

    -- Advanced Anti-Fling (Telekinesis / High-Speed Unanchored Prop + Player Collision Counter)
    State.Conns.antiFlingStepped = S.RunService.Stepped:Connect(function()
        if not (State.AdvancedAntiFling or State.BuildModeActive) then return end
        local myChar = S.LocalPlayer.Character; local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myChar or not myHrp then return end

        for _, plr in ipairs(S.Players:GetPlayers()) do
            if plr ~= S.LocalPlayer and plr.Character then
                for _, p in ipairs(plr.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
            end
        end

        if State.AdvancedAntiFling then
            local myPos = myHrp.Position
            for _, obj in ipairs(S.Workspace:GetDescendants()) do
                if obj:IsA("BasePart") and not obj.Anchored and not obj:IsDescendantOf(myChar) then
                    if (obj.Position - myPos).Magnitude < 45 and (obj.AssemblyLinearVelocity.Magnitude > 35 or obj.AssemblyAngularVelocity.Magnitude > 25) then
                        obj.CanCollide = false; obj.CanTouch = false
                        obj.AssemblyLinearVelocity = Vector3.zero; obj.AssemblyAngularVelocity = Vector3.zero
                    end
                end
            end
            if myHrp.AssemblyAngularVelocity.Magnitude > 20 or myHrp.AssemblyLinearVelocity.Magnitude > 115 then
                myHrp.AssemblyLinearVelocity = Vector3.zero; myHrp.AssemblyAngularVelocity = Vector3.zero
                if State.LastSafeCharCF then myHrp.CFrame = State.LastSafeCharCF end
            elseif myHrp.AssemblyLinearVelocity.Magnitude < 65 then
                State.LastSafeCharCF = myHrp.CFrame
            end
        end
    end)

    State.Conns.cloneHeartbeatConn = S.RunService.Heartbeat:Connect(function(dt)
        elapsedClock += dt; Fn.updateRadiusVisualFrame()
        local char = S.LocalPlayer.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid")
        if State.BuildModeActive and hrp and State.BuildSavedCharCF then
            hrp.Anchored = true; hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero; hrp.CFrame = State.BuildSavedCharCF
        end

        local totalClones = #State.Clones; if totalClones == 0 or not hrp or not hum then return end
        local curPos, isJumping = hrp.Position, (hum:GetState() == Enum.HumanoidStateType.Jumping or hum:GetState() == Enum.HumanoidStateType.Freefall)
        if not lastTrailPos or (curPos - lastTrailPos).Magnitude >= 0.45 then
            lastTrailPos = curPos; local tr = State.PlayerTrail; tr[#tr + 1] = { cf = hrp.CFrame, jumping = isJumping }; if #tr > State.MaxTrailPoints then table.remove(tr, 1) end
        end
        local syncTrack = (State.CloneApplyTarget ~= "Me" and State.CloneSyncEmotes and State.CurrentTrack and State.CurrentTrack.IsPlaying) and State.CurrentTrack or nil
        local trailLen, ppc = #State.PlayerTrail, math.max(3, math.floor(State.CloneSpacing * 1.8))

        for i = totalClones, 1, -1 do
            local c = State.Clones[i]
            if not c or not c.model or not c.model.Parent or not c.hrp or not c.hrp.Parent then table.remove(State.Clones, i); Fn.updateCloneStatusUI()
            else
                local curCF, isMoving = c.hrp.CFrame, false
                if State.CloneMoveMode == "Stay" or State.CloneMoveMode == "Build" then
                    c.hrp.Anchored = true; c.hrp.CFrame = (State.CloneMoveMode == "Build") and (c.buildCFrame or curCF) or (c.frozenCFrame or curCF)
                elseif State.CloneMoveMode == "Follow" then
                    if State.ClonePhysicsEnabled and c.hum then
                        c.hrp.Anchored = false; c.hum.WalkSpeed = hum.WalkSpeed; c.hum.JumpPower = hum.JumpPower
                        local ang = ((i - 1) / math.max(1, totalClones)) * math.pi * 2; local fDist = math.max(3.2, State.CloneSpacing * 0.75)
                        local dGoal = curPos + Vector3.new(math.cos(ang) * fDist, 0, math.sin(ang) * fDist)
                        local hDist, hDiff = Vector3.new(dGoal.X - curCF.Position.X, 0, dGoal.Z - curCF.Position.Z).Magnitude, curPos.Y - curCF.Position.Y
                        if hDiff > 110 then
                            c.hrp.AssemblyLinearVelocity = Vector3.zero; c.pathWaypoints = nil; local fl = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
                            c.model:PivotTo(Fn.findSafeGroundedSpawnCF(CFrame.lookAt(curPos, curPos + ((fl.Magnitude > 0.01) and fl.Unit or Vector3.new(0,0,-1))), c.footHeight or 3.0, true))
                        elseif hDist > 2.0 or math.abs(hDiff) > 3.5 then
                            isMoving = true; local vh = Vector3.new(c.hrp.AssemblyLinearVelocity.X, 0, c.hrp.AssemblyLinearVelocity.Z).Magnitude
                            c.stuckTimer = (vh < 2.2) and (c.stuckTimer + dt) or 0
                            if ((hDiff > 3.2) or (c.stuckTimer > 0.55) or ((curPos - curCF.Position).Magnitude > 22)) and (os.clock() - c.lastPathCompute) > 1.0 then computeClonePathToTarget(c, curCF.Position, curPos) end
                            if c.pathWaypoints and c.pathWaypoints[c.pathWaypointIdx] then
                                local wp = c.pathWaypoints[c.pathWaypointIdx]; c.hum:MoveTo(wp.Position)
                                if (wp.Action == Enum.PathWaypointAction.Jump or (wp.Position.Y - curCF.Position.Y) > 1.8) and (os.clock() - c.lastJumpTick) > 0.55 then
                                    c.lastJumpTick = os.clock(); c.hum.Jump = true; if c.jumpTrack and not c.jumpTrack.IsPlaying then Fn.safe(function() c.jumpTrack:Play(0.08) end) end
                                end
                                if Vector3.new(wp.Position.X - curCF.Position.X, 0, wp.Position.Z - curCF.Position.Z).Magnitude < 2.6 then c.pathWaypointIdx += 1; if c.pathWaypointIdx > #c.pathWaypoints then c.pathWaypoints = nil end end
                            else
                                c.hum:MoveTo(dGoal)
                                if (hDiff > 2.2 or isJumping or c.stuckTimer > 0.45) and (os.clock() - c.lastJumpTick) > 0.65 then
                                    c.lastJumpTick = os.clock(); c.hum.Jump = true; if c.jumpTrack and not c.jumpTrack.IsPlaying then Fn.safe(function() c.jumpTrack:Play(0.08) end) end
                                end
                            end
                        else c.pathWaypoints = nil; c.stuckTimer = 0; c.hum:Move(Vector3.zero, false) end
                    else
                        c.hrp.Anchored = true; local tCF = curCF
                        if trailLen > 0 then local node = State.PlayerTrail[math.max(1, trailLen - (i * ppc))]; if node then tCF = node.cf; if node.jumping and c.jumpTrack and not c.jumpTrack.IsPlaying then Fn.safe(function() c.jumpTrack:Play(0.08) end) end end end
                        c.hrp.CFrame = curCF:Lerp(tCF, math.clamp(dt * 12, 0.08, 1)); isMoving = (tCF.Position - curCF.Position).Magnitude > 0.22
                    end
                elseif State.CloneMoveMode == "Mirror" then
                    local tCF = Fn.computeFormationCFrame(hrp.CFrame, i, totalClones, State.CloneFormation, State.CloneSpacing, elapsedClock, c)
                    if State.ClonePhysicsEnabled and c.hum then c.hrp.Anchored = false; c.hum:MoveTo(tCF.Position); if isJumping and (os.clock() - c.lastJumpTick) > 0.65 then c.lastJumpTick = os.clock(); c.hum.Jump = true end
                    else c.hrp.Anchored = true; c.hrp.CFrame = curCF:Lerp(tCF, math.clamp(dt * 14, 0.1, 1)) end
                    isMoving = hum.MoveDirection.Magnitude > 0.1
                elseif State.CloneMoveMode == "Wander" then
                    if os.clock() > c.wanderNextTick or not c.wanderTarget then c.wanderNextTick = os.clock() + 1.8 + math.random() * 2.4; local ra, rd = math.random() * math.pi * 2, math.random() * State.CloneSpacing; c.wanderTarget = curPos + Vector3.new(math.cos(ra) * rd, 0, math.sin(ra) * rd) end
                    if State.ClonePhysicsEnabled and c.hum then c.hrp.Anchored = false; if Vector3.new(c.wanderTarget.X - curCF.Position.X, 0, c.wanderTarget.Z - curCF.Position.Z).Magnitude > 1.6 then c.hum:MoveTo(c.wanderTarget); isMoving = true else c.hum:Move(Vector3.zero, false) end
                    else c.hrp.Anchored = true; local gCF = CFrame.lookAt(c.wanderTarget, c.wanderTarget + curCF.LookVector); c.hrp.CFrame = curCF:Lerp(gCF, math.clamp(dt * 3.5, 0.04, 1)); isMoving = (gCF.Position - curCF.Position).Magnitude > 0.25 end
                else
                    if State.CloneFormation == "Back Scatter" and State.ClonePhysicsEnabled then
                        c.hrp.Anchored = false
                        if (curPos.Y - curCF.Position.Y) > 95 then c.hrp.AssemblyLinearVelocity = Vector3.zero; local fl = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z); c.model:PivotTo(Fn.findSafeGroundedSpawnCF(CFrame.lookAt(curPos, curPos + ((fl.Magnitude > 0.01) and fl.Unit or Vector3.new(0,0,-1))), c.footHeight or 3.0, true)) end
                    else
                        c.hrp.Anchored = true; local tCF = Fn.computeFormationCFrame(hrp.CFrame, i, totalClones, State.CloneFormation, State.CloneSpacing, elapsedClock, c)
                        if State.ClonePhysicsEnabled and State.CloneFormation ~= "Halo" and State.CloneFormation ~= "Stairs" then local gCF, okG = Fn.findGroundedCFrame(tCF, c.footHeight or 3.0, 22); if okG then tCF = gCF end end
                        c.hrp.CFrame = curCF:Lerp(tCF, math.clamp(dt * 14, 0.1, 1)); isMoving = (tCF.Position - curCF.Position).Magnitude > 0.22
                    end
                end
                if isMoving ~= c.isMovingState then
                    c.isMovingState = isMoving
                    if isMoving then if c.idleTrack then Fn.safe(function() c.idleTrack:Stop(0.15) end) end; if c.walkTrack and not c.walkTrack.IsPlaying then Fn.safe(function() c.walkTrack:Play(0.15) end) end
                    else if c.walkTrack then Fn.safe(function() c.walkTrack:Stop(0.15) end) end; if c.idleTrack and not c.idleTrack.IsPlaying then Fn.safe(function() c.idleTrack:Play(0.15) end) end end
                end
                if syncTrack and State.ActiveEmoteContentId then Fn.playEmoteOnClone(c, State.ActiveEmoteContentId, syncTrack.Speed, syncTrack.Looped, syncTrack.TimePosition) end
            end
        end
    end)

    local function bindCharacter(char)
        if State.Conns.runConn then State.Conns.runConn:Disconnect(); State.Conns.runConn = nil end
        if State.Conns.stateConn then State.Conns.stateConn:Disconnect(); State.Conns.stateConn = nil end
        Fn.clearMirroredTracks(); State.PlayerTrail = {}; lastTrailPos = nil; if not char then return end
        if State.PersistPackOnDeath and State.ActivePackEntry then
            task.spawn(function()
                local anim, hum = char:WaitForChild("Animate", 8), char:WaitForChild("Humanoid", 8)
                if anim and hum and State.PersistPackOnDeath and State.ActivePackEntry then local tr = Fn.resolveAnimPackTracks(State.ActivePackEntry); if tr then Fn.applyTracksToCharacter(char, tr); Fn.refreshCardHighlights() end end
            end)
        elseif not State.PersistPackOnDeath and State.ActivePackEntry then State.ActivePackEntry = nil; Fn.refreshCardHighlights() end
        local hum = char:WaitForChild("Humanoid", 5)
        if hum then
            State.Conns.runConn = hum.Running:Connect(function(spd) if not State.Uninterrupted and spd > 1.5 and State.CurrentTrack then Fn.stopCurrentEmote() end end)
            State.Conns.stateConn = hum.StateChanged:Connect(function(_, ns)
                if not State.CurrentTrack then return end
                if ns == Enum.HumanoidStateType.Jumping or ns == Enum.HumanoidStateType.Freefall then
                    if not State.Uninterrupted then Fn.stopCurrentEmote() else Fn.safe(function() State.CurrentTrack.Priority = Enum.AnimationPriority.Action4 end) end
                end
            end)
        end
    end
    bindCharacter(S.LocalPlayer.Character)
    State.Conns.charConn = S.LocalPlayer.CharacterAdded:Connect(bindCharacter)

    -- Global Add-on Bridge (getgenv().zpost_Studio)
    local env = (getgenv and getgenv()) or _G
    env.zpost_Studio = {
        Version = "3.0-Delta",
        S = S, State = State, UI = UI, Fn = Fn,
        RegisterModule = function(name, initFn)
            if State.Modules[name] and type(State.Modules[name].cleanup) == "function" then Fn.safe(State.Modules[name].cleanup) end
            local ok, mod = Fn.safe(initFn, S, State, UI, Fn)
            if ok then State.Modules[name] = (type(mod) == "table") and mod or {} end
        end
    }

    Fn.fetchAndCacheStudioData(false)

    cleanup[#cleanup + 1] = function()
        if Fn.exitBuildMode then Fn.exitBuildMode() end
        Fn.stopTargetPlayerSync(); Fn.stopCurrentEmote(); Fn.clearAllClones()
        for _, mod in pairs(State.Modules) do if type(mod.cleanup) == "function" then Fn.safe(mod.cleanup) end end
        if State.RadiusRingPart then Fn.safe(function() State.RadiusRingPart:Destroy() end) end
        if State.RadiusBackPart then Fn.safe(function() State.RadiusBackPart:Destroy() end) end
        if State.CloneFolder and State.CloneFolder.Parent then Fn.safe(function() State.CloneFolder:Destroy() end) end
        Fn.restoreDefaultCharacterAnims()
        for _, conn in pairs(State.Conns) do if conn then Fn.safe(function() conn:Disconnect() end) end end
        State.Conns = {}; if UI.ScreenGui and UI.ScreenGui.Parent then UI.ScreenGui:Destroy() end
        env.zpost_Studio = nil; State.AllEmotes = {}; State.AllPacks = {}; State.FilteredItems = {}; State.SeenEmoteIds = {}; State.SeenPackIds = {}
    end
end
