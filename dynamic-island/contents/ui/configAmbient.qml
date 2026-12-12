import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ColumnLayout {
    property alias cfg_ambientThreshold: threshold.currentIndex
    property alias cfg_ambientEndpoint: endpoint.text
    property alias cfg_ambientModel: modelField.text
    property alias cfg_agentUrl: agent.text
    property alias cfg_shareUsage: shareUsage.checked
    property alias cfg_sharePerProcess: sharePerProcess.checked
    property alias cfg_shareBackground: shareBackground.checked
    property alias cfg_shareForeground: shareForeground.checked
    property alias cfg_shareApps: shareApps.checked
    property alias cfg_shareDownloads: shareDownloads.checked
    property alias cfg_shareNetwork: shareNetwork.checked
    property alias cfg_shareDevices: shareDevices.checked
    property alias cfg_shareConnect: shareConnect.checked
    property alias cfg_shareSoftware: shareSoftware.checked
    property alias cfg_shareApplications: shareApplications.checked
    property alias cfg_shareMedia: shareMedia.checked
    property alias cfg_shareSystem: shareSystem.checked
    property alias cfg_shareInstall: shareInstall.checked
    property alias cfg_shareLlm: shareLlm.checked

    Label {
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        text: "Selected data goes to this API every 5 minutes. Charges may apply."
    }
    RowLayout {
        Label { text: "API base URL" }
        TextField {
            id: endpoint
            Layout.fillWidth: true
            placeholderText: "http://localhost:11434/v1"
        }
    }
    RowLayout {
        Label { text: "Model ID" }
        TextField { id: modelField; Layout.fillWidth: true; placeholderText: "Model served by this endpoint" }
    }
    Label {
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        text: "Use HTTPS or local HTTP. Plasma environment: OPENAI_API_KEY for OpenAI, optional DI_AMBIENT_API_KEY for other servers."
    }
    RowLayout {
        Label { text: "Show on pill" }
        ComboBox { id: threshold; model: ["Critical only", "Warning and Critical", "All levels"] }
    }
    TextField {
        id: agent
        Layout.fillWidth: true
        placeholderText: "Optional agent URL, e.g. https://chatgpt.com/?q={prompt}"
    }
    Label {
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        text: "{prompt} shares findings and a fresh sample via URL on click. This may appear in browser history and server logs."
    }
    ScrollView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        Column {
                CheckBox { id: shareUsage; text: "CPU, GPU and RAM usage" }
                CheckBox { id: sharePerProcess; text: "CPU and RAM by process (includes names)" }
                CheckBox { id: shareBackground; text: "Processes without a Plasma window" }
                CheckBox { id: shareForeground; text: "Focused window process" }
                CheckBox { id: shareApps; text: "Open application processes" }
                CheckBox { id: shareDownloads; text: "Recent Downloads names and partial files" }
                CheckBox { id: shareNetwork; text: "Network byte rates (no contents)" }
                CheckBox { id: shareDevices; text: "Connected USB and Bluetooth devices" }
                CheckBox { id: shareConnect; text: "Reachable KDE Connect devices" }
                CheckBox { id: shareSoftware; text: "OS updates (local package index)" }
                CheckBox { id: shareApplications; text: "Flatpak application updates" }
                CheckBox { id: shareMedia; text: "Media card" }
                CheckBox { id: shareSystem; text: "System card (usage)" }
                CheckBox { id: shareInstall; text: "Packages card" }
                CheckBox { id: shareLlm; text: "Local LLM card" }
        }
    }
}
