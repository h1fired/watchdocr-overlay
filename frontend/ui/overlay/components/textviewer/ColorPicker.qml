import QtQuick
import QtQuick.Layouts
import "qrc:/qml/ui/common/controls"

ColumnLayout {
    id: root

    property string value: "#000000"

    signal moved(string value)
    signal picked(string value)

    property real hue: 0
    property real saturation: 0
    property real brightness: 0

    readonly property bool dragging: svMouse.pressed || hueMouse.pressed
    readonly property color _valueColor: root.value

    spacing: 12

    function toHex(h, s, v) {
        return Qt.hsva(h, s, v, 1).toString().toUpperCase();
    }

    function normalize(text) {
        let hex = text.trim().replace(/^#/, "");
        return /^[0-9A-Fa-f]{6}$/.test(hex) ? "#" + hex.toUpperCase() : "";
    }

    function syncFromValue() {
        if (root.dragging)
            return;

        let c = root._valueColor;
        if (c.hsvValue > 0 && c.hsvSaturation > 0)
            root.hue = c.hsvHue;
        if (c.hsvValue > 0)
            root.saturation = c.hsvSaturation;
        root.brightness = c.hsvValue;
    }

    function emitMoved() {
        root.moved(root.toHex(root.hue, root.saturation, root.brightness));
    }

    function emitPicked() {
        root.picked(root.toHex(root.hue, root.saturation, root.brightness));
    }

    on_ValueColorChanged: root.syncFromValue()
    Component.onCompleted: root.syncFromValue()

    Rectangle {
        id: svArea

        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 120

        radius: 6
        color: Qt.hsva(root.hue, 1, 1, 1)

        Rectangle {
            anchors.fill: parent
            radius: parent.radius

            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#FFFFFFFF" }
                GradientStop { position: 1.0; color: "#00FFFFFF" }
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius

            gradient: Gradient {
                GradientStop { position: 0.0; color: "#00000000" }
                GradientStop { position: 1.0; color: "#FF000000" }
            }
        }

        Rectangle {
            x: root.saturation * (parent.width - width)
            y: (1 - root.brightness) * (parent.height - height)

            width: 14
            height: 14

            radius: width / 2
            color: root.value
            border.width: 2
            border.color: "#F1F1F1"
        }

        MouseArea {
            id: svMouse

            anchors.fill: parent
            cursorShape: Qt.CrossCursor

            function update(mouse) {
                root.saturation = Math.min(Math.max(mouse.x / width, 0), 1);
                root.brightness = 1 - Math.min(Math.max(mouse.y / height, 0), 1);
                root.emitMoved();
            }

            onPressed: (mouse) => update(mouse)
            onPositionChanged: (mouse) => update(mouse)
            onReleased: root.emitPicked()
        }
    }

    Rectangle {
        id: hueBar

        Layout.fillWidth: true
        Layout.preferredHeight: 12

        radius: height / 2

        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0 / 6; color: "#FF0000" }
            GradientStop { position: 1 / 6; color: "#FFFF00" }
            GradientStop { position: 2 / 6; color: "#00FF00" }
            GradientStop { position: 3 / 6; color: "#00FFFF" }
            GradientStop { position: 4 / 6; color: "#0000FF" }
            GradientStop { position: 5 / 6; color: "#FF00FF" }
            GradientStop { position: 6 / 6; color: "#FF0000" }
        }

        Rectangle {
            x: root.hue * (parent.width - width)
            anchors.verticalCenter: parent.verticalCenter

            width: 14
            height: 14

            radius: width / 2
            color: Qt.hsva(root.hue, 1, 1, 1)
            border.width: 2
            border.color: "#F1F1F1"
        }

        MouseArea {
            id: hueMouse

            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor

            function update(mouse) {
                root.hue = Math.min(Math.max(mouse.x / width, 0), 1);
                root.emitMoved();
            }

            onPressed: (mouse) => update(mouse)
            onPositionChanged: (mouse) => update(mouse)
            onReleased: root.emitPicked()
        }
    }

    OTextField {
        id: hexField

        Layout.fillWidth: true
        Layout.preferredHeight: 32

        text: root.value.toUpperCase()

        validator: RegularExpressionValidator {
            regularExpression: /#?[0-9A-Fa-f]{0,6}/
        }

        onEditingFinished: {
            let value = root.normalize(text);
            if (value !== "" && value !== root.value.toUpperCase())
                root.picked(value);
            text = Qt.binding(() => root.value.toUpperCase());
        }
    }
}
