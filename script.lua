-- rob_raid/script.lua
-- k1ngcheef's vault | Luau / Roblox Client (Potassium Executor, x64 UNC)
-- Full Rob Raid / Rob Run Instrumentation Suite:
--   - Clean Sidebar + 2-Column Vault UI with Live Color Pickers, Keybind Modes (Toggle/Hold), EN/ES Localization
--   - Silent Aim (__namecall hook) / Camera / Mouse Aimbot + Smart Target Switch + Adaptive Aim + Triggerbot
--   - Full Player ESP (6 Role Categories w/ Per-Category Overrides, Chams Capsule/Procedural, Skeleton, Badges)
--   - World ESP (8 Categories, Rarity & Value Filters, One-Line Loot Summary, Grenade Fuse/Thrower, Shot Rays, Kill Feed, Offscreen Arrows)
--   - 2D Radar (Circle/Square, Rotatable, Grid/Rings/Cardinals/FOV Cone, Height Indicators, Edge Arrows, Weapon & Loot Categories)
--   - Safe Anti-Ban Movement (Smart Noclip, Clamped Speed, Bhop, No Fall Damage, Infinite Stamina, Auto-Interact)
--   - Room Players Page, Managed Friends w/ Role Overrides, Theme Presets + Custom JSON Theme, Profile Auto-Save/Auto-Load

if not game:IsLoaded() then
    game.Loaded:Wait()
end

if _G.__K1NGCHEEF_RR_CLEANUP then
    pcall(_G.__K1NGCHEEF_RR_CLEANUP)
end

-- ============================================================================
-- 1. SERVICES & POTASSIUM EXECUTOR ENVIRONMENT
-- ============================================================================
local cloneRef = typeof(cloneref) == "function" and cloneref or function(obj) return obj end

local Players = cloneRef(game:GetService("Players"))
local RunService = cloneRef(game:GetService("RunService"))
local UserInputService = cloneRef(game:GetService("UserInputService"))
local TweenService = cloneRef(game:GetService("TweenService"))
local RawWorkspace = game:GetService("Workspace")
local Workspace = cloneRef(RawWorkspace)
local Lighting = cloneRef(game:GetService("Lighting"))
local HttpService = cloneRef(game:GetService("HttpService"))
local SoundService = cloneRef(game:GetService("SoundService"))
local CoreGui = cloneRef(game:GetService("CoreGui"))
local GuiService = cloneRef(game:GetService("GuiService"))

local LocalPlayer = Players.LocalPlayer
local RawCam = RawWorkspace.CurrentCamera
local Camera = Workspace.CurrentCamera

local Env = {
    Executor = (typeof(identifyexecutor) == "function" and select(1, pcall(identifyexecutor)) and identifyexecutor()) or "Potassium",
    GetHui = typeof(gethui) == "function" and gethui or nil,
    CloneRef = cloneRef,
    HookMeta = typeof(hookmetamethod) == "function" and hookmetamethod or nil,
    HookFunc = typeof(hookfunction) == "function" and hookfunction or nil,
    RestoreFunc = typeof(restorefunction) == "function" and restorefunction or nil,
    GetRawMeta = typeof(getrawmetatable) == "function" and getrawmetatable or nil,
    GetNamecall = typeof(getnamecallmethod) == "function" and getnamecallmethod or nil,
    CheckCaller = typeof(checkcaller) == "function" and checkcaller or nil,
    NewCClosure = typeof(newcclosure) == "function" and newcclosure or function(f) return f end,
    GetGC = typeof(getgc) == "function" and getgc or nil,
    FirePrompt = typeof(fireproximityprompt) == "function" and fireproximityprompt or nil,
    MouseMoveRel = typeof(mousemoverel) == "function" and mousemoverel or nil,
    Mouse1Click = typeof(mouse1click) == "function" and mouse1click or nil,
    Mouse1Press = typeof(mouse1press) == "function" and mouse1press or nil,
    Mouse1Release = typeof(mouse1release) == "function" and mouse1release or nil,
    SetFpsCap = typeof(setfpscap) == "function" and setfpscap or nil,
    IsRbxActive = typeof(isrbxactive) == "function" and isrbxactive or nil,
    SetClipboard = typeof(setclipboard) == "function" and setclipboard or nil,
    WriteFile = typeof(writefile) == "function" and writefile or nil,
    ReadFile = typeof(readfile) == "function" and readfile or nil,
    IsFile = typeof(isfile) == "function" and isfile or nil,
    ListFiles = typeof(listfiles) == "function" and listfiles or nil,
    DelFile = typeof(delfile) == "function" and delfile or nil,
    MakeFolder = typeof(makefolder) == "function" and makefolder or nil,
    IsFolder = typeof(isfolder) == "function" and isfolder or nil,
    HasDrawing = typeof(Drawing) == "table" or typeof(Drawing) == "function",
}

local CONFIG_DIR = "k1ngcheefs_vault_robraid"
local PROFILES_DIR = CONFIG_DIR .. "/profiles"
local THEMES_DIR = CONFIG_DIR .. "/themes"

if Env.MakeFolder and Env.IsFolder then
    pcall(function()
        if not Env.IsFolder(CONFIG_DIR) then Env.MakeFolder(CONFIG_DIR) end
        if not Env.IsFolder(PROFILES_DIR) then Env.MakeFolder(PROFILES_DIR) end
        if not Env.IsFolder(THEMES_DIR) then Env.MakeFolder(THEMES_DIR) end
    end)
end

-- ============================================================================
-- 2. THEME PRESETS & FULL CONFIGURATION SCHEMA
-- ============================================================================
local ThemePresets = {
    ["Vault Crimson"] = {
        Bg = Color3.fromRGB(13, 14, 18),
        Sidebar = Color3.fromRGB(17, 18, 24),
        Header = Color3.fromRGB(19, 20, 27),
        Card = Color3.fromRGB(22, 24, 32),
        Element = Color3.fromRGB(30, 33, 44),
        Border = Color3.fromRGB(45, 48, 63),
        Accent = Color3.fromRGB(224, 62, 82),
        AccentBright = Color3.fromRGB(246, 92, 108),
        Text = Color3.fromRGB(238, 240, 246),
        SubText = Color3.fromRGB(145, 150, 166),
        Good = Color3.fromRGB(78, 214, 138),
        Warn = Color3.fromRGB(245, 178, 72),
    },
    ["Obsidian Gold"] = {
        Bg = Color3.fromRGB(12, 12, 14),
        Sidebar = Color3.fromRGB(16, 16, 20),
        Header = Color3.fromRGB(18, 18, 22),
        Card = Color3.fromRGB(23, 23, 28),
        Element = Color3.fromRGB(32, 32, 40),
        Border = Color3.fromRGB(54, 49, 38),
        Accent = Color3.fromRGB(218, 168, 56),
        AccentBright = Color3.fromRGB(242, 194, 78),
        Text = Color3.fromRGB(242, 240, 234),
        SubText = Color3.fromRGB(156, 150, 138),
        Good = Color3.fromRGB(88, 212, 138),
        Warn = Color3.fromRGB(238, 92, 82),
    },
    ["Midnight Cyan"] = {
        Bg = Color3.fromRGB(10, 14, 20),
        Sidebar = Color3.fromRGB(13, 18, 26),
        Header = Color3.fromRGB(15, 21, 30),
        Card = Color3.fromRGB(18, 26, 36),
        Element = Color3.fromRGB(25, 36, 50),
        Border = Color3.fromRGB(38, 56, 76),
        Accent = Color3.fromRGB(48, 186, 232),
        AccentBright = Color3.fromRGB(92, 212, 250),
        Text = Color3.fromRGB(234, 244, 252),
        SubText = Color3.fromRGB(138, 158, 178),
        Good = Color3.fromRGB(72, 220, 158),
        Warn = Color3.fromRGB(245, 168, 68),
    },
    ["Emerald Tactical"] = {
        Bg = Color3.fromRGB(11, 16, 14),
        Sidebar = Color3.fromRGB(14, 20, 18),
        Header = Color3.fromRGB(16, 23, 20),
        Card = Color3.fromRGB(20, 29, 25),
        Element = Color3.fromRGB(28, 40, 35),
        Border = Color3.fromRGB(42, 62, 54),
        Accent = Color3.fromRGB(58, 204, 132),
        AccentBright = Color3.fromRGB(88, 232, 160),
        Text = Color3.fromRGB(236, 246, 240),
        SubText = Color3.fromRGB(140, 162, 150),
        Good = Color3.fromRGB(88, 232, 160),
        Warn = Color3.fromRGB(245, 176, 68),
    },
    ["Monochrome Carbon"] = {
        Bg = Color3.fromRGB(12, 12, 13),
        Sidebar = Color3.fromRGB(16, 16, 18),
        Header = Color3.fromRGB(18, 18, 20),
        Card = Color3.fromRGB(24, 24, 27),
        Element = Color3.fromRGB(34, 34, 38),
        Border = Color3.fromRGB(54, 54, 60),
        Accent = Color3.fromRGB(210, 214, 224),
        AccentBright = Color3.fromRGB(245, 247, 252),
        Text = Color3.fromRGB(242, 242, 246),
        SubText = Color3.fromRGB(148, 148, 156),
        Good = Color3.fromRGB(108, 220, 148),
        Warn = Color3.fromRGB(238, 102, 102),
    },
    ["Rose Velvet"] = {
        Bg = Color3.fromRGB(16, 12, 16),
        Sidebar = Color3.fromRGB(21, 15, 21),
        Header = Color3.fromRGB(23, 17, 24),
        Card = Color3.fromRGB(29, 21, 30),
        Element = Color3.fromRGB(40, 29, 42),
        Border = Color3.fromRGB(64, 44, 66),
        Accent = Color3.fromRGB(232, 88, 154),
        AccentBright = Color3.fromRGB(252, 124, 182),
        Text = Color3.fromRGB(246, 238, 244),
        SubText = Color3.fromRGB(166, 144, 160),
        Good = Color3.fromRGB(92, 218, 152),
        Warn = Color3.fromRGB(245, 176, 82),
    },
}

local function makeCategoryESP(color, maxDist)
    return {
        Enabled = true,
        MaxDistance = maxDist or 850,
        Color = color,
        SkeletonColor = color,
        ChamsColor = color,
        Box = true,
        Name = true,
        Skeleton = false,
        Distance = true,
        Weapon = true,
        Health = true,
        HeadDot = false,
        Snapline = false,
        Flags = true,
        ClanTag = true,
        HeldItem = true,
        Downed = true,
        VehicleType = true,
        WantedStatus = true,
        Voice = true,
        Chams = false,
    }
end

local function makeWorldCat(enabled, color, maxDist)
    return {
        Enabled = enabled,
        Name = true,
        Distance = true,
        Color = color,
        MaxDistance = maxDist or 450,
    }
end

local Config = {
    UI = {
        Open = true,
        Theme = {
            Preset = "Vault Crimson",
            CustomEnabled = false,
            CustomPath = THEMES_DIR .. "/custom.json",
            Bg = ThemePresets["Vault Crimson"].Bg,
            Sidebar = ThemePresets["Vault Crimson"].Sidebar,
            Header = ThemePresets["Vault Crimson"].Header,
            Card = ThemePresets["Vault Crimson"].Card,
            Element = ThemePresets["Vault Crimson"].Element,
            Border = ThemePresets["Vault Crimson"].Border,
            Accent = ThemePresets["Vault Crimson"].Accent,
            AccentBright = ThemePresets["Vault Crimson"].AccentBright,
            Text = ThemePresets["Vault Crimson"].Text,
            SubText = ThemePresets["Vault Crimson"].SubText,
            Good = ThemePresets["Vault Crimson"].Good,
            Warn = ThemePresets["Vault Crimson"].Warn,
        },
    },

    Aimbot = {
        Enabled = false,
        Mode = "SilentAim", -- "SilentAim" | "Camera" | "Mouse"
        BindMode = "Hold",  -- "Always" | "Hold" | "Toggle"
        Key = Enum.UserInputType.MouseButton2,
        AimPart = "Head",   -- "Head" | "Neck" | "Chest" | "Body" | "Feet" | "Closest"
        AdaptiveAim = true,
        ShowAimPoint = true,
        DrawFOV = true,
        FOVRadius = 150,
        FOVColor = Color3.fromRGB(224, 62, 82),
        Smoothing = 6,
        MaxDistance = 650,
        Priority = "Crosshair FOV", -- "Crosshair FOV" | "World Distance"
        SmartSwitch = true,
        SwitchMargin = 24,
        RequireVisible = true,
        IgnoreTeammates = true,
        IgnoreFriends = true,
        IgnoreDead = true,
        IgnoreHandcuffed = true,
        IgnoreDowned = true,
        IgnoreHidden = true,
        RequireFocus = true,
    },

    Triggerbot = {
        Enabled = false,
        BindMode = "Hold", -- "Hold" | "Toggle"
        Key = Enum.KeyCode.T,
        HitPart = "Head",  -- "Head" | "Neck" | "Chest" | "Body" | "Feet" | "Closest"
        BoneHitbox6Px = true,
        RadiusPx = 6,
        ReactionDelayMs = 35,
        PostShotCooldownMs = 120,
        MaxDistance = 400,
        OnlyWhileAiming = false,
        RequireVisible = true,
        IgnoreTeammates = true,
        IgnoreFriends = true,
        IgnoreDead = true,
        IgnoreHandcuffed = true,
        RequireFocus = true,
    },

    ESP = {
        Enabled = true,
        BoxStyle = "Corner", -- "None" | "Full" | "Corner"
        BoxThickness = 1.4,
        FilledBox = false,
        FillAlpha = 0.16,
        Skeleton = false,
        SkeletonColor = Color3.fromRGB(240, 240, 245),
        SkeletonThickness = 1.2,
        Chams = false,
        ChamsStyle = "Procedural Body", -- "Capsule" | "Procedural Body"
        ChamsScale = 1.0,
        ChamsColor = Color3.fromRGB(224, 62, 82),
        ChamsOpacity = 0.45,
        HealthBar = true,
        Nickname = true,
        ClanTag = true,
        PlayerRole = true,
        Distance = true,
        HiddenBadge = true,
        SeatBadge = true,
        VehicleType = true,
        WantedLevel = true,
        BribeAmount = true,
        CargoCoinValue = true,
        UserTypeColor = true,
        VoiceBadge = true,
        ThreatLevel = true,
        LookDirection = false,
        Snaplines = "None", -- "None" | "Bottom" | "Center" | "Top"
        TextSize = 12,
        LabelBackground = true,
        DistanceFade = true,
        MotionPrediction = false,
        MaxPredictionMs = 180,
        MaxDistance = 900,

        IgnoreTeammates = false,
        IgnoreDead = true,
        EnemyColor = Color3.fromRGB(238, 72, 82),
        AllyColor = Color3.fromRGB(72, 184, 246),
        HandcuffedOverride = true,
        HandcuffedColor = Color3.fromRGB(245, 198, 72),

        ActiveCategory = "Robbers",
        Categories = {
            Robbers = makeCategoryESP(Color3.fromRGB(238, 74, 82), 900),
            Cops = makeCategoryESP(Color3.fromRGB(68, 152, 248), 900),
            Citizens = makeCategoryESP(Color3.fromRGB(218, 222, 232), 600),
            Prisoners = makeCategoryESP(Color3.fromRGB(246, 146, 58), 800),
            Others = makeCategoryESP(Color3.fromRGB(186, 142, 242), 750),
            Friends = makeCategoryESP(Color3.fromRGB(76, 224, 144), 1000),
        },
    },

    World = {
        GroundLootESP = true,
        LootRarityTint = true,
        MinRarity = "All", -- "All" | "Uncommon" | "Rare" | "Epic" | "Legendary"
        MaxLootDistance = 400,
        LootValueDisplay = true,
        MinCashValue = 0,
        TotalLootSummary = true,
        CashNodes = true,
        HideEmptyLoot = true,

        VehicleESP = true,
        GrenadeWarning = true,
        GrenadeWarningRadius = 35,
        GrenadeFuseTimer = true,
        GrenadeThrowerName = true,

        RecentShots = true,
        RecentShotLifetime = 1.6,
        RayLength = 140,
        ShotColor = Color3.fromRGB(255, 210, 88),
        OffscreenArrows = true,
        IncludeAlliesArrows = false,
        ArrowColor = Color3.fromRGB(238, 72, 82),
        KillFeed = true,

        ActiveCategory = "Ground Loot",
        Categories = {
            ["Ground Loot"] = makeWorldCat(true, Color3.fromRGB(92, 226, 154), 400),
            ["Hiding Spots"] = makeWorldCat(false, Color3.fromRGB(134, 174, 246), 300),
            ["Buyers"] = makeWorldCat(true, Color3.fromRGB(244, 198, 72), 650),
            ["Points of Interest"] = makeWorldCat(true, Color3.fromRGB(192, 138, 248), 850),
            ["Containers"] = makeWorldCat(true, Color3.fromRGB(108, 206, 242), 380),
            ["Safes"] = makeWorldCat(true, Color3.fromRGB(248, 132, 68), 550),
            ["Cash"] = makeWorldCat(true, Color3.fromRGB(84, 232, 120), 420),
            ["Vehicles"] = makeWorldCat(true, Color3.fromRGB(232, 232, 120), 750),
        },
    },

    Radar = {
        Enabled = true,
        Style = "Circle", -- "Circle" | "Square"
        Size = 185,
        Zoom = 1.0,
        Opacity = 0.92,
        BackgroundAlpha = 0.72,
        Position = "Top Left", -- "Top Left" | "Top Right" | "Bottom Left" | "Bottom Right"
        Range = 220,
        Grid = true,
        Rings = true,
        CardinalDirections = true,
        DistanceRings = true,
        BorderThickness = 1.5,
        RotateWithPlayer = true,
        EntityCount = true,
        HeightIndicator = true,
        DotMinSize = 3,
        DotMaxSize = 6,
        DotDistanceLabels = false,
        Cone = true,
        ConeFOV = 70,
        EdgeArrows = true,

        Filters = {
            Players = true,
            Vehicles = true,
            Containers = false,
            Safes = true,
            Cash = true,
            Grenades = true,
            GrenadeDangerRings = true,
            Weapons = true,
        },
        WeaponCategories = {
            Rifle = true,
            SMG = true,
            Shotgun = true,
            Pistol = true,
            Sniper = true,
            Melee = false,
            Other = true, -- Ammo, Armor, Meds, Keys
        },
        Colors = {
            LootLabels = true,
            Enemy = Color3.fromRGB(238, 72, 82),
            Ally = Color3.fromRGB(72, 184, 246),
            Dead = Color3.fromRGB(128, 132, 144),
            Vehicle = Color3.fromRGB(238, 224, 108),
            Container = Color3.fromRGB(108, 206, 242),
            Cash = Color3.fromRGB(84, 232, 120),
            Grenade = Color3.fromRGB(255, 88, 62),
            Safe = Color3.fromRGB(248, 132, 68),
            Weapon = Color3.fromRGB(204, 152, 246),
        },
    },

    Misc = {
        CustomCrosshair = true,
        CrosshairStyle = "Cross+Dot", -- "Cross" | "Circle" | "Dot" | "Cross+Dot"
        CrosshairSize = 7,
        CrosshairGap = 3,
        CrosshairThickness = 1.5,
        CrosshairColor = Color3.fromRGB(242, 244, 250),

        HitMarker = true,
        HitMarkerColor = Color3.fromRGB(255, 255, 255),
        KillCounter = true,
        LocalHUD = true,
        Watermark = true,
        WatermarkPosition = "Top Right", -- "Top Left" | "Top Right" | "Bottom Left" | "Bottom Right"
        FPSCounter = true,
        StatusBar = "Bottom", -- "Top" | "Bottom" | "Off"
        SessionTimer = true,

        -- Safe anti-ban movement suite
        Noclip = false,
        SafeSpeed = false,
        SafeSpeedValue = 21, -- Clamped <= 26 studs/s to avoid server speed flags
        BunnyHop = false,
        SafeHighJump = false,
        SafeJumpPower = 56,
        InfiniteStamina = false,
        NoFallDamage = true,
        InstantInteract = false,
        AutoInteractCash = false,
        VehicleFly = false,
        VehicleFlySpeed = 85,
        VehicleFlyNoclip = false,
        PlayerFly = false,
        PlayerFlySpeed = 60,
        PlayerFlyNoclip = true,

        PanicMode = false,
        StreamProof = true,
        VSync = true,
        FPSCap = 144,
        MemoryBackend = "Auto", -- "Auto" | "IOCTL" | "Win32" | "Kernel"
        DriverDeviceName = "\\\\.\\PotassiumKM",
        UncollectedPlayersToast = true,
    },

    Friends = {
        List = {}, -- { ["Nickname"] = { OverrideRole = "Friend" | "Ally" | "Auto", AddedAt = os.time() } }
        RoleOverride = "Ally", -- "Ally" | "Friend" | "None"
    },

    Settings = {
        ProfileName = "default",
        AutoSave = false,
        AutoSaveInterval = 30,
        AutoLoadOnStart = true,
        Language = "English", -- "English" | "Español"
        Notifications = true,
        NotificationDuration = 3.5,
        LowResourceMode = false,
    },

    Keybinds = {
        Exit = { Key = Enum.KeyCode.End, Mode = "Toggle" },
        Menu = { Key = Enum.KeyCode.RightShift, Mode = "Toggle" },
        Aimbot = { Key = Enum.UserInputType.MouseButton2, Mode = "Hold" },
        Triggerbot = { Key = Enum.KeyCode.T, Mode = "Hold" },
        ESP = { Key = Enum.KeyCode.F2, Mode = "Toggle" },
        Radar = { Key = Enum.KeyCode.F3, Mode = "Toggle" },
        PanicMode = { Key = Enum.KeyCode.Delete, Mode = "Toggle" },
        Noclip = { Key = Enum.KeyCode.V, Mode = "Toggle" },
        VehicleFly = { Key = Enum.KeyCode.F4, Mode = "Toggle" },
        PlayerFly = { Key = Enum.KeyCode.F, Mode = "Toggle" },
    },
}

-- ============================================================================
-- 3. RUNTIME STATE, LOCALIZATION & EVENT TRACKING
-- ============================================================================
local Runtime = {
    Unloaded = false,
    StartTime = os.clock(),
    Connections = {},
    UIRefreshers = {},
    ThemeUpdaters = {},
    ListeningBind = nil,
    BindStates = {
        Aimbot = { Holding = false, Toggled = false },
        Triggerbot = { Holding = false, Toggled = false },
        ESP = { Holding = false, Toggled = true },
        Radar = { Holding = false, Toggled = true },
        PanicMode = { Holding = false, Toggled = false },
        Noclip = { Holding = false, Toggled = false },
        VehicleFly = { Holding = false, Toggled = false },
        PlayerFly = { Holding = false, Toggled = false },
    },
    CurrentTarget = nil,      -- { Player, Part, Pos, ScreenDist }
    CurrentAimPoint = nil,
    AimActive = false,
    FireUntil = 0,            -- short window after left-click so delayed shot handlers still get silent aim
    TriggerFireUntil = 0,     -- set around triggerbot's synthetic click
    LastTriggerShot = 0,
    TriggerPendingSince = 0,
    Kills = 0,
    HitMarkerUntil = 0,
    FpsValue = 60,
    FpsFrames = 0,
    FpsClock = os.clock(),
    LastAutoSave = os.clock(),
    LastSlowTick = 0,
    LastFlagTick = 0,
    LastWorldTick = 0,
    LastRadarTick = 0,
    LastHudTick = 0,
    LastInteractTick = 0,

    PlayerCache = {},         -- [Player] = { Character, Humanoid, Root, Head, Bones, LastHP, Role, IsMate, Clan, Flags }
    SeenRoomPlayers = {},     -- [UserId/Name] = true
    WorldCache = {},          -- [Instance] = { Category, Part, Name, Value, Empty, Rarity, WeaponCat, CreatedAt, Thrower }
    WorldCount = 0,
    RecentShots = {},         -- { Origin, EndPos, Color, CreatedAt }
    KillFeedEntries = {},     -- { Text, Color, CreatedAt }
    Highlights = {},          -- [Player] = Highlight or { Folder }
    NoclipParts = {},
    VehicleNoclipParts = {},
    VehicleFlyBV = nil,
    VehicleFlyBG = nil,
    VehicleFlyRoot = nil,
    PlayerFlyBV = nil,
    PlayerFlyBG = nil,
    PlayerFlyRoot = nil,
    OldNamecall = nil,
    OldIndex = nil,
    NamecallTarget = nil,     -- metamethod function we hooked, for restorefunction on unload
    IndexTarget = nil,
    DrawingCount = 0,

    Drawings = {
        FOV = nil,
        AimPoint = nil,
        Crosshair = {},
        CrosshairCircle = nil,
        HitMarker = {},
        Watermark = nil,
        StatusBarBg = nil,
        StatusBarText = nil,
        LocalHudBg = nil,
        LocalHudText = nil,
        LootSummaryBg = nil,
        LootSummaryText = nil,
        GrenadeWarnText = nil,
        Players = {},         -- [Player] = table of Drawing objects
        WorldPool = {},       -- Fixed pool of max 36 Text drawings
        ShotRays = {},
        KillFeed = {},
        Arrows = {},
        Radar = {
            Bg = nil, Border = nil, Grid = {}, Rings = {}, Cardinals = {},
            Cone = {}, Center = nil, Count = nil, Dots = {}, EdgeArrows = {},
        },
    },
    NotifyFn = nil,
}

local Locale = {
    English = {
        Brand = "k1ngcheef's vault",
        Subtitle = "ROB RAID",
        TabAimbot = "Aimbot",
        TabVisuals = "Visuals",
        TabWorld = "World",
        TabRadar = "Radar",
        TabMisc = "Misc",
        TabPlayers = "Players",
        TabFriends = "Friends",
        TabThemes = "Themes",
        TabSettings = "Settings",
        HiddenBadge = "HIDDEN",
        SeatBadge = "SEAT",
        VoiceBadge = "VOICE",
        DownedBadge = "DOWNED",
        CuffedBadge = "CUFFED",
        TotalLoot = "Total Loot Value",
        GrenadeWarn = "GRENADE WARNING",
        PanicActive = "PANIC MODE",
        SaveOk = "Profile saved: ",
        LoadOk = "Profile loaded: ",
        Uncollected = "New player in room: ",
    },
    ["Español"] = {
        Brand = "k1ngcheef's vault",
        Subtitle = "ROB RAID",
        TabAimbot = "Apuntado",
        TabVisuals = "Visuales",
        TabWorld = "Mundo",
        TabRadar = "Radar",
        TabMisc = "Varios",
        TabPlayers = "Sala",
        TabFriends = "Amigos",
        TabThemes = "Temas",
        TabSettings = "Ajustes",
        HiddenBadge = "ESCONDIDO",
        SeatBadge = "T/ASIENTO",
        VoiceBadge = "VOZ",
        DownedBadge = "ABATIDO",
        CuffedBadge = "ESPOSADO",
        TotalLoot = "Valor Total Botín",
        GrenadeWarn = "ALERTA GRANADA",
        PanicActive = "MODO PÁNICO",
        SaveOk = "Perfil guardado: ",
        LoadOk = "Perfil cargado: ",
        Uncollected = "Nuevo jugador en sala: ",
    },
}

