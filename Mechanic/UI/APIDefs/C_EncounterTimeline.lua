-- Generated APIDefinitions for namespace: C_EncounterTimeline
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_EncounterTimeline.AddEditModeEvents"] = {
    key = "C_EncounterTimeline.AddEditModeEvents",
    name = "AddEditModeEvents",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.AddEditModeEvents",
    params = {  },
    returns = { { name = "loopTimerDuration", type = "Seconds", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.AddScriptEvent"] = {
    key = "C_EncounterTimeline.AddScriptEvent",
    name = "AddScriptEvent",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.AddScriptEvent",
    params = { { name = "eventInfo", type = "EncounterTimelineScriptEventRequest", default = nil } },
    returns = { { name = "eventID", type = "EncounterTimelineEventID", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.CancelAllScriptEvents"] = {
    key = "C_EncounterTimeline.CancelAllScriptEvents",
    name = "CancelAllScriptEvents",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.CancelAllScriptEvents",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.CancelEditModeEvents"] = {
    key = "C_EncounterTimeline.CancelEditModeEvents",
    name = "CancelEditModeEvents",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.CancelEditModeEvents",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.CancelScriptEvent"] = {
    key = "C_EncounterTimeline.CancelScriptEvent",
    name = "CancelScriptEvent",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.CancelScriptEvent",
    params = { { name = "eventID", type = "EncounterTimelineEventID", default = nil } },
    returns = {  },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.FinishScriptEvent"] = {
    key = "C_EncounterTimeline.FinishScriptEvent",
    name = "FinishScriptEvent",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.FinishScriptEvent",
    params = { { name = "eventID", type = "EncounterTimelineEventID", default = nil } },
    returns = {  },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.GetCurrentTime"] = {
    key = "C_EncounterTimeline.GetCurrentTime",
    name = "GetCurrentTime",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetCurrentTime",
    params = {  },
    returns = { { name = "currentTime", type = "Seconds", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.GetEventColor"] = {
    key = "C_EncounterTimeline.GetEventColor",
    name = "GetEventColor",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetEventColor",
    params = { { name = "eventID", type = "EncounterTimelineEventID", default = nil }, { name = "overrideTrigger", type = "EncounterEventColorTrigger", default = nil } },
    returns = { { name = "color", type = "colorRGBA", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenEncounterEvent, SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.GetEventCountBySource"] = {
    key = "C_EncounterTimeline.GetEventCountBySource",
    name = "GetEventCountBySource",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetEventCountBySource",
    params = { { name = "source", type = "EncounterTimelineEventSource", default = nil } },
    returns = { { name = "count", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterTimeline.GetEventHighlightTime"] = {
    key = "C_EncounterTimeline.GetEventHighlightTime",
    name = "GetEventHighlightTime",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetEventHighlightTime",
    params = {  },
    returns = { { name = "highlightTime", type = "Seconds", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.GetEventInfo"] = {
    key = "C_EncounterTimeline.GetEventInfo",
    name = "GetEventInfo",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetEventInfo",
    params = { { name = "eventID", type = "EncounterTimelineEventID", default = nil } },
    returns = { { name = "info", type = "EncounterTimelineEventInfo", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenEncounterEvent, SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.GetEventList"] = {
    key = "C_EncounterTimeline.GetEventList",
    name = "GetEventList",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetEventList",
    params = {  },
    returns = { { name = "events", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.GetEventState"] = {
    key = "C_EncounterTimeline.GetEventState",
    name = "GetEventState",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetEventState",
    params = { { name = "eventID", type = "EncounterTimelineEventID", default = nil } },
    returns = { { name = "state", type = "EncounterTimelineEventState", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.GetEventTimeElapsed"] = {
    key = "C_EncounterTimeline.GetEventTimeElapsed",
    name = "GetEventTimeElapsed",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetEventTimeElapsed",
    params = { { name = "eventID", type = "EncounterTimelineEventID", default = nil } },
    returns = { { name = "timeElapsed", type = "Seconds", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.GetEventTimeRemaining"] = {
    key = "C_EncounterTimeline.GetEventTimeRemaining",
    name = "GetEventTimeRemaining",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetEventTimeRemaining",
    params = { { name = "eventID", type = "EncounterTimelineEventID", default = nil } },
    returns = { { name = "timeRemaining", type = "Seconds", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.GetEventTimer"] = {
    key = "C_EncounterTimeline.GetEventTimer",
    name = "GetEventTimer",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetEventTimer",
    params = { { name = "eventID", type = "EncounterTimelineEventID", default = nil } },
    returns = { { name = "duration", type = "LuaDurationObject", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.GetEventTrack"] = {
    key = "C_EncounterTimeline.GetEventTrack",
    name = "GetEventTrack",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetEventTrack",
    params = { { name = "eventID", type = "EncounterTimelineEventID", default = nil } },
    returns = { { name = "track", type = "EncounterTimelineTrack", canBeSecret = false }, { name = "trackSortIndex", type = "luaIndex", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.GetSortedEventList"] = {
    key = "C_EncounterTimeline.GetSortedEventList",
    name = "GetSortedEventList",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetSortedEventList",
    params = { { name = "maxEventCount", type = "number", default = nil }, { name = "maxEventDuration", type = "Seconds", default = nil }, { name = "excludeTerminalStates", type = "bool", default = true }, { name = "excludeHiddenEvents", type = "bool", default = true } },
    returns = { { name = "events", type = "table", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.GetTrackInfo"] = {
    key = "C_EncounterTimeline.GetTrackInfo",
    name = "GetTrackInfo",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetTrackInfo",
    params = { { name = "track", type = "EncounterTimelineTrack", default = nil } },
    returns = { { name = "trackInfo", type = "EncounterTimelineTrackInfo", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.GetTrackList"] = {
    key = "C_EncounterTimeline.GetTrackList",
    name = "GetTrackList",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetTrackList",
    params = {  },
    returns = { { name = "tracks", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.GetTrackMaxEventDuration"] = {
    key = "C_EncounterTimeline.GetTrackMaxEventDuration",
    name = "GetTrackMaxEventDuration",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetTrackMaxEventDuration",
    params = { { name = "track", type = "EncounterTimelineTrack", default = nil } },
    returns = { { name = "maxEventDuration", type = "Seconds", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.GetTrackType"] = {
    key = "C_EncounterTimeline.GetTrackType",
    name = "GetTrackType",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetTrackType",
    params = { { name = "track", type = "EncounterTimelineTrack", default = nil } },
    returns = { { name = "trackType", type = "EncounterTimelineTrackType", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.GetViewType"] = {
    key = "C_EncounterTimeline.GetViewType",
    name = "GetViewType",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.GetViewType",
    params = {  },
    returns = { { name = "viewType", type = "EncounterTimelineViewType", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.HasActiveEvents"] = {
    key = "C_EncounterTimeline.HasActiveEvents",
    name = "HasActiveEvents",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.HasActiveEvents",
    params = {  },
    returns = { { name = "hasActiveEvents", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.HasAnyEvents"] = {
    key = "C_EncounterTimeline.HasAnyEvents",
    name = "HasAnyEvents",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.HasAnyEvents",
    params = {  },
    returns = { { name = "hasAnyEvents", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.HasPausedEvents"] = {
    key = "C_EncounterTimeline.HasPausedEvents",
    name = "HasPausedEvents",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.HasPausedEvents",
    params = {  },
    returns = { { name = "hasPausedEvents", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.HasVisibleEvents"] = {
    key = "C_EncounterTimeline.HasVisibleEvents",
    name = "HasVisibleEvents",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.HasVisibleEvents",
    params = {  },
    returns = { { name = "hasVisibleEvents", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.IsEventBlocked"] = {
    key = "C_EncounterTimeline.IsEventBlocked",
    name = "IsEventBlocked",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.IsEventBlocked",
    params = { { name = "eventID", type = "EncounterTimelineEventID", default = nil } },
    returns = { { name = "blocked", type = "bool", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.IsFeatureAvailable"] = {
    key = "C_EncounterTimeline.IsFeatureAvailable",
    name = "IsFeatureAvailable",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.IsFeatureAvailable",
    params = {  },
    returns = { { name = "isAvailable", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.IsFeatureEnabled"] = {
    key = "C_EncounterTimeline.IsFeatureEnabled",
    name = "IsFeatureEnabled",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.IsFeatureEnabled",
    params = {  },
    returns = { { name = "isAvailableAndEnabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterTimeline.PauseScriptEvent"] = {
    key = "C_EncounterTimeline.PauseScriptEvent",
    name = "PauseScriptEvent",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.PauseScriptEvent",
    params = { { name = "eventID", type = "EncounterTimelineEventID", default = nil } },
    returns = {  },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.ResumeScriptEvent"] = {
    key = "C_EncounterTimeline.ResumeScriptEvent",
    name = "ResumeScriptEvent",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.ResumeScriptEvent",
    params = { { name = "eventID", type = "EncounterTimelineEventID", default = nil } },
    returns = {  },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_EncounterTimeline.SetEventIconTextures"] = {
    key = "C_EncounterTimeline.SetEventIconTextures",
    name = "SetEventIconTextures",
    category = "general",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.SetEventIconTextures",
    params = { { name = "eventID", type = "EncounterTimelineEventID", default = nil }, { name = "includeIcons", type = "EncounterEventIconmask", default = nil }, { name = "textures", type = "table", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterTimeline.SetViewType"] = {
    key = "C_EncounterTimeline.SetViewType",
    name = "SetViewType",
    category = "combat_midnight",
    subcategory = "c_encountertimeline",
    funcPath = "C_EncounterTimeline.SetViewType",
    params = { { name = "viewType", type = "EncounterTimelineViewType", default = nil } },
    returns = {  },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}
