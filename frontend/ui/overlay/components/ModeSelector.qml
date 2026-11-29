import QtQuick
import QtQuick.Layouts
import "qrc:/qml/ui/common/controls"

Rectangle {
    id: root

    property string currentMode: "onetime"
    signal modeRequested(string mode)

    ListModel {
        id: modesModel

        ListElement {
            name: "onetime"
            title: "One-time"
        }

        ListElement {
            name: "live"
            title: "Live"
        }
    }

    implicitWidth: row.implicitWidth + 8

    radius: 6

    color: "#2C2C2C"

    RowLayout {
        id: row

        anchors.fill: parent
        anchors.margins: 4
        spacing: 4

        Repeater {
            model: modesModel

            OButton {
                Layout.fillHeight: true
                Layout.preferredWidth: implicitWidth + 12

                checked: root.currentMode === model.name

                background: Rectangle {
                    color: checked ? "#414141" : "transparent"
                    radius: 4
                }

                text: model.title
                font.family: "Segoe UI"
                font.weight: 600
                font.pixelSize: 12
                palette.buttonText: hovered ? "#E7E7E7" : "#ADADAD"
                palette.brightText : "#E7E7E7"

                onClicked: {
                    root.modeRequested(model.name);
                }
            }
        }
    }
}