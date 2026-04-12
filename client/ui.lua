local UiState = {
    Initialized = false,
    FlowState = 0,
    Style = 0,
    FlowBlock = 0,
    Timer = {},
    Score = {},
    Fisting = {},
    Countdown = {},
    WrongWay = {},
    Meters = {},
    DynamicIcons = {},
}

local UiHandles = {
    Timer = {},
    Score = {},
    Fisting = {},
    Countdown = {},
    WrongWay = {},
    Meters = {},
    DynamicIcons = {},
}

local UI_FLOW_STATE <const> = {
    READY_TO_ENTER = 0,
    ENTERING = 1,
    RUNNING = 2,
    REQUEST_EXIT = 3,
    EXITING = 4,
}

-- =============================================================================
-- Internal Mapping Helpers
-- =============================================================================

--- @desc Fully initializes or resets the UiState to default values.
local function ResetUiState()
    UiState.Timer = {
        Visible = false,
        Value = "00:00",
        ValueLow = false,
        Message = "",
        MessageLow = false,
    }

    UiState.Score = {
        Visible = false,
        LeftScore = "0",
        LeftColor = "COLOR_BLUE",
        LeftTextColor = "COLOR_BLACK",
        RightScore = "0",
        RightColor = "COLOR_RED",
        RightTextColor = "COLOR_BLACK",
    }

    UiState.Fisting = {
        Visible = false,
        LeftMeter = 0,
        LeftColor = "COLOR_BLUE",
        RightMeter = 0,
        RightColor = "COLOR_RED",
    }

    UiState.Countdown = {
        Visible = false,
    }

    UiState.WrongWay = {
        Visible = false,
    }

    UiState.Meters = {}
    for i = 1, 10 do
        UiState.Meters[i] = {
            Visible = false,
            Background = false,
            Blinking = false,
            Pulsing = false,
            MeterVisible = false,
            MeterValue = 0.0,
            MeterColor = "COLOR_PURE_WHITE",
            MeterThirds = false,
            IconTxd = "",
            IconTxn = "",
            IconColor = "COLOR_PURE_WHITE",
            ShowAlternateIcons = false,
            SecondaryTxd = "",
            SecondaryTxn = "",
            SecondaryColor = "COLOR_PURE_WHITE",
            OverlayVisible = false,
            OverlayTxd = "",
            OverlayTxn = "",
            OverlayColor = "COLOR_PURE_WHITE",
            Text = "",
        }
    end

    UiState.DynamicIcons = {}
    for i = 1, 6 do
        UiState.DynamicIcons[i] = {
            Visible = false,
            Background = false,
            Blinking = false,
            Pulsing = false,
            IconTxd = "",
            IconTxn = "",
            IconColor = "COLOR_PURE_WHITE",
            ShowAlternateIcons = false,
            SecondaryTxd = "",
            SecondaryTxn = "",
            SecondaryColor = "COLOR_PURE_WHITE",
            OverlayVisible = false,
            OverlayTxd = "",
            OverlayTxn = "",
            OverlayColor = "COLOR_PURE_WHITE",
            Text = "",
        }
    end
end

local function ApplyTimerData(data)
    UiState.Timer.Visible = data.Visible == true
    UiState.Timer.Value = data.Value or "00:00"
    UiState.Timer.ValueLow = data.ValueLow == true
    UiState.Timer.Message = data.Message or ""
    UiState.Timer.MessageLow = data.MessageLow == true
end

local function ApplyScoreData(data)
    UiState.Score.Visible = data.Visible == true
    UiState.Score.LeftScore = tostring(data.LeftScore or "0")
    UiState.Score.LeftColor = data.LeftColor or "COLOR_BLUE"
    UiState.Score.LeftTextColor = data.LeftTextColor or "COLOR_BLACK"
    UiState.Score.RightScore = tostring(data.RightScore or "0")
    UiState.Score.RightColor = data.RightColor or "COLOR_RED"
    UiState.Score.RightTextColor = data.RightTextColor or "COLOR_BLACK"
end

local function ApplyFistingData(data)
    UiState.Fisting.Visible = data.Visible == true
    UiState.Fisting.LeftMeter = data.LeftMeter or 0
    UiState.Fisting.LeftColor = data.LeftColor or "COLOR_BLUE"
    UiState.Fisting.RightMeter = data.RightMeter or 0
    UiState.Fisting.RightColor = data.RightColor or "COLOR_RED"
