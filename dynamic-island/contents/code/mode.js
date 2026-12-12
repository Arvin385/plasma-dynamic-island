// Priority resolution + pill display-text builder. Extracted from main.qml
// (Phase 2). Pure functions: callers pass in the current widget state, so the
// reactive binding graphs in main.qml stay intact (these are only called from
// inside property/function bindings that already depend on the inputs).

// Default priority when the user has not pinned a mode.
function defaultPriority(installModeActive, mediaModeActive, llmModeActive) {
    if (installModeActive) return "install"
    if (mediaModeActive) return "media"
    if (llmModeActive) return "llm"
    return "idle"
}

// Resolve the effective priority mode, honoring a sticky user selection that is
// still backed by a live signal.
function resolvePriority(userSticky, installModeActive, mediaModeActive, llmModeActive, defaultPri) {
    if (userSticky === "install" && installModeActive) return "install"
    if (userSticky === "media" && mediaModeActive) return "media"
    if (userSticky === "llm" && llmModeActive) return "llm"
    if (userSticky === "system") return "system"
    return defaultPri
}

// Build the pill label for a given mode. `d` carries the widget state:
//   installData, mediaData, mediaText, llmData,
//   pillLlmModel, pillLlmPhase, pillLlmTps,
//   sysData, userSticky, idleGreeting, formatMediaText (function)
function getDisplayText(mode, d) {
    if (mode === "install") {
        var a = (d.installData && d.installData.action) ? String(d.installData.action) : ""
        var pkg = (d.installData && d.installData.package) ? String(d.installData.package) : ""
        if (a.indexOf("install") >= 0 && a.indexOf("installed") < 0)
            return "INSTALLING " + pkg.toUpperCase() + " ▼"
        if (a.indexOf("remov") >= 0 || a.indexOf("uninstall") >= 0)
            return "REMOVING " + pkg.toUpperCase() + " ×"
        if (a.indexOf("installed") >= 0)
            return pkg.toUpperCase() + " INSTALLED ✓"
        if (a.indexOf("removed") >= 0)
            return pkg.toUpperCase() + " REMOVED"
        return (pkg || a || "PACKAGE").toUpperCase()
    }
    if (mode === "media") {
        var t = (d.mediaData && d.mediaData.title) ? String(d.mediaData.title) : d.mediaText
        var ar = (d.mediaData && d.mediaData.artist) ? String(d.mediaData.artist) : ""
        if (t && ar) return "♫ " + t + " — " + ar
        if (t) return d.formatMediaText(t)
        return "♫ Media"
    }
    if (mode === "llm") {
        var model = d.pillLlmModel || ((d.llmData && d.llmData.model) ? String(d.llmData.model) : "LLM")
        if (d.pillLlmPhase === "idle")
            return model + " · idle"
        if (d.pillLlmTps > 0)
            return model + " · " + d.pillLlmTps.toFixed(1) + " tok/s"
        return model + " · processing"
    }
    // Idle: greeting on the pill. System metrics only when System is prioritized.
    if (mode === "system" && d.userSticky === "system") {
        return systemText(d.sysData || {}, false)
    }
    return d.idleGreeting
}

function percentage(value) {
    return typeof value === "number" && value >= 0 && value <= 100
        ? Math.round(value) + "%" : "N/A"
}

function systemText(data, expanded) {
    var text = "CPU " + percentage(data.cpu) + " · RAM " + percentage(data.ram)
    var gpus = data.gpus || []
    if (!gpus.length) return text + " · GPU N/A"
    for (var i = 0; i < gpus.length; ++i) {
        var label = expanded && gpus[i].name ? gpus[i].name : "GPU" + i
        text += (expanded ? "\n" : " · ") + label + " " + percentage(gpus[i].util)
    }
    return text
}
