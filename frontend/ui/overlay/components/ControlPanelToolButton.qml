import QtQuick
import QtQuick.Controls
import App.Backend
import "qrc:/qml/ui/common/controls"

OButton {
    id: root

    property string feature: ""
    readonly property string unavailableReason: (
        feature === "" ? "" : (Backend.Mode.unavailable[feature] ?? "")
    )
    readonly property bool available: unavailableReason === ""

    icon.color: (
        !enabled || !available ? "#A0A0A0" : (checked ? "#75A0FF" : "#E9E9E9")
    )
    icon.width: 22
    icon.height: 22

    background: Rectangle {
        color: (
            !parent.enabled || !root.available ? "transparent" :
            parent.hovered || parent.checked ? "#2C2C2C" : "transparent"
        )
        radius: 6
    }

    ToolTip.visible: hovered && available
    ToolTip.delay: 1000

    MouseArea {
        id: unavailableBlocker

        anchors.fill: parent

        visible: !root.available
        hoverEnabled: true
        acceptedButtons: Qt.AllButtons
    }

    ToolTip {
        visible: unavailableBlocker.containsMouse
        delay: 1000
        text: root.unavailableReason
    }
}
