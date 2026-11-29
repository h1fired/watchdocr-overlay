import QtQuick

Rectangle {
    id: root

    required property var textStyle

    property int cellSize: 10

    implicitHeight: 136

    radius: 8
    color: "transparent"

    Canvas {
        id: checker

        anchors.fill: parent

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            let ctx = getContext("2d");
            ctx.reset();
            ctx.beginPath();
            ctx.roundedRect(0, 0, width, height, root.radius, root.radius);
            ctx.clip();
            ctx.fillStyle = "#2A2A2A";
            ctx.fillRect(0, 0, width, height);
            ctx.fillStyle = "#333333";
            for (let y = 0; y < height; y += root.cellSize) {
                for (let x = 0; x < width; x += root.cellSize) {
                    if ((x / root.cellSize + y / root.cellSize) % 2 === 0)
                        ctx.fillRect(x, y, root.cellSize, root.cellSize);
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent

        radius: 8
        color: Qt.alpha(root.textStyle.background_color, root.textStyle.background_opacity)
        clip: true

        Column {
            width: parent.width - (anchors.margins * 2)

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.margins: 16

            Repeater {
                model: [
                    { text: "Previous translated line", previous: true },
                    { text: "Current translated line of the text", previous: false },
                ]

                delegate: Text {
                    required property var modelData

                    width: parent.width
                    text: modelData.text

                    font.family: "Segoe UI"
                    font.weight: 600
                    font.pixelSize: root.textStyle.font_size
                    color: root.textStyle.text_color
                    style: root.textStyle.outline_enabled ? Text.Outline : Text.Normal
                    styleColor: root.textStyle.outline_color
                    wrapMode: Text.WordWrap
                    horizontalAlignment: ({
                        "left": Text.AlignLeft,
                        "center": Text.AlignHCenter,
                        "right": Text.AlignRight,
                    })[root.textStyle.text_align] ?? Text.AlignLeft

                    opacity: modelData.previous ? 0.5 : 1
                }
            }
        }
    }
}