end

local function ApplyMeterData(index, data)
    local meter = UiState.Meters[index]
    meter.Visible = data.Visible == true
    meter.Background = data.Background == true
    meter.Blinking = data.Blinking == true
    meter.Pulsing = data.Pulsing == true
    meter.MeterVisible = data.MeterVisible ~= false
    meter.MeterValue = data.MeterValue or 0.0
    meter.MeterColor = data.MeterColor or "COLOR_PURE_WHITE"
    meter.MeterThirds = data.MeterThirds == true
    meter.IconTxd = data.IconTxd or ""
    meter.IconTxn = data.IconTxn or ""
    meter.IconColor = data.IconColor or "COLOR_PURE_WHITE"
    meter.ShowAlternateIcons = data.ShowAlternateIcons == true
    meter.SecondaryTxd = data.SecondaryTxd or ""
    meter.SecondaryTxn = data.SecondaryTxn or ""
    meter.SecondaryColor = data.SecondaryColor or "COLOR_PURE_WHITE"
    meter.OverlayVisible = data.OverlayVisible == true
    meter.OverlayTxd = data.OverlayTxd or ""
    meter.OverlayTxn = data.OverlayTxn or ""
    meter.OverlayColor = data.OverlayColor or "COLOR_PURE_WHITE"
    meter.Text = data.Text or ""
end

local function ApplyDynamicIconData(index, data)
    local icon = UiState.DynamicIcons[index]
    icon.Visible = data.Visible == true
    icon.Background = data.Background == true
    icon.Blinking = data.Blinking == true
    icon.Pulsing = data.Pulsing == true
    icon.IconTxd = data.IconTxd or ""
    icon.IconTxn = data.IconTxn or ""
    icon.IconColor = data.IconColor or "COLOR_PURE_WHITE"
    icon.ShowAlternateIcons = data.ShowAlternateIcons == true
    icon.SecondaryTxd = data.SecondaryTxd or ""
    icon.SecondaryTxn = data.SecondaryTxn or ""
    icon.SecondaryColor = data.SecondaryColor or "COLOR_PURE_WHITE"
    icon.OverlayVisible = data.OverlayVisible == true
    icon.OverlayTxd = data.OverlayTxd or ""
    icon.OverlayTxn = data.OverlayTxn or ""
    icon.OverlayColor = data.OverlayColor or "COLOR_PURE_WHITE"
    icon.Text = data.Text or ""
end

-- =============================================================================
-- Core System Logic (Databindings & Maintain)
-- =============================================================================

local function InitializeMeterDatabindings(hasMeter, parent, name, state)
    local container = DatabindingAddDataContainer(parent, name)
    local result = {}

    result.Visible = DatabindingAddDataBool(container, "visible", state.Visible)
    result.Background = DatabindingAddDataBool(container, "isIconBackgroundVisible", state.Background)
    result.Blinking = DatabindingAddDataBool(container, "showBlinkIcon", state.Blinking)
    result.Pulsing = DatabindingAddDataBool(container, "showPulse", state.Pulsing)

    if hasMeter then
        result.MeterVisible = DatabindingAddDataBool(container, "meterVisible", state.MeterVisible)
        result.MeterValue = DatabindingAddDataFloat(container, "meterValue", state.MeterValue)
        result.MeterColor = DatabindingAddDataString(container, "meterColor", state.MeterColor)
        result.MeterThirds = DatabindingAddDataBool(container, "meterThirdsVisible", state.MeterThirds)
    end

    result.IconTxd = DatabindingAddDataString(container, "txd", state.IconTxd)
    result.IconTxn = DatabindingAddDataString(container, "txn", state.IconTxn)
    result.IconColor = DatabindingAddDataString(container, "imgColor", state.IconColor)

    result.ShowAlternateIcons = DatabindingAddDataBool(container, "showAlternateIcons", state.ShowAlternateIcons)
    result.SecondaryTxd = DatabindingAddDataString(container, "secondaryTxd", state.SecondaryTxd)
    result.SecondaryTxn = DatabindingAddDataString(container, "secondaryTxn", state.SecondaryTxn)
    result.SecondaryColor = DatabindingAddDataString(container, "secondaryImgColor", state.SecondaryColor)

    result.OverlayVisible = DatabindingAddDataBool(container, "overlayVisible", state.OverlayVisible)
    result.OverlayTxd = DatabindingAddDataString(container, "overlayTxd", state.OverlayTxd)
    result.OverlayTxn = DatabindingAddDataString(container, "overlayTxn", state.OverlayTxn)
    result.OverlayColor = DatabindingAddDataString(container, "overlayColor", state.OverlayColor)

    result.Text = DatabindingAddDataString(container, "text", state.Text)

    return result