local function L(key)
    local lang = Locale[Config.Settings.Language] or Locale.English
    return lang[key] or Locale.English[key] or key
end

local function connect(signal, fn)
    local conn = signal:Connect(fn)
    table.insert(Runtime.Connections, conn)
    return conn
end

-- Executor drawing objects are a scarce retained resource. Past the cap Drawing.new fails, so every
-- consumer must treat nil as "skip this element" rather than indexing it and killing the whole engine.
local MAX_DRAWINGS = 4096

local function newDrawing(kind, props)
    if not Env.HasDrawing then return nil end
    if (Runtime.DrawingCount or 0) >= MAX_DRAWINGS then return nil end
    local ok, obj = pcall(Drawing.new, kind)
    if not ok or not obj then return nil end
    Runtime.DrawingCount = (Runtime.DrawingCount or 0) + 1
    if props then
        for k, v in pairs(props) do
            pcall(function() obj[k] = v end)
        end
    end
    return obj
end

local function removeDrawing(d)
    if d == nil or d == true or d == false then return end
    pcall(function() d:Remove() end)
    Runtime.DrawingCount = math.max(0, (Runtime.DrawingCount or 0) - 1)
end

-- Engine calls used to fail silently inside pcall, leaving drawings in their last visible state.
-- Report each distinct engine failure once so a stuck element names its own cause in the console.
local function safeCall(name, fn, ...)
    local ok, err = pcall(fn, ...)
    if ok then return end
    local errors = Runtime.EngineErrors
    if not errors then errors = {}; Runtime.EngineErrors = errors end
    local key = name .. ": " .. tostring(err)
    if not errors[key] and (Runtime.EngineErrorCount or 0) < 32 then
        errors[key] = true
        Runtime.EngineErrorCount = (Runtime.EngineErrorCount or 0) + 1
        warn("[RobRaid] " .. key)
    end
end

local function keyToString(key)
    if not key then return "None" end
    return tostring(key):gsub("Enum%.KeyCode%.", ""):gsub("Enum%.UserInputType%.", "")
end

local function isGameFocused()
    if Env.IsRbxActive then
        local ok, active = pcall(Env.IsRbxActive)
        if ok then return active end
    end
    return UserInputService:GetFocusedTextBox() == nil
end

local function notify(title, msg, dur)
    if not Config.Settings.Notifications or Config.Misc.PanicMode then return end
    if Runtime.NotifyFn then
        pcall(Runtime.NotifyFn, title, msg, dur or Config.Settings.NotificationDuration)
    end
end

-- ============================================================================
-- 4. PROFILE & THEME SERIALIZATION (POTASSIUM FS)
-- ============================================================================
local ConfigIO = {}
do
    local function serializeValue(v)
        local t = typeof(v)
        if t == "Color3" then
            return { __c3 = { math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5) } }
        elseif t == "EnumItem" then
            return { __enum = tostring(v) }
        elseif type(v) == "table" then
            local out = {}
            for k, val in pairs(v) do
                out[k] = serializeValue(val)
            end
            return out
        end
        return v
    end

    local function deserializeValue(v)
        if type(v) ~= "table" then return v end
        if v.__c3 then
            return Color3.fromRGB(v.__c3[1] or 255, v.__c3[2] or 255, v.__c3[3] or 255)
        elseif v.__enum then
            local parts = string.split(v.__enum, ".")
            if #parts == 3 and parts[1] == "Enum" then
                local ok, enumObj = pcall(function() return Enum[parts[2]][parts[3]] end)
                if ok then return enumObj end
            end
            return nil
        end
        local out = {}
        for k, val in pairs(v) do
            out[k] = deserializeValue(val)
        end
        return out
    end

    local function mergeTable(dst, src)
        for k, v in pairs(src) do
            if type(v) == "table" and type(dst[k]) == "table" and not v.__c3 and not v.__enum then
                mergeTable(dst[k], v)
            elseif v ~= nil then
                dst[k] = v
            end
        end
    end

    function ConfigIO.SaveProfile(name)
        if not (Env.WriteFile and HttpService) then return false end
        local safeName = (name and name ~= "" and name:gsub("[^%w_%-]", "_")) or "default"
        local path = PROFILES_DIR .. "/" .. safeName .. ".json"
        local payload = serializeValue(Config)
        local ok = pcall(function()
            Env.WriteFile(path, HttpService:JSONEncode(payload))
            if Config.Settings.AutoLoadOnStart then
                Env.WriteFile(CONFIG_DIR .. "/autoload.txt", safeName)
            end
        end)
        return ok
    end

    function ConfigIO.LoadProfile(name)
        if not (Env.ReadFile and Env.IsFile and HttpService) then return false end
        local safeName = (name and name ~= "" and name:gsub("[^%w_%-]", "_")) or "default"
        local path = PROFILES_DIR .. "/" .. safeName .. ".json"
        if not Env.IsFile(path) then return false end
        local ok, data = pcall(function()
            return HttpService:JSONDecode(Env.ReadFile(path))
        end)
        if not ok or type(data) ~= "table" then return false end
        mergeTable(Config, deserializeValue(data))
        for _, fn in ipairs(Runtime.UIRefreshers) do pcall(fn) end
        for _, fn in ipairs(Runtime.ThemeUpdaters) do pcall(fn) end
        return true
    end

    function ConfigIO.GetAutoloadName()
        if Env.IsFile and Env.ReadFile and Env.IsFile(CONFIG_DIR .. "/autoload.txt") then
            local ok, txt = pcall(Env.ReadFile, CONFIG_DIR .. "/autoload.txt")
            if ok and txt and txt ~= "" then return txt:gsub("%s+", "") end
        end
        return nil
    end

    function ConfigIO.ApplyPreset(presetName)
        local p = ThemePresets[presetName]
        if not p then return end
        Config.UI.Theme.Preset = presetName
        for k, col in pairs(p) do
            Config.UI.Theme[k] = col
        end
        for _, fn in ipairs(Runtime.ThemeUpdaters) do pcall(fn) end
    end

    function ConfigIO.SaveCustomTheme(path)
        if not Env.WriteFile then return false end
        local p = path or Config.UI.Theme.CustomPath
        local data = serializeValue({
            Bg = Config.UI.Theme.Bg,
            Sidebar = Config.UI.Theme.Sidebar,
            Header = Config.UI.Theme.Header,
            Card = Config.UI.Theme.Card,
            Element = Config.UI.Theme.Element,
            Border = Config.UI.Theme.Border,
            Accent = Config.UI.Theme.Accent,
            AccentBright = Config.UI.Theme.AccentBright,
            Text = Config.UI.Theme.Text,
            SubText = Config.UI.Theme.SubText,
            Good = Config.UI.Theme.Good,
            Warn = Config.UI.Theme.Warn,
        })
        return pcall(function() Env.WriteFile(p, HttpService:JSONEncode(data)) end)
    end

    function ConfigIO.LoadCustomTheme(path)
        if not (Env.IsFile and Env.ReadFile) then return false end
        local p = path or Config.UI.Theme.CustomPath
        if not Env.IsFile(p) then return false end
        local ok, raw = pcall(function() return HttpService:JSONDecode(Env.ReadFile(p)) end)
        if not ok or type(raw) ~= "table" then return false end
        local dec = deserializeValue(raw)
        for k, v in pairs(dec) do
            if typeof(v) == "Color3" then
                Config.UI.Theme[k] = v
            end
        end
        for _, fn in ipairs(Runtime.ThemeUpdaters) do pcall(fn) end
        return true
    end
end

