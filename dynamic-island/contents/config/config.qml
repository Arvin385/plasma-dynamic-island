import QtQuick 2.15
import org.kde.plasma.configuration 2.0

ConfigModel {
    ConfigCategory {
        name: "General"
        icon: "preferences-desktop"
        source: "configGeneral.qml"
    }
    ConfigCategory {
        name: "Ambient Intelligence"
        icon: "dialog-information"
        source: "configAmbient.qml"
    }
}