end

function InitializeMainDatabindings()
    local centralInfo = DatabindingAddDataContainerFromPath("", "centralInfoDatastore")
    UiHandles.Timer.Visible = DatabindingAddDataBool(centralInfo, "isVisible", UiState.Timer.Visible)
    UiHandles.Timer.Value = DatabindingAddDataString(centralInfo, "timerString", UiState.Timer.Value)
    UiHandles.Timer.ValueLow = DatabindingAddDataBool(centralInfo, "isTimerLow", UiState.Timer.ValueLow)
    UiHandles.Timer.Message = DatabindingAddDataString(centralInfo, "timerMessageString", UiState.Timer.Message)
    UiHandles.Timer.MessageLow = DatabindingAddDataBool(centralInfo, "isTimerMessageLow", UiState.Timer.MessageLow)

    local score = DatabindingAddDataContainer(centralInfo, "score")
    UiHandles.Score.Visible = DatabindingAddDataBool(score, "visible", UiState.Score.Visible)
    UiHandles.Score.LeftScore = DatabindingAddDataString(score, "leftScore", UiState.Score.LeftScore)
    UiHandles.Score.LeftColor = DatabindingAddDataString(score, "leftScoreColor", UiState.Score.LeftColor)
    UiHandles.Score.LeftTextColor = DatabindingAddDataString(score, "leftScoreTextColor", UiState.Score.LeftTextColor)
    UiHandles.Score.RightScore = DatabindingAddDataString(score, "rightScore", UiState.Score.RightScore)
    UiHandles.Score.RightColor = DatabindingAddDataString(score, "rightScoreColor", UiState.Score.RightColor)
    UiHandles.Score.RightTextColor = DatabindingAddDataString(score, "rightScoreTextColor", UiState.Score.RightTextColor)

    local fisting = DatabindingAddDataContainer(centralInfo, "fistingMeter")
    UiHandles.Fisting.Visible = DatabindingAddDataBool(fisting, "isVisible", UiState.Fisting.Visible)
    UiHandles.Fisting.LeftMeter = DatabindingAddDataInt(fisting, "setLeftMeter", UiState.Fisting.LeftMeter)
    UiHandles.Fisting.LeftColor = DatabindingAddDataString(fisting, "setLeftMeterColor", UiState.Fisting.LeftColor)
    UiHandles.Fisting.RightMeter = DatabindingAddDataInt(fisting, "setRightMeter", UiState.Fisting.RightMeter)
    UiHandles.Fisting.RightColor = DatabindingAddDataString(fisting, "setRightMeterColor", UiState.Fisting.RightColor)

    local countDownTimer = DatabindingAddDataContainer(centralInfo, "countDownTimer")
    UiHandles.Countdown.Visible = DatabindingAddDataBool(countDownTimer, "isVisible", UiState.Countdown.Visible)

    local wrongWay = DatabindingAddDataContainer(centralInfo, "wrongWay")
    UiHandles.WrongWay.Visible = DatabindingAddDataBool(wrongWay, "isVisible", UiState.WrongWay.Visible)

    for i = 1, 10 do
        UiHandles.Meters[i] =
            InitializeMeterDatabindings(
                true,
                centralInfo,
                string.format("meter%d", i - 1),
                UiState.Meters[i]
            )
    end

    for i = 1, 6 do
        UiHandles.DynamicIcons[i] =
            InitializeMeterDatabindings(
                false,
                centralInfo,
                string.format("dynamicIcon%d", i - 1),
                UiState.DynamicIcons[i]
            )
    end
end