-- ============================================================================
-- 5. ROB RAID GAME STATE & ENTITY CLASSIFIER (EVENT-DRIVEN)
-- ============================================================================
local GameState = {}
do
    local RarityOrder = { All = 0, Uncommon = 1, Rare = 2, Epic = 3, Legendary = 4 }
    local RarityColors = {
        Common = Color3.fromRGB(200, 204, 214),
        Uncommon = Color3.fromRGB(86, 218, 128),
        Rare = Color3.fromRGB(72, 166, 248),
        Epic = Color3.fromRGB(188, 96, 248),
        Legendary = Color3.fromRGB(248, 186, 62),
    }

    local function readAttrOrVal(obj, names)
        if not obj then return nil end
        for _, n in ipairs(names) do
            local a = obj:GetAttribute(n)
            if a ~= nil then return a end
            local c = obj:FindFirstChild(n)
            if c and c:IsA("ValueBase") then return c.Value end
        end
        return nil
    end

    function GameState.IsFriend(plr)
        if not plr then return false end
        if Config.Friends.List[plr.Name] or Config.Friends.List[plr.DisplayName] then
            return true
        end
        return false
    end

    function GameState.GetPlayerRole(plr, char)
        if GameState.IsFriend(plr) and Config.Friends.RoleOverride == "Friend" then
            return "Friends"
        end
        local roleRaw = readAttrOrVal(plr, { "Role", "Class", "Faction", "Job", "Side" })
            or readAttrOrVal(char, { "Role", "Class", "Faction", "Job", "Side" })
            or (plr.Team and plr.Team.Name)
            or ""
        local s = string.lower(tostring(roleRaw))
        if string.find(s, "rob", 1, true) or string.find(s, "thief", 1, true) or string.find(s, "crim", 1, true) or string.find(s, "raider", 1, true) then
            return "Robbers"
        elseif string.find(s, "cop", 1, true) or string.find(s, "police", 1, true) or string.find(s, "swat", 1, true) or string.find(s, "guard", 1, true) or string.find(s, "sec", 1, true) then
            return "Cops"
        elseif string.find(s, "prison", 1, true) or string.find(s, "inmate", 1, true) then
            return "Prisoners"
        elseif string.find(s, "cit", 1, true) or string.find(s, "civ", 1, true) or string.find(s, "hostage", 1, true) then
            return "Citizens"
        end
        return "Others"
    end

    function GameState.IsTeammate(plr)
        if not plr or plr == LocalPlayer then return false end
        if GameState.IsFriend(plr) and Config.Friends.RoleOverride == "Ally" then
            return true
        end
        -- Only a real shared Team object counts. Reading loose "Side"/"Faction" attributes
        -- matched every player with the same role string and filtered whole lobbies out.
        local lt, pt = LocalPlayer.Team, plr.Team
        return lt ~= nil and pt ~= nil and lt == pt
    end

    -- Downed/knocked players can sit at Health 0 without ever entering the Dead state.
    -- Only HumanoidStateType.Dead means the character is actually gone.
    function GameState.IsDead(hum)
        if not hum then return true end
        local ok, hp = pcall(function() return hum.Health end)
        if ok and hp and hp > 0 then return false end
        local okState, state = pcall(function() return hum:GetState() end)
        if okState then return state == Enum.HumanoidStateType.Dead end
        return true
    end

    function GameState.GetClanTag(plr, char)
        local tag = readAttrOrVal(plr, { "Clan", "ClanTag", "Crew", "Gang", "Squad", "Party" })
            or readAttrOrVal(char, { "Clan", "ClanTag", "Crew" })
        if tag and tostring(tag) ~= "" then return "[" .. tostring(tag) .. "]" end
        local dn = plr.DisplayName or ""
        local bracket = string.match(dn, "^(%b[])")
        return bracket
    end

    function GameState.GetPlayerFlags(plr, char, hum)
        local cuffed = readAttrOrVal(char, { "Handcuffed", "Cuffed", "Arrested", "Restrained", "Ziptied" })
            or readAttrOrVal(plr, { "Handcuffed", "Cuffed", "Arrested" })
        local downed = readAttrOrVal(char, { "Downed", "Knocked", "BleedingOut", "Injured" })
            or (hum and hum.PlatformStand and hum.Health > 0 and hum.Health <= 25)
        local hidden = readAttrOrVal(char, { "Hidden", "Escondido", "Stealth", "InLocker", "Hiding" })
            or readAttrOrVal(plr, { "Hidden", "Escondido", "Hiding" })
        local voice = readAttrOrVal(char, { "Speaking", "IsSpeaking", "Voice", "VOZ" })
            or readAttrOrVal(plr, { "Speaking", "IsSpeaking", "Voice" })
        local wanted = readAttrOrVal(plr, { "Wanted", "WantedLevel", "Stars", "Pursuit" })
            or readAttrOrVal(char, { "Wanted", "WantedLevel", "Stars" })
        local bribe = readAttrOrVal(plr, { "Bribe", "BribeAmount" }) or readAttrOrVal(char, { "Bribe", "BribeAmount" })
        local cargo = readAttrOrVal(plr, { "Cargo", "BagValue", "LootValue", "Cash", "Coins", "Money" })
            or readAttrOrVal(char, { "Cargo", "BagValue", "LootValue" })

        local seatVeh = nil
        if hum and hum.SeatPart then
            local anc = hum.SeatPart:FindFirstAncestorOfClass("Model")
            seatVeh = anc and anc.Name or "Vehicle"
        end

        local tool = char and char:FindFirstChildOfClass("Tool")
        local threat = "Unarmed"
        if tool then
            local tn = string.lower(tool.Name)
            if string.find(tn, "rpg") or string.find(tn, "sniper") or string.find(tn, "ak") or string.find(tn, "ar") or string.find(tn, "rifle") or string.find(tn, "shotgun") then
                threat = "HIGH"
            elseif string.find(tn, "smg") or string.find(tn, "pistol") or string.find(tn, "glock") or string.find(tn, "gun") or string.find(tn, "taser") then
                threat = "MED"
            elseif string.find(tn, "knife") or string.find(tn, "bat") or string.find(tn, "crowbar") then
                threat = "LOW"
            else
                threat = "ITEM"
            end
        end

        return {
            Handcuffed = cuffed == true,
            Downed = downed == true,
            Hidden = hidden == true,
            Voice = voice == true,
            Wanted = tonumber(wanted) or (wanted == true and 1 or 0),
            Bribe = tonumber(bribe) or 0,
            Cargo = tonumber(cargo) or 0,
            SeatVehicle = seatVeh,
            ToolName = tool and tool.Name or nil,
            Threat = threat,
        }
    end

    function GameState.ClassifyWeapon(name)
        local n = string.lower(name or "")
        if string.find(n, "ak") or string.find(n, "m4") or string.find(n, "ar") or string.find(n, "rifle") or string.find(n, "scar") then
            return "Rifle"
        elseif string.find(n, "mp5") or string.find(n, "ump") or string.find(n, "smg") or string.find(n, "uzi") or string.find(n, "p90") then
            return "SMG"
        elseif string.find(n, "shot") or string.find(n, "spas") or string.find(n, "pump") or string.find(n, "db") then
            return "Shotgun"
        elseif string.find(n, "sniper") or string.find(n, "awp") or string.find(n, "msr") then
            return "Sniper"
        elseif string.find(n, "pistol") or string.find(n, "glock") or string.find(n, "deagle") or string.find(n, "usp") or string.find(n, "revolver") then
            return "Pistol"
        elseif string.find(n, "knife") or string.find(n, "crowbar") or string.find(n, "bat") or string.find(n, "melee") then
            return "Melee"
        elseif string.find(n, "ammo") or string.find(n, "armor") or string.find(n, "vest") or string.find(n, "med") or string.find(n, "key") or string.find(n, "card") then
            return "Other"
        end
        return nil
    end

    function GameState.GetRarity(inst)
        local r = readAttrOrVal(inst, { "Rarity", "Tier", "Quality" })
        if r then
            local rs = string.lower(tostring(r))
            if string.find(rs, "legend") or string.find(rs, "myth") then return "Legendary" end
            if string.find(rs, "epic") then return "Epic" end
            if string.find(rs, "rare") then return "Rare" end
            if string.find(rs, "uncommon") then return "Uncommon" end
        end
        local nl = string.lower(inst.Name)
        if string.find(nl, "diamond") or string.find(nl, "gold") or string.find(nl, "artifact") or string.find(nl, "crown") then
            return "Legendary"
        elseif string.find(nl, "jewel") or string.find(nl, "vault") or string.find(nl, "ruby") then
            return "Epic"
        elseif string.find(nl, "watch") or string.find(nl, "ring") or string.find(nl, "briefcase") then
            return "Rare"
        elseif string.find(nl, "cash") or string.find(nl, "coin") then
            return "Uncommon"
        end
        return "Common"
    end

    function GameState.PassesRarity(rarity)
        return (RarityOrder[rarity] or 0) >= (RarityOrder[Config.World.MinRarity] or 0)
    end

    function GameState.RarityColor(rarity, fallback)
        return RarityColors[rarity] or fallback
    end

    function GameState.GetWorldValue(inst)
        local val = readAttrOrVal(inst, { "Value", "Cash", "Money", "Worth", "Amount", "Price", "Reward" })
        return tonumber(val) or 0
    end

    function GameState.IsEmptyWorld(inst)
        local emp = readAttrOrVal(inst, { "Empty", "Looted", "Collected", "Opened", "Depleted" })
        if emp == true then return true end
        local val = readAttrOrVal(inst, { "Value", "Cash", "Amount", "Uses" })
        if type(val) == "number" and val <= 0 then return true end
        return false
    end

    function GameState.ClassifyWorldObject(inst)
        if not inst or not inst.Parent then return nil end
        if Players:GetPlayerFromCharacter(inst) then return nil end
        local ancModel = inst:FindFirstAncestorOfClass("Model")
        if ancModel and Players:GetPlayerFromCharacter(ancModel) then return nil end

        local nl = string.lower(inst.Name)
        local part = inst:IsA("BasePart") and inst or (inst:IsA("Model") and (inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")))
        if not part then return nil end

        local cat = nil
        local wCat = GameState.ClassifyWeapon(inst.Name)

        if string.find(nl, "grenade") or string.find(nl, "frag") or string.find(nl, "flashbang") or string.find(nl, "smoke") or string.find(nl, "c4") or string.find(nl, "molotov") then
            cat = "Grenade"
        elseif string.find(nl, "safe") or string.find(nl, "vaultdoor") or string.find(nl, "vault_box") then
            cat = "Safes"
        elseif string.find(nl, "cash") or string.find(nl, "money") or string.find(nl, "stack") or string.find(nl, "register") or string.find(nl, "atm") or string.find(nl, "coin") then
            cat = "Cash"
        elseif string.find(nl, "locker") or string.find(nl, "closet") or string.find(nl, "hide") or string.find(nl, "vent") or string.find(nl, "bush") then
            cat = "Hiding Spots"
        elseif string.find(nl, "buyer") or string.find(nl, "fence") or string.find(nl, "dealer") or string.find(nl, "pawn") or string.find(nl, "dropoff") or string.find(nl, "extract") then
            cat = "Buyers"
        elseif string.find(nl, "chest") or string.find(nl, "crate") or string.find(nl, "cabinet") or string.find(nl, "drawer") or string.find(nl, "container") or string.find(nl, "bag") or string.find(nl, "case") then
            cat = "Containers"
        elseif inst:IsA("VehicleSeat") or (inst:IsA("Model") and (inst:FindFirstChildOfClass("VehicleSeat") or string.find(nl, "car") or string.find(nl, "van") or string.find(nl, "truck") or string.find(nl, "heli") or string.find(nl, "bike"))) then
            cat = "Vehicles"
        elseif string.find(nl, "alarm") or string.find(nl, "camera") or string.find(nl, "keycard") or string.find(nl, "terminal") or string.find(nl, "laser") or string.find(nl, "poi") then
            cat = "Points of Interest"
        elseif inst:IsA("Tool") or wCat or string.find(nl, "loot") or string.find(nl, "jewel") or string.find(nl, "gold") or string.find(nl, "diamond") or string.find(nl, "gem") or string.find(nl, "item") then
            cat = "Ground Loot"
        elseif inst:FindFirstChildOfClass("ProximityPrompt") then
            cat = "Containers"
        end

        if not cat then return nil end

        local thrower = readAttrOrVal(inst, { "Thrower", "Owner", "Creator", "Player" })
        local fuse = tonumber(readAttrOrVal(inst, { "Fuse", "FuseTime", "Timer", "DetonateTime" })) or 3.0

        return {
            Category = cat,
            Part = part,
            Name = inst.Name,
            Value = GameState.GetWorldValue(inst),
            Empty = GameState.IsEmptyWorld(inst),
            Rarity = GameState.GetRarity(inst),
            WeaponCat = wCat,
            CreatedAt = os.clock(),
            FuseTime = fuse,
            Thrower = thrower and tostring(thrower) or nil,
        }
    end
end

-- ============================================================================
-- 6. EVENT-DRIVEN PLAYER, WORLD, SHOT & KILLFEED CACHING
-- ============================================================================
local CacheEngine = {}
do
    local function disconnectData(data)
        if not data or not data.Conns then return end
        for _, c in ipairs(data.Conns) do pcall(function() c:Disconnect() end) end
        data.Conns = {}
    end

    local function detachPlayerData(plr)
        local data = Runtime.PlayerCache[plr]
        if data then
            disconnectData(data)
            Runtime.PlayerCache[plr] = nil
        end
    end

    function CacheEngine.ClearPlayerVisuals(plr)
        detachPlayerData(plr)
        local entry = Runtime.Drawings.Players[plr]
        if entry then
            for k, v in pairs(entry) do
                if k ~= "_Hidden" then
                    if type(v) == "table" then
                        for _, d in pairs(v) do removeDrawing(d) end
                    else
                        removeDrawing(v)
                    end
                end
            end
            Runtime.Drawings.Players[plr] = nil
        end
        local hl = Runtime.Highlights[plr]
        if hl then
            if typeof(hl) == "Instance" then
                pcall(function() hl:Destroy() end)
            elseif type(hl) == "table" then
                for _, h in ipairs(hl) do pcall(function() h:Destroy() end) end
            end
            Runtime.Highlights[plr] = nil
        end
    end

    local BONE_NAMES = {
        "Head", "HumanoidRootPart", "UpperTorso", "LowerTorso", "Torso",
        "LeftUpperArm", "LeftLowerArm", "RightUpperArm", "RightLowerArm",
        "LeftUpperLeg", "LeftLowerLeg", "RightUpperLeg", "RightLowerLeg",
        "Left Arm", "Right Arm", "Left Leg", "Right Leg", "LeftFoot", "RightFoot",
    }

    local function collectBones(char)
        local b = {}
        for _, n in ipairs(BONE_NAMES) do
            local p = char:FindFirstChild(n)
            if (not p or not p:IsA("BasePart")) then
                local ok, deep = pcall(function() return char:FindFirstChild(n, true) end)
                if ok then p = deep end
            end
            if p and p:IsA("BasePart") then b[n] = p end
        end
        return b
    end

    local function resolveRoot(char, hum)
        local root = char:FindFirstChild("HumanoidRootPart")
        if root and root:IsA("BasePart") then return root end
        if hum then
            local ok, r = pcall(function() return hum.RootPart end)
            if ok and r and r.Parent then return r end
        end
        if char.PrimaryPart and char.PrimaryPart:IsA("BasePart") then return char.PrimaryPart end
        return char:FindFirstChildWhichIsA("BasePart") or char:FindFirstChildWhichIsA("BasePart", true)
    end

    function CacheEngine.HidePlayerVisuals(plr)
        local entry = Runtime.Drawings.Players[plr]
        if entry and not entry._Hidden then
            entry._Hidden = true
            for k, v in pairs(entry) do
                if k ~= "_Hidden" then
                    if type(v) == "table" then
                        for _, d in pairs(v) do if d then d.Visible = false end end
                    elseif v then
                        v.Visible = false
                    end
                end
            end
        end
    end

    -- Builds one cache record for the live character. Runs synchronously: no WaitForChild
    -- yield means a player can never be skipped just because a thread was suspended.
    local function syncPlayer(plr)
        if plr == LocalPlayer then return end
        local char = plr.Character
        if not char or not char.Parent then
            local data = Runtime.PlayerCache[plr]
            if data and data.Character ~= char then detachPlayerData(plr) end
            return
        end

        local data = Runtime.PlayerCache[plr]
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then
            local ok, deep = pcall(function() return char:FindFirstChildWhichIsA("Humanoid", true) end)
            if ok then hum = deep end
        end
        local root = resolveRoot(char, hum)

        if data and data.Character == char then
            if hum then data.Humanoid = hum end
            if root then data.Root = root end
            if not data.Head or not data.Head.Parent then data.Head = char:FindFirstChild("Head") or root end
            return data
        end

        if not hum or not root or not root.Parent then return nil end

        if data then detachPlayerData(plr) end
        data = {
            Character = char,
            Humanoid = hum,
            Root = root,
            Head = char:FindFirstChild("Head") or root,
            Bones = collectBones(char),
            LastHP = hum.Health,
            DiedHandled = false,
            Role = GameState.GetPlayerRole(plr, char),
            IsMate = GameState.IsTeammate(plr),
            Clan = GameState.GetClanTag(plr, char),
            Flags = GameState.GetPlayerFlags(plr, char, hum),
            FlagsAt = os.clock(),
            Conns = {},
        }
        Runtime.PlayerCache[plr] = data

        local function own(signal, fn)
            local ok, conn = pcall(function() return signal:Connect(fn) end)
            if ok and conn then
                data.Conns[#data.Conns + 1] = conn
                return conn
            end
            return nil
        end

        own(char.ChildAdded, function(child)
            if child:IsA("BasePart") then
                data.Bones[child.Name] = child
                if child.Name == "Head" then data.Head = child end
                if child.Name == "HumanoidRootPart" then data.Root = child end
            elseif child:IsA("Humanoid") then
                data.Humanoid = child
            elseif child:IsA("Tool") then
                data.Flags = GameState.GetPlayerFlags(plr, char, hum)
            end
        end)

        -- Watch shots only on player characters (avoids Workspace.DescendantAdded storm)
        own(char.DescendantAdded, function(inst)
            if Config.World.RecentShots and inst:IsA("Sound") then
                local nl = string.lower(inst.Name)
                if string.find(nl, "fire", 1, true) or string.find(nl, "shoot", 1, true) or string.find(nl, "shot", 1, true) then
                    local pPart = inst.Parent and inst.Parent:IsA("BasePart") and inst.Parent or data.Head or data.Root
                    if pPart then
                        local origin = pPart.Position
                        table.insert(Runtime.RecentShots, 1, {
                            Origin = origin,
                            EndPos = origin + pPart.CFrame.LookVector * Config.World.RayLength,
                            Color = Config.World.ShotColor,
                            CreatedAt = os.clock(),
                            IsAlly = data.IsMate,
                        })
                        if #Runtime.RecentShots > 20 then table.remove(Runtime.RecentShots) end
                    end
                end
            end
        end)

        own(hum.HealthChanged, function(hp)
            local prev = data.LastHP or hp
            if hp < prev and (prev - hp) >= 1 and Runtime.CurrentTarget and Runtime.CurrentTarget.Player == plr then
                if Config.Misc.HitMarker then
                    Runtime.HitMarkerUntil = os.clock() + 0.16
                end
            end
            data.LastHP = hp
        end)

        own(hum.Died, function()
            if data.DiedHandled then return end
            data.DiedHandled = true
            local killerTag = hum:FindFirstChild("creator") or hum:FindFirstChild("Killer")
            local killerName = killerTag and tostring(killerTag.Value) or nil
            if Runtime.CurrentTarget and Runtime.CurrentTarget.Player == plr then
                Runtime.Kills = Runtime.Kills + 1
                killerName = killerName or LocalPlayer.Name
            end
            if Config.World.KillFeed then
                local txt = killerName and string.format("%s  ->  %s", killerName, plr.DisplayName or plr.Name)
                    or string.format("[DOWN] %s", plr.DisplayName or plr.Name)
                table.insert(Runtime.KillFeedEntries, 1, {
                    Text = txt,
                    Color = (killerName == LocalPlayer.Name) and Config.UI.Theme.Good or Config.UI.Theme.Warn,
                    CreatedAt = os.clock(),
                })
                if #Runtime.KillFeedEntries > 6 then
                    table.remove(Runtime.KillFeedEntries)
                end
            end
        end)

        return data
    end

    function CacheEngine.SyncPlayers()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then pcall(syncPlayer, plr) end
        end
    end

    function CacheEngine.RefreshPlayerStates()
        CacheEngine.SyncPlayers()
        for plr, data in pairs(Runtime.PlayerCache) do
            local char, hum = data.Character, data.Humanoid
            if not plr.Parent or not char or not char.Parent then
                detachPlayerData(plr)
            else
                local liveHum = char:FindFirstChildOfClass("Humanoid") or hum
                local liveRoot = resolveRoot(char, liveHum)
                if liveHum then data.Humanoid = liveHum; hum = liveHum end
                if liveRoot then data.Root = liveRoot end
                data.Role = GameState.GetPlayerRole(plr, char)
                data.IsMate = GameState.IsTeammate(plr)
                data.Clan = GameState.GetClanTag(plr, char)
                if not data.Flags or (os.clock() - (data.FlagsAt or 0)) >= 0.2 then
                    data.Flags = GameState.GetPlayerFlags(plr, char, hum)
                    data.FlagsAt = os.clock()
                end
                if not data.Head or not data.Head.Parent then data.Head = char:FindFirstChild("Head") or data.Root end
                data.Bones = collectBones(char)
            end
        end
    end

    local function setupPlayer(plr)
        if plr == LocalPlayer then return end
        if not Runtime.SeenRoomPlayers[plr.Name] then
            Runtime.SeenRoomPlayers[plr.Name] = true
            if Config.Misc.UncollectedPlayersToast and (os.clock() - Runtime.StartTime) > 3 then
                notify("Room Players", L("Uncollected") .. (plr.DisplayName or plr.Name), 3)
            end
        end
        pcall(syncPlayer, plr)
        connect(plr.CharacterAdded, function()
            task.defer(function() if not Runtime.Unloaded then pcall(syncPlayer, plr) end end)
        end)
        connect(plr.CharacterRemoving, function()
            detachPlayerData(plr)
            CacheEngine.HidePlayerVisuals(plr)
        end)
        if Runtime.RebuildRoomFn then task.defer(Runtime.RebuildRoomFn) end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        Runtime.SeenRoomPlayers[plr.Name] = true
        setupPlayer(plr)
    end
    CacheEngine.SyncPlayers()
    connect(Players.PlayerAdded, setupPlayer)
    connect(Players.PlayerRemoving, function(plr)
        CacheEngine.ClearPlayerVisuals(plr)
        if Runtime.RebuildRoomFn then task.defer(Runtime.RebuildRoomFn) end
    end)

    -- Bounded Event-driven World Discovery (no Workspace.DescendantAdded storm)
    local MAX_WORLD_CACHE = 250
    local function tryRegisterWorld(inst)
        if Runtime.Unloaded or not inst or not inst.Parent then return end
        if Runtime.WorldCache[inst] or Runtime.WorldCount >= MAX_WORLD_CACHE then return end
        local info = GameState.ClassifyWorldObject(inst)
        if info then
            Runtime.WorldCache[inst] = info
            Runtime.WorldCount = Runtime.WorldCount + 1
        end
    end

    local function watchFolder(folder)
        if not folder or not (folder:IsA("Folder") or folder:IsA("Model")) then return end
        local nl = string.lower(folder.Name)
        if string.find(nl, "loot", 1, true) or string.find(nl, "drop", 1, true) or string.find(nl, "cash", 1, true)
            or string.find(nl, "safe", 1, true) or string.find(nl, "veh", 1, true) or string.find(nl, "item", 1, true)
            or string.find(nl, "pickup", 1, true) or string.find(nl, "world", 1, true) or string.find(nl, "map", 1, true)
            or string.find(nl, "rob", 1, true) or string.find(nl, "interact", 1, true) then
            connect(folder.ChildAdded, function(c)
                task.defer(tryRegisterWorld, c)
            end)
        end
    end

    -- Bounded initial world scan spread across frames
    task.spawn(function()
        local children = Workspace:GetChildren()
        for i, child in ipairs(children) do
            if Runtime.Unloaded or Runtime.WorldCount >= MAX_WORLD_CACHE then break end
            tryRegisterWorld(child)
            watchFolder(child)
            if child:IsA("Folder") then
                local sub = child:GetChildren()
                for j, s in ipairs(sub) do
                    if Runtime.WorldCount >= MAX_WORLD_CACHE then break end
                    tryRegisterWorld(s)
                    if j % 50 == 0 then task.wait() end
                end
            end
            if i % 30 == 0 then task.wait() end
        end
    end)

    connect(Workspace.ChildAdded, function(inst)
        task.defer(function()
            tryRegisterWorld(inst)
            watchFolder(inst)
        end)
    end)
    connect(Workspace.ChildRemoved, function(inst)
        if Runtime.WorldCache[inst] then
            Runtime.WorldCache[inst] = nil
            Runtime.WorldCount = math.max(0, Runtime.WorldCount - 1)
        end
    end)
end

-- ============================================================================
-- 7. AIMBOT, SILENT AIM (__namecall), & TRIGGERBOT ENGINE
-- ============================================================================
local CombatEngine = {}
do
    local BONE_ALIASES = {
        Head = { "Head" },
        Neck = { "Head", "UpperTorso", "Torso" },
        Chest = { "UpperTorso", "Torso" },
        Body = { "HumanoidRootPart", "LowerTorso", "Torso" },
        Feet = { "LeftFoot", "RightFoot", "Left Leg", "Right Leg", "HumanoidRootPart" },
    }

    local visParams = RaycastParams.new()
    visParams.FilterType = Enum.RaycastFilterType.Exclude
    visParams.IgnoreWater = true

    function CombatEngine.IsVisible(pos, targetChar)
        if not Camera then return false end
        local origin = Camera.CFrame.Position
        local exclude = { LocalPlayer.Character, Camera }
        local lChar = LocalPlayer.Character
        local lHum = lChar and lChar:FindFirstChildOfClass("Humanoid")
        if lHum and lHum.SeatPart then
            local veh = lHum.SeatPart:FindFirstAncestorOfClass("Model")
            if veh then table.insert(exclude, veh) end
        end
        for _ = 1, 3 do
            visParams.FilterDescendantsInstances = exclude
            local hit = Workspace:Raycast(origin, pos - origin, visParams)
            if not hit then return true end
            if hit.Instance:IsDescendantOf(targetChar) then return true end
            if not hit.Instance.CanCollide or hit.Instance.Transparency >= 0.7 then
                table.insert(exclude, hit.Instance)
            else
                return false
            end
        end
        return false
    end

    local function getPartPosition(data, partPref, dist)
        local bones = data.Bones or {}
        local root = data.Root
        local chosenPart = nil

        if partPref == "Closest" then
            local center = Camera.ViewportSize * 0.5
            local bestD = math.huge
            for _, name in ipairs({ "Head", "UpperTorso", "Torso", "HumanoidRootPart", "LeftFoot", "RightFoot" }) do
                local p = bones[name]
                if p and p.Parent then
                    local sp, vis = Camera:WorldToViewportPoint(p.Position)
                    if vis and sp.Z > 0 then
                        local d2 = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if d2 < bestD then
                            bestD = d2
                            chosenPart = p
                        end
                    end
                end
            end
        else
            for _, name in ipairs(BONE_ALIASES[partPref] or BONE_ALIASES.Head) do
                local p = bones[name]
                if p and p.Parent then
                    chosenPart = p
                    break
                end
            end
        end

        chosenPart = chosenPart or data.Head or root
        local pos = chosenPart.Position

        if partPref == "Neck" and chosenPart.Name == "Head" then
            pos = pos - Vector3.new(0, 0.55, 0)
        elseif partPref == "Feet" and chosenPart == root then
            pos = pos - Vector3.new(0, 2.5, 0)
        end

        if Config.Aimbot.AdaptiveAim and dist > 120 then
            local chest = bones.UpperTorso or bones.Torso or root
            if chest then
                local alpha = math.clamp((dist - 120) / math.max(Config.Aimbot.MaxDistance - 120, 100), 0, 0.85)
                pos = pos:Lerp(chest.Position, alpha)
            end
        end

        return chosenPart, pos
    end

    local function passesFilters(plr, data, cfg)
        local hum = data.Humanoid
        if cfg.IgnoreDead and GameState.IsDead(hum) then return false end
        if cfg.IgnoreTeammates and data.IsMate then return false end
        if cfg.IgnoreFriends and GameState.IsFriend(plr) then return false end
        local flags = data.Flags
        if flags then
            if cfg.IgnoreHandcuffed and flags.Handcuffed then return false end
            if cfg.IgnoreDowned and flags.Downed then return false end
            if cfg.IgnoreHidden and flags.Hidden then return false end
        end
        return true
    end

    function CombatEngine.SelectTarget(cfg, partPref, fovLimit, maxDist)
        if not Camera then return nil end
        local center = Camera.ViewportSize * 0.5
        local camPos = Camera.CFrame.Position
        local best = nil
        local bestScore = math.huge
        local currentScore = nil
        local currentCandidate = nil

        for plr, data in pairs(Runtime.PlayerCache) do
            local char, root = data.Character, data.Root
            if char and char.Parent and root and root.Parent and passesFilters(plr, data, cfg) then
                local worldDist = (root.Position - camPos).Magnitude
                if worldDist <= maxDist then
                    local part, pos = getPartPosition(data, partPref, worldDist)
                    local sp, onScreen = Camera:WorldToViewportPoint(pos)
                    if onScreen and sp.Z > 0 then
                        local fovDist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if fovDist <= fovLimit then
                            if not cfg.RequireVisible or CombatEngine.IsVisible(pos, char) then
                                local score = (Config.Aimbot.Priority == "World Distance") and worldDist or fovDist
                                local cand = { Player = plr, Part = part, Pos = pos, ScreenPos = Vector2.new(sp.X, sp.Y), FovDist = fovDist, WorldDist = worldDist, Score = score }
                                if Runtime.CurrentTarget and Runtime.CurrentTarget.Player == plr then
                                    currentCandidate = cand
                                    currentScore = score
                                end
                                if score < bestScore then
                                    bestScore = score
                                    best = cand
                                end
                            end
                        end
                    end
                end
            end
        end

        -- Smart Target Switching with Switch Margin
        if Config.Aimbot.SmartSwitch and currentCandidate and best and currentCandidate.Player ~= best.Player then
            if (currentScore - bestScore) < Config.Aimbot.SwitchMargin then
                return currentCandidate
            end
        end
        return best
    end

    local function isAimbotActive()
        if not Config.Aimbot.Enabled or Config.Misc.PanicMode then return false end
        if Config.Aimbot.RequireFocus and not isGameFocused() then return false end
        local mode = Config.Aimbot.BindMode
        if mode == "Always" then return true end
        local bs = Runtime.BindStates.Aimbot
        if mode == "Toggle" then return bs.Toggled end
        if Config.Aimbot.Mode == "SilentAim" then
            return bs.Holding or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        end
        return bs.Holding
    end

    -- Potassium Silent Aim hooks (__namecall for world raycasts + camera ray builders, __index for Mouse.Hit/Target)
    if Env.HookMeta and Env.GetNamecall and Env.CheckCaller then
        local oldNamecall
        local inHook = false

        -- Silent aim only touches game calls while the player is actually shooting. Spoofing
        -- Camera ray builders / Mouse.Hit on the aim-key hold alone made the game's camera
        -- controller read the target position as its own camera ray and lock in place.
        local function aimEngaged()
            if Runtime.Unloaded or inHook or Config.Misc.PanicMode then return false end
            if not Config.Aimbot.Enabled or Config.Aimbot.Mode ~= "SilentAim" then return false end
            if not Runtime.CurrentAimPoint then return false end
            if Config.Aimbot.BindMode == "Toggle" then
                return Runtime.BindStates.Aimbot.Toggled == true
            end
            return true
        end

        local function mouse1Held()
            return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        end

        local function firingNow()
            local now = os.clock()
            if now <= (Runtime.FireUntil or 0) or now <= (Runtime.TriggerFireUntil or 0) then
                return true
            end
            -- Input handlers can run after a weapon handler on the same click. Ask the engine
            -- directly while aiming; the cached FireUntil then covers the rest of the burst.
            inHook = true
            local ok, pressed = pcall(mouse1Held)
            inHook = false
            if ok and pressed then
                Runtime.FireUntil = now + 0.12
                return true
            end
            return false
        end

        local function callOldNamecall(self, args)
            inHook = true
            local ok, result = pcall(oldNamecall, self, table.unpack(args, 1, args.n))
            inHook = false
            if not ok then error(result, 0) end
            return result
        end

        local function isShotRay(origin, direction)
            if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then return false end
            if direction.Magnitude < 1 then return false end
            local camPos = RawCam and RawCam.CFrame.Position or (Camera and Camera.CFrame.Position)
            local char = LocalPlayer.Character
            local charPos = char and (
                (char:FindFirstChild("Head") and char.Head.Position)
                or (char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart.Position)
            ) or camPos
            if not camPos then return false end
            if (origin - camPos).Magnitude > 18 and (origin - charPos).Magnitude > 18 then return false end
            -- Any ray leaving the local shooter/camera in roughly the camera's forward hemisphere.
            -- Loosened from a tight cone so third-person muzzles and spread-shifted shot rays still match.
            local look = RawCam and RawCam.CFrame.LookVector or (Camera and Camera.CFrame.LookVector)
            return look ~= nil and direction.Unit:Dot(look) > 0.35
        end

        local function aimDirection(origin, dir)
            local toTarget = Runtime.CurrentAimPoint - origin
            local dist = toTarget.Magnitude
            if dist < 0.01 then return dir end
            return toTarget.Unit * math.max(dir.Magnitude, dist + 8)
        end

        local rawMeta = Env.GetRawMeta and Env.GetRawMeta(game)
        Runtime.NamecallTarget = rawMeta and rawMeta.__namecall or nil
        oldNamecall = Env.HookMeta(game, "__namecall", Env.NewCClosure(function(self, ...)
            -- Executor-side calls must bypass before any state read.
            if Env.CheckCaller() then
                return oldNamecall(self, ...)
            end
            -- Every instance method in the game passes through here. Only Workspace and the current
            -- Camera are candidates for silent aim, so reject everything else before state checks.
            if self ~= RawWorkspace and not (RawCam and self == RawCam) then
                return oldNamecall(self, ...)
            end
            if not aimEngaged() then
                return oldNamecall(self, ...)
            end

            local method = Env.GetNamecall()
            local relevant
            if self == RawWorkspace then
                relevant = method == "Raycast" or method == "Blockcast" or method == "Spherecast"
                    or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay" or method == "FindPartOnRayWithWhitelist"
                    or method == "GetPartBoundsInRadius" or method == "GetPartsInRadius"
            else
                relevant = method == "ScreenPointToRay" or method == "ViewportPointToRay"
            end
            if not relevant or not firingNow() then
                return oldNamecall(self, ...)
            end

            if self == RawWorkspace then
                if method == "Raycast" or method == "Blockcast" or method == "Spherecast" then
                    local args = table.pack(...)
                    local dirIdx = (method == "Raycast") and 2 or 3
                    if isShotRay(args[1], args[dirIdx]) then
                        args[dirIdx] = aimDirection(args[1], args[dirIdx])
                        return callOldNamecall(self, args)
                    end
                elseif method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay" or method == "FindPartOnRayWithWhitelist" then
                    local args = table.pack(...)
                    local ray = args[1]
                    if typeof(ray) == "Ray" and isShotRay(ray.Origin, ray.Direction) then
                        args[1] = Ray.new(ray.Origin, aimDirection(ray.Origin, ray.Direction))
                        return callOldNamecall(self, args)
                    end
                elseif method == "GetPartBoundsInRadius" or method == "GetPartsInRadius" then
                    -- grenade/splash style radius queries centred near the local shooter
                    local args = table.pack(...)
                    if typeof(args[1]) == "Vector3" and (args[1] - Runtime.CurrentAimPoint).Magnitude > 0.01 then
                        local char = LocalPlayer.Character
                        local near = char and char:FindFirstChild("HumanoidRootPart")
                            and (args[1] - char.HumanoidRootPart.Position).Magnitude <= 30
                        if near then
                            args[1] = Runtime.CurrentAimPoint
                            return callOldNamecall(self, args)
                        end
                    end
                end
            elseif RawCam and self == RawCam and (method == "ScreenPointToRay" or method == "ViewportPointToRay") then
                local camPos = RawCam.CFrame.Position
                local toTarget = Runtime.CurrentAimPoint - camPos
                if toTarget.Magnitude > 0.01 then
                    return Ray.new(camPos, toTarget.Unit)
                end
            end
            return oldNamecall(self, ...)
        end))
        Runtime.OldNamecall = oldNamecall

        -- Mouse.Hit / Target / UnitRay path: games that read the mouse point or target directly instead of
        -- building their own ray still get the aim point while a shot is being fired.
        local mouseOk, mouse = pcall(function() return LocalPlayer:GetMouse() end)
        if mouseOk and mouse then
            local oldIndex
            local rawMeta = Env.GetRawMeta and Env.GetRawMeta(game)
            Runtime.IndexTarget = rawMeta and rawMeta.__index or nil
            local ok = pcall(function()
                oldIndex = Env.HookMeta(game, "__index", Env.NewCClosure(function(self, key)
                    if self == mouse and (key == "Hit" or key == "Target" or key == "UnitRay") then
                        if Env.CheckCaller and Env.CheckCaller() then
                            return oldIndex(self, key)
                        end
                        if aimEngaged() and firingNow() then
                            local aimPos = Runtime.CurrentAimPoint
                            if key == "Hit" then
                                return CFrame.new(aimPos)
                            elseif key == "Target" then
                                local tgt = Runtime.CurrentTarget
                                local part = tgt and (tgt.Part or tgt.Head)
                                if part and part.Parent then return part end
                                return nil
                            elseif key == "UnitRay" then
                                local camPos = RawCam and RawCam.CFrame.Position or (Camera and Camera.CFrame.Position)
                                if camPos then return Ray.new(camPos, (aimPos - camPos).Unit) end
                            end
                        end
                    end
                    return oldIndex(self, key)
                end))
            end)
            if ok and oldIndex then Runtime.OldIndex = oldIndex end
        end
    end

    function CombatEngine.Step()
        RawCam = RawWorkspace.CurrentCamera
        if not Camera or Config.Misc.PanicMode then
            Runtime.CurrentTarget = nil
            Runtime.CurrentAimPoint = nil
            Runtime.AimActive = false
            return
        end

        local center = Camera.ViewportSize * 0.5
        local nowClock = os.clock()
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            Runtime.FireUntil = math.max(Runtime.FireUntil or 0, nowClock + 0.12)
        end
        local aimActive = isAimbotActive()
        Runtime.AimActive = aimActive

        if Config.Aimbot.Enabled then
            local tgt = CombatEngine.SelectTarget(Config.Aimbot, Config.Aimbot.AimPart, Config.Aimbot.FOVRadius, Config.Aimbot.MaxDistance)
            Runtime.CurrentTarget = tgt
            Runtime.CurrentAimPoint = tgt and tgt.Pos or nil

            if aimActive and tgt then
                if Config.Aimbot.Mode == "Camera" then
                    local goal = CFrame.lookAt(Camera.CFrame.Position, tgt.Pos)
                    local alpha = math.clamp(1 / math.max(Config.Aimbot.Smoothing, 1), 0.04, 1)
                    Camera.CFrame = Camera.CFrame:Lerp(goal, alpha)
                elseif Config.Aimbot.Mode == "Mouse" and Env.MouseMoveRel then
                    local smooth = math.max(Config.Aimbot.Smoothing, 1)
                    Env.MouseMoveRel((tgt.ScreenPos.X - center.X) / smooth, (tgt.ScreenPos.Y - center.Y) / smooth)
                end
            end
        else
            Runtime.CurrentTarget = nil
            Runtime.CurrentAimPoint = nil
        end

        -- Triggerbot
        local bsTrig = Runtime.BindStates.Triggerbot
        local trigActive = Config.Triggerbot.Enabled
            and ((Config.Triggerbot.BindMode == "Toggle" and bsTrig.Toggled) or (Config.Triggerbot.BindMode == "Hold" and bsTrig.Holding))
            and (not Config.Triggerbot.RequireFocus or isGameFocused())
            and (not Config.Triggerbot.OnlyWhileAiming or aimActive)

        if trigActive and Env.Mouse1Click then
            local rad = Config.Triggerbot.BoneHitbox6Px and 6 or Config.Triggerbot.RadiusPx
            local trigTarget = CombatEngine.SelectTarget(Config.Triggerbot, Config.Triggerbot.HitPart, rad, Config.Triggerbot.MaxDistance)
            local now = os.clock()
            if trigTarget then
                if Runtime.TriggerPendingSince == 0 then
                    Runtime.TriggerPendingSince = now
                end
                local delayS = Config.Triggerbot.ReactionDelayMs / 1000
                local cdS = Config.Triggerbot.PostShotCooldownMs / 1000
                if (now - Runtime.TriggerPendingSince) >= delayS and (now - Runtime.LastTriggerShot) >= cdS then
                    Runtime.LastTriggerShot = now
                    Runtime.TriggerPendingSince = 0
                    Runtime.TriggerFireUntil = now + 0.2
                    Runtime.FireUntil = math.max(Runtime.FireUntil or 0, now + 0.2)
                    pcall(Env.Mouse1Click)
                end
            else
                Runtime.TriggerPendingSince = 0
            end
        else
            Runtime.TriggerPendingSince = 0
        end
    end
end

-- ============================================================================
-- 8. PLAYER & WORLD VISUALS + CHAMS + ARROWS + KILLFEED + SHOTS
-- ============================================================================
local VisualsEngine = {}
do
    local SKELETON_R15 = {
        { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
        { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" },
        { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" },
        { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" },
        { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" },
    }
    local SKELETON_R6 = {
        { "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
        { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
    }

    -- Drawings for optional ESP parts are created on first use so disabled features don't exhaust
    -- the executor's drawing pool (which silently freezes every ESP element once full).
    local function entryDrawing(e, key, kind, props)
        local d = e[key]
        if d then return d end
        d = newDrawing(kind, props)
        e[key] = d
        return d
    end

    local function entryList(e, key, count, kind, props)
        local list = e[key]
        if not list then list = {}; e[key] = list end
        for i = 1, count do
            if not list[i] then list[i] = newDrawing(kind, props) end
        end
        return list
    end

    local function ensurePlayerEntry(plr)
        local e = Runtime.Drawings.Players[plr]
        if e then return e end
        e = {
            HealthBg = newDrawing("Line", { Visible = false, Thickness = 3.5, Color = Color3.new(0, 0, 0) }),
            HealthBar = newDrawing("Line", { Visible = false, Thickness = 1.8 }),
            LabelBg = newDrawing("Square", { Visible = false, Filled = true, Color = Color3.fromRGB(10, 10, 14), Transparency = 0.65 }),
            TopText = newDrawing("Text", { Visible = false, Center = true, Outline = true, Size = 12 }),
            BotText = newDrawing("Text", { Visible = false, Center = true, Outline = true, Size = 11 }),
            BadgeText = newDrawing("Text", { Visible = false, Center = true, Outline = true, Size = 11 }),
            _Hidden = true,
        }
        Runtime.Drawings.Players[plr] = e
        return e
    end

    local function hideEntry(e)
        if e._Hidden then return end
        e._Hidden = true
        for k, v in pairs(e) do
            if k ~= "_Hidden" then
                if type(v) == "table" then
                    for _, d in pairs(v) do if d then d.Visible = false end end
                elseif v then
                    v.Visible = false
                end
            end
        end
    end

    local function drawCorners(corners, x, y, w, h, col, thick, alpha)
        local lw, lh = math.max(w * 0.26, 4), math.max(h * 0.22, 4)
        local pts = {
            { Vector2.new(x, y), Vector2.new(x + lw, y) },
            { Vector2.new(x, y), Vector2.new(x, y + lh) },
            { Vector2.new(x + w, y), Vector2.new(x + w - lw, y) },
            { Vector2.new(x + w, y), Vector2.new(x + w, y + lh) },
            { Vector2.new(x, y + h), Vector2.new(x + lw, y + h) },
            { Vector2.new(x, y + h), Vector2.new(x, y + h - lh) },
            { Vector2.new(x + w, y + h), Vector2.new(x + w - lw, y + h) },
            { Vector2.new(x + w, y + h), Vector2.new(x + w, y + h - lh) },
        }
        for i = 1, 8 do
            local l = corners and corners[i]
            if l then
                l.From = pts[i][1]
                l.To = pts[i][2]
                l.Color = col
                l.Thickness = thick
                l.Transparency = alpha
                l.Visible = true
            end
        end
    end

    function VisualsEngine.UpdatePlayers()
        local espOn = Config.ESP.Enabled and Runtime.BindStates.ESP.Toggled and not Config.Misc.PanicMode
        local camPos = Camera.CFrame.Position
        local vp = Camera.ViewportSize
        local lowRes = Config.Settings.LowResourceMode

        for plr, data in pairs(Runtime.PlayerCache) do
            local e = Runtime.Drawings.Players[plr]
            local char, hum, root = data.Character, data.Humanoid, data.Root
            if not espOn or not plr.Parent or plr.Character ~= char or not char or not char.Parent or not root or not root.Parent then
                if e then hideEntry(e) end
            else
                if not e then e = ensurePlayerEntry(plr) end
                local isDead = GameState.IsDead(hum)
                local isMate = data.IsMate == true
                local role = data.Role or "Others"
                if GameState.IsFriend(plr) then role = "Friends" end
                local catCfg = Config.ESP.Categories[role] or Config.ESP.Categories.Others
                local maxD = math.min(Config.ESP.MaxDistance, catCfg.MaxDistance or 900)

                local dist = (root.Position - camPos).Magnitude
                if (Config.ESP.IgnoreDead and isDead)
                    or (Config.ESP.IgnoreTeammates and isMate)
                    or not catCfg.Enabled
                    or dist > maxD then
                    hideEntry(e)
                else
                    -- Motion prediction offset
                    local predPos = root.Position
                    if Config.ESP.MotionPrediction and not lowRes then
                        local vel = root.AssemblyLinearVelocity
                        local tSec = math.clamp(dist / 600, 0, Config.ESP.MaxPredictionMs / 1000)
                        predPos = predPos + vel * tSec
                    end

                    local sp, inViewport = Camera:WorldToViewportPoint(predPos)
                    if not inViewport or sp.Z <= 0 or sp.X < -250 or sp.X > vp.X + 250 or sp.Y < -250 or sp.Y > vp.Y + 250 then
                        hideEntry(e)
                    else
                        e._Hidden = false
                        local flags = data.Flags or {}
                        local bones = data.Bones or {}
                        local alpha = 1.0
                        if Config.ESP.DistanceFade and not lowRes then
                            alpha = math.clamp(1.15 - (dist / math.max(maxD, 1)) * 0.65, 0.35, 1.0)
                        end

                        local baseColor = Config.ESP.UserTypeColor and catCfg.Color or (isMate and Config.ESP.AllyColor or Config.ESP.EnemyColor)
                        if Config.ESP.HandcuffedOverride and flags.Handcuffed then
                            baseColor = Config.ESP.HandcuffedColor
                        end

                        -- Project head-top and feet-bottom independently. A point behind or outside the camera
                        -- returns invalid coordinates; silently feeding those into the box collapsed it.
                        local headPos = data.Head and data.Head.Parent and data.Head.Position or (predPos + Vector3.new(0, 2.2, 0))
                        local topV, topIn = Camera:WorldToViewportPoint(headPos + Vector3.new(0, 0.65, 0))
                        local botV, botIn = Camera:WorldToViewportPoint(predPos - Vector3.new(0, 2.8, 0))
                        local topOk = topIn and topV.Z > 0
                        local botOk = botIn and botV.Z > 0
                        if not topOk then topV = Vector3.new(sp.X, sp.Y - 26, sp.Z) end
                        if not botOk then botV = Vector3.new(sp.X, sp.Y + 26, sp.Z) end
                        local topY, botY = math.min(topV.Y, botV.Y), math.max(topV.Y, botV.Y)
                        local h = math.clamp(botY - topY, 12, vp.Y * 0.92)
                        local w = math.clamp(h * 0.58, 8, vp.X * 0.5)
                        local x, y = sp.X - w * 0.5, topY

                        -- Box
                        if catCfg.Box and Config.ESP.BoxStyle == "Full" then
                            if e.Corners then for _, c in pairs(e.Corners) do if c then c.Visible = false end end end
                            local outline = entryDrawing(e, "BoxOutline", "Square", { Visible = false, Filled = false, Color = Color3.new(0, 0, 0), Thickness = 2.6 })
                            local box = entryDrawing(e, "Box", "Square", { Visible = false, Filled = false, Thickness = 1.4 })
                            if outline then
                                outline.Position, outline.Size, outline.Transparency, outline.Visible = Vector2.new(x, y), Vector2.new(w, h), alpha, true
                            end
                            if box then
                                box.Position, box.Size, box.Color, box.Thickness, box.Transparency, box.Visible = Vector2.new(x, y), Vector2.new(w, h), baseColor, Config.ESP.BoxThickness, alpha, true
                            end
                        elseif catCfg.Box and Config.ESP.BoxStyle == "Corner" then
                            if e.BoxOutline then e.BoxOutline.Visible = false end
                            if e.Box then e.Box.Visible = false end
                            local corners = entryList(e, "Corners", 8, "Line", { Visible = false, Thickness = 1.5 })
                            drawCorners(corners, x, y, w, h, baseColor, Config.ESP.BoxThickness, alpha)
                        else
                            if e.BoxOutline then e.BoxOutline.Visible = false end
                            if e.Box then e.Box.Visible = false end
                            if e.Corners then for _, c in pairs(e.Corners) do if c then c.Visible = false end end end
                        end

                        -- Filled Box
                        if Config.ESP.FilledBox and catCfg.Box and Config.ESP.BoxStyle ~= "None" then
                            local bg = entryDrawing(e, "BoxBg", "Square", { Visible = false, Filled = true, Transparency = 0.16 })
                            if bg then
                                bg.Position, bg.Size = Vector2.new(x, y), Vector2.new(w, h)
                                bg.Color = baseColor
                                bg.Transparency = Config.ESP.FillAlpha * alpha
                                bg.Visible = true
                            end
                        elseif e.BoxBg then
                            e.BoxBg.Visible = false
                        end

                        -- Health Bar
                        if Config.ESP.HealthBar and catCfg.Health and hum and e.HealthBg and e.HealthBar then
                            local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                            local bx = x - 5
                            e.HealthBg.From, e.HealthBg.To, e.HealthBg.Transparency, e.HealthBg.Visible = Vector2.new(bx, y + h), Vector2.new(bx, y), alpha, true
                            e.HealthBar.From, e.HealthBar.To = Vector2.new(bx, y + h), Vector2.new(bx, y + h - h * pct)
                            e.HealthBar.Color = Color3.fromRGB(math.floor(255 * (1 - pct)), math.floor(235 * pct), 70)
                            e.HealthBar.Transparency = alpha
                            e.HealthBar.Visible = true
                        else
                            if e.HealthBg then e.HealthBg.Visible = false end
                            if e.HealthBar then e.HealthBar.Visible = false end
                        end

                        -- Top Label (Clan Tag + Nickname + Role)
                        local topParts = {}
                        if Config.ESP.ClanTag and catCfg.ClanTag and data.Clan then
                            table.insert(topParts, data.Clan)
                        end
                        if Config.ESP.Nickname and catCfg.Name then
                            table.insert(topParts, plr.DisplayName or plr.Name)
                        end
                        if Config.ESP.PlayerRole then
                            table.insert(topParts, "[" .. string.sub(role, 1, 3):upper() .. "]")
                        end

                        if #topParts > 0 then
                            local txt = table.concat(topParts, " ")
                            if e.TopText then
                                e.TopText.Text = txt
                                e.TopText.Size = Config.ESP.TextSize
                                e.TopText.Color = baseColor
                                e.TopText.Transparency = alpha
                                e.TopText.Position = Vector2.new(sp.X, y - Config.ESP.TextSize - 4)
                                e.TopText.Visible = true
                            end
                            if Config.ESP.LabelBackground and not lowRes and e.LabelBg then
                                local tw = #txt * (Config.ESP.TextSize * 0.56) + 8
                                e.LabelBg.Position = Vector2.new(sp.X - tw * 0.5, y - Config.ESP.TextSize - 5)
                                e.LabelBg.Size = Vector2.new(tw, Config.ESP.TextSize + 3)
                                e.LabelBg.Transparency = 0.55 * alpha
                                e.LabelBg.Visible = true
                            elseif e.LabelBg then
                                e.LabelBg.Visible = false
                            end
                        else
                            if e.TopText then e.TopText.Visible = false end
                            if e.LabelBg then e.LabelBg.Visible = false end
                        end

                        -- Bottom Label (Distance + Weapon/Held Item + Cargo/Coin + Threat)
                        local botParts = {}
                        if Config.ESP.Distance and catCfg.Distance then
                            table.insert(botParts, string.format("%dm", math.floor(dist)))
                        end
                        if (catCfg.Weapon or catCfg.HeldItem) and flags.ToolName then
                            table.insert(botParts, flags.ToolName)
                        end
                        if Config.ESP.CargoCoinValue and flags.Cargo > 0 then
                            table.insert(botParts, "$" .. tostring(flags.Cargo))
                        end
                        if Config.ESP.ThreatLevel and flags.Threat ~= "Unarmed" then
                            table.insert(botParts, "T:" .. flags.Threat)
                        end
                        if #botParts > 0 then
                            if e.BotText then
                                e.BotText.Text = table.concat(botParts, " | ")
                                e.BotText.Size = math.max(Config.ESP.TextSize - 1, 10)
                                e.BotText.Color = Color3.fromRGB(220, 224, 236)
                                e.BotText.Transparency = alpha
                                e.BotText.Position = Vector2.new(sp.X, y + h + 2)
                                e.BotText.Visible = true
                            end
                        elseif e.BotText then
                            e.BotText.Visible = false
                        end

                        -- Badges (Hidden, Seat, Vehicle, Wanted, Bribe, Voice, Downed, Cuffed)
                        local badges = {}
                        if catCfg.Flags then
                            if Config.ESP.HiddenBadge and flags.Hidden then table.insert(badges, L("HiddenBadge")) end
                            if Config.ESP.SeatBadge and catCfg.VehicleType and flags.SeatVehicle then
                                table.insert(badges, L("SeatBadge") .. (Config.ESP.VehicleType and (":" .. flags.SeatVehicle) or ""))
                            end
                            if Config.ESP.VoiceBadge and catCfg.Voice and flags.Voice then table.insert(badges, L("VoiceBadge")) end
                            if Config.ESP.WantedLevel and catCfg.WantedStatus and flags.Wanted > 0 then
                                table.insert(badges, "★" .. tostring(flags.Wanted))
                            end
                            if Config.ESP.BribeAmount and flags.Bribe > 0 then
                                table.insert(badges, "BRIBE:$" .. tostring(flags.Bribe))
                            end
                            if catCfg.Downed and flags.Downed then table.insert(badges, L("DownedBadge")) end
                            if flags.Handcuffed then table.insert(badges, L("CuffedBadge")) end
                        end
                        if #badges > 0 then
                            if e.BadgeText then
                                e.BadgeText.Text = table.concat(badges, " ")
                                e.BadgeText.Size = math.max(Config.ESP.TextSize - 1, 10)
                                e.BadgeText.Color = Config.UI.Theme.Warn
                                e.BadgeText.Transparency = alpha
                                e.BadgeText.Position = Vector2.new(sp.X, y + h + 15)
                                e.BadgeText.Visible = true
                            end
                        elseif e.BadgeText then
                            e.BadgeText.Visible = false
                        end

                        -- Skeleton (uses cached bone refs; lines created only when skeleton display is on)
                        if (Config.ESP.Skeleton or catCfg.Skeleton) and not lowRes then
                            local links = bones.UpperTorso and SKELETON_R15 or SKELETON_R6
                            local skelCol = catCfg.SkeletonColor or Config.ESP.SkeletonColor
                            local skel = entryList(e, "Skeleton", #SKELETON_R15, "Line", { Visible = false, Thickness = 1.2 })
                            for i = 1, #SKELETON_R15 do
                                local l = skel[i]
                                local pair = links[i]
                                if l and pair then
                                    local pA, pB = bones[pair[1]], bones[pair[2]]
                                    if pA and pB and pA.Parent and pB.Parent then
                                        local sA, vA = Camera:WorldToViewportPoint(pA.Position)
                                        local sB, vB = Camera:WorldToViewportPoint(pB.Position)
                                        if vA and vB and sA.Z > 0 and sB.Z > 0 then
                                            l.From, l.To = Vector2.new(sA.X, sA.Y), Vector2.new(sB.X, sB.Y)
                                            l.Color, l.Thickness, l.Transparency, l.Visible = skelCol, Config.ESP.SkeletonThickness, alpha, true
                                        else l.Visible = false end
                                    else l.Visible = false end
                                elseif l then
                                    l.Visible = false
                                end
                            end
                        elseif e.Skeleton then
                            for _, l in pairs(e.Skeleton) do if l and l.Visible then l.Visible = false end end
                        end

                        -- Head Dot
                        if catCfg.HeadDot and data.Head then
                            local dot = entryDrawing(e, "HeadDot", "Circle", { Visible = false, Filled = true, Radius = 3.0 })
                            if dot then
                                local hp, hv = Camera:WorldToViewportPoint(data.Head.Position)
                                if hv and hp.Z > 0 then
                                    dot.Position, dot.Color, dot.Transparency, dot.Visible = Vector2.new(hp.X, hp.Y), baseColor, alpha, true
                                else dot.Visible = false end
                            end
                        elseif e.HeadDot then
                            e.HeadDot.Visible = false
                        end

                        -- Look Direction
                        if Config.ESP.LookDirection and data.Head and not lowRes then
                            local lookLine = entryDrawing(e, "Look", "Line", { Visible = false, Thickness = 1.4, Color = Color3.fromRGB(255, 224, 96) })
                            if lookLine then
                                local h1, v1 = Camera:WorldToViewportPoint(data.Head.Position)
                                local h2, v2 = Camera:WorldToViewportPoint(data.Head.Position + data.Head.CFrame.LookVector * 5)
                                if v1 and v2 and h1.Z > 0 and h2.Z > 0 then
                                    lookLine.From, lookLine.To, lookLine.Transparency, lookLine.Visible = Vector2.new(h1.X, h1.Y), Vector2.new(h2.X, h2.Y), alpha, true
                                else lookLine.Visible = false end
                            end
                        elseif e.Look then
                            e.Look.Visible = false
                        end

                        -- Snaplines
                        local snapMode = Config.ESP.Snaplines
                        if (snapMode ~= "None" or catCfg.Snapline) and snapMode ~= "None" then
                            local snapLine = entryDrawing(e, "Snap", "Line", { Visible = false, Thickness = 1.1 })
                            if snapLine then
                                local fromY = (snapMode == "Top" and 0) or (snapMode == "Center" and vp.Y * 0.5) or vp.Y
                                snapLine.From, snapLine.To = Vector2.new(vp.X * 0.5, fromY), Vector2.new(sp.X, y + h)
                                snapLine.Color, snapLine.Transparency, snapLine.Visible = baseColor, 0.55 * alpha, true
                            end
                        elseif e.Snap then
                            e.Snap.Visible = false
                        end
                    end
                end
            end
        end

        -- Sweep any Drawing entry whose player left PlayerCache or streamed out
        for plr, e in pairs(Runtime.Drawings.Players) do
            local data = Runtime.PlayerCache[plr]
            if not espOn or not plr.Parent or not data or not data.Root or not data.Root.Parent or plr.Character ~= data.Character then
                hideEntry(e)
            end
        end
    end

    function VisualsEngine.UpdateChams()
        local espOn = Config.ESP.Enabled and Runtime.BindStates.ESP.Toggled and not Config.Misc.PanicMode
        for plr, data in pairs(Runtime.PlayerCache) do
            local char, hum = data.Character, data.Humanoid
            local role = GameState.GetPlayerRole(plr, char)
            if GameState.IsFriend(plr) then role = "Friends" end
            local catCfg = Config.ESP.Categories[role] or Config.ESP.Categories.Others
            local want = espOn and (Config.ESP.Chams or catCfg.Chams) and char and char.Parent and hum and not GameState.IsDead(hum)
                and not (Config.ESP.IgnoreTeammates and GameState.IsTeammate(plr))
                and catCfg.Enabled

            local hl = Runtime.Highlights[plr]
            if want then
                local col = catCfg.ChamsColor or Config.ESP.ChamsColor
                if Config.ESP.ChamsStyle == "Capsule" then
                    if typeof(hl) == "Instance" then pcall(function() hl:Destroy() end); hl = nil end
                    if not hl then
                        hl = {}
                        for _, pName in ipairs({ "Head", "UpperTorso", "Torso", "LowerTorso" }) do
                            local part = char:FindFirstChild(pName)
                            if part and part:IsA("BasePart") then
                                local box = Instance.new("BoxHandleAdornment")
                                box.AlwaysOnTop = true
                                box.ZIndex = 5
                                box.Adornee = part
                                box.Parent = part
                                table.insert(hl, box)
                            end
                        end
                        Runtime.Highlights[plr] = hl
                    end
                    for _, box in ipairs(hl) do
                        if box and box.Adornee then
                            box.Size = box.Adornee.Size * Config.ESP.ChamsScale
                            box.Color3 = col
                            box.Transparency = 1 - Config.ESP.ChamsOpacity
                            box.Visible = true
                        end
                    end
                else
                    if type(hl) == "table" then
                        for _, b in ipairs(hl) do pcall(function() b:Destroy() end) end
                        hl = nil
                    end
                    if not hl or not hl.Parent then
                        hl = Instance.new("Highlight")
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hl.Adornee = char
                        hl.Parent = char
                        Runtime.Highlights[plr] = hl
                    end
                    hl.FillColor = col
                    hl.OutlineColor = Color3.new(1, 1, 1)
                    hl.FillTransparency = 1 - Config.ESP.ChamsOpacity
                    hl.OutlineTransparency = 0.25
                    hl.Enabled = true
                end
            elseif hl then
                if typeof(hl) == "Instance" then
                    hl.Enabled = false
                elseif type(hl) == "table" then
                    for _, b in ipairs(hl) do b.Visible = false end
                end
            end
        end
    end

    local MAX_WORLD_LABELS = 36
    local function getWorldLabel(idx)
        local lbl = Runtime.Drawings.WorldPool[idx]
        if not lbl then
            lbl = newDrawing("Text", { Visible = false, Center = true, Outline = true, Size = 11 })
            Runtime.Drawings.WorldPool[idx] = lbl
        end
        return lbl
    end

    function VisualsEngine.UpdateWorld()
        local espOn = Config.ESP.Enabled and Runtime.BindStates.ESP.Toggled and not Config.Misc.PanicMode
        local camPos = Camera.CFrame.Position
        local totalLootVal = 0
        local nearestGrenadeDist = math.huge
        local nearestGrenadeInfo = nil
        local shownCount = 0

        if espOn then
            for inst, info in pairs(Runtime.WorldCache) do
                if not inst or not inst.Parent or not info.Part or not info.Part.Parent then
                    Runtime.WorldCache[inst] = nil
                    Runtime.WorldCount = math.max(0, Runtime.WorldCount - 1)
                else
                    local diff = info.Part.Position - camPos
                    local distSq = diff.X * diff.X + diff.Y * diff.Y + diff.Z * diff.Z

                    if info.Category == "Grenade" then
                        local warnR = Config.World.GrenadeWarningRadius
                        if Config.World.GrenadeWarning and distSq <= (warnR * warnR) then
                            local dist = math.sqrt(distSq)
                            if dist < nearestGrenadeDist then
                                nearestGrenadeDist = dist
                                nearestGrenadeInfo = info
                            end
                            if shownCount < MAX_WORLD_LABELS then
                                local sp, onScreen = Camera:WorldToViewportPoint(info.Part.Position)
                                if onScreen and sp.Z > 0 then
                                    shownCount = shownCount + 1
                                    local lbl = getWorldLabel(shownCount)
                                    if lbl then
                                        local rem = math.max(0, info.FuseTime - (os.clock() - info.CreatedAt))
                                        local parts = { "GRENADE" }
                                        if Config.World.GrenadeFuseTimer then table.insert(parts, string.format("%.1fs", rem)) end
                                        if Config.World.GrenadeThrowerName and info.Thrower then table.insert(parts, info.Thrower) end
                                        table.insert(parts, string.format("%dm", math.floor(dist)))
                                        lbl.Text = table.concat(parts, " | ")
                                        lbl.Position = Vector2.new(sp.X, sp.Y)
                                        lbl.Color = Config.Radar.Colors.Grenade
                                        lbl.Visible = true
                                    end
                                end
                            end
                        end
                    else
                        local catCfg = Config.World.Categories[info.Category]
                        local maxD = catCfg and catCfg.MaxDistance or 0
                        if catCfg and catCfg.Enabled and distSq <= (maxD * maxD) then
                            local show = true
                            local col = catCfg.Color
                            if info.Category == "Ground Loot" then
                                if not Config.World.GroundLootESP or distSq > (Config.World.MaxLootDistance * Config.World.MaxLootDistance) or not GameState.PassesRarity(info.Rarity) then
                                    show = false
                                elseif Config.World.LootRarityTint then
                                    col = GameState.RarityColor(info.Rarity, col)
                                end
                            elseif info.Category == "Cash" and not Config.World.CashNodes then
                                show = false
                            elseif info.Category == "Vehicles" and not Config.World.VehicleESP then
                                show = false
                            end

                            if show and (info.Category == "Ground Loot" or info.Category == "Cash" or info.Category == "Safes" or info.Category == "Containers") then
                                if Config.World.HideEmptyLoot and info.Empty then
                                    show = false
                                elseif info.Value > 0 and info.Value < Config.World.MinCashValue then
                                    show = false
                                end
                            end

                            if show then
                                if info.Value > 0 then totalLootVal = totalLootVal + info.Value end
                                if shownCount < MAX_WORLD_LABELS then
                                    local sp, onScreen = Camera:WorldToViewportPoint(info.Part.Position)
                                    if onScreen and sp.Z > 0 then
                                        shownCount = shownCount + 1
                                        local lbl = getWorldLabel(shownCount)
                                        if lbl then
                                            local labelParts = {}
                                            if catCfg.Name then table.insert(labelParts, info.Name) end
                                            if Config.World.LootValueDisplay and info.Value > 0 then
                                                table.insert(labelParts, "$" .. tostring(info.Value))
                                            end
                                            if catCfg.Distance then table.insert(labelParts, string.format("[%dm]", math.floor(math.sqrt(distSq)))) end
                                            lbl.Text = table.concat(labelParts, " ")
                                            lbl.Position = Vector2.new(sp.X, sp.Y)
                                            lbl.Color = col
                                            lbl.Visible = true
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        for i = shownCount + 1, #Runtime.Drawings.WorldPool do
            local lbl = Runtime.Drawings.WorldPool[i]
            if lbl and lbl.Visible then lbl.Visible = false end
        end

        -- Total Loot Value One-Line Summary
        if Config.World.TotalLootSummary and espOn then
            local sum = Runtime.Drawings.LootSummaryText
            if not sum then
                sum = newDrawing("Text", { Visible = false, Size = 13, Center = true, Outline = true, Color = Config.UI.Theme.Good })
                Runtime.Drawings.LootSummaryText = sum
            end
            if sum then
                local vp = Camera.ViewportSize
                sum.Text = string.format("%s: $%d", L("TotalLoot"), totalLootVal)
                sum.Position = Vector2.new(vp.X * 0.5, 42)
                sum.Visible = true
            end
        elseif Runtime.Drawings.LootSummaryText then
            Runtime.Drawings.LootSummaryText.Visible = false
        end

        -- Grenade Warning Banner
        if nearestGrenadeInfo and Config.World.GrenadeWarning and not Config.Misc.PanicMode then
            local warn = Runtime.Drawings.GrenadeWarnText
            if not warn then
                warn = newDrawing("Text", { Visible = false, Size = 16, Center = true, Outline = true, Color = Color3.fromRGB(255, 72, 62) })
                Runtime.Drawings.GrenadeWarnText = warn
            end
            if warn then
                local vp = Camera.ViewportSize
                local rem = math.max(0, nearestGrenadeInfo.FuseTime - (os.clock() - nearestGrenadeInfo.CreatedAt))
                warn.Text = string.format("! %s (%.1fm | %.1fs) !", L("GrenadeWarn"), nearestGrenadeDist, rem)
                warn.Position = Vector2.new(vp.X * 0.5, vp.Y * 0.22)
                warn.Visible = true
            end
        elseif Runtime.Drawings.GrenadeWarnText then
            Runtime.Drawings.GrenadeWarnText.Visible = false
        end

        -- Recent Shots Rays
        local now = os.clock()
        for i = #Runtime.RecentShots, 1, -1 do
            if (now - Runtime.RecentShots[i].CreatedAt) > Config.World.RecentShotLifetime then
                table.remove(Runtime.RecentShots, i)
            end
        end
        for i = 1, 25 do
            local line = Runtime.Drawings.ShotRays[i]
            if not line then
                line = newDrawing("Line", { Visible = false, Thickness = 1.6 })
                Runtime.Drawings.ShotRays[i] = line
            end
            if line then
                local shot = Runtime.RecentShots[i]
                if shot and Config.World.RecentShots and not Config.Misc.PanicMode and (not shot.IsAlly or Config.World.IncludeAlliesArrows) then
                    local s1, v1 = Camera:WorldToViewportPoint(shot.Origin)
                    local s2, v2 = Camera:WorldToViewportPoint(shot.EndPos)
                    if v1 and v2 and s1.Z > 0 and s2.Z > 0 then
                        line.From, line.To = Vector2.new(s1.X, s1.Y), Vector2.new(s2.X, s2.Y)
                        line.Color = shot.Color
                        line.Transparency = math.clamp(1 - ((now - shot.CreatedAt) / math.max(Config.World.RecentShotLifetime, 0.1)), 0.1, 1)
                        line.Visible = true
                    else line.Visible = false end
                else
                    line.Visible = false
                end
            end
        end

        -- Kill Feed
        for i = #Runtime.KillFeedEntries, 1, -1 do
            if (now - Runtime.KillFeedEntries[i].CreatedAt) > 6.0 then
                table.remove(Runtime.KillFeedEntries, i)
            end
        end
        for i = 1, 6 do
            local lbl = Runtime.Drawings.KillFeed[i]
            if not lbl then
                lbl = newDrawing("Text", { Visible = false, Size = 12, Outline = true, Center = false })
                Runtime.Drawings.KillFeed[i] = lbl
            end
            if lbl then
                local kf = Runtime.KillFeedEntries[i]
                if kf and Config.World.KillFeed and not Config.Misc.PanicMode then
                    local vp = Camera.ViewportSize
                    lbl.Text = kf.Text
                    lbl.Color = kf.Color
                    lbl.Position = Vector2.new(vp.X - 240, 68 + (i - 1) * 16)
                    lbl.Visible = true
                else
                    lbl.Visible = false
                end
            end
        end

        -- Offscreen Arrows
        local arrowIdx = 0
        if Config.World.OffscreenArrows and espOn then
            local vp = Camera.ViewportSize
            local center = vp * 0.5
            local ringR = math.min(vp.X, vp.Y) * 0.38
            for plr, data in pairs(Runtime.PlayerCache) do
                if arrowIdx >= 16 then break end
                local hum, root = data.Humanoid, data.Root
                if hum and not GameState.IsDead(hum) and root and root.Parent and (Config.World.IncludeAlliesArrows or not GameState.IsTeammate(plr)) then
                    local sp, onScreen = Camera:WorldToViewportPoint(root.Position)
                    if not onScreen or sp.Z <= 0 or sp.X < 0 or sp.X > vp.X or sp.Y < 0 or sp.Y > vp.Y then
                        arrowIdx = arrowIdx + 1
                        local tri = Runtime.Drawings.Arrows[arrowIdx]
                        if not tri then
                            tri = newDrawing("Triangle", { Visible = false, Filled = true })
                            Runtime.Drawings.Arrows[arrowIdx] = tri
                        end
                        if tri then
                            local rel = Camera.CFrame:PointToObjectSpace(root.Position)
                            local ang = math.atan2(rel.X, -rel.Z)
                            local dir = Vector2.new(math.sin(ang), -math.cos(ang))
                            local pos = center + dir * ringR
                            local perp = Vector2.new(-dir.Y, dir.X)
                            tri.PointA = pos + dir * 10
                            tri.PointB = pos - dir * 6 + perp * 6
                            tri.PointC = pos - dir * 6 - perp * 6
                            tri.Color = GameState.IsTeammate(plr) and Config.ESP.AllyColor or Config.World.ArrowColor
                            tri.Visible = true
                        end
                    end
                end
            end
        end
        for i = arrowIdx + 1, #Runtime.Drawings.Arrows do
            if Runtime.Drawings.Arrows[i] then Runtime.Drawings.Arrows[i].Visible = false end
        end
    end
end

-- ============================================================================
-- 9. 2D RADAR ENGINE (CIRCLE/SQUARE, ROTATION, CONE, HEIGHT, EDGE ARROWS)
-- ============================================================================
local RadarEngine = {}
do
    local R = Runtime.Drawings.Radar
    R.Bg = newDrawing("Square", { Visible = false, Filled = true })
    R.Border = newDrawing("Square", { Visible = false, Filled = false })
    R.CircleBg = newDrawing("Circle", { Visible = false, Filled = true, NumSides = 64 })
    R.CircleBorder = newDrawing("Circle", { Visible = false, Filled = false, NumSides = 64 })
    for i = 1, 8 do R.Grid[i] = newDrawing("Line", { Visible = false, Thickness = 1 }) end
    for i = 1, 3 do R.Rings[i] = newDrawing("Circle", { Visible = false, Filled = false, NumSides = 48, Thickness = 1 }) end
    for i = 1, 4 do R.Cardinals[i] = newDrawing("Text", { Visible = false, Size = 11, Center = true, Outline = true }) end
    for i = 1, 2 do R.Cone[i] = newDrawing("Line", { Visible = false, Thickness = 1.2, Color = Color3.fromRGB(220, 224, 240) }) end
    R.Center = newDrawing("Triangle", { Visible = false, Filled = true, Color = Color3.new(1, 1, 1) })
    R.Count = newDrawing("Text", { Visible = false, Size = 11, Center = false, Outline = true, Color = Color3.new(1, 1, 1) })

    local function hideAll()
        if R._Hidden then return end
        R._Hidden = true
        for _, d in pairs({ R.Bg, R.Border, R.CircleBg, R.CircleBorder, R.Center, R.Count }) do
            if d then d.Visible = false end
        end
        for _, list in pairs({ R.Grid, R.Rings, R.Cardinals, R.Cone }) do
            for _, d in ipairs(list) do if d then d.Visible = false end end
        end
        for _, slot in ipairs(R.Dots) do
            if slot.Dot and slot.Dot.Visible then slot.Dot.Visible = false end
            if slot.Label and slot.Label.Visible then slot.Label.Visible = false end
            if slot.Ring and slot.Ring.Visible then slot.Ring.Visible = false end
        end
        for _, ea in ipairs(R.EdgeArrows) do if ea and ea.Visible then ea.Visible = false end end
    end

    local function getDotSlot(idx)
        local slot = R.Dots[idx]
        if not slot then slot = {}; R.Dots[idx] = slot end
        if not slot.Dot then
            slot.Dot = newDrawing("Circle", { Visible = false, Filled = true, NumSides = 16 })
        end
        if not slot.Label then
            slot.Label = newDrawing("Text", { Visible = false, Size = 10, Center = true, Outline = true })
        end
        return slot
    end

    function RadarEngine.Update()
        if not Config.Radar.Enabled or not Runtime.BindStates.Radar.Toggled or Config.Misc.PanicMode or not Camera then
            hideAll()
            return
        end
        local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not localRoot then hideAll(); return end
        if not (R.Bg and R.Border and R.CircleBg and R.CircleBorder and R.Center and R.Count) then
            hideAll(); return
        end
        R._Hidden = false

        local vp = Camera.ViewportSize
        local sz = Config.Radar.Size
        local pad = 18
        local posName = Config.Radar.Position
        local ox = (posName == "Top Right" or posName == "Bottom Right") and (vp.X - sz - pad) or pad
        local oy = (posName == "Bottom Left" or posName == "Bottom Right") and (vp.Y - sz - pad - 24) or (pad + 22)
        local center = Vector2.new(ox + sz * 0.5, oy + sz * 0.5)
        local radius = sz * 0.5
        local isCircle = Config.Radar.Style == "Circle"

        local bgCol = Config.UI.Theme.Bg
        local borderCol = Config.UI.Theme.Border

        if isCircle then
            R.Bg.Visible, R.Border.Visible = false, false
            R.CircleBg.Position, R.CircleBg.Radius, R.CircleBg.Color, R.CircleBg.Transparency, R.CircleBg.Visible = center, radius, bgCol, Config.Radar.BackgroundAlpha, true
            R.CircleBorder.Position, R.CircleBorder.Radius, R.CircleBorder.Color, R.CircleBorder.Thickness, R.CircleBorder.Transparency, R.CircleBorder.Visible = center, radius, borderCol, Config.Radar.BorderThickness, Config.Radar.Opacity, true
        else
            R.CircleBg.Visible, R.CircleBorder.Visible = false, false
            R.Bg.Position, R.Bg.Size, R.Bg.Color, R.Bg.Transparency, R.Bg.Visible = Vector2.new(ox, oy), Vector2.new(sz, sz), bgCol, Config.Radar.BackgroundAlpha, true
            R.Border.Position, R.Border.Size, R.Border.Color, R.Border.Thickness, R.Border.Transparency, R.Border.Visible = Vector2.new(ox, oy), Vector2.new(sz, sz), borderCol, Config.Radar.BorderThickness, Config.Radar.Opacity, true
        end

        -- Grid
        if Config.Radar.Grid then
            local lines = {
                { Vector2.new(center.X, oy), Vector2.new(center.X, oy + sz) },
                { Vector2.new(ox, center.Y), Vector2.new(ox + sz, center.Y) },
            }
            for i = 1, 2 do
                local g = R.Grid[i]
                if g then
                    g.From, g.To = lines[i][1], lines[i][2]
                    g.Color = borderCol
                    g.Transparency = 0.45 * Config.Radar.Opacity
                    g.Visible = true
                end
            end
        else
            for _, l in ipairs(R.Grid) do if l then l.Visible = false end end
        end

        -- Rings / Distance Rings
        if Config.Radar.Rings or Config.Radar.DistanceRings then
            for i = 1, 3 do
                local ring = R.Rings[i]
                if ring then
                    ring.Position = center
                    ring.Radius = radius * (i / 3)
                    ring.Color = borderCol
                    ring.Transparency = 0.35 * Config.Radar.Opacity
                    ring.Visible = true
                end
            end
        else
            for _, r in ipairs(R.Rings) do if r then r.Visible = false end end
        end

        -- Cam yaw for rotation
        local camLook = Camera.CFrame.LookVector
        local yaw = Config.Radar.RotateWithPlayer and math.atan2(-camLook.X, -camLook.Z) or 0
        local cosY, sinY = math.cos(yaw), math.sin(yaw)

        -- Cardinal Directions
        if Config.Radar.CardinalDirections then
            local dirs = { { "N", Vector2.new(0, -1) }, { "E", Vector2.new(1, 0) }, { "S", Vector2.new(0, 1) }, { "W", Vector2.new(-1, 0) } }
            for i, d in ipairs(dirs) do
                local v = d[2]
                local rx = v.X * cosY - v.Y * sinY
                local ry = v.X * sinY + v.Y * cosY
                local cp = center + Vector2.new(rx, ry) * (radius - 10)
                local car = R.Cardinals[i]
                if car then
                    car.Text = d[1]
                    car.Position = cp - Vector2.new(0, 5)
                    car.Color = Config.UI.Theme.SubText
                    car.Transparency = Config.Radar.Opacity
                    car.Visible = true
                end
            end
        else
            for _, c in ipairs(R.Cardinals) do if c then c.Visible = false end end
        end

        -- View Cone
        if Config.Radar.Cone then
            local halfFov = math.rad(Config.Radar.ConeFOV * 0.5)
            local baseAng = Config.Radar.RotateWithPlayer and -math.pi * 0.5 or (math.atan2(camLook.Z, camLook.X))
            for i = 1, 2 do
                local coneLine = R.Cone[i]
                if coneLine then
                    local a = baseAng + (i == 1 and -halfFov or halfFov)
                    coneLine.From = center
                    coneLine.To = center + Vector2.new(math.cos(a), math.sin(a)) * (radius * 0.55)
                    coneLine.Transparency = 0.45 * Config.Radar.Opacity
                    coneLine.Visible = true
                end
            end
        else
            for _, l in ipairs(R.Cone) do if l then l.Visible = false end end
        end

        -- Local Center Arrow
        R.Center.PointA = center + Vector2.new(0, -5)
        R.Center.PointB = center + Vector2.new(-4, 4)
        R.Center.PointC = center + Vector2.new(4, 4)
        R.Center.Visible = true

        local scale = (radius / math.max(Config.Radar.Range, 10)) * Config.Radar.Zoom
        local dotIdx, edgeIdx, entityCount = 0, 0, 0
        local originPos = localRoot.Position

        local function worldToRadar(worldPos)
            local dx = worldPos.X - originPos.X
            local dz = worldPos.Z - originPos.Z
            local rx = dx * cosY - dz * sinY
            local rz = dx * sinY + dz * cosY
            return Vector2.new(rx * scale, rz * scale), (worldPos.Y - originPos.Y), math.sqrt(dx * dx + dz * dz)
        end

        local function plotContact(worldPos, col, labelStr, isGrenade)
            local rel, dy, dist2D = worldToRadar(worldPos)
            local clipped = false
            if isCircle then
                if rel.Magnitude > (radius - 5) then
                    clipped = true
                    rel = rel.Unit * (radius - 5)
                end
            else
                if math.abs(rel.X) > (radius - 5) or math.abs(rel.Y) > (radius - 5) then
                    clipped = true
                    rel = Vector2.new(math.clamp(rel.X, -radius + 5, radius - 5), math.clamp(rel.Y, -radius + 5, radius - 5))
                end
            end

            if clipped then
                if Config.Radar.EdgeArrows and edgeIdx < 20 then
                    edgeIdx = edgeIdx + 1
                    local ea = R.EdgeArrows[edgeIdx]
                    if not ea then
                        ea = newDrawing("Triangle", { Visible = false, Filled = true })
                        R.EdgeArrows[edgeIdx] = ea
                    end
                    if ea then
                        local dir = rel.Unit
                        local perp = Vector2.new(-dir.Y, dir.X)
                        local ep = center + rel
                        ea.PointA = ep + dir * 4
                        ea.PointB = ep - dir * 4 + perp * 3.5
                        ea.PointC = ep - dir * 4 - perp * 3.5
                        ea.Color = col
                        ea.Transparency = Config.Radar.Opacity
                        ea.Visible = true
                    end
                end
                return
            end

            entityCount = entityCount + 1
            if dotIdx >= 64 then return end
            dotIdx = dotIdx + 1
            local slot = getDotSlot(dotIdx)
            if not slot then return end
            local dp = center + rel
            local dotR = math.clamp(Config.Radar.DotMinSize + (1 - math.clamp(dist2D / Config.Radar.Range, 0, 1)) * (Config.Radar.DotMaxSize - Config.Radar.DotMinSize), 2, 10)
            if slot.Dot then
                slot.Dot.Position = dp
                slot.Dot.Radius = dotR
                slot.Dot.Color = col
                slot.Dot.Transparency = Config.Radar.Opacity
                slot.Dot.Visible = true
            end

            if isGrenade and Config.Radar.Filters.GrenadeDangerRings then
                if not slot.Ring then
                    slot.Ring = newDrawing("Circle", { Visible = false, Filled = false, NumSides = 24, Thickness = 1.2 })
                end
                if slot.Ring then
                    slot.Ring.Position = dp
                    slot.Ring.Radius = math.max(Config.World.GrenadeWarningRadius * scale, 6)
                    slot.Ring.Color = Config.Radar.Colors.Grenade
                    slot.Ring.Transparency = 0.6 * Config.Radar.Opacity
                    slot.Ring.Visible = true
                end
            elseif slot.Ring then
                slot.Ring.Visible = false
            end

            local txtParts = {}
            if Config.Radar.HeightIndicator and math.abs(dy) > 8 then
                table.insert(txtParts, dy > 0 and "^" or "v")
            end
            if Config.Radar.DotDistanceLabels then
                table.insert(txtParts, string.format("%dm", math.floor(dist2D)))
            end
            if labelStr and Config.Radar.Colors.LootLabels then
                table.insert(txtParts, labelStr)
            end
            if #txtParts > 0 then
                if slot.Label then
                    slot.Label.Text = table.concat(txtParts, " ")
                    slot.Label.Position = dp + Vector2.new(0, dotR + 2)
                    slot.Label.Color = col
                    slot.Label.Transparency = Config.Radar.Opacity
                    slot.Label.Visible = true
                end
            elseif slot.Label then
                slot.Label.Visible = false
            end
        end

        if Config.Radar.Filters.Players then
            for plr, data in pairs(Runtime.PlayerCache) do
                if data.Root and data.Root.Parent then
                    local dead = GameState.IsDead(data.Humanoid)
                    local col = dead and Config.Radar.Colors.Dead or (data.IsMate and Config.Radar.Colors.Ally or Config.Radar.Colors.Enemy)
                    plotContact(data.Root.Position, col, nil, false)
                end
            end
        end

        local rangeSq = (Config.Radar.Range * 1.35) ^ 2
        for inst, info in pairs(Runtime.WorldCache) do
            if inst.Parent and info.Part and info.Part.Parent then
                local diff = info.Part.Position - originPos
                if (diff.X * diff.X + diff.Z * diff.Z) <= rangeSq or Config.Radar.EdgeArrows then
                    if info.Category == "Grenade" and Config.Radar.Filters.Grenades then
                        plotContact(info.Part.Position, Config.Radar.Colors.Grenade, "!", true)
                    elseif info.Category == "Vehicles" and Config.Radar.Filters.Vehicles then
                        plotContact(info.Part.Position, Config.Radar.Colors.Vehicle, nil, false)
                    elseif info.Category == "Containers" and Config.Radar.Filters.Containers then
                        plotContact(info.Part.Position, Config.Radar.Colors.Container, info.Name, false)
                    elseif info.Category == "Safes" and Config.Radar.Filters.Safes then
                        plotContact(info.Part.Position, Config.Radar.Colors.Safe, "SAFE", false)
                    elseif info.Category == "Cash" and Config.Radar.Filters.Cash then
                        plotContact(info.Part.Position, Config.Radar.Colors.Cash, "$", false)
                    elseif info.Category == "Ground Loot" and Config.Radar.Filters.Weapons and info.WeaponCat and Config.Radar.WeaponCategories[info.WeaponCat] then
                        plotContact(info.Part.Position, Config.Radar.Colors.Weapon, info.WeaponCat, false)
                    end
                end
            end
        end

        for i = dotIdx + 1, #R.Dots do
            local slot = R.Dots[i]
            if slot then
                if slot.Dot and slot.Dot.Visible then slot.Dot.Visible = false end
                if slot.Label and slot.Label.Visible then slot.Label.Visible = false end
                if slot.Ring and slot.Ring.Visible then slot.Ring.Visible = false end
            end
        end
        for i = edgeIdx + 1, #R.EdgeArrows do
            local ea = R.EdgeArrows[i]
            if ea and ea.Visible then ea.Visible = false end
        end

        if R.Count then
            if Config.Radar.EntityCount then
                R.Count.Text = string.format("Contacts: %d", entityCount)
                R.Count.Position = Vector2.new(ox + 4, oy + sz + 4)
                R.Count.Visible = true
            else
                R.Count.Visible = false
            end
        end
    end
end

-- ============================================================================
-- 10. CROSSHAIR, HUD, SAFE MOVEMENT & PERFORMANCE
-- ============================================================================
local MiscEngine = {}
do
    for i = 1, 4 do
        Runtime.Drawings.Crosshair[i] = newDrawing("Line", { Visible = false })
        Runtime.Drawings.HitMarker[i] = newDrawing("Line", { Visible = false, Thickness = 1.8 })
    end
    Runtime.Drawings.CrosshairCircle = newDrawing("Circle", { Visible = false, Filled = false, NumSides = 36 })
    Runtime.Drawings.FOV = newDrawing("Circle", { Visible = false, Filled = false, NumSides = 72, Thickness = 1.4 })
    Runtime.Drawings.AimPoint = newDrawing("Circle", { Visible = false, Filled = true, Radius = 3.5, Color = Color3.fromRGB(255, 224, 96) })
    Runtime.Drawings.Watermark = newDrawing("Text", { Visible = false, Size = 13, Outline = true })
    Runtime.Drawings.StatusBarBg = newDrawing("Square", { Visible = false, Filled = true, Transparency = 0.72 })
    Runtime.Drawings.StatusBarText = newDrawing("Text", { Visible = false, Size = 12, Center = true, Outline = true })
    Runtime.Drawings.LocalHudBg = newDrawing("Square", { Visible = false, Filled = true, Transparency = 0.72 })
    Runtime.Drawings.LocalHudText = newDrawing("Text", { Visible = false, Size = 12, Outline = true })

    function MiscEngine.UpdateHUD()
        local vp = Camera.ViewportSize
        local center = vp * 0.5
        local panic = Config.Misc.PanicMode

        -- FPS calculation
        Runtime.FpsFrames = Runtime.FpsFrames + 1
        local now = os.clock()
        if (now - Runtime.FpsClock) >= 0.5 then
            Runtime.FpsValue = math.floor(Runtime.FpsFrames / (now - Runtime.FpsClock) + 0.5)
            Runtime.FpsFrames = 0
            Runtime.FpsClock = now
        end

        -- FOV Circle & Aim Point
        if Runtime.Drawings.FOV then
            Runtime.Drawings.FOV.Position = center
            Runtime.Drawings.FOV.Radius = Config.Aimbot.FOVRadius
            Runtime.Drawings.FOV.Color = Config.Aimbot.FOVColor
            Runtime.Drawings.FOV.Visible = not panic and Config.Aimbot.Enabled and Config.Aimbot.DrawFOV
        end
        if Runtime.Drawings.AimPoint then
            if not panic and Config.Aimbot.Enabled and Config.Aimbot.ShowAimPoint and Runtime.CurrentAimPoint then
                local sp, vis = Camera:WorldToViewportPoint(Runtime.CurrentAimPoint)
                Runtime.Drawings.AimPoint.Position = Vector2.new(sp.X, sp.Y)
                Runtime.Drawings.AimPoint.Visible = vis and sp.Z > 0
            else
                Runtime.Drawings.AimPoint.Visible = false
            end
        end

        -- Custom Crosshair
        local showCh = not panic and Config.Misc.CustomCrosshair
        local style = Config.Misc.CrosshairStyle
        local sz, gap, thick, col = Config.Misc.CrosshairSize, Config.Misc.CrosshairGap, Config.Misc.CrosshairThickness, Config.Misc.CrosshairColor
        local showLines = showCh and (style == "Cross" or style == "Cross+Dot")
        local pts = {
            { Vector2.new(center.X - gap - sz, center.Y), Vector2.new(center.X - gap, center.Y) },
            { Vector2.new(center.X + gap, center.Y), Vector2.new(center.X + gap + sz, center.Y) },
            { Vector2.new(center.X, center.Y - gap - sz), Vector2.new(center.X, center.Y - gap) },
            { Vector2.new(center.X, center.Y + gap), Vector2.new(center.X, center.Y + gap + sz) },
        }
        for i = 1, 4 do
            local l = Runtime.Drawings.Crosshair[i]
            if l then
                l.From, l.To, l.Color, l.Thickness, l.Visible = pts[i][1], pts[i][2], col, thick, showLines
            end
        end
        if Runtime.Drawings.CrosshairCircle then
            local showCirc = showCh and (style == "Circle" or style == "Dot" or style == "Cross+Dot")
            Runtime.Drawings.CrosshairCircle.Position = center
            Runtime.Drawings.CrosshairCircle.Radius = (style == "Circle") and sz or 2.2
            Runtime.Drawings.CrosshairCircle.Filled = (style == "Dot" or style == "Cross+Dot")
            Runtime.Drawings.CrosshairCircle.Color = col
            Runtime.Drawings.CrosshairCircle.Thickness = thick
            Runtime.Drawings.CrosshairCircle.Visible = showCirc
        end

        -- Hit Marker
        local showHM = not panic and Config.Misc.HitMarker and (now < Runtime.HitMarkerUntil)
        local hmPts = {
            { Vector2.new(center.X - 9, center.Y - 9), Vector2.new(center.X - 3, center.Y - 3) },
            { Vector2.new(center.X + 3, center.Y - 3), Vector2.new(center.X + 9, center.Y - 9) },
            { Vector2.new(center.X - 9, center.Y + 9), Vector2.new(center.X - 3, center.Y + 3) },
            { Vector2.new(center.X + 3, center.Y + 3), Vector2.new(center.X + 9, center.Y + 9) },
        }
        for i = 1, 4 do
            local l = Runtime.Drawings.HitMarker[i]
            if l then
                l.From, l.To, l.Color, l.Visible = hmPts[i][1], hmPts[i][2], Config.Misc.HitMarkerColor, showHM
            end
        end

        -- Watermark (Four Corners)
        if Runtime.Drawings.Watermark then
            if not panic and Config.Misc.Watermark then
                local wp = Config.Misc.WatermarkPosition
                local txt = string.format("k1ngcheef's vault  |  Rob Raid  |  %s", Env.Executor)
                local wx = (wp == "Top Right" or wp == "Bottom Right") and (vp.X - 270) or 16
                local wy = (wp == "Bottom Left" or wp == "Bottom Right") and (vp.Y - 38) or 14
                Runtime.Drawings.Watermark.Text = txt
                Runtime.Drawings.Watermark.Position = Vector2.new(wx, wy)
                Runtime.Drawings.Watermark.Color = Config.UI.Theme.AccentBright
                Runtime.Drawings.Watermark.Visible = true
            else
                Runtime.Drawings.Watermark.Visible = false
            end
        end

        -- Status Bar & Local HUD (throttled to 5Hz so we don't rebuild strings/write drawings every frame)
        if (now - Runtime.LastHudTick) >= 0.2 then
            Runtime.LastHudTick = now

            if Runtime.Drawings.StatusBarBg and Runtime.Drawings.StatusBarText then
                if not panic and Config.Misc.StatusBar ~= "Off" then
                    local sbParts = { "k1ngcheef's vault" }
                    if Config.Misc.FPSCounter then table.insert(sbParts, string.format("FPS: %d", Runtime.FpsValue)) end
                    if Config.Misc.KillCounter then table.insert(sbParts, string.format("Kills: %d", Runtime.Kills)) end
                    if Config.Misc.SessionTimer then
                        local elapsed = math.floor(now - Runtime.StartTime)
                        table.insert(sbParts, string.format("%02d:%02d", math.floor(elapsed / 60), elapsed % 60))
                    end
                    table.insert(sbParts, "Backend: " .. Config.Misc.MemoryBackend)
                    local by = (Config.Misc.StatusBar == "Top") and 0 or (vp.Y - 22)
                    Runtime.Drawings.StatusBarBg.Position = Vector2.new(0, by)
                    Runtime.Drawings.StatusBarBg.Size = Vector2.new(vp.X, 22)
                    Runtime.Drawings.StatusBarBg.Color = Config.UI.Theme.Header
                    Runtime.Drawings.StatusBarBg.Visible = true
                    Runtime.Drawings.StatusBarText.Text = table.concat(sbParts, "   |   ")
                    Runtime.Drawings.StatusBarText.Position = Vector2.new(vp.X * 0.5, by + 4)
                    Runtime.Drawings.StatusBarText.Color = Config.UI.Theme.Text
                    Runtime.Drawings.StatusBarText.Visible = true
                else
                    if Runtime.Drawings.StatusBarBg.Visible then Runtime.Drawings.StatusBarBg.Visible = false end
                    if Runtime.Drawings.StatusBarText.Visible then Runtime.Drawings.StatusBarText.Visible = false end
                end
            end

            if Runtime.Drawings.LocalHudBg and Runtime.Drawings.LocalHudText then
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not panic and Config.Misc.LocalHUD and hum then
                    local flags = GameState.GetPlayerFlags(LocalPlayer, char, hum)
                    local armor = LocalPlayer:GetAttribute("Armor") or char:GetAttribute("Armor") or 0
                    local st = flags.Hidden and L("HiddenBadge") or (flags.SeatVehicle or "ACTIVE")
                    local txt = string.format("HP: %d/%d  |  ARMOR: %d  |  %s", math.floor(hum.Health), math.floor(hum.MaxHealth), tonumber(armor) or 0, st)
                    Runtime.Drawings.LocalHudBg.Position = Vector2.new(16, vp.Y - 64)
                    Runtime.Drawings.LocalHudBg.Size = Vector2.new(255, 24)
                    Runtime.Drawings.LocalHudBg.Color = Config.UI.Theme.Card
                    Runtime.Drawings.LocalHudBg.Visible = true
                    Runtime.Drawings.LocalHudText.Text = txt
                    Runtime.Drawings.LocalHudText.Position = Vector2.new(24, vp.Y - 59)
                    Runtime.Drawings.LocalHudText.Color = Config.UI.Theme.Good
                    Runtime.Drawings.LocalHudText.Visible = true
                else
                    if Runtime.Drawings.LocalHudBg.Visible then Runtime.Drawings.LocalHudBg.Visible = false end
                    if Runtime.Drawings.LocalHudText.Visible then Runtime.Drawings.LocalHudText.Visible = false end
                end
            end
        end
    end

    local function clearVehicleFly()
        if Runtime.VehicleFlyBV then pcall(function() Runtime.VehicleFlyBV:Destroy() end); Runtime.VehicleFlyBV = nil end
        if Runtime.VehicleFlyBG then pcall(function() Runtime.VehicleFlyBG:Destroy() end); Runtime.VehicleFlyBG = nil end
        Runtime.VehicleFlyRoot = nil
        if next(Runtime.VehicleNoclipParts) ~= nil then
            for p in pairs(Runtime.VehicleNoclipParts) do
                if p and p.Parent then p.CanCollide = true end
            end
            table.clear(Runtime.VehicleNoclipParts)
        end
    end

    local function clearPlayerFly()
        if Runtime.PlayerFlyBV then pcall(function() Runtime.PlayerFlyBV:Destroy() end); Runtime.PlayerFlyBV = nil end
        if Runtime.PlayerFlyBG then pcall(function() Runtime.PlayerFlyBG:Destroy() end); Runtime.PlayerFlyBG = nil end
        if Runtime.PlayerFlyRoot then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then pcall(function() hum.PlatformStand = false end) end
            Runtime.PlayerFlyRoot = nil
        end
    end

    local function restoreNoclipParts()
        for p in pairs(Runtime.NoclipParts) do
            if p and p.Parent then p.CanCollide = true end
        end
        table.clear(Runtime.NoclipParts)
    end

    -- Camera follow watchdog: if the default camera was detached or flipped to Scriptable, the camera
    -- stays parked while the character walks off. Re-attach it to the live humanoid every frame.
    function MiscEngine.EnsureCameraFollow()
        if Runtime.Unloaded or Config.Misc.PanicMode then return end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 or not Camera then return end
        if Camera.CameraSubject ~= hum then
            pcall(function() Camera.CameraSubject = hum end)
        end
        if Camera.CameraType == Enum.CameraType.Scriptable then
            pcall(function() Camera.CameraType = Enum.CameraType.Custom end)
        end
    end

    -- Safe Anti-Ban Movement (Stepped for collision + Heartbeat for clamped physics)
    connect(RunService.Stepped, function()
        if Runtime.Unloaded or Config.Misc.PanicMode then
            clearVehicleFly()
            clearPlayerFly()
            restoreNoclipParts()
            return
        end
        local char = LocalPlayer.Character
        if not char then return end
        local flyNoclip = Config.Misc.PlayerFly and Runtime.BindStates.PlayerFly.Toggled and Config.Misc.PlayerFlyNoclip
        local noclipOn = (Config.Misc.Noclip and Runtime.BindStates.Noclip.Toggled) or flyNoclip
        if noclipOn then
            for _, p in ipairs(char:GetChildren()) do
                if p:IsA("BasePart") and p.CanCollide then
                    Runtime.NoclipParts[p] = true
                    p.CanCollide = false
                end
            end
        elseif next(Runtime.NoclipParts) ~= nil then
            restoreNoclipParts()
        end

        -- Vehicle Noclip while flying
        local hum = char:FindFirstChildOfClass("Humanoid")
        local seat = hum and hum.SeatPart
        local vFlyOn = Config.Misc.VehicleFly and Runtime.BindStates.VehicleFly.Toggled and seat
        if vFlyOn and Config.Misc.VehicleFlyNoclip then
            local vehModel = seat:FindFirstAncestorOfClass("Model")
            if vehModel then
                for _, p in ipairs(vehModel:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then
                        Runtime.VehicleNoclipParts[p] = true
                        p.CanCollide = false
                    end
                end
            end
        elseif next(Runtime.VehicleNoclipParts) ~= nil then
            for p in pairs(Runtime.VehicleNoclipParts) do
                if p and p.Parent then p.CanCollide = true end
            end
            table.clear(Runtime.VehicleNoclipParts)
        end
    end)

    function MiscEngine.UpdateMovement(dt)
        if Config.Misc.PanicMode then
            clearVehicleFly()
            clearPlayerFly()
            return
        end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root then
            clearVehicleFly()
            clearPlayerFly()
            return
        end

        -- Vehicle Fly
        local seat = hum.SeatPart
        local vFlyOn = Config.Misc.VehicleFly and Runtime.BindStates.VehicleFly.Toggled and seat and Camera
        if vFlyOn then
            local vRoot = seat.AssemblyRootPart or seat
            if Runtime.VehicleFlyRoot ~= vRoot or not Runtime.VehicleFlyBV or not Runtime.VehicleFlyBV.Parent then
                clearVehicleFly()
                Runtime.VehicleFlyRoot = vRoot
                local bv = Instance.new("BodyVelocity")
                bv.Name = "_KCV_VFlyBV"
                bv.MaxForce = Vector3.new(1e7, 1e7, 1e7)
                bv.P = 12500
                bv.Velocity = Vector3.zero
                bv.Parent = vRoot
                Runtime.VehicleFlyBV = bv

                local bg = Instance.new("BodyGyro")
                bg.Name = "_KCV_VFlyBG"
                bg.MaxTorque = Vector3.new(4e5, 4e5, 4e5)
                bg.P = 3000
                bg.D = 350
                bg.CFrame = vRoot.CFrame
                bg.Parent = vRoot
                Runtime.VehicleFlyBG = bg
            end

            local move = Vector3.zero
            local cf = Camera.CFrame
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cf.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cf.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cf.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cf.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
                move = move + Vector3.yAxis
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
                move = move - Vector3.yAxis
            end

            local vel = (move.Magnitude > 0.01) and (move.Unit * Config.Misc.VehicleFlySpeed) or Vector3.zero
            Runtime.VehicleFlyBV.Velocity = vel
            Runtime.VehicleFlyBG.CFrame = CFrame.lookAt(vRoot.Position, vRoot.Position + cf.LookVector)
            vRoot.AssemblyAngularVelocity = Vector3.zero
        elseif Runtime.VehicleFlyBV or Runtime.VehicleFlyBG then
            clearVehicleFly()
        end

        -- Player Fly (noclip flight on the local character)
        local flyOn = Config.Misc.PlayerFly and Runtime.BindStates.PlayerFly.Toggled and hum.Health > 0
        if flyOn then
            if Runtime.PlayerFlyRoot ~= root or not Runtime.PlayerFlyBV or not Runtime.PlayerFlyBV.Parent then
                clearPlayerFly()
                Runtime.PlayerFlyRoot = root

                local bv = Instance.new("BodyVelocity")
                bv.Name = "_KCV_PFlyBV"
                bv.MaxForce = Vector3.new(1e7, 1e7, 1e7)
                bv.P = 12500
                bv.Velocity = Vector3.zero
                bv.Parent = root
                Runtime.PlayerFlyBV = bv

                local bg = Instance.new("BodyGyro")
                bg.Name = "_KCV_PFlyBG"
                bg.MaxTorque = Vector3.new(4e5, 4e5, 4e5)
                bg.P = 3000
                bg.D = 350
                bg.CFrame = root.CFrame
                bg.Parent = root
                Runtime.PlayerFlyBG = bg
            end

            hum.PlatformStand = true
            local cf = Camera and Camera.CFrame or root.CFrame
            local move = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cf.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cf.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cf.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cf.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
                move = move + Vector3.yAxis
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
                move = move - Vector3.yAxis
            end

            local vel = (move.Magnitude > 0.01) and (move.Unit * Config.Misc.PlayerFlySpeed) or Vector3.zero
            Runtime.PlayerFlyBV.Velocity = vel
            local flatLook = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
            if flatLook.Magnitude > 0.01 then
                Runtime.PlayerFlyBG.CFrame = CFrame.lookAt(root.Position, root.Position + flatLook.Unit)
            end
            root.AssemblyAngularVelocity = Vector3.zero
        elseif Runtime.PlayerFlyBV or Runtime.PlayerFlyBG then
            clearPlayerFly()
        end

        -- Safe Speed: gentle CFrame micro-step when moving (clamped well below anti-cheat teleport delta)
        if not flyOn and Config.Misc.SafeSpeed and hum.MoveDirection.Magnitude > 0.05 then
            local targetSpeed = math.clamp(Config.Misc.SafeSpeedValue, 16, 26)
            local extra = math.max(0, targetSpeed - hum.WalkSpeed)
            if extra > 0 then
                root.CFrame = root.CFrame + (hum.MoveDirection * (extra * dt))
            end
        end

        -- Bunny Hop
        if not flyOn and Config.Misc.BunnyHop and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            if hum.FloorMaterial ~= Enum.Material.Air then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end

        -- Safe High Jump
        if Config.Misc.SafeHighJump then
            hum.UseJumpPower = true
            hum.JumpPower = math.clamp(Config.Misc.SafeJumpPower, 50, 68)
        end

        -- No Fall Damage (soften downward velocity before impact)
        if Config.Misc.NoFallDamage then
            local vel = root.AssemblyLinearVelocity
            if vel.Y < -52 then
                root.AssemblyLinearVelocity = Vector3.new(vel.X, -48, vel.Z)
            end
        end

        -- Infinite Stamina (local attribute reset)
        if Config.Misc.InfiniteStamina then
            if LocalPlayer:GetAttribute("Stamina") ~= nil then LocalPlayer:SetAttribute("Stamina", 100) end
            if char:GetAttribute("Stamina") ~= nil then char:SetAttribute("Stamina", 100) end
            local stVal = char:FindFirstChild("Stamina") or LocalPlayer:FindFirstChild("Stamina")
            if stVal and stVal:IsA("NumberValue") then stVal.Value = 100 end
        end

        -- Instant / Auto Interact via Potassium fireproximityprompt (throttled to 0.15s)
        local now = os.clock()
        if (Config.Misc.InstantInteract or Config.Misc.AutoInteractCash) and Env.FirePrompt and (now - Runtime.LastInteractTick) >= 0.15 then
            Runtime.LastInteractTick = now
            local myPos = root.Position
            for inst, info in pairs(Runtime.WorldCache) do
                if inst.Parent and info.Part then
                    local d = info.Part.Position - myPos
                    if (d.X * d.X + d.Y * d.Y + d.Z * d.Z) <= 196 then
                        if Config.Misc.AutoInteractCash and (info.Category == "Cash" or info.Category == "Ground Loot") then
                            local prompt = inst:FindFirstChildWhichIsA("ProximityPrompt", true)
                            if prompt and prompt.Enabled then pcall(Env.FirePrompt, prompt) end
                        elseif Config.Misc.InstantInteract then
                            local prompt = inst:FindFirstChildWhichIsA("ProximityPrompt", true)
                            if prompt and prompt.HoldDuration > 0 then prompt.HoldDuration = 0 end
                        end
                    end
                end
            end
        end
    end
end

-- ============================================================================
-- 11. CLEAN VAULT UI BUILDER ("k1ngcheef's vault")
-- ============================================================================
local GuiRoot
local MainFrame
local RoomListContainer
local FriendsListContainer
local BuildUI = function()
    local targetParent = (Config.Misc.StreamProof and Env.GetHui and Env.GetHui()) or CoreGui
    GuiRoot = Instance.new("ScreenGui")
    GuiRoot.Name = "k1ngcheefs_vault_robraid"
    GuiRoot.ResetOnSpawn = false
    GuiRoot.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local ok = pcall(function() GuiRoot.Parent = targetParent end)
    if not ok then GuiRoot.Parent = LocalPlayer:WaitForChild("PlayerGui") end

    local T = Config.UI.Theme
    local function mkCorner(obj, r)
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 5); c.Parent = obj; return c
    end
    local function mkStroke(obj, col, th)
        local s = Instance.new("UIStroke"); s.Color = col or T.Border; s.Thickness = th or 1; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = obj
        table.insert(Runtime.ThemeUpdaters, function() s.Color = Config.UI.Theme.Border end)
        return s
    end
    local function tween(obj, props, dur)
        TweenService:Create(obj, TweenInfo.new(dur or 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end
    local function nextOrder(p)
        local n = (p:GetAttribute("_O") or 0) + 1
        p:SetAttribute("_O", n)
        return n
    end

    -- Notification Stack
    local NotifyHolder = Instance.new("Frame")
    NotifyHolder.Size = UDim2.new(0, 290, 0, 320)
    NotifyHolder.Position = UDim2.new(1, -304, 1, -340)
    NotifyHolder.BackgroundTransparency = 1
    NotifyHolder.Parent = GuiRoot
    local nl = Instance.new("UIListLayout"); nl.VerticalAlignment = Enum.VerticalAlignment.Bottom; nl.Padding = UDim.new(0, 6); nl.Parent = NotifyHolder

    Runtime.NotifyFn = function(title, msg, dur)
        local toast = Instance.new("Frame")
        toast.Size = UDim2.new(1, 0, 0, 48)
        toast.BackgroundColor3 = Config.UI.Theme.Card
        toast.BorderSizePixel = 0
        toast.Parent = NotifyHolder
        mkCorner(toast, 5); mkStroke(toast)

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(0, 3, 1, 0)
        bar.BackgroundColor3 = Config.UI.Theme.Accent
        bar.BorderSizePixel = 0
        bar.Parent = toast
        mkCorner(bar, 2)

        local t1 = Instance.new("TextLabel")
        t1.Size = UDim2.new(1, -14, 0, 18); t1.Position = UDim2.new(0, 10, 0, 5)
        t1.BackgroundTransparency = 1; t1.Font = Enum.Font.GothamBold; t1.TextSize = 11
        t1.TextColor3 = Config.UI.Theme.AccentBright; t1.TextXAlignment = Enum.TextXAlignment.Left; t1.Text = title; t1.Parent = toast

        local t2 = Instance.new("TextLabel")
        t2.Size = UDim2.new(1, -14, 0, 18); t2.Position = UDim2.new(0, 10, 0, 23)
        t2.BackgroundTransparency = 1; t2.Font = Enum.Font.Gotham; t2.TextSize = 11
        t2.TextColor3 = Config.UI.Theme.Text; t2.TextXAlignment = Enum.TextXAlignment.Left; t2.Text = msg; t2.Parent = toast

        task.delay(dur or 3, function()
            if toast and toast.Parent then toast:Destroy() end
        end)
    end

    -- Main Vault Window
    MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 760, 0, 515)
    MainFrame.Position = UDim2.new(0.5, -380, 0.5, -258)
    MainFrame.BackgroundColor3 = T.Bg
    MainFrame.BorderSizePixel = 0
    MainFrame.Active = true
    MainFrame.Draggable = true
    MainFrame.Visible = Config.UI.Open
    MainFrame.Parent = GuiRoot
    mkCorner(MainFrame, 7)
    mkStroke(MainFrame)
    table.insert(Runtime.ThemeUpdaters, function() MainFrame.BackgroundColor3 = Config.UI.Theme.Bg end)

    -- Sidebar
    local Sidebar = Instance.new("Frame")
    Sidebar.Size = UDim2.new(0, 154, 1, 0)
    Sidebar.BackgroundColor3 = T.Sidebar
    Sidebar.BorderSizePixel = 0
    Sidebar.Parent = MainFrame
    mkCorner(Sidebar, 7)
    table.insert(Runtime.ThemeUpdaters, function() Sidebar.BackgroundColor3 = Config.UI.Theme.Sidebar end)

    local Brand = Instance.new("TextLabel")
    Brand.Size = UDim2.new(1, -16, 0, 22); Brand.Position = UDim2.new(0, 12, 0, 14)
    Brand.BackgroundTransparency = 1; Brand.Font = Enum.Font.GothamBlack; Brand.TextSize = 13
    Brand.TextColor3 = T.AccentBright; Brand.TextXAlignment = Enum.TextXAlignment.Left
    Brand.Text = "k1ngcheef's vault"; Brand.Parent = Sidebar
    table.insert(Runtime.ThemeUpdaters, function() Brand.TextColor3 = Config.UI.Theme.AccentBright end)

    local SubBrand = Instance.new("TextLabel")
    SubBrand.Size = UDim2.new(1, -16, 0, 14); SubBrand.Position = UDim2.new(0, 12, 0, 34)
    SubBrand.BackgroundTransparency = 1; SubBrand.Font = Enum.Font.Code; SubBrand.TextSize = 10
    SubBrand.TextColor3 = T.SubText; SubBrand.TextXAlignment = Enum.TextXAlignment.Left
    SubBrand.Text = "ROB RAID  |  " .. Env.Executor; SubBrand.Parent = Sidebar

    local TabHolder = Instance.new("Frame")
    TabHolder.Size = UDim2.new(1, -16, 1, -92); TabHolder.Position = UDim2.new(0, 8, 0, 60)
    TabHolder.BackgroundTransparency = 1; TabHolder.Parent = Sidebar
    local tl = Instance.new("UIListLayout"); tl.SortOrder = Enum.SortOrder.LayoutOrder; tl.Padding = UDim.new(0, 4); tl.Parent = TabHolder

    -- Top Bar + Content Area
    local TopBar = Instance.new("Frame")
    TopBar.Size = UDim2.new(1, -154, 0, 42); TopBar.Position = UDim2.new(0, 154, 0, 0)
    TopBar.BackgroundColor3 = T.Header; TopBar.BorderSizePixel = 0; TopBar.Parent = MainFrame
    mkCorner(TopBar, 7)
    table.insert(Runtime.ThemeUpdaters, function() TopBar.BackgroundColor3 = Config.UI.Theme.Header end)

    local TopTitle = Instance.new("TextLabel")
    TopTitle.Size = UDim2.new(0.6, 0, 1, 0); TopTitle.Position = UDim2.new(0, 16, 0, 0)
    TopTitle.BackgroundTransparency = 1; TopTitle.Font = Enum.Font.GothamBold; TopTitle.TextSize = 13
    TopTitle.TextColor3 = T.Text; TopTitle.TextXAlignment = Enum.TextXAlignment.Left; TopTitle.Text = "Aimbot"; TopTitle.Parent = TopBar
    table.insert(Runtime.ThemeUpdaters, function() TopTitle.TextColor3 = Config.UI.Theme.Text end)

    local TopRightBadge = Instance.new("TextLabel")
    TopRightBadge.Size = UDim2.new(0, 190, 0, 22); TopRightBadge.Position = UDim2.new(1, -202, 0.5, -11)
    TopRightBadge.BackgroundColor3 = T.Card; TopRightBadge.Font = Enum.Font.Code; TopRightBadge.TextSize = 10
    TopRightBadge.TextColor3 = T.Good; TopRightBadge.Text = "POTASSIUM UNC READY"; TopRightBadge.Parent = TopBar
    mkCorner(TopRightBadge, 4); mkStroke(TopRightBadge)

    local PageArea = Instance.new("Frame")
    PageArea.Size = UDim2.new(1, -170, 1, -54); PageArea.Position = UDim2.new(0, 162, 0, 48)
    PageArea.BackgroundTransparency = 1; PageArea.Parent = MainFrame

    -- Shared Inline Color Picker Modal
    local ColorModal = Instance.new("Frame")
    ColorModal.Size = UDim2.new(0, 210, 0, 145)
    ColorModal.Position = UDim2.new(0.5, -105, 0.5, -72)
    ColorModal.BackgroundColor3 = T.Card
    ColorModal.BorderSizePixel = 0
    ColorModal.ZIndex = 30
    ColorModal.Visible = false
    ColorModal.Parent = MainFrame
    mkCorner(ColorModal, 6); mkStroke(ColorModal)
    local cmTargetTbl, cmTargetKey, cmCallback = nil, nil, nil
    local cmPreview = Instance.new("Frame")
    cmPreview.Size = UDim2.new(1, -20, 0, 18); cmPreview.Position = UDim2.new(0, 10, 0, 10)
    cmPreview.ZIndex = 31; cmPreview.BorderSizePixel = 0; cmPreview.Parent = ColorModal; mkCorner(cmPreview, 4)
    local cmSwatches = {
        Color3.fromRGB(224, 62, 82), Color3.fromRGB(246, 146, 58), Color3.fromRGB(244, 198, 72),
        Color3.fromRGB(78, 214, 138), Color3.fromRGB(68, 172, 248), Color3.fromRGB(186, 118, 246),
        Color3.fromRGB(240, 242, 248), Color3.fromRGB(140, 146, 160),
    }
    local swRow = Instance.new("Frame")
    swRow.Size = UDim2.new(1, -20, 0, 22); swRow.Position = UDim2.new(0, 10, 0, 34); swRow.BackgroundTransparency = 1; swRow.ZIndex = 31; swRow.Parent = ColorModal
    local swl = Instance.new("UIListLayout"); swl.FillDirection = Enum.FillDirection.Horizontal; swl.Padding = UDim.new(0, 4); swl.Parent = swRow
    for _, sc in ipairs(cmSwatches) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 20, 0, 20); b.BackgroundColor3 = sc; b.Text = ""; b.ZIndex = 32; b.Parent = swRow; mkCorner(b, 3)
        b.MouseButton1Click:Connect(function()
            if cmTargetTbl and cmTargetKey then
                cmTargetTbl[cmTargetKey] = sc
                cmPreview.BackgroundColor3 = sc
                if cmCallback then cmCallback(sc) end
                for _, fn in ipairs(Runtime.UIRefreshers) do pcall(fn) end
                for _, fn in ipairs(Runtime.ThemeUpdaters) do pcall(fn) end
            end
        end)
    end
    local cmHex = Instance.new("TextBox")
    cmHex.Size = UDim2.new(1, -20, 0, 22); cmHex.Position = UDim2.new(0, 10, 0, 68)
    cmHex.BackgroundColor3 = T.Element; cmHex.Font = Enum.Font.Code; cmHex.TextSize = 11
    cmHex.TextColor3 = T.Text; cmHex.PlaceholderText = "#RRGGBB"; cmHex.Text = ""; cmHex.ZIndex = 31; cmHex.Parent = ColorModal; mkCorner(cmHex, 4)
    cmHex.FocusLost:Connect(function()
        local hex = cmHex.Text:gsub("#", ""):gsub("%s+", "")
        if #hex == 6 and cmTargetTbl and cmTargetKey then
            local r = tonumber(hex:sub(1, 2), 16)
            local g = tonumber(hex:sub(3, 4), 16)
            local b = tonumber(hex:sub(5, 6), 16)
            if r and g and b then
                local col = Color3.fromRGB(r, g, b)
                cmTargetTbl[cmTargetKey] = col
                cmPreview.BackgroundColor3 = col
                if cmCallback then cmCallback(col) end
                for _, fn in ipairs(Runtime.UIRefreshers) do pcall(fn) end
                for _, fn in ipairs(Runtime.ThemeUpdaters) do pcall(fn) end
            end
        end
    end)

    local cmClose = Instance.new("TextButton")
    cmClose.Size = UDim2.new(1, -20, 0, 24); cmClose.Position = UDim2.new(0, 10, 1, -32)
    cmClose.BackgroundColor3 = T.Element; cmClose.Font = Enum.Font.GothamBold; cmClose.TextSize = 11
    cmClose.TextColor3 = T.Text; cmClose.Text = "Close"; cmClose.ZIndex = 31; cmClose.Parent = ColorModal; mkCorner(cmClose, 4)
    cmClose.MouseButton1Click:Connect(function() ColorModal.Visible = false end)

    -- Tab & Control Constructors
    local Tabs, ActiveTab = {}, nil
    local function addTab(nameKey, fallbackName)
        local btn = Instance.new("TextButton")
        btn.LayoutOrder = nextOrder(TabHolder)
        btn.Size = UDim2.new(1, 0, 0, 32)
        btn.BackgroundColor3 = T.Card
        btn.BackgroundTransparency = 1
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 11
        btn.TextColor3 = T.SubText
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.Text = "   " .. fallbackName
        btn.AutoButtonColor = false
        btn.Parent = TabHolder
        mkCorner(btn, 5)

        table.insert(Runtime.UIRefreshers, function()
            btn.Text = "   " .. L(nameKey)
            if ActiveTab == fallbackName then TopTitle.Text = L(nameKey) end
        end)

        local page = Instance.new("Frame")
        page.Size = UDim2.new(1, 0, 1, 0); page.BackgroundTransparency = 1; page.Visible = false; page.Parent = PageArea

        local cols = {}
        for c = 1, 2 do
            local col = Instance.new("ScrollingFrame")
            col.Size = UDim2.new(0.492, 0, 1, 0)
            col.Position = UDim2.new((c - 1) * 0.508, 0, 0, 0)
            col.BackgroundTransparency = 1
            col.ScrollBarThickness = 2
            col.ScrollBarImageColor3 = T.Accent
            col.CanvasSize = UDim2.new(0, 0, 0, 0)
            col.AutomaticCanvasSize = Enum.AutomaticSize.Y
            col.Parent = page
            local ll = Instance.new("UIListLayout"); ll.SortOrder = Enum.SortOrder.LayoutOrder; ll.Padding = UDim.new(0, 8); ll.Parent = col
            cols[c] = col
        end

        Tabs[fallbackName] = { Btn = btn, Page = page, Key = nameKey }
        btn.MouseButton1Click:Connect(function()
            ActiveTab = fallbackName
            TopTitle.Text = L(nameKey)
            for tName, tObj in pairs(Tabs) do
                local sel = (tName == fallbackName)
                tObj.Page.Visible = sel
                tween(tObj.Btn, {
                    BackgroundTransparency = sel and 0 or 1,
                    BackgroundColor3 = sel and Config.UI.Theme.Accent or Config.UI.Theme.Card,
                    TextColor3 = sel and Config.UI.Theme.Text or Config.UI.Theme.SubText,
                }, 0.12)
            end
        end)

        if not ActiveTab then
            ActiveTab = fallbackName
            page.Visible = true
            btn.BackgroundTransparency = 0
            btn.BackgroundColor3 = T.Accent
            btn.TextColor3 = T.Text
            TopTitle.Text = fallbackName
        end
        return cols
    end

    local function addCard(col, title)
        local card = Instance.new("Frame")
        card.LayoutOrder = nextOrder(col)
        card.Size = UDim2.new(1, -4, 0, 0)
        card.AutomaticSize = Enum.AutomaticSize.Y
        card.BackgroundColor3 = Config.UI.Theme.Card
        card.BorderSizePixel = 0
        card.Parent = col
        mkCorner(card, 5); mkStroke(card)
        table.insert(Runtime.ThemeUpdaters, function() card.BackgroundColor3 = Config.UI.Theme.Card end)

        local ll = Instance.new("UIListLayout"); ll.SortOrder = Enum.SortOrder.LayoutOrder; ll.Padding = UDim.new(0, 5); ll.Parent = card
        local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0, 8); pad.PaddingBottom = UDim.new(0, 9); pad.PaddingLeft = UDim.new(0, 10); pad.PaddingRight = UDim.new(0, 10); pad.Parent = card

        local hdr = Instance.new("TextLabel")
        hdr.LayoutOrder = nextOrder(card); hdr.Size = UDim2.new(1, 0, 0, 18); hdr.BackgroundTransparency = 1
        hdr.Font = Enum.Font.GothamBold; hdr.TextSize = 11; hdr.TextColor3 = Config.UI.Theme.AccentBright
        hdr.TextXAlignment = Enum.TextXAlignment.Left; hdr.Text = string.upper(title); hdr.Parent = card
        table.insert(Runtime.ThemeUpdaters, function() hdr.TextColor3 = Config.UI.Theme.AccentBright end)
        return card
    end

    local function addToggle(card, label, tblOrFn, key, onChange)
        local row = Instance.new("TextButton")
        row.LayoutOrder = nextOrder(card); row.Size = UDim2.new(1, 0, 0, 22); row.BackgroundTransparency = 1; row.Text = ""; row.AutoButtonColor = false; row.Parent = card

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -38, 1, 0); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11
        lbl.TextColor3 = Config.UI.Theme.SubText; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = label; lbl.Parent = row

        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(0, 30, 0, 15); pill.Position = UDim2.new(1, -30, 0.5, -7); pill.BorderSizePixel = 0; pill.Parent = row; mkCorner(pill, 8)
        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 11, 0, 11); knob.BorderSizePixel = 0; knob.BackgroundColor3 = Color3.new(1, 1, 1); knob.Parent = pill; mkCorner(knob, 6)

        local function getTbl() return type(tblOrFn) == "function" and tblOrFn() or tblOrFn end
        local function refresh()
            local t = getTbl()
            local on = t and t[key] == true
            tween(pill, { BackgroundColor3 = on and Config.UI.Theme.Accent or Config.UI.Theme.Element }, 0.1)
            tween(knob, { Position = on and UDim2.new(1, -13, 0.5, -5) or UDim2.new(0, 2, 0.5, -5) }, 0.1)
            lbl.TextColor3 = on and Config.UI.Theme.Text or Config.UI.Theme.SubText
        end
        table.insert(Runtime.UIRefreshers, refresh); refresh()

        row.MouseButton1Click:Connect(function()
            local t = getTbl()
            if not t then return end
            t[key] = not t[key]
            refresh()
            if onChange then pcall(onChange, t[key]) end
        end)
    end

    local function addSlider(card, label, tblOrFn, key, minV, maxV, step, suffix, onChange)
        local row = Instance.new("Frame")
        row.LayoutOrder = nextOrder(card); row.Size = UDim2.new(1, 0, 0, 24); row.BackgroundTransparency = 1; row.Parent = card

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.47, 0, 1, 0); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11
        lbl.TextColor3 = Config.UI.Theme.SubText; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = label; lbl.Parent = row

        local track = Instance.new("TextButton")
        track.Size = UDim2.new(0.51, 0, 0, 16); track.Position = UDim2.new(0.49, 0, 0.5, -8)
        track.BackgroundColor3 = Config.UI.Theme.Element; track.Text = ""; track.AutoButtonColor = false; track.Parent = row; mkCorner(track, 3)

        local fill = Instance.new("Frame"); fill.BorderSizePixel = 0; fill.BackgroundColor3 = Config.UI.Theme.Accent; fill.Parent = track; mkCorner(fill, 3)
        local valL = Instance.new("TextLabel"); valL.Size = UDim2.new(1, 0, 1, 0); valL.BackgroundTransparency = 1; valL.Font = Enum.Font.GothamBold; valL.TextSize = 10; valL.TextColor3 = Config.UI.Theme.Text; valL.Parent = track

        local function getTbl() return type(tblOrFn) == "function" and tblOrFn() or tblOrFn end
        local function refresh()
            local t = getTbl()
            local v = (t and t[key]) or minV
            fill.Size = UDim2.new(math.clamp((v - minV) / math.max(maxV - minV, 0.001), 0, 1), 0, 1, 0)
            fill.BackgroundColor3 = Config.UI.Theme.Accent
            valL.Text = tostring(v) .. (suffix or "")
        end
        table.insert(Runtime.UIRefreshers, refresh); refresh()

        local dragging = false
        local function applyX(x)
            local t = getTbl()
            if not t then return end
            local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            local raw = minV + (maxV - minV) * rel
            local st = step or 1
            local val = math.clamp(math.floor(raw / st + 0.5) * st, minV, maxV)
            if st < 1 then val = math.floor(val * 100 + 0.5) / 100 end
            t[key] = val
            refresh()
            if onChange then pcall(onChange, val) end
        end
        track.InputBegan:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; applyX(inp.Position.X) end end)
        connect(UserInputService.InputChanged, function(inp) if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then applyX(inp.Position.X) end end)
        connect(UserInputService.InputEnded, function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
    end

    local function addDropdown(card, label, tblOrFn, key, opts, onChange)
        local row = Instance.new("Frame")
        row.LayoutOrder = nextOrder(card); row.Size = UDim2.new(1, 0, 0, 24); row.BackgroundTransparency = 1; row.Parent = card

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.47, 0, 1, 0); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11
        lbl.TextColor3 = Config.UI.Theme.SubText; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = label; lbl.Parent = row

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.51, 0, 0, 20); btn.Position = UDim2.new(0.49, 0, 0.5, -10)
        btn.BackgroundColor3 = Config.UI.Theme.Element; btn.Font = Enum.Font.GothamSemibold; btn.TextSize = 10; btn.TextColor3 = Config.UI.Theme.Text
        btn.AutoButtonColor = false; btn.Parent = row; mkCorner(btn, 3); mkStroke(btn)

        local function getTbl() return type(tblOrFn) == "function" and tblOrFn() or tblOrFn end
        local function refresh()
            local t = getTbl()
            btn.Text = t and tostring(t[key]) or ""
            btn.BackgroundColor3 = Config.UI.Theme.Element
        end
        table.insert(Runtime.UIRefreshers, refresh); refresh()

        btn.MouseButton1Click:Connect(function()
            local t = getTbl()
            if not t then return end
            local idx = 1
            for i, v in ipairs(opts) do if v == t[key] then idx = i; break end end
            t[key] = opts[(idx % #opts) + 1]
            refresh()
            if onChange then pcall(onChange, t[key]) end
        end)
    end

    local function addColor(card, label, tblOrFn, key, onChange)
        local row = Instance.new("Frame")
        row.LayoutOrder = nextOrder(card); row.Size = UDim2.new(1, 0, 0, 22); row.BackgroundTransparency = 1; row.Parent = card

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -38, 1, 0); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11
        lbl.TextColor3 = Config.UI.Theme.SubText; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = label; lbl.Parent = row

        local sw = Instance.new("TextButton")
        sw.Size = UDim2.new(0, 30, 0, 16); sw.Position = UDim2.new(1, -30, 0.5, -8); sw.Text = ""; sw.AutoButtonColor = false; sw.Parent = row
        mkCorner(sw, 3); mkStroke(sw)

        local function getTbl() return type(tblOrFn) == "function" and tblOrFn() or tblOrFn end
        local function refresh()
            local t = getTbl()
            sw.BackgroundColor3 = (t and t[key]) or Color3.new(1, 1, 1)
        end
        table.insert(Runtime.UIRefreshers, refresh); refresh()

        sw.MouseButton1Click:Connect(function()
            cmTargetTbl = getTbl()
            cmTargetKey = key
            cmCallback = onChange
            cmPreview.BackgroundColor3 = cmTargetTbl[key]
            ColorModal.Visible = true
        end)
    end

    local function addKeybind(card, label, tbl, key, modeTbl, modeKey)
        local row = Instance.new("Frame")
        row.LayoutOrder = nextOrder(card); row.Size = UDim2.new(1, 0, 0, 24); row.BackgroundTransparency = 1; row.Parent = card

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.45, 0, 1, 0); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11
        lbl.TextColor3 = Config.UI.Theme.SubText; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = label; lbl.Parent = row

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(modeTbl and 0.30 or 0.51, 0, 0, 20); btn.Position = UDim2.new(0.49, 0, 0.5, -10)
        btn.BackgroundColor3 = Config.UI.Theme.Element; btn.Font = Enum.Font.GothamBold; btn.TextSize = 10; btn.TextColor3 = Config.UI.Theme.AccentBright
        btn.AutoButtonColor = false; btn.Parent = row; mkCorner(btn, 3); mkStroke(btn)

        local modeBtn
        if modeTbl and modeKey then
            modeBtn = Instance.new("TextButton")
            modeBtn.Size = UDim2.new(0.19, 0, 0, 20); modeBtn.Position = UDim2.new(0.81, 0, 0.5, -10)
            modeBtn.BackgroundColor3 = Config.UI.Theme.Element; modeBtn.Font = Enum.Font.GothamSemibold; modeBtn.TextSize = 9; modeBtn.TextColor3 = Config.UI.Theme.Text
            modeBtn.AutoButtonColor = false; modeBtn.Parent = row; mkCorner(modeBtn, 3); mkStroke(modeBtn)
            modeBtn.MouseButton1Click:Connect(function()
                modeTbl[modeKey] = (modeTbl[modeKey] == "Toggle") and "Hold" or "Toggle"
                modeBtn.Text = modeTbl[modeKey]
            end)
        end

        local function refresh()
            btn.Text = keyToString(tbl[key])
            if modeBtn then modeBtn.Text = modeTbl[modeKey] end
        end
        table.insert(Runtime.UIRefreshers, refresh); refresh()

        btn.MouseButton1Click:Connect(function()
            btn.Text = "..."
            Runtime.ListeningBind = function(input)
                if input.KeyCode == Enum.KeyCode.Escape then
                    tbl[key] = nil
                elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                    tbl[key] = input.KeyCode
                elseif input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton3 then
                    tbl[key] = input.UserInputType
                end
                btn.Text = keyToString(tbl[key])
                Runtime.ListeningBind = nil
            end
        end)
    end

    local function addTextInput(card, label, tbl, key, onSubmit)
        local row = Instance.new("Frame")
        row.LayoutOrder = nextOrder(card); row.Size = UDim2.new(1, 0, 0, 24); row.BackgroundTransparency = 1; row.Parent = card

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.42, 0, 1, 0); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11
        lbl.TextColor3 = Config.UI.Theme.SubText; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = label; lbl.Parent = row

        local tb = Instance.new("TextBox")
        tb.Size = UDim2.new(0.56, 0, 0, 20); tb.Position = UDim2.new(0.44, 0, 0.5, -10)
        tb.BackgroundColor3 = Config.UI.Theme.Element; tb.Font = Enum.Font.Code; tb.TextSize = 10; tb.TextColor3 = Config.UI.Theme.Text
        tb.ClearTextOnFocus = false; tb.Text = tbl and tostring(tbl[key] or "") or ""; tb.Parent = row; mkCorner(tb, 3); mkStroke(tb)

        if tbl and key then
            table.insert(Runtime.UIRefreshers, function() tb.Text = tostring(tbl[key] or "") end)
        end
        tb.FocusLost:Connect(function(enter)
            if tbl and key then tbl[key] = tb.Text end
            if onSubmit then pcall(onSubmit, tb.Text, enter) end
        end)
        return tb
    end

    local function addButton(card, label, fn)
        local btn = Instance.new("TextButton")
        btn.LayoutOrder = nextOrder(card); btn.Size = UDim2.new(1, 0, 0, 25)
        btn.BackgroundColor3 = Config.UI.Theme.Accent; btn.Font = Enum.Font.GothamBold; btn.TextSize = 11
        btn.TextColor3 = Config.UI.Theme.Text; btn.Text = label; btn.AutoButtonColor = false; btn.Parent = card; mkCorner(btn, 4)
        table.insert(Runtime.ThemeUpdaters, function() btn.BackgroundColor3 = Config.UI.Theme.Accent end)
        btn.MouseButton1Click:Connect(function() pcall(fn) end)
    end

    -- ========================================================================
    -- BUILD ALL 9 VAULT TABS
    -- ========================================================================
    -- 1. AIMBOT & TRIGGERBOT
    do
        local cols = addTab("TabAimbot", "Aimbot")
        local c1 = addCard(cols[1], "Aimbot / Silent Aim")
        addToggle(c1, "Enable Aimbot", Config.Aimbot, "Enabled")
        addDropdown(c1, "Mode", Config.Aimbot, "Mode", { "SilentAim", "Camera", "Mouse" }, function(m)
            if (m == "Camera" or m == "Mouse") and Config.Aimbot.BindMode == "Always" then
                Config.Aimbot.BindMode = "Hold"
                for _, fn in ipairs(Runtime.UIRefreshers) do pcall(fn) end
            end
        end)
        addDropdown(c1, "Bind Mode", Config.Aimbot, "BindMode", { "Always", "Hold", "Toggle" })
        addKeybind(c1, "Aim Key", Config.Aimbot, "Key")
        addDropdown(c1, "Aim Part", Config.Aimbot, "AimPart", { "Head", "Neck", "Chest", "Body", "Feet", "Closest" })
        addToggle(c1, "Adaptive Aim (Distance Drift)", Config.Aimbot, "AdaptiveAim")
        addToggle(c1, "Show Aim Point", Config.Aimbot, "ShowAimPoint")
        addToggle(c1, "Draw FOV Circle", Config.Aimbot, "DrawFOV")
        addSlider(c1, "FOV Radius", Config.Aimbot, "FOVRadius", 15, 400, 5, "px")
        addColor(c1, "FOV Circle Color", Config.Aimbot, "FOVColor")
        addSlider(c1, "Aim Smoothing", Config.Aimbot, "Smoothing", 1, 25, 1)
        addSlider(c1, "Max Aim Distance", Config.Aimbot, "MaxDistance", 50, 1500, 25, "m")

        local c2 = addCard(cols[1], "Target Rules & Filters")
        addDropdown(c2, "Target Priority", Config.Aimbot, "Priority", { "Crosshair FOV", "World Distance" })
        addToggle(c2, "Smart Target Switching", Config.Aimbot, "SmartSwitch")
        addSlider(c2, "Switch Margin", Config.Aimbot, "SwitchMargin", 5, 100, 5)
        addToggle(c2, "Require Visible (LOS)", Config.Aimbot, "RequireVisible")
        addToggle(c2, "Ignore Teammates", Config.Aimbot, "IgnoreTeammates")
        addToggle(c2, "Ignore Friends", Config.Aimbot, "IgnoreFriends")
        addToggle(c2, "Ignore Dead Players", Config.Aimbot, "IgnoreDead")
        addToggle(c2, "Ignore Handcuffed", Config.Aimbot, "IgnoreHandcuffed")
        addToggle(c2, "Ignore Downed Players", Config.Aimbot, "IgnoreDowned")
        addToggle(c2, "Ignore Hidden Players", Config.Aimbot, "IgnoreHidden")
        addToggle(c2, "Require Game Focus", Config.Aimbot, "RequireFocus")

        local c3 = addCard(cols[2], "Triggerbot")
        addToggle(c3, "Enable Triggerbot", Config.Triggerbot, "Enabled")
        addDropdown(c3, "Trigger Bind Mode", Config.Triggerbot, "BindMode", { "Hold", "Toggle" })
        addKeybind(c3, "Trigger Key", Config.Triggerbot, "Key")
        addDropdown(c3, "Hit Part", Config.Triggerbot, "HitPart", { "Head", "Neck", "Chest", "Body", "Feet", "Closest" })
        addToggle(c3, "Bone Hitbox (6px Lock)", Config.Triggerbot, "BoneHitbox6Px")
        addSlider(c3, "Trigger Radius", Config.Triggerbot, "RadiusPx", 2, 40, 1, "px")
        addSlider(c3, "Reaction Delay", Config.Triggerbot, "ReactionDelayMs", 0, 250, 5, "ms")
        addSlider(c3, "Post-Shot Cooldown", Config.Triggerbot, "PostShotCooldownMs", 40, 500, 10, "ms")
        addSlider(c3, "Max Distance", Config.Triggerbot, "MaxDistance", 25, 1000, 25, "m")
        addToggle(c3, "Only While Aiming", Config.Triggerbot, "OnlyWhileAiming")
        addToggle(c3, "Require Visible (LOS)", Config.Triggerbot, "RequireVisible")
        addToggle(c3, "Ignore Teammates", Config.Triggerbot, "IgnoreTeammates")
        addToggle(c3, "Ignore Friends", Config.Triggerbot, "IgnoreFriends")
        addToggle(c3, "Ignore Dead Players", Config.Triggerbot, "IgnoreDead")
        addToggle(c3, "Ignore Handcuffed", Config.Triggerbot, "IgnoreHandcuffed")
        addToggle(c3, "Require Game Focus", Config.Triggerbot, "RequireFocus")
    end

    -- 2. PLAYER VISUALS (ESP)
    do
        local cols = addTab("TabVisuals", "Visuals")
        local v1 = addCard(cols[1], "Player Display")
        addToggle(v1, "Enable Visuals", Config.ESP, "Enabled")
        addDropdown(v1, "ESP Box", Config.ESP, "BoxStyle", { "None", "Full", "Corner" })
        addSlider(v1, "Box Thickness", Config.ESP, "BoxThickness", 1, 4, 0.2)
        addToggle(v1, "Filled Box", Config.ESP, "FilledBox")
        addToggle(v1, "Skeleton Display", Config.ESP, "Skeleton")
        addColor(v1, "Skeleton Color", Config.ESP, "SkeletonColor")
        addSlider(v1, "Skeleton Thickness", Config.ESP, "SkeletonThickness", 1, 4, 0.2)
        addToggle(v1, "Chams Silhouette", Config.ESP, "Chams")
        addDropdown(v1, "Chams Style", Config.ESP, "ChamsStyle", { "Procedural Body", "Capsule" })
        addSlider(v1, "Chams Scale", Config.ESP, "ChamsScale", 0.8, 1.5, 0.05)
        addColor(v1, "Chams Color", Config.ESP, "ChamsColor")
        addSlider(v1, "Chams Opacity", Config.ESP, "ChamsOpacity", 0.1, 1.0, 0.05)
        addToggle(v1, "Health Bar", Config.ESP, "HealthBar")
        addToggle(v1, "Nickname", Config.ESP, "Nickname")
        addToggle(v1, "Clan Tag", Config.ESP, "ClanTag")
        addToggle(v1, "Player Role", Config.ESP, "PlayerRole")
        addToggle(v1, "Distance", Config.ESP, "Distance")

        local v2 = addCard(cols[1], "Badges & Prediction")
        addToggle(v2, "Hidden Badge (ESCONDIDO)", Config.ESP, "HiddenBadge")
        addToggle(v2, "Seat Badge (T/ASIENTO)", Config.ESP, "SeatBadge")
        addToggle(v2, "Vehicle Type While Seated", Config.ESP, "VehicleType")
        addToggle(v2, "Wanted Level (Pursuit)", Config.ESP, "WantedLevel")
        addToggle(v2, "Bribe Amount", Config.ESP, "BribeAmount")
        addToggle(v2, "Cargo & Coin Value", Config.ESP, "CargoCoinValue")
        addToggle(v2, "User Type / Color Class", Config.ESP, "UserTypeColor")
        addToggle(v2, "Voice Badge (VOZ)", Config.ESP, "VoiceBadge")
        addToggle(v2, "Threat Level", Config.ESP, "ThreatLevel")
        addToggle(v2, "Look Direction", Config.ESP, "LookDirection")
        addDropdown(v2, "Snaplines", Config.ESP, "Snaplines", { "None", "Bottom", "Center", "Top" })
        addSlider(v2, "Text Size", Config.ESP, "TextSize", 10, 18, 1)
        addToggle(v2, "Label Background", Config.ESP, "LabelBackground")
        addToggle(v2, "Distance Fade", Config.ESP, "DistanceFade")
        addToggle(v2, "Motion Prediction", Config.ESP, "MotionPrediction")
        addSlider(v2, "Max Prediction (ms)", Config.ESP, "MaxPredictionMs", 40, 400, 10, "ms")
        addSlider(v2, "Max ESP Distance", Config.ESP, "MaxDistance", 100, 1500, 50, "m")

        local v3 = addCard(cols[2], "Player Filters & Colors")
        addToggle(v3, "Ignore Teammates", Config.ESP, "IgnoreTeammates")
        addToggle(v3, "Ignore Dead Players", Config.ESP, "IgnoreDead")
        addColor(v3, "Enemy Color", Config.ESP, "EnemyColor")
        addColor(v3, "Ally Color", Config.ESP, "AllyColor")
        addToggle(v3, "Handcuffed Color Override", Config.ESP, "HandcuffedOverride")
        addColor(v3, "Handcuffed Color", Config.ESP, "HandcuffedColor")

        local v4 = addCard(cols[2], "Individual Category ESP")
        local function getCat() return Config.ESP.Categories[Config.ESP.ActiveCategory] end
        addDropdown(v4, "Category", Config.ESP, "ActiveCategory", { "Robbers", "Cops", "Citizens", "Prisoners", "Others", "Friends" }, function()
            for _, fn in ipairs(Runtime.UIRefreshers) do pcall(fn) end
        end)
        addToggle(v4, "Enable Category", getCat, "Enabled")
        addSlider(v4, "Category Max Dist", getCat, "MaxDistance", 100, 1500, 50, "m")
        addColor(v4, "Category Color", getCat, "Color")
        addColor(v4, "Category Skeleton Color", getCat, "SkeletonColor")
        addColor(v4, "Category Chams Color", getCat, "ChamsColor")
        addToggle(v4, "Box", getCat, "Box")
        addToggle(v4, "Name", getCat, "Name")
        addToggle(v4, "Skeleton", getCat, "Skeleton")
        addToggle(v4, "Distance", getCat, "Distance")
        addToggle(v4, "Weapon", getCat, "Weapon")
        addToggle(v4, "Health", getCat, "Health")
        addToggle(v4, "Head Dot", getCat, "HeadDot")
        addToggle(v4, "Snapline", getCat, "Snapline")
        addToggle(v4, "Flags", getCat, "Flags")
        addToggle(v4, "Clan Tag", getCat, "ClanTag")
        addToggle(v4, "Held Item", getCat, "HeldItem")
        addToggle(v4, "Downed", getCat, "Downed")
        addToggle(v4, "Vehicle Type", getCat, "VehicleType")
        addToggle(v4, "Wanted Status", getCat, "WantedStatus")
        addToggle(v4, "Voice", getCat, "Voice")
        addToggle(v4, "Chams", getCat, "Chams")
    end

    -- 3. WORLD ESP
    do
        local cols = addTab("TabWorld", "World")
        local w1 = addCard(cols[1], "Loot & Cash")
        addToggle(w1, "Ground Loot ESP", Config.World, "GroundLootESP")
        addToggle(w1, "Loot Rarity Tint", Config.World, "LootRarityTint")
        addDropdown(w1, "Minimum Rarity", Config.World, "MinRarity", { "All", "Uncommon", "Rare", "Epic", "Legendary" })
        addSlider(w1, "Max Loot Distance", Config.World, "MaxLootDistance", 50, 1000, 25, "m")
        addToggle(w1, "Loot Value Display", Config.World, "LootValueDisplay")
        addSlider(w1, "Min Cash Value", Config.World, "MinCashValue", 0, 5000, 50, "$")
        addToggle(w1, "Total Loot One-Line Summary", Config.World, "TotalLootSummary")
        addToggle(w1, "Cash Nodes", Config.World, "CashNodes")
        addToggle(w1, "Hide Empty Loot", Config.World, "HideEmptyLoot")

        local w2 = addCard(cols[1], "Vehicles & Grenades")
        addToggle(w2, "Vehicle ESP", Config.World, "VehicleESP")
        addToggle(w2, "Grenade Warning", Config.World, "GrenadeWarning")
        addSlider(w2, "Grenade Warn Radius", Config.World, "GrenadeWarningRadius", 10, 100, 5, "m")
        addToggle(w2, "Grenade Fuse Timer", Config.World, "GrenadeFuseTimer")
        addToggle(w2, "Grenade Thrower Name", Config.World, "GrenadeThrowerName")

        local w3 = addCard(cols[2], "World Intel")
        addToggle(w3, "Recent Shots", Config.World, "RecentShots")
        addSlider(w3, "Recent Shot Lifetime", Config.World, "RecentShotLifetime", 0.3, 5.0, 0.2, "s")
        addSlider(w3, "Ray Length", Config.World, "RayLength", 30, 300, 10, "m")
        addColor(w3, "Shot Ray Color", Config.World, "ShotColor")
        addToggle(w3, "Offscreen Arrows", Config.World, "OffscreenArrows")
        addToggle(w3, "Include Allies", Config.World, "IncludeAlliesArrows")
        addColor(w3, "Arrow Color", Config.World, "ArrowColor")
        addToggle(w3, "Kill Feed", Config.World, "KillFeed")

        local w4 = addCard(cols[2], "World Categories")
        local function getWCat() return Config.World.Categories[Config.World.ActiveCategory] end
        addDropdown(w4, "Category", Config.World, "ActiveCategory", {
            "Ground Loot", "Hiding Spots", "Buyers", "Points of Interest",
            "Containers", "Safes", "Cash", "Vehicles",
        }, function()
            for _, fn in ipairs(Runtime.UIRefreshers) do pcall(fn) end
        end)
        addToggle(w4, "Enable Category", getWCat, "Enabled")
        addToggle(w4, "Show Name", getWCat, "Name")
        addToggle(w4, "Show Distance", getWCat, "Distance")
        addColor(w4, "Category Color", getWCat, "Color")
        addSlider(w4, "Max Distance", getWCat, "MaxDistance", 50, 1500, 25, "m")
    end

    -- 4. RADAR
    do
        local cols = addTab("TabRadar", "Radar")
        local r1 = addCard(cols[1], "Radar Configuration")
        addToggle(r1, "Enable Radar", Config.Radar, "Enabled")
        addDropdown(r1, "Style", Config.Radar, "Style", { "Circle", "Square" })
        addSlider(r1, "Radar Size", Config.Radar, "Size", 100, 340, 5, "px")
        addSlider(r1, "Zoom", Config.Radar, "Zoom", 0.4, 3.0, 0.1, "x")
        addSlider(r1, "Opacity", Config.Radar, "Opacity", 0.2, 1.0, 0.05)
        addSlider(r1, "Background Alpha", Config.Radar, "BackgroundAlpha", 0.1, 1.0, 0.05)
        addDropdown(r1, "Position", Config.Radar, "Position", { "Top Left", "Top Right", "Bottom Left", "Bottom Right" })
        addSlider(r1, "Range (m)", Config.Radar, "Range", 50, 600, 10, "m")
        addToggle(r1, "Grid", Config.Radar, "Grid")
        addToggle(r1, "Rings", Config.Radar, "Rings")
        addToggle(r1, "Cardinal Directions", Config.Radar, "CardinalDirections")
        addToggle(r1, "Distance Rings", Config.Radar, "DistanceRings")
        addSlider(r1, "Border Thickness", Config.Radar, "BorderThickness", 1, 4, 0.5)
        addToggle(r1, "Rotate With Player", Config.Radar, "RotateWithPlayer")
        addToggle(r1, "Entity Count Display", Config.Radar, "EntityCount")
        addToggle(r1, "Height Indicator (^/v)", Config.Radar, "HeightIndicator")
        addSlider(r1, "Dot Min Size", Config.Radar, "DotMinSize", 2, 6, 0.5)
        addSlider(r1, "Dot Max Size", Config.Radar, "DotMaxSize", 3, 10, 0.5)
        addToggle(r1, "Dot Distance Labels", Config.Radar, "DotDistanceLabels")
        addToggle(r1, "View Cone", Config.Radar, "Cone")
        addSlider(r1, "Cone FOV", Config.Radar, "ConeFOV", 30, 120, 5, "°")
        addToggle(r1, "Edge Arrows", Config.Radar, "EdgeArrows")

        local r2 = addCard(cols[2], "Entity Filters")
        addToggle(r2, "Players", Config.Radar.Filters, "Players")
        addToggle(r2, "Vehicles", Config.Radar.Filters, "Vehicles")
        addToggle(r2, "Containers", Config.Radar.Filters, "Containers")
        addToggle(r2, "Safes", Config.Radar.Filters, "Safes")
        addToggle(r2, "Cash", Config.Radar.Filters, "Cash")
        addToggle(r2, "Grenades", Config.Radar.Filters, "Grenades")
        addToggle(r2, "Grenade Danger Rings", Config.Radar.Filters, "GrenadeDangerRings")
        addToggle(r2, "Weapons", Config.Radar.Filters, "Weapons")

        local r3 = addCard(cols[2], "Weapon Categories")
        addToggle(r3, "Rifle", Config.Radar.WeaponCategories, "Rifle")
        addToggle(r3, "SMG", Config.Radar.WeaponCategories, "SMG")
        addToggle(r3, "Shotgun", Config.Radar.WeaponCategories, "Shotgun")
        addToggle(r3, "Pistol", Config.Radar.WeaponCategories, "Pistol")
        addToggle(r3, "Sniper", Config.Radar.WeaponCategories, "Sniper")
        addToggle(r3, "Melee", Config.Radar.WeaponCategories, "Melee")
        addToggle(r3, "Other (Ammo/Armor/Meds/Keys)", Config.Radar.WeaponCategories, "Other")

        local r4 = addCard(cols[2], "Radar Colors")
        addToggle(r4, "Loot Labels", Config.Radar.Colors, "LootLabels")
        addColor(r4, "Enemy Color", Config.Radar.Colors, "Enemy")
        addColor(r4, "Ally Color", Config.Radar.Colors, "Ally")
        addColor(r4, "Dead Player Color", Config.Radar.Colors, "Dead")
        addColor(r4, "Vehicle Color", Config.Radar.Colors, "Vehicle")
        addColor(r4, "Container Color", Config.Radar.Colors, "Container")
        addColor(r4, "Cash Color", Config.Radar.Colors, "Cash")
        addColor(r4, "Grenade Color", Config.Radar.Colors, "Grenade")
    end

    -- 5. MISCELLANEOUS
    do
        local cols = addTab("TabMisc", "Misc")
        local m1 = addCard(cols[1], "Crosshair & HUD")
        addToggle(m1, "Custom Crosshair", Config.Misc, "CustomCrosshair")
        addDropdown(m1, "Crosshair Style", Config.Misc, "CrosshairStyle", { "Cross", "Circle", "Dot", "Cross+Dot" })
        addSlider(m1, "Size", Config.Misc, "CrosshairSize", 2, 20, 1)
        addSlider(m1, "Gap", Config.Misc, "CrosshairGap", 0, 12, 1)
        addSlider(m1, "Thickness", Config.Misc, "CrosshairThickness", 1, 4, 0.5)
        addColor(m1, "Crosshair Color", Config.Misc, "CrosshairColor")
        addToggle(m1, "Hit Marker", Config.Misc, "HitMarker")
        addColor(m1, "Hit Marker Color", Config.Misc, "HitMarkerColor")
        addToggle(m1, "Kill Counter", Config.Misc, "KillCounter")
        addToggle(m1, "Local HUD (HP/Armor/Status)", Config.Misc, "LocalHUD")
        addToggle(m1, "Watermark", Config.Misc, "Watermark")
        addDropdown(m1, "Watermark Position", Config.Misc, "WatermarkPosition", { "Top Left", "Top Right", "Bottom Left", "Bottom Right" })
        addToggle(m1, "FPS Counter", Config.Misc, "FPSCounter")
        addDropdown(m1, "Status Bar", Config.Misc, "StatusBar", { "Top", "Bottom", "Off" })
        addToggle(m1, "Session Timer", Config.Misc, "SessionTimer")

        local m2 = addCard(cols[2], "Safe Movement & Vehicle")
        addToggle(m2, "Smart Noclip", Config.Misc, "Noclip", function(on) Runtime.BindStates.Noclip.Toggled = on end)
        addToggle(m2, "Vehicle Fly (Space/Ctrl)", Config.Misc, "VehicleFly", function(on) Runtime.BindStates.VehicleFly.Toggled = on end)
        addSlider(m2, "Vehicle Fly Speed", Config.Misc, "VehicleFlySpeed", 20, 250, 5)
        addToggle(m2, "Vehicle Fly Noclip", Config.Misc, "VehicleFlyNoclip")
        addToggle(m2, "Player Fly (Space/Ctrl)", Config.Misc, "PlayerFly", function(on) Runtime.BindStates.PlayerFly.Toggled = on end)
        addSlider(m2, "Player Fly Speed", Config.Misc, "PlayerFlySpeed", 20, 250, 5)
        addToggle(m2, "Player Fly Noclip", Config.Misc, "PlayerFlyNoclip")
        addToggle(m2, "Safe Speed Boost", Config.Misc, "SafeSpeed")
        addSlider(m2, "Safe Speed Cap", Config.Misc, "SafeSpeedValue", 16, 26, 1)
        addToggle(m2, "Bunny Hop", Config.Misc, "BunnyHop")
        addToggle(m2, "Safe High Jump", Config.Misc, "SafeHighJump")
        addSlider(m2, "Safe Jump Power", Config.Misc, "SafeJumpPower", 50, 68, 2)
        addToggle(m2, "Infinite Stamina", Config.Misc, "InfiniteStamina")
        addToggle(m2, "No Fall Damage", Config.Misc, "NoFallDamage")
        addToggle(m2, "Instant Interact", Config.Misc, "InstantInteract")
        addToggle(m2, "Auto Collect Nearby Cash", Config.Misc, "AutoInteractCash")

        local m3 = addCard(cols[2], "Engine & Safety")
        addToggle(m3, "Panic Mode (Hide All)", Config.Misc, "PanicMode", function(on)
            Runtime.BindStates.PanicMode.Toggled = on
            if MainFrame then MainFrame.Visible = not on and Config.UI.Open end
        end)
        addToggle(m3, "Stream Proof (gethui)", Config.Misc, "StreamProof")
        addToggle(m3, "VSync", Config.Misc, "VSync")
        addSlider(m3, "FPS Cap (Potassium)", Config.Misc, "FPSCap", 30, 360, 5, "", function(val)
            if Env.SetFpsCap then pcall(Env.SetFpsCap, val) end
        end)
        addDropdown(m3, "Memory Backend", Config.Misc, "MemoryBackend", { "Auto", "IOCTL", "Win32", "Kernel" })
        addTextInput(m3, "Driver Device Name", Config.Misc, "DriverDeviceName")
        addToggle(m3, "Uncollected Players Toast", Config.Misc, "UncollectedPlayersToast")
    end

    -- 6. ROOM PLAYERS PAGE
    do
        local cols = addTab("TabPlayers", "Players")
        local p1 = addCard(cols[1], "Room Players List")
        local refreshBtn
        RoomListContainer = Instance.new("Frame")
        RoomListContainer.LayoutOrder = nextOrder(p1)
        RoomListContainer.Size = UDim2.new(1, 0, 0, 0)
        RoomListContainer.AutomaticSize = Enum.AutomaticSize.Y
        RoomListContainer.BackgroundTransparency = 1
        RoomListContainer.Parent = p1
        local rl = Instance.new("UIListLayout"); rl.SortOrder = Enum.SortOrder.LayoutOrder; rl.Padding = UDim.new(0, 4); rl.Parent = RoomListContainer

        local function rebuildRoomPlayers()
            for _, c in ipairs(RoomListContainer:GetChildren()) do
                if c:IsA("Frame") then c:Destroy() end
            end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer then
                    local row = Instance.new("Frame")
                    row.Size = UDim2.new(1, 0, 0, 26)
                    row.BackgroundColor3 = Config.UI.Theme.Element
                    row.Parent = RoomListContainer; mkCorner(row, 4)

                    local role = GameState.GetPlayerRole(plr, plr.Character)
                    local isFr = GameState.IsFriend(plr)
                    local lbl = Instance.new("TextLabel")
                    lbl.Size = UDim2.new(1, -68, 1, 0); lbl.Position = UDim2.new(0, 8, 0, 0)
                    lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 10
                    lbl.TextColor3 = isFr and Config.UI.Theme.Good or Config.UI.Theme.Text
                    lbl.TextXAlignment = Enum.TextXAlignment.Left
                    lbl.Text = string.format("%s [%s]", plr.DisplayName or plr.Name, role)
                    lbl.Parent = row

                    local fBtn = Instance.new("TextButton")
                    fBtn.Size = UDim2.new(0, 56, 0, 18); fBtn.Position = UDim2.new(1, -60, 0.5, -9)
                    fBtn.BackgroundColor3 = isFr and Config.UI.Theme.Warn or Config.UI.Theme.Accent
                    fBtn.Font = Enum.Font.GothamBold; fBtn.TextSize = 9; fBtn.TextColor3 = Config.UI.Theme.Text
                    fBtn.Text = isFr and "Remove" or "+Friend"; fBtn.AutoButtonColor = false; fBtn.Parent = row; mkCorner(fBtn, 3)
                    fBtn.MouseButton1Click:Connect(function()
                        if Config.Friends.List[plr.Name] then
                            Config.Friends.List[plr.Name] = nil
                        else
                            Config.Friends.List[plr.Name] = { OverrideRole = Config.Friends.RoleOverride }
                        end
                        rebuildRoomPlayers()
                        if Runtime.RebuildFriendsFn then Runtime.RebuildFriendsFn() end
                    end)
                end
            end
        end
        Runtime.RebuildRoomFn = rebuildRoomPlayers
        addButton(cols[2] and addCard(cols[2], "Room Actions") or p1, "Refresh Room Players", rebuildRoomPlayers)
        rebuildRoomPlayers()
    end

    -- 7. FRIENDS
    do
        local cols = addTab("TabFriends", "Friends")
        local f1 = addCard(cols[1], "Add Friend by Nickname")
        local temp = { Nickname = "" }
        addTextInput(f1, "Nickname", temp, "Nickname")
        addDropdown(f1, "Role / Team Override", Config.Friends, "RoleOverride", { "Ally", "Friend", "None" })

        local f2 = addCard(cols[2], "Managed Friends List")
        FriendsListContainer = Instance.new("Frame")
        FriendsListContainer.LayoutOrder = nextOrder(f2)
        FriendsListContainer.Size = UDim2.new(1, 0, 0, 0); FriendsListContainer.AutomaticSize = Enum.AutomaticSize.Y
        FriendsListContainer.BackgroundTransparency = 1; FriendsListContainer.Parent = f2
        local fl = Instance.new("UIListLayout"); fl.SortOrder = Enum.SortOrder.LayoutOrder; fl.Padding = UDim.new(0, 4); fl.Parent = FriendsListContainer

        local function rebuildFriends()
            for _, c in ipairs(FriendsListContainer:GetChildren()) do
                if c:IsA("Frame") then c:Destroy() end
            end
            for nick in pairs(Config.Friends.List) do
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 24); row.BackgroundColor3 = Config.UI.Theme.Element; row.Parent = FriendsListContainer; mkCorner(row, 4)
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -60, 1, 0); lbl.Position = UDim2.new(0, 8, 0, 0); lbl.BackgroundTransparency = 1
                lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 11; lbl.TextColor3 = Config.UI.Theme.Good; lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Text = nick; lbl.Parent = row
                local rm = Instance.new("TextButton")
                rm.Size = UDim2.new(0, 48, 0, 18); rm.Position = UDim2.new(1, -52, 0.5, -9)
                rm.BackgroundColor3 = Config.UI.Theme.Warn; rm.Font = Enum.Font.GothamBold; rm.TextSize = 9; rm.TextColor3 = Config.UI.Theme.Text
                rm.Text = "Remove"; rm.AutoButtonColor = false; rm.Parent = row; mkCorner(rm, 3)
                rm.MouseButton1Click:Connect(function()
                    Config.Friends.List[nick] = nil
                    rebuildFriends()
                    if Runtime.RebuildRoomFn then Runtime.RebuildRoomFn() end
                end)
            end
        end
        Runtime.RebuildFriendsFn = rebuildFriends
        addButton(f1, "Add Friend", function()
            local nick = temp.Nickname and temp.Nickname:gsub("^%s+", ""):gsub("%s+$", "")
            if nick and nick ~= "" then
                Config.Friends.List[nick] = { OverrideRole = Config.Friends.RoleOverride }
                temp.Nickname = ""
                rebuildFriends()
                if Runtime.RebuildRoomFn then Runtime.RebuildRoomFn() end
                notify("Friends", "Added " .. nick, 2.5)
            end
        end)
        rebuildFriends()
    end

    -- 8. THEMES
    do
        local cols = addTab("TabThemes", "Themes")
        local th1 = addCard(cols[1], "Theme Presets")
        addDropdown(th1, "Preset", Config.UI.Theme, "Preset", {
            "Vault Crimson", "Obsidian Gold", "Midnight Cyan", "Emerald Tactical", "Monochrome Carbon", "Rose Velvet",
        }, function(p)
            ConfigIO.ApplyPreset(p)
            for _, fn in ipairs(Runtime.UIRefreshers) do pcall(fn) end
        end)
        addColor(th1, "Accent Color", Config.UI.Theme, "Accent")
        addColor(th1, "Accent Bright", Config.UI.Theme, "AccentBright")
        addColor(th1, "Background", Config.UI.Theme, "Bg")
        addColor(th1, "Card Surface", Config.UI.Theme, "Card")

        local th2 = addCard(cols[2], "Custom Theme File")
        addToggle(th2, "Custom Theme Toggle", Config.UI.Theme, "CustomEnabled", function(on)
            if on then
                local ok = ConfigIO.LoadCustomTheme(Config.UI.Theme.CustomPath)
                notify("Theme", ok and "Loaded custom theme" or "Theme file not found — saved current", 3)
                if not ok then ConfigIO.SaveCustomTheme(Config.UI.Theme.CustomPath) end
            else
                ConfigIO.ApplyPreset(Config.UI.Theme.Preset)
            end
        end)
        addTextInput(th2, "Custom Theme Path", Config.UI.Theme, "CustomPath")
        addButton(th2, "Save Current to Custom Path", function()
            local ok = ConfigIO.SaveCustomTheme(Config.UI.Theme.CustomPath)
            notify("Theme", ok and "Saved theme JSON" or "Write unavailable", 2.5)
        end)
        addButton(th2, "Load from Custom Path", function()
            local ok = ConfigIO.LoadCustomTheme(Config.UI.Theme.CustomPath)
            notify("Theme", ok and "Loaded theme JSON" or "Theme file not found", 2.5)
        end)
    end

    -- 9. GENERAL SETTINGS & KEYBINDS
    do
        local cols = addTab("TabSettings", "Settings")
        local s1 = addCard(cols[1], "Profiles & Localization")
        addTextInput(s1, "Profile Name", Config.Settings, "ProfileName")
        addToggle(s1, "Auto-Save Profile", Config.Settings, "AutoSave")
        addSlider(s1, "Auto-Save Interval", Config.Settings, "AutoSaveInterval", 10, 180, 5, "s")
        addToggle(s1, "Auto-Load on Start", Config.Settings, "AutoLoadOnStart")
        addButton(s1, "Save Profile Now", function()
            local ok = ConfigIO.SaveProfile(Config.Settings.ProfileName)
            notify("Profiles", ok and (L("SaveOk") .. Config.Settings.ProfileName) or "File API unavailable", 3)
        end)
        addButton(s1, "Load Profile Now", function()
            local ok = ConfigIO.LoadProfile(Config.Settings.ProfileName)
            notify("Profiles", ok and (L("LoadOk") .. Config.Settings.ProfileName) or "Profile not found", 3)
        end)
        addDropdown(s1, "Language / Idioma", Config.Settings, "Language", { "English", "Español" }, function()
            for _, fn in ipairs(Runtime.UIRefreshers) do pcall(fn) end
        end)
        addToggle(s1, "Notifications", Config.Settings, "Notifications")
        addSlider(s1, "Notification Duration", Config.Settings, "NotificationDuration", 1, 8, 0.5, "s")
        addToggle(s1, "Low Resource Mode", Config.Settings, "LowResourceMode")

        local s2 = addCard(cols[2], "Custom Keybinds (Toggle / Hold)")
        addKeybind(s2, "Menu Key", Config.Keybinds.Menu, "Key", Config.Keybinds.Menu, "Mode")
        addKeybind(s2, "Exit / Unload Key", Config.Keybinds.Exit, "Key", Config.Keybinds.Exit, "Mode")
        addKeybind(s2, "Aimbot Key", Config.Keybinds.Aimbot, "Key", Config.Keybinds.Aimbot, "Mode")
        addKeybind(s2, "Triggerbot Key", Config.Keybinds.Triggerbot, "Key", Config.Keybinds.Triggerbot, "Mode")
        addKeybind(s2, "ESP Key", Config.Keybinds.ESP, "Key", Config.Keybinds.ESP, "Mode")
        addKeybind(s2, "Radar Key", Config.Keybinds.Radar, "Key", Config.Keybinds.Radar, "Mode")
        addKeybind(s2, "Panic Mode Key", Config.Keybinds.PanicMode, "Key", Config.Keybinds.PanicMode, "Mode")
        addKeybind(s2, "Noclip Key", Config.Keybinds.Noclip, "Key", Config.Keybinds.Noclip, "Mode")
        addKeybind(s2, "Vehicle Fly Key", Config.Keybinds.VehicleFly, "Key", Config.Keybinds.VehicleFly, "Mode")
        addKeybind(s2, "Player Fly Key", Config.Keybinds.PlayerFly, "Key", Config.Keybinds.PlayerFly, "Mode")
        addButton(s2, "Unload Script", function()
            if _G.__K1NGCHEEF_RR_CLEANUP then _G.__K1NGCHEEF_RR_CLEANUP() end
        end)
    end
end

-- ============================================================================
-- 12. INPUT HANDLING, AUTO-LOAD, MAIN LOOP & CLEANUP
-- ============================================================================
local function matchBind(input, key)
    if not key then return false end
    return input.KeyCode == key or input.UserInputType == key
end

connect(UserInputService.InputBegan, function(input, gameProcessed)
    if Runtime.ListeningBind then
        Runtime.ListeningBind(input)
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1 and not gameProcessed then
        Runtime.FireUntil = math.max(Runtime.FireUntil or 0, os.clock() + 0.12)
    end

    if matchBind(input, Config.Aimbot.Key) or matchBind(input, Config.Keybinds.Aimbot.Key) then
        Runtime.BindStates.Aimbot.Holding = true
        if Config.Aimbot.BindMode == "Toggle" or Config.Keybinds.Aimbot.Mode == "Toggle" then
            Runtime.BindStates.Aimbot.Toggled = not Runtime.BindStates.Aimbot.Toggled
        end
    end
    if matchBind(input, Config.Triggerbot.Key) or matchBind(input, Config.Keybinds.Triggerbot.Key) then
        Runtime.BindStates.Triggerbot.Holding = true
        if Config.Triggerbot.BindMode == "Toggle" or Config.Keybinds.Triggerbot.Mode == "Toggle" then
            Runtime.BindStates.Triggerbot.Toggled = not Runtime.BindStates.Triggerbot.Toggled
        end
    end

    if gameProcessed then return end

    if matchBind(input, Config.Keybinds.Menu.Key) then
        Config.UI.Open = not Config.UI.Open
        if MainFrame and not Config.Misc.PanicMode then MainFrame.Visible = Config.UI.Open end
    elseif matchBind(input, Config.Keybinds.Exit.Key) then
        if _G.__K1NGCHEEF_RR_CLEANUP then _G.__K1NGCHEEF_RR_CLEANUP() end
    elseif matchBind(input, Config.Keybinds.ESP.Key) then
        Runtime.BindStates.ESP.Holding = true
        if Config.Keybinds.ESP.Mode == "Toggle" then
            Runtime.BindStates.ESP.Toggled = not Runtime.BindStates.ESP.Toggled
        end
    elseif matchBind(input, Config.Keybinds.Radar.Key) then
        Runtime.BindStates.Radar.Holding = true
        if Config.Keybinds.Radar.Mode == "Toggle" then
            Runtime.BindStates.Radar.Toggled = not Runtime.BindStates.Radar.Toggled
        end
    elseif matchBind(input, Config.Keybinds.PanicMode.Key) then
        Config.Misc.PanicMode = not Config.Misc.PanicMode
        Runtime.BindStates.PanicMode.Toggled = Config.Misc.PanicMode
        if MainFrame then MainFrame.Visible = (not Config.Misc.PanicMode) and Config.UI.Open end
    elseif matchBind(input, Config.Keybinds.Noclip.Key) then
        Runtime.BindStates.Noclip.Holding = true
        if Config.Keybinds.Noclip.Mode == "Toggle" then
            Runtime.BindStates.Noclip.Toggled = not Runtime.BindStates.Noclip.Toggled
            Config.Misc.Noclip = Runtime.BindStates.Noclip.Toggled
        end
    elseif matchBind(input, Config.Keybinds.VehicleFly.Key) then
        Runtime.BindStates.VehicleFly.Holding = true
        if Config.Keybinds.VehicleFly.Mode == "Toggle" then
            Runtime.BindStates.VehicleFly.Toggled = not Runtime.BindStates.VehicleFly.Toggled
            Config.Misc.VehicleFly = Runtime.BindStates.VehicleFly.Toggled
        end
    elseif matchBind(input, Config.Keybinds.PlayerFly.Key) then
        Runtime.BindStates.PlayerFly.Holding = true
        if Config.Keybinds.PlayerFly.Mode == "Toggle" then
            Runtime.BindStates.PlayerFly.Toggled = not Runtime.BindStates.PlayerFly.Toggled
            Config.Misc.PlayerFly = Runtime.BindStates.PlayerFly.Toggled
        end
    end
end)

connect(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        Runtime.FireUntil = math.max(Runtime.FireUntil or 0, os.clock() + 0.06)
    end
    if matchBind(input, Config.Aimbot.Key) or matchBind(input, Config.Keybinds.Aimbot.Key) then
        Runtime.BindStates.Aimbot.Holding = false
    end
    if matchBind(input, Config.Triggerbot.Key) or matchBind(input, Config.Keybinds.Triggerbot.Key) then
        Runtime.BindStates.Triggerbot.Holding = false
    end
    if matchBind(input, Config.Keybinds.ESP.Key) then Runtime.BindStates.ESP.Holding = false end
    if matchBind(input, Config.Keybinds.Radar.Key) then Runtime.BindStates.Radar.Holding = false end
    if matchBind(input, Config.Keybinds.Noclip.Key) then Runtime.BindStates.Noclip.Holding = false end
    if matchBind(input, Config.Keybinds.VehicleFly.Key) then Runtime.BindStates.VehicleFly.Holding = false end
    if matchBind(input, Config.Keybinds.PlayerFly.Key) then Runtime.BindStates.PlayerFly.Holding = false end
end)

-- Auto-load profile if present, then build UI
do
    local autoName = ConfigIO.GetAutoloadName()
    if autoName and Config.Settings.AutoLoadOnStart then
        Config.Settings.ProfileName = autoName
        ConfigIO.LoadProfile(autoName)
    end
    if Env.SetFpsCap and Config.Misc.FPSCap then
        pcall(Env.SetFpsCap, Config.Misc.FPSCap)
    end
    BuildUI()
end

-- Main Frame Loop (bound after CameraModule/vehicle cameras so WorldToViewportPoint never lags or freezes)
local RENDER_STEP_NAME = "k1ngcheef_rr_frame"
pcall(function() RunService:UnbindFromRenderStep(RENDER_STEP_NAME) end)

local lowResAccum = 0
RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, function(dt)
    if Runtime.Unloaded then return end
    Camera = Workspace.CurrentCamera
    if not Camera then return end

    if Config.Keybinds.ESP.Mode == "Hold" then
        Runtime.BindStates.ESP.Toggled = Runtime.BindStates.ESP.Holding
    end
    if Config.Keybinds.Radar.Mode == "Hold" then
        Runtime.BindStates.Radar.Toggled = Runtime.BindStates.Radar.Holding
    end
    if Config.Keybinds.Noclip.Mode == "Hold" then
        Runtime.BindStates.Noclip.Toggled = Runtime.BindStates.Noclip.Holding
        Config.Misc.Noclip = Runtime.BindStates.Noclip.Holding
    end
    if Config.Keybinds.VehicleFly.Mode == "Hold" then
        Runtime.BindStates.VehicleFly.Toggled = Runtime.BindStates.VehicleFly.Holding
        Config.Misc.VehicleFly = Runtime.BindStates.VehicleFly.Holding
    end
    if Config.Keybinds.PlayerFly.Mode == "Hold" then
        Runtime.BindStates.PlayerFly.Toggled = Runtime.BindStates.PlayerFly.Holding
        Config.Misc.PlayerFly = Runtime.BindStates.PlayerFly.Holding
    end

    safeCall("EnsureCameraFollow", MiscEngine.EnsureCameraFollow)
    safeCall("CombatEngine.Step", CombatEngine.Step)
    safeCall("MiscEngine.UpdateMovement", MiscEngine.UpdateMovement, dt)
    safeCall("MiscEngine.UpdateHUD", MiscEngine.UpdateHUD)

    local now = os.clock()
    local lowRes = Config.Settings.LowResourceMode
    local playerStep = lowRes and 0.033 or 0
    local radarStep = lowRes and 0.08 or 0.033

    if playerStep == 0 or (now - lowResAccum) >= playerStep then
        lowResAccum = now
        safeCall("VisualsEngine.UpdatePlayers", VisualsEngine.UpdatePlayers)
        safeCall("VisualsEngine.UpdateWorld", VisualsEngine.UpdateWorld)
    end

    if (now - Runtime.LastRadarTick) >= radarStep then
        Runtime.LastRadarTick = now
        safeCall("RadarEngine.Update", RadarEngine.Update)
    end

    if (now - Runtime.LastFlagTick) >= 0.25 then
        Runtime.LastFlagTick = now
        safeCall("CacheEngine.RefreshPlayerStates", CacheEngine.RefreshPlayerStates)
    end

    if (now - Runtime.LastSlowTick) >= 0.45 then
        Runtime.LastSlowTick = now
        safeCall("VisualsEngine.UpdateChams", VisualsEngine.UpdateChams)
        for inst, info in pairs(Runtime.WorldCache) do
            if inst.Parent then
                info.Empty = GameState.IsEmptyWorld(inst)
            end
        end
    end

    if Config.Settings.AutoSave and (now - Runtime.LastAutoSave) >= Config.Settings.AutoSaveInterval then
        Runtime.LastAutoSave = now
        safeCall("ConfigIO.SaveProfile", ConfigIO.SaveProfile, Config.Settings.ProfileName)
    end
end)

-- Cleanup Handler
_G.__K1NGCHEEF_RR_CLEANUP = function()
    if Runtime.Unloaded then return end
    Runtime.Unloaded = true
    pcall(function() RunService:UnbindFromRenderStep(RENDER_STEP_NAME) end)
    -- Do not "restore" by calling hookmetamethod(game, method, old) again: re-hooking the
    -- game metamethods on Potassium crashed the client on unload. Revert through the
    -- executor's restorefunction on the function that was hooked. If that is unavailable,
    -- leave the hooks installed as pass-throughs: Runtime.Unloaded makes both short-circuit.
    if Env.RestoreFunc then
        if Runtime.NamecallTarget then pcall(Env.RestoreFunc, Runtime.NamecallTarget) end
        if Runtime.IndexTarget then pcall(Env.RestoreFunc, Runtime.IndexTarget) end
    end
    Runtime.NamecallTarget = nil
    Runtime.IndexTarget = nil
    Runtime.OldNamecall = nil
    Runtime.OldIndex = nil
    for _, conn in ipairs(Runtime.Connections) do pcall(function() conn:Disconnect() end) end
    table.clear(Runtime.Connections)

    if Runtime.VehicleFlyBV then pcall(function() Runtime.VehicleFlyBV:Destroy() end); Runtime.VehicleFlyBV = nil end
    if Runtime.VehicleFlyBG then pcall(function() Runtime.VehicleFlyBG:Destroy() end); Runtime.VehicleFlyBG = nil end
    if Runtime.PlayerFlyBV then pcall(function() Runtime.PlayerFlyBV:Destroy() end); Runtime.PlayerFlyBV = nil end
    if Runtime.PlayerFlyBG then pcall(function() Runtime.PlayerFlyBG:Destroy() end); Runtime.PlayerFlyBG = nil end
    local lChar = LocalPlayer.Character
    local lHum = lChar and lChar:FindFirstChildOfClass("Humanoid")
    if lHum then pcall(function() lHum.PlatformStand = false end) end
    for p in pairs(Runtime.VehicleNoclipParts) do
        if p and p.Parent then p.CanCollide = true end
    end
    table.clear(Runtime.VehicleNoclipParts)
    for p in pairs(Runtime.NoclipParts) do
        if p and p.Parent then p.CanCollide = true end
    end
    table.clear(Runtime.NoclipParts)

    for plr in pairs(Runtime.PlayerCache) do
        CacheEngine.ClearPlayerVisuals(plr)
    end
    for plr in pairs(Runtime.Drawings.Players) do
        CacheEngine.ClearPlayerVisuals(plr)
    end
    for _, lbl in ipairs(Runtime.Drawings.WorldPool) do
        removeDrawing(lbl)
    end
    table.clear(Runtime.Drawings.WorldPool)
    table.clear(Runtime.WorldCache)

    local D = Runtime.Drawings
    for _, d in pairs({ D.FOV, D.AimPoint, D.CrosshairCircle, D.Watermark, D.StatusBarBg, D.StatusBarText, D.LocalHudBg, D.LocalHudText, D.LootSummaryBg, D.LootSummaryText, D.GrenadeWarnText }) do
        removeDrawing(d)
    end
    for _, list in pairs({ D.Crosshair, D.HitMarker, D.ShotRays, D.KillFeed, D.Arrows }) do
        for _, d in ipairs(list) do removeDrawing(d) end
    end
    local R = D.Radar
    for _, d in pairs({ R.Bg, R.Border, R.CircleBg, R.CircleBorder, R.Center, R.Count }) do removeDrawing(d) end
    for _, list in pairs({ R.Grid, R.Rings, R.Cardinals, R.Cone, R.EdgeArrows }) do
        for _, d in ipairs(list) do removeDrawing(d) end
    end
    for _, slot in ipairs(R.Dots) do
        removeDrawing(slot.Dot); removeDrawing(slot.Label); removeDrawing(slot.Ring)
    end

    if GuiRoot then pcall(function() GuiRoot:Destroy() end) end
    _G.__K1NGCHEEF_RR_CLEANUP = nil
end

notify("k1ngcheef's vault", "Loaded Rob Raid suite on " .. tostring(Env.Executor), 4)
