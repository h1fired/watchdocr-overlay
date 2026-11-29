import QtQuick
import QtQuick.Controls.Basic

Slider {
    id: root

    implicitWidth: 140
    implicitHeight: 16

    padding: 0

    background: Rectangle {
        x: root.leftPadding
        y: root.topPadding + root.availableHeight / 2 - height / 2

        width: root.availableWidth
        height: 4

        radius: height / 2
        color: "#242424"

        Rectangle {
            width: root.visualPosition * parent.width
            height: parent.height

            radius: height / 2
            color: root.enabled ? "#75A0FF" : Qt.darker("#75A0FF", 3.0)
        }
    }

    handle: Rectangle {
        x: root.leftPadding + root.visualPosition * (root.availableWidth - width)
        y: root.topPadding + root.availableHeight / 2 - height / 2

        width: 12
        height: 12

        radius: width / 2
        color: root.pressed ? "#F1F1F1" : root.enabled ? "#DBDBDB" : "#151515"
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onPressed: (e) => {
            e.accepted = false;
        }
    }
}