function UpdateMeterUi(hasMeter, handles, state)
    DatabindingWriteDataBool(handles.Visible, state.Visible == true)
    if not state.Visible then return end

    DatabindingWriteDataBool(handles.Background, state.Background == true)
    DatabindingWriteDataBool(handles.Blinking, state.Blinking == true)
    DatabindingWriteDataBool(handles.Pulsing, state.Pulsing == true)

    if hasMeter then
        local meter = state.MeterVisible == true
        DatabindingWriteDataBool(handles.MeterVisible, meter)
        DatabindingWriteDataFloat(handles.MeterValue, meter and state.MeterValue or 0)
        DatabindingWriteDataString(handles.MeterColor, meter and state.MeterColor or "COLOR_PURE_WHITE")
        DatabindingWriteDataBool(handles.MeterThirds, meter and state.MeterThirds or false)
    end

    DatabindingWriteDataString(handles.IconTxd, state.IconTxd or "")
    DatabindingWriteDataString(handles.IconTxn, state.IconTxn or "")
    DatabindingWriteDataString(handles.IconColor, state.IconColor or "COLOR_PURE_WHITE")

    local alternate = state.ShowAlternateIcons == true
    DatabindingWriteDataBool(handles.ShowAlternateIcons, alternate)
    DatabindingWriteDataString(handles.SecondaryTxd, alternate and state.SecondaryTxd or "")
    DatabindingWriteDataString(handles.SecondaryTxn, alternate and state.SecondaryTxn or "")
    DatabindingWriteDataString(handles.SecondaryColor, alternate and state.SecondaryColor or "COLOR_PURE_WHITE")

    local overlay = state.OverlayVisible == true
    DatabindingWriteDataBool(handles.OverlayVisible, overlay)
    DatabindingWriteDataString(handles.OverlayTxd, overlay and state.OverlayTxd or "")
    DatabindingWriteDataString(handles.OverlayTxn, overlay and state.OverlayTxn or "")
    DatabindingWriteDataString(handles.OverlayColor, overlay and state.OverlayColor or "COLOR_PURE_WHITE")

    DatabindingWriteDataString(handles.Text, state.Text or "")
end

function UpdateMainUi()
    local timer = UiState.Timer
    local isVisible = timer.Visible
    local showMsg = isVisible and (timer.Message ~= "")
    local showVal = isVisible and not showMsg
    DatabindingWriteDataBool(UiHandles.Timer.Visible, isVisible)
    DatabindingWriteDataString(UiHandles.Timer.Value, showVal and (timer.Value or "") or "")
    DatabindingWriteDataBool(UiHandles.Timer.ValueLow, showVal and (timer.ValueLow == true))
    DatabindingWriteDataString(UiHandles.Timer.Message, showMsg and timer.Message or "")
    DatabindingWriteDataBool(UiHandles.Timer.MessageLow, showMsg and (timer.MessageLow == true))

    local score = UiState.Score or {}
    local scoreVisible = score.Visible == true
    DatabindingWriteDataBool(UiHandles.Score.Visible, scoreVisible)
    DatabindingWriteDataString(UiHandles.Score.LeftScore, scoreVisible and score.LeftScore or "")
    DatabindingWriteDataString(UiHandles.Score.LeftColor, scoreVisible and score.LeftColor or "COLOR_BLUE")
    DatabindingWriteDataString(UiHandles.Score.LeftTextColor, scoreVisible and score.LeftTextColor or "COLOR_BLACK")
    DatabindingWriteDataString(UiHandles.Score.RightScore, scoreVisible and score.RightScore or "")
    DatabindingWriteDataString(UiHandles.Score.RightColor, scoreVisible and score.RightColor or "COLOR_RED")
    DatabindingWriteDataString(UiHandles.Score.RightTextColor, scoreVisible and score.RightTextColor or "COLOR_BLACK")

    local fisting = UiState.Fisting or {}
    local fistingVisible = fisting.Visible == true
    DatabindingWriteDataBool(UiHandles.Fisting.Visible, fistingVisible)
    DatabindingWriteDataInt(UiHandles.Fisting.LeftMeter, fistingVisible and fisting.LeftMeter or 0)
    DatabindingWriteDataString(UiHandles.Fisting.LeftColor, fistingVisible and fisting.LeftColor or "COLOR_BLUE")
    DatabindingWriteDataInt(UiHandles.Fisting.RightMeter, fistingVisible and fisting.RightMeter or 0)
    DatabindingWriteDataString(UiHandles.Fisting.RightColor, fistingVisible and fisting.RightColor or "COLOR_RED")

    DatabindingWriteDataBool(UiHandles.Countdown.Visible, UiState.Countdown.Visible == true)
    DatabindingWriteDataBool(UiHandles.WrongWay.Visible, UiState.WrongWay.Visible == true)

    for i = 1, 10 do
        UpdateMeterUi(true, UiHandles.Meters[i], UiState.Meters[i])
    end

    for i = 1, 6 do
        UpdateMeterUi(false, UiHandles.DynamicIcons[i], UiState.DynamicIcons[i])
    end
