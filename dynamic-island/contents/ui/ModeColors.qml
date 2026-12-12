pragma Singleton
import QtQuick 2.15

// Single source of truth for pill + card colors (Phase 2). Previously the same
// state (priority mode + install action) was mapped to color in four separate,
// subtly different blocks — background.dominantColor, textDisplay.color,
// AppletCard.cardColor and the ExpandedView install card. Centralizing them here
// removes the drift risk.
//
// Themes (selected in Settings → General):
//   classic  — the original palette; pill bg + flowing rainbow rim + colored cards.
//   midnight — dark version of classic: the pill background stays the idle
//              near-black for every state, while the rim glows in the *classic*
//              mode color. Cards go dark with that same color as a glow border.
//   wood     — warm beige / brown / walnut / mahogany palette. The rim glow is
//              just a tad brighter than the background (no rainbow accents).
//   metal    — gold / bronze / silver / obsidian palette. The rim glow tracks
//              the background like Wood (no rainbow accents): obsidian idle and
//              removals, bronze for installs and LLM, silver for system, and
//              gold for media and completed states.
//
// All functions take `theme` explicitly so callers keep their bindings reactive:
// a theme change re-evaluates every binding that references islandRoot.theme.
QtObject {
    readonly property color ambientSilver: "#C3C8CE"
    readonly property color ambientInk: "#F3F5F7"
    readonly property color ambientHeading: "#D2D6DB"
    readonly property color ambientBase: "#191B1E"
    function ambientAccent(level) {
        if (level === "Critical") return "#FF8585"
        if (level === "Warning") return "#FFD078"
        if (level === "Info") return "#76DBBC"
        return ambientSilver
    }

    id: root

    // --- Classic palette -----------------------------------------------------

    // Classic dominant color (the mode/state color). Used directly as the pill
    // bg for Classic, and as the rim glow source for both Classic and Midnight.
    function classicDominantColor(mode, rawAction, isInstalling, isUninstalling, isInstalled, isUninstalled, isMediaOnly) {
        if (mode === "install") {
            var a = String(rawAction || "")
            if (a.indexOf("remov") >= 0 || a.indexOf("uninstall") >= 0)
                return Qt.rgba(0.75, 0.25, 0.15, 1.0)
            if (a.indexOf("installed") >= 0 || a.indexOf("removed") >= 0)
                return Qt.rgba(0.15, 0.55, 0.25, 1.0)
            return Qt.rgba(0.12, 0.35, 0.65, 1.0)
        }
        if (mode === "media") return Qt.rgba(0.4, 0.2, 0.5, 1.0)
        if (mode === "ambient") return ambientSilver
        if (mode === "llm") return Qt.rgba(0.15, 0.35, 0.4, 1.0)
        if (isInstalling) return Qt.rgba(0.12, 0.35, 0.65, 1.0)
        if (isUninstalling) return Qt.rgba(0.75, 0.25, 0.15, 1.0)
        if (isInstalled) return Qt.rgba(0.15, 0.55, 0.25, 1.0)
        if (isUninstalled) return Qt.rgba(0.6, 0.45, 0.15, 1.0)
        if (isMediaOnly) return Qt.rgba(0.4, 0.2, 0.5, 1.0)
        return Qt.rgba(0.08, 0.08, 0.08, 1.0)
    }

    // --- Metal palette -------------------------------------------------------

    // Obsidian / bronze / silver / gold. Obsidian carries idle and removal
    // states, bronze the active install and LLM work, silver the system mode,
    // and gold the media mode plus completed installs/removals.
    function metalDominantColor(mode, rawAction, isInstalling, isUninstalling, isInstalled, isUninstalled, isMediaOnly) {
        if (mode === "install") {
            var a = String(rawAction || "")
            if (a.indexOf("remov") >= 0 || a.indexOf("uninstall") >= 0)
                return "#15151B"   // obsidian (removing)
            if (a.indexOf("installed") >= 0 || a.indexOf("removed") >= 0)
                return "#9C7A24"   // gold (done)
            return "#8A5A2E"       // bronze (installing)
        }
        if (mode === "media") return "#9C7A24"   // gold
        if (mode === "ambient") return ambientSilver
        if (mode === "llm") return "#8A5A2E"     // bronze
        if (isInstalling) return "#8A5A2E"
        if (isUninstalling) return "#15151B"
        if (isInstalled) return "#9C7A24"
        if (isUninstalled) return "#9C7A24"
        if (isMediaOnly) return "#9C7A24"
        return "#15151B"           // obsidian (idle)
    }

    // --- Wood palette --------------------------------------------------------

    function woodDominantColor(mode, rawAction, isInstalling, isUninstalling, isInstalled, isUninstalled, isMediaOnly) {
        if (mode === "install") {
            var a = String(rawAction || "")
            if (a.indexOf("remov") >= 0 || a.indexOf("uninstall") >= 0)
                return "#5C2E1A"   // deep mahogany (removing)
            if (a.indexOf("installed") >= 0 || a.indexOf("removed") >= 0)
                return "#8B6A44"   // warm tan (done)
            return "#7B5E42"       // brown (installing)
        }
        if (mode === "media") return "#6B3A28"   // mahogany
        if (mode === "ambient") return ambientSilver
        if (mode === "llm") return "#4F3A2A"     // walnut
        if (isInstalling) return "#7B5E42"
        if (isUninstalling) return "#5C2E1A"
        if (isInstalled) return "#8B6A44"
        if (isUninstalled) return "#8B6A44"
        if (isMediaOnly) return "#6B3A28"
        return "#463324"           // dark walnut (idle)
    }

    // --- Pill background -----------------------------------------------------

    function pillColor(theme, mode, rawAction, isInstalling, isUninstalling, isInstalled, isUninstalled, isMediaOnly) {
        if (mode === "ambient") return ambientBase
        if (theme === "midnight")
            // Same near-black as the Classic idle ("Hello, …!") background.
            return Qt.rgba(0.08, 0.08, 0.08, 1.0)
        if (theme === "wood")
            return woodDominantColor(mode, rawAction, isInstalling, isUninstalling, isInstalled, isUninstalled, isMediaOnly)
        if (theme === "metal")
            return metalDominantColor(mode, rawAction, isInstalling, isUninstalling, isInstalled, isUninstalled, isMediaOnly)
        return classicDominantColor(mode, rawAction, isInstalling, isUninstalling, isInstalled, isUninstalled, isMediaOnly)
    }

    // --- Rim glow source -----------------------------------------------------

    // Midnight wants the classic mode color to glow on the dark pill; Wood and
    // Metal glow in their own background; Classic glows in classic.
    function rimGlowColor(theme, mode, rawAction, isInstalling, isUninstalling, isInstalled, isUninstalled, isMediaOnly) {
        if (theme === "wood")
            return woodDominantColor(mode, rawAction, isInstalling, isUninstalling, isInstalled, isUninstalled, isMediaOnly)
        if (theme === "metal")
            return metalDominantColor(mode, rawAction, isInstalling, isUninstalling, isInstalled, isUninstalled, isMediaOnly)
        return classicDominantColor(mode, rawAction, isInstalling, isUninstalling, isInstalled, isUninstalled, isMediaOnly)
    }

    // Wood/Metal keep the rim subtle (just brighter than bg); Classic/Midnight
    // use the flowing mint/purple/gold accent gradient.
    function rimUsesAccentGlow(theme) {
        return theme !== "wood" && theme !== "metal"
    }

    // --- Pill label ----------------------------------------------------------

    // Light label colors work on Classic, Midnight (near-black) and Wood (medium-
    // dark browns) backgrounds alike, so text stays theme-independent.
    function textColor(isInstalling, isUninstalling, isInstalled, isUninstalled, isMediaOnly, isDefaultState) {
        if (isInstalling) return "#E8F4FD"
        if (isUninstalling) return "#FDE8E8"
        if (isInstalled) return "#E8F5E8"
        if (isUninstalled) return "#FDF4E8"
        if (isMediaOnly) return "#F4E8FD"
        if (isDefaultState) return "#E0E0E0"
        return "#FFFFFF"
    }

    // --- Expanded-view card fill ---------------------------------------------

    function classicCardColor(modeId, installModeActive, rawAction) {
        if (modeId === "system") return "#1E4D6B"
        if (modeId === "media") return "#5B2A7A"
        if (modeId === "ambient") return ambientSilver
        if (modeId === "llm") return "#0D5C56"
        if (modeId === "install") {
            if (!installModeActive) return "#1E4A7A"
            var a = String(rawAction || "")
            if (a.indexOf("remov") >= 0 || a.indexOf("uninstall") >= 0) return "#7A2A2A"
            if (a.indexOf("installed") >= 0 || a.indexOf("removed") >= 0) return "#2A6B45"
            return "#1E4A7A"
        }
        return "#2A5A8C"
    }

    function metalCardColor(modeId, installModeActive, rawAction) {
        if (modeId === "system") return "#3E454E"   // steel
        if (modeId === "media") return "#54401A"    // dark gold
        if (modeId === "ambient") return ambientSilver
        if (modeId === "llm") return "#4E3620"      // dark bronze
        if (modeId === "install") {
            if (!installModeActive) return "#232329"
            var a = String(rawAction || "")
            if (a.indexOf("remov") >= 0 || a.indexOf("uninstall") >= 0) return "#1A1A20"
            if (a.indexOf("installed") >= 0 || a.indexOf("removed") >= 0) return "#54401A"
            return "#4E3620"
        }
        return "#232329"
    }

    function woodCardColor(modeId, installModeActive, rawAction) {
        if (modeId === "system") return "#4A3524"   // walnut
        if (modeId === "media") return "#6B3A28"    // mahogany
        if (modeId === "ambient") return ambientSilver
        if (modeId === "llm") return "#5C4632"      // brown
        if (modeId === "install") {
            if (!installModeActive) return "#4F3A2A"
            var a = String(rawAction || "")
            if (a.indexOf("remov") >= 0 || a.indexOf("uninstall") >= 0) return "#5C2E1A"
            if (a.indexOf("installed") >= 0 || a.indexOf("removed") >= 0) return "#8B6A44"
            return "#6E4F36"
        }
        return "#5C4632"
    }

    function cardColor(theme, modeId, installModeActive, rawAction) {
        if (modeId === "ambient") return ambientBase
        if (theme === "midnight")
            return Qt.rgba(0.09, 0.10, 0.13, 1.0)   // near-black card
        if (theme === "wood")
            return woodCardColor(modeId, installModeActive, rawAction)
        if (theme === "metal")
            return metalCardColor(modeId, installModeActive, rawAction)
        return classicCardColor(modeId, installModeActive, rawAction)
    }

    // --- Expanded-view card glow border --------------------------------------

    // Classic cards keep no border (transparent → AppletCard border width 0).
    // Midnight echoes the classic accent color as a glow; Wood/Metal a brighter
    // shade of their own card fill.
    function cardGlowColor(theme, modeId, installModeActive, rawAction) {
        if (modeId === "ambient") return ambientSilver
        if (theme === "midnight")
            return classicCardColor(modeId, installModeActive, rawAction)
        if (theme === "wood")
            return Qt.lighter(woodCardColor(modeId, installModeActive, rawAction), 1.18)
        if (theme === "metal")
            return Qt.lighter(metalCardColor(modeId, installModeActive, rawAction), 1.18)
        return "transparent"
    }
}
