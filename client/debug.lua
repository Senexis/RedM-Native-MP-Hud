local RANDOM_ICONS = {
    { txd = "blips_mp",         txn = "BLIP_MP_BASE" },
    { txd = "blips_mp",         txn = "BLIP_MP_PREDATOR_HUNT_MASK" },
    { txd = "blips_mp",         txn = "BLIP_MP_PLAYLIST_RACES" },
    { txd = "blips_mp",         txn = "BLIP_AMBIENT_VIP" },
    { txd = "blips_mp",         txn = "BLIP_AMBIENT_MARKED_FOR_DEATH" },
    { txd = "generic_textures", txn = "TEMP_PEDSHOT" },
}

local isTestLoopActive = false

local function GetRandCol()
    return string.format("COLOR_NET_PLAYER%d", math.random(1, 32))
end

local function GetRandBool()
    return math.random() > 0.5
end

local function GenerateMockTimer(ms, isFrac)
    local totalSeconds = math.floor(ms / 1000)
    local min, sec = math.floor(totalSeconds / 60), totalSeconds % 60
    local val =
        isFrac and string.format("%02d:%02d.%03d", min, sec, ms % 1000) or
        string.format("%02d:%02d", min, sec)

    return {
        Visible = GetRandBool(),
        Value = val,
        ValueLow = GetRandBool(),
        Message = (math.random() > 0.7 and "ALERT" or ""),
        MessageLow = GetRandBool(),
    }
end

local function GenerateMockScore()
    return {
        Visible = GetRandBool(),
        LeftScore = tostring(math.random(0, 99)),
        LeftColor = GetRandCol(),
        LeftTextColor = GetRandCol(),
        RightScore = tostring(math.random(0, 99)),
        RightColor = GetRandCol(),
        RightTextColor = GetRandCol(),
    }
end

local function GenerateMockFisting()
    return {
        Visible = GetRandBool(),
        LeftMeter = math.random(0, 100),
        LeftColor = GetRandCol(),
        RightMeter = math.random(0, 100),
        RightColor = GetRandCol(),
    }
end

local function GenerateMockMeterData()
    local i1 = RANDOM_ICONS[math.random(#RANDOM_ICONS)]
    local i2 = RANDOM_ICONS[math.random(#RANDOM_ICONS)]
    local i3 = RANDOM_ICONS[math.random(#RANDOM_ICONS)]

    return {
        Visible = GetRandBool(),
        Background = GetRandBool(),
        Blinking = GetRandBool(),
        Pulsing = GetRandBool(),
        MeterVisible = GetRandBool(),
        MeterValue = math.random(),
        MeterColor = GetRandCol(),
        MeterThirds = GetRandBool(),
        IconTxd = i1.txd,
        IconTxn = i1.txn,
        IconColor = GetRandCol(),
        ShowAlternateIcons = GetRandBool(),
        SecondaryTxd = i2.txd,
        SecondaryTxn = i2.txn,
        SecondaryColor = GetRandCol(),
        OverlayVisible = GetRandBool(),
        OverlayTxd = i3.txd,
        OverlayTxn = i3.txn,
        OverlayColor = GetRandCol(),
        Text = "RND_" .. math.random(10, 99),
    }
end

local function GenerateMockMeters(count)
    local m = {}
    for i = 1, count do
        m[i] = GenerateMockMeterData()
    end
    return m
end

local TEST_SCENARIOS = {
    {
        name = "SetTimerScoresAndMeters",
        func = function(ms)
            SetTimerScoresAndMeters(GenerateMockTimer(ms), GenerateMockScore(), GenerateMockMeters(5))
        end,
    },
    {
        name = "SetTimerTwoMetersPlusEightMeters",
        func = function(ms)
            SetTimerTwoMetersPlusEightMeters(GenerateMockTimer(ms), GenerateMockMeters(10))
        end,
    },
    {
        name = "SetTimerAndScores",
        func = function(ms)
            SetTimerAndScores(GenerateMockTimer(ms), GenerateMockScore(), GetRandBool())
        end,
    },
    {
        name = "SetTimerAndFistingMeter",
        func = function(ms)
            SetTimerAndFistingMeter(GenerateMockTimer(ms), GenerateMockFisting())
        end,
    },
    {
        name = "SetTimerScoresAndFistingMeter",
        func = function(ms)
            SetTimerScoresAndFistingMeter(
                GenerateMockTimer(ms),
                GenerateMockScore(),
                GenerateMockFisting()
            )
        end,
    },
    {
        name = "SetFiveMeters",
        func = function(ms)
            SetFiveMeters(GenerateMockMeters(5))
        end,
    },
    {
        name = "SetMsTimerAndScores",
        func = function(ms)
            SetMsTimerAndScores(
                GenerateMockTimer(ms, true),
                GenerateMockScore(),
                GenerateMockMeterData(),
                GetRandBool(),
                GetRandBool()
            )
        end,
    },
    {
        name = "SetTimerOnly",
        func = function(ms)
            SetTimerOnly(GenerateMockTimer(ms), GetRandBool())
        end,
    },
    {
        name = "SetTimerAndAvatars",
        func = function(ms)
            SetTimerAndAvatars(
                GenerateMockTimer(ms),
                GenerateMockMeters(6), -- Avatars use the same data structure as meters
                GenerateMockMeters(2)
            )
        end,
    },
    {
        name = "SetTimerAndOneMeter",
        func = function(ms)
            SetTimerAndOneMeter(GenerateMockTimer(ms), GenerateMockMeterData())
        end,
    },
    {
        name = "SetTimerAndThreeMeters",
        func = function(ms)
            SetTimerAndThreeMeters(GenerateMockTimer(ms), GenerateMockMeters(3), GetRandBool())
        end,
    },
    {
        name = "SetTimerAndFourMeters",
        func = function(ms)
            SetTimerAndFourMeters(GenerateMockTimer(ms), GenerateMockMeters(4))
        end,
    },
    {
        name = "SetTimerAndEightMeters",
        func = function(ms)
            SetTimerAndEightMeters(GenerateMockTimer(ms), GenerateMockMeters(8))
        end,
    },
    {
        name = "SetFractionTimer",
        func = function(ms)
            SetFractionTimer(GenerateMockTimer(ms, true))
        end,
    },
    {
        name = "SetFractionTimerScoresAndMeter",
        func = function(ms)
            SetFractionTimerScoresAndMeter(
                GenerateMockTimer(ms, true),
                GenerateMockScore(),
                GenerateMockMeterData()
            )
        end,
    },
}

RegisterCommand("uitest", function()
    if isTestLoopActive then
        return
    end
    isTestLoopActive = true
    local start = GetGameTimer()

    Citizen.CreateThread(function()
        while isTestLoopActive do
            for _, scenario in ipairs(TEST_SCENARIOS) do
                if not isTestLoopActive then
                    break
                end
                print("[HUD] Running Scenario: " .. scenario.name)
                local scenarioEndTime = GetGameTimer() + 4000
                while isTestLoopActive and GetGameTimer() < scenarioEndTime do
                    scenario.func(GetGameTimer() - start)
                    Wait(250)
                end
            end
        end
        ClearUi()
        print("[HUD] Test Finished.")
    end)
end, false)

RegisterCommand("stopuitest", function()
    isTestLoopActive = false
end, false)