end

-- =============================================================================
-- Public High-Level API
-- =============================================================================

local function SetInternalStyle(hash)
    if UiState.Style == hash then
        return
    end
    if UiState.FlowState ~= UI_FLOW_STATE.READY_TO_ENTER and UiState.Style ~= hash then
        UiState.FlowState = UI_FLOW_STATE.REQUEST_EXIT
    end
    UiState.Style = hash
    ResetUiState()
end

--- @desc Timer, Scores, and up to 5 meters.
function SetTimerScoresAndMeters(timer, scores, meters)
    SetInternalStyle(`cTimer_Scores_and_meters`)
    ApplyTimerData(timer)
    ApplyScoreData(scores)
    if meters then
        for i = 1, 5 do
            ApplyMeterData(i, meters[i])
        end
    end
end

--- @desc Timer with 2 main meters and 8 additional meters below.
function SetTimerTwoMetersPlusEightMeters(timer, meters)
    SetInternalStyle(`cTimer_two_meters_plus_eight_meters`)
    ApplyTimerData(timer)
    if meters then
        for i = 1, 10 do
            ApplyMeterData(i, meters[i])
        end
    end
end

--- @desc Standard timer and scores with support for 3-2-1 countdown.
function SetTimerAndScores(timer, scores, showCountdown)
    SetInternalStyle(`cTimerAndScores`)
    ApplyTimerData(timer)
    ApplyScoreData(scores)
    UiState.Countdown.Visible = showCountdown == true
end

--- @desc Basic timer with the dual fisting meter.
function SetTimerAndFistingMeter(timer, fisting)
    SetInternalStyle(`cTimer_and_fistingMeter`)
    ApplyTimerData(timer)
    ApplyFistingData(fisting)
end

--- @desc Timer, Scores, and the dual fisting meter.
function SetTimerScoresAndFistingMeter(timer, scores, fisting)
    SetInternalStyle(`cTimer_scores_and_fistingMeter`)
    ApplyTimerData(timer)
    ApplyScoreData(scores)
    ApplyFistingData(fisting)
end

--- @desc Style containing 5 meters.
function SetFiveMeters(meters)
    SetInternalStyle(`four_meters`)
    if meters then
        for i = 1, 5 do
            ApplyMeterData(i, meters[i])
        end
    end
end

--- @desc Precision timer with scores, single meter, wrong way icon, and countdown.
function SetMsTimerAndScores(timer, scores, meter, wrongWay, showCountdown)
    SetInternalStyle(`msTimer_and_scores`)
    ApplyTimerData(timer)
    ApplyScoreData(scores)
    ApplyMeterData(1, meter)
    UiState.WrongWay.Visible = wrongWay == true
    UiState.Countdown.Visible = showCountdown == true
end

--- @desc Basic timer with optional central countdown.
function SetTimerOnly(timer, showCountdown)
    SetInternalStyle(`cTimer`)
    ApplyTimerData(timer)
    UiState.Countdown.Visible = showCountdown == true
end

--- @desc Style containing 6 dynamic icons, 2 regular meters, and a timer.
function SetTimerAndAvatars(timer, avatars, meters)
    SetInternalStyle(`cTimer_and_avatars`)
    ApplyTimerData(timer)
    if avatars then
        for i = 1, 6 do
            ApplyDynamicIconData(i, avatars[i])
        end
    end
    if meters then
        ApplyMeterData(1, meters[1])
        ApplyMeterData(2, meters[2])
    end
end

--- @desc Timer and one meter.
function SetTimerAndOneMeter(timer, meter)
    SetInternalStyle(`cTimer_and_one_meter`)
    ApplyTimerData(timer)
    ApplyMeterData(1, meter)
end

--- @desc Timer and three meters (supports central countdown).
function SetTimerAndThreeMeters(timer, meters, showCountdown)
    SetInternalStyle(`cTimer_and_two_meters`)
    ApplyTimerData(timer)
    if meters then
        for i = 1, 3 do
            ApplyMeterData(i, meters[i])
        end
    end
    UiState.Countdown.Visible = showCountdown == true
