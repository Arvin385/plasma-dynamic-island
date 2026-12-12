import QtQuick 2.15
import "../code/mode.js" as Mode

Item {
    id: root
    property var islandRoot

    // Theme from the root, defaulted for null-safety in the card bindings.
    readonly property string islandTheme: islandRoot ? islandRoot.theme : "classic"

    implicitWidth: 410
    // 24px of headroom above the top card for the floating minimize button
    implicitHeight: stack.implicitHeight + 24
    width: implicitWidth
    height: implicitHeight

    // Floating minimize — tiny, top-right
    Rectangle {
        width: 20
        height: 20
        radius: 10
        z: 20
        anchors.right: parent.right
        anchors.top: parent.top
        color: Qt.rgba(0.16, 0.16, 0.18, 0.92)
        Text {
            anchors.centerIn: parent
            text: "▾"
            color: "#fff"
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
        MouseArea {
            anchors.fill: parent
            anchors.margins: -6
            cursorShape: Qt.PointingHandCursor
            hoverEnabled: true
            onEntered: if (islandRoot) islandRoot.cancelCollapse()
            onClicked: {
                if (islandRoot) {
                    islandRoot.cancelCollapse()
                    islandRoot.expanded = false
                }
            }
        }
    }

    // Bottom-anchored: the stack hugs the widget pill; the container's top
    // floats just above the first card (headroom for the minimize button).
    Column {
        id: stack
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        spacing: 6

        AppletCard {
            width: parent.width
            islandRoot: root.islandRoot
            visible: islandRoot && islandRoot.settings.showAmbient
            modeId: "ambient"
            title: "Ambient Intelligence"
            active: true
            cardColor: ModeColors.cardColor(islandTheme, modeId)
            glowColor: ModeColors.cardGlowColor(islandTheme, modeId)
            contentComponent: Component {
                Column {
                    spacing: 8
                    Repeater {
                        model: root.islandRoot ? root.islandRoot.ambient.lines : []
                        Row {
                            id: finding
                            width: parent.width
                            spacing: 8
                            readonly property string level: modelData.level || ""
                            readonly property color accent: ModeColors.ambientAccent(level)
                            Rectangle {
                                width: 20
                                height: 20
                                radius: 10
                                color: Qt.alpha(finding.accent, 0.14)
                                Text {
                                    anchors.centerIn: parent
                                    color: finding.accent
                                    font.pixelSize: 14
                                    font.bold: true
                                    text: finding.level === "Critical" ? "!" : finding.level === "Warning" ? "▲" : "i"
                                }
                            }
                            Column {
                                width: finding.width - 20 - finding.spacing
                                spacing: 2
                                Text {
                                    visible: !!finding.level
                                    text: finding.level
                                    color: finding.accent
                                    font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                }
                                Text {
                                    width: parent.width
                                    textFormat: Text.PlainText
                                    text: modelData.summary
                                    color: ModeColors.ambientInk
                                    font.pixelSize: 16
                                    wrapMode: Text.Wrap
                                }
                            }
                        }
                    }
                }
            }
        }
        AppletCard {
            width: parent.width
            islandRoot: root.islandRoot
            modeId: "system"
            visible: islandRoot && islandRoot.settings.showSystem
            title: "System"
            alwaysShow: true
            cardColor: ModeColors.cardColor(islandTheme, "system")
            glowColor: ModeColors.cardGlowColor(islandTheme, "system")
            contentComponent: systemBody
        }
        AppletCard {
            width: parent.width
            islandRoot: root.islandRoot
            modeId: "media"
            visible: islandRoot && islandRoot.settings.showMedia
            title: "Media"
            alwaysShow: true
            active: islandRoot && islandRoot.mediaModeActive
            cardColor: ModeColors.cardColor(islandTheme, "media")
            glowColor: ModeColors.cardGlowColor(islandTheme, "media")
            contentComponent: mediaBody
        }
        AppletCard {
            width: parent.width
            islandRoot: root.islandRoot
            modeId: "llm"
            visible: islandRoot && islandRoot.settings.showLlm
            title: "Local LLM"
            alwaysShow: true
            active: islandRoot && islandRoot.llmModeActive
            cardColor: ModeColors.cardColor(islandTheme, "llm")
            glowColor: ModeColors.cardGlowColor(islandTheme, "llm")
            contentComponent: llmBody
        }
        AppletCard {
            width: parent.width
            islandRoot: root.islandRoot
            modeId: "install"
            visible: islandRoot && islandRoot.settings.showInstall
            title: "Packages"
            alwaysShow: true
            active: islandRoot && islandRoot.installModeActive
            cardColor: ModeColors.cardColor(
                islandTheme,
                "install",
                islandRoot && islandRoot.installModeActive,
                String((islandRoot && islandRoot.installData && islandRoot.installData.action) || "")
            )
            glowColor: ModeColors.cardGlowColor(
                islandTheme,
                "install",
                islandRoot && islandRoot.installModeActive,
                String((islandRoot && islandRoot.installData && islandRoot.installData.action) || "")
            )
            contentComponent: installBody
        }
    }

    Component {
        id: systemBody
        Text {
            width: parent ? parent.width : 360
            textFormat: Text.PlainText
            text: Mode.systemText(islandRoot ? islandRoot.sysData : {}, true)
            color: "#FFFFFF"
            font.pixelSize: 16
            font.weight: Font.Medium
            font.family: islandRoot ? islandRoot.uiFont : "sans-serif"
            wrapMode: Text.Wrap
        }
    }

    Component {
        id: mediaBody
        Column {
            spacing: 2
            width: parent ? parent.width : 360
            property bool live: islandRoot && islandRoot.mediaModeActive
            property var m: islandRoot ? islandRoot.mediaData : ({})
            Text {
                width: parent.width
                text: live
                    ? (function () {
                        var t = m.title || "—"
                        var a = m.artist || ""
                        return a ? (t + "  —  " + a) : t
                    })()
                    : "No media currently playing"
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
                color: live ? "#FFFFFF" : Qt.rgba(1, 1, 1, 0.55)
                font.pixelSize: live ? 16 : 14
                font.weight: live ? Font.DemiBold : Font.Medium
                font.family: islandRoot ? islandRoot.uiFont : "sans-serif"
            }
            Text {
                width: parent.width
                visible: live
                text: {
                    var parts = []
                    if (m.source) parts.push(m.source)
                    if (m.speaker) parts.push(m.speaker)
                    return parts.join(" · ")
                }
                color: Qt.rgba(1, 1, 1, 0.55)
                font.pixelSize: 14
                elide: Text.ElideRight
                font.family: islandRoot ? islandRoot.uiFont : "sans-serif"
            }
        }
    }

    Component {
        id: llmBody
        Column {
            spacing: 2
            width: parent ? parent.width : 360
            property bool live: islandRoot && islandRoot.llmModeActive
            property var l: islandRoot ? islandRoot.llmData : ({})
            Text {
                width: parent.width
                text: live
                    ? ((l.model || "Model") + "  ·  " + (l.runner || "?") + "  ·  ctx " + (l.context || "—"))
                    : "No local models detected"
                color: live ? "#FFFFFF" : Qt.rgba(1, 1, 1, 0.55)
                font.pixelSize: 16
                font.weight: live ? Font.DemiBold : Font.Medium
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                font.family: islandRoot ? islandRoot.uiFont : "sans-serif"
            }
            Text {
                width: parent.width
                visible: live
                text: {
                    var sizeMb = Number(l.ram_mb || l.size_mb || 0)
                    var sizeLabel = sizeMb >= 1024
                        ? (sizeMb / 1024).toFixed(2) + " GB"
                        : Math.round(sizeMb) + " MB"
                    var phase = String(l.phase || "idle")
                    var tps = Number(l.tokens_per_second || 0)
                    var phaseTxt
                    if (phase === "idle")
                        phaseTxt = "idle"
                    else if (tps > 0)
                        phaseTxt = tps.toFixed(1) + " tok/s"
                    else
                        phaseTxt = "processing"
                    return "CPU " + Math.round(Number(l.cpu || 0)) + "%"
                         + " · RAM " + sizeLabel
                         + " · GPU " + Math.round(Number(l.gpu || 0)) + "%"
                         + " · " + phaseTxt
                }
                color: Qt.rgba(1, 1, 1, 0.8)
                font.pixelSize: 14
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                font.family: islandRoot ? islandRoot.uiFont : "sans-serif"
            }
        }
    }

    Component {
        id: installBody
        Column {
            spacing: 2
            width: parent ? parent.width : 360
            property bool live: islandRoot && islandRoot.installModeActive
            property var i: islandRoot ? islandRoot.installData : ({})
            Text {
                width: parent.width
                text: live
                    ? ((i.action || "") + " " + (i.package || "")).trim()
                    : "No current installations occurring"
                color: live ? "#FFFFFF" : Qt.rgba(1, 1, 1, 0.55)
                font.pixelSize: 16
                font.weight: live ? Font.DemiBold : Font.Medium
                elide: Text.ElideRight
                wrapMode: Text.Wrap
            maximumLineCount: 2
                font.family: islandRoot ? islandRoot.uiFont : "sans-serif"
            }
            Text {
                width: parent.width
                text: live ? (i.command || "") : ""
                visible: live && text.length > 0
                color: Qt.rgba(1, 1, 1, 0.55)
                font.pixelSize: 14
                wrapMode: Text.WrapAnywhere
                maximumLineCount: 2
                elide: Text.ElideRight
                font.family: islandRoot ? islandRoot.uiFont : "sans-serif"
            }
        }
    }

    HoverHandler {
        onHoveredChanged: {
            if (!islandRoot) return
            if (hovered) islandRoot.cancelCollapse()
            else islandRoot.scheduleCollapse()
        }
    }
}
