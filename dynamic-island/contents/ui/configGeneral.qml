import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import org.kde.kirigami 2.20 as Kirigami

Kirigami.FormLayout {
    id: page
    property alias cfg_showSystem: showSystem.checked
    property alias cfg_showMedia: showMedia.checked
    property alias cfg_showLlm: showLlm.checked
    property alias cfg_showInstall: showInstall.checked
    property alias cfg_showAmbient: showAmbient.checked

    Label { text: "Visible mode cards"; font.bold: true }
    CheckBox { id: showSystem; text: "System" }
    CheckBox { id: showMedia; text: "Media" }
    CheckBox { id: showLlm; text: "Local LLM" }
    CheckBox { id: showInstall; text: "Packages" }
    CheckBox { id: showAmbient; text: "Ambient Intelligence" }


    // The cfg_ prefix binds this field to the `userName` entry in config/main.xml.
    property alias cfg_userName: nameField.text

    TextField {
        id: nameField
        Kirigami.FormData.label: "What's your name?"
        placeholderText: "Shown in the idle greeting"
    }

    Label {
        visible: nameField.text.trim() === ""
        Layout.fillWidth: true
        text: "Leave empty to use DI_USER_NAME from ~/.config/dynamic-island.env"
        opacity: 0.7
        wrapMode: Text.WordWrap
        font: Kirigami.Theme.smallFont
    }

    // cfg_theme binds to the `theme` entry in config/main.xml. The combo stores
    // lowercase keys (classic | midnight | wood | metal) so the value is stable
    // regardless of the display label's capitalization.
    property alias cfg_theme: themeCombo.themeKey

    ComboBox {
        id: themeCombo
        Kirigami.FormData.label: "Theme"

        readonly property var keys: ["classic", "midnight", "wood", "metal"]
        readonly property var labels: ["Classic", "Midnight", "Wood", "Metal"]

        property string themeKey: "classic"
        model: labels

        onThemeKeyChanged: {
            var idx = keys.indexOf(themeKey)
            currentIndex = idx >= 0 ? idx : 0
        }
        onActivated: themeKey = keys[index]
    }

    Label {
        Layout.fillWidth: true
        text: {
            switch (themeCombo.themeKey) {
            case "midnight":
                return "Dark pill that keeps the mode color as a glowing rim."
            case "wood":
                return "Warm beige, brown, walnut and mahogany tones."
            case "metal":
                return "Gold, bronze, silver and obsidian tones."
            default:
                return "Original Dynamic Island colors."
            }
        }
        opacity: 0.7
        wrapMode: Text.WordWrap
        font: Kirigami.Theme.smallFont
    }
}