end

--- @desc Timer and four meters.
function SetTimerAndFourMeters(timer, meters)
    SetInternalStyle(`cTimer_and_four_meters`)
    ApplyTimerData(timer)
    if meters then
        for i = 1, 4 do
            ApplyMeterData(i, meters[i])
        end
    end
end

--- @desc Timer and eight meters.
function SetTimerAndEightMeters(timer, meters)
    SetInternalStyle(`cTimer_and_eight_meters`)
    ApplyTimerData(timer)
    if meters then
        for i = 1, 8 do
            ApplyMeterData(i, meters[i])
        end
    end
end

--- @desc Fractional style timer.
function SetFractionTimer(timer)
    SetInternalStyle(`fTimer`)
    ApplyTimerData(timer)
end

--- @desc Fractional timer, scores, and a single meter.
function SetFractionTimerScoresAndMeter(timer, scores, meter)
    SetInternalStyle(`fTimer_scores_and_a_meter`)
    ApplyTimerData(timer)
    ApplyScoreData(scores)
    ApplyMeterData(1, meter)
end

--- @desc Shuts down the UI state.
function ClearUi()
    UiState.Style = 0
    UiState.FlowState = UI_FLOW_STATE.REQUEST_EXIT
end

-- =============================================================================
-- State Machine Maintenance
-- =============================================================================

local FLOW_BLOCK_HASH <const> = -119209833
local STATE_MACHINE_HASH <const> = 1546991729

function MaintainUi()
    if UiState.FlowState == UI_FLOW_STATE.READY_TO_ENTER then
        if UiState.Style == 0 then
            return
        end
        if UiState.FlowBlock == 0 then
            UiState.FlowBlock = UiflowblockRequest(FLOW_BLOCK_HASH)
        end
        if UiflowblockIsLoaded(UiState.FlowBlock) == 0 then
            return
        end
        UiState.FlowState = UI_FLOW_STATE.ENTERING
    elseif UiState.FlowState == UI_FLOW_STATE.ENTERING then
        UiflowblockEnter(UiState.FlowBlock, UiState.Style)
        if UiStateMachineExists(STATE_MACHINE_HASH) == 0 then
            UiStateMachineCreate(STATE_MACHINE_HASH, UiState.FlowBlock)
        end
        if not UiState.Initialized then
            InitializeMainDatabindings()
            UiState.Initialized = true
        end
        EnableHudContext("HUD_CTX_MP_INSTANCED_TOP_RIGHT_HUD")
        UpdateMainUi()
        UiState.FlowState = UI_FLOW_STATE.RUNNING
    elseif UiState.FlowState == UI_FLOW_STATE.RUNNING then
        if UiState.Style == 0 then
            UiState.FlowState = UI_FLOW_STATE.REQUEST_EXIT
            return
        end
        UpdateMainUi()
    elseif UiState.FlowState == UI_FLOW_STATE.REQUEST_EXIT then
        ResetUiState()
        UpdateMainUi()
        DisableHudContext("HUD_CTX_MP_INSTANCED_TOP_RIGHT_HUD")
        if
            UiStateMachineExists(STATE_MACHINE_HASH) and
            UiStateMachineCanRequestTransition(STATE_MACHINE_HASH)
        then
            UiStateMachineRequestExit(STATE_MACHINE_HASH, 0)
            UiState.FlowState = UI_FLOW_STATE.EXITING
        else
            UiState.FlowState = UI_FLOW_STATE.READY_TO_ENTER
        end
    elseif UiState.FlowState == UI_FLOW_STATE.EXITING then
        if UiStateMachineIsExited(STATE_MACHINE_HASH) == 0 then
            if UiStateMachineExists(STATE_MACHINE_HASH) then
                UiStateMachineDestroy(STATE_MACHINE_HASH)
            end
        end
        UiState.FlowState = UI_FLOW_STATE.READY_TO_ENTER
    end
end

Citizen.CreateThread(function()
    ResetUiState()

    while true do
        if UiState.Style == 0 and UiState.FlowState == UI_FLOW_STATE.READY_TO_ENTER then
            Wait(25)
            goto continue
        end

        MaintainUi()
        Wait(0)

        ::continue::
    end
end)
