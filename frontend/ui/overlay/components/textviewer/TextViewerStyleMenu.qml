import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import App.Backend
import "qrc:/qml/ui/common/controls"
import "qrc:/qml/ui/common/components"

OMessageBoxFrame {
    id: root

    readonly property int titleBarHeight: 52

    readonly property int rowHeight: 32
    readonly property int labelWidth: 64
    readonly property int valueWidth: 40

    readonly property var savedStyle: Backend.Settings.values.text_viewer_style
    property var style: savedStyle

    readonly property var colorLabels: ({
        "text_color": "Text color",
        "outline_color": "Outline color",
        "background_color": "Background color",
    })
    property string colorKey: "text_color"

    implicitWidth: 560
    implicitHeight: content.implicitHeight + titleBarHeight + 1

    title: "Text viewer style"

    color: "#1A1A1A"
    radius: 15
    border.width: 1
    border.color: "#353535"

    function preview(key, value) {
        let next = Object.assign({}, root.style);
        next[key] = value;
        root.style = next;
    }

    function commit() {
        Backend.Settings.set("text_viewer_style", root.style);
        root.style = Qt.binding(() => root.savedStyle);
    }

    function apply(key, value) {
        root.preview(key, value);
        root.commit();
    }

    component SectionHeader: OText {
        Layout.fillWidth: true
        font.weight: 600
        font.pixelSize: 11
        color: "#8a8a8a"
    }

    component RowLabel: OText {
        Layout.preferredWidth: root.labelWidth
        font.pixelSize: 12
        color: "#d4d4d4"
        elide: Text.ElideRight
    }

    component Section: ColumnLayout {
        Layout.fillWidth: true
        spacing: 8
    }

    component SliderRow: RowLayout {
        id: sliderRow

        property alias label: sliderLabel.text
        property alias slider: rowSlider
        property string valueText

        Layout.fillWidth: true
        Layout.preferredHeight: root.rowHeight
        spacing: 12

        RowLabel {
            id: sliderLabel
        }

        OSlider {
            id: rowSlider

            Layout.fillWidth: true
        }

        OText {
            Layout.preferredWidth: root.valueWidth
            horizontalAlignment: Text.AlignRight
            text: sliderRow.valueText
            font.pixelSize: 12
            font.features: ({ "tnum": 1 })
            color: "#8a8a8a"
        }
    }

    component AlignRow: RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: root.rowHeight
        spacing: 12

        RowLabel {
            text: "Align"
        }

        Rectangle {
            Layout.preferredHeight: root.rowHeight
            implicitWidth: alignButtons.implicitWidth + 6

            radius: 6
            color: "#242424"
            border.width: 1
            border.color: "#2C2C2C"

            RowLayout {
                id: alignButtons

                anchors.fill: parent
                anchors.margins: 3

                spacing: 2

                Repeater {
                    model: [
                        { value: "left", title: "Align left" },
                        { value: "center", title: "Align center" },
                        { value: "right", title: "Align right" },
                    ]

                    OButton {
                        id: alignButton

                        required property var modelData
                        readonly property bool selected: root.style.text_align === modelData.value

                        Layout.fillHeight: true
                        Layout.preferredWidth: 34

                        display: AbstractButton.IconOnly
                        icon.source: "qrc:/qml/resources/icons/align_" + modelData.value + ".svg"
                        icon.width: 14
                        icon.height: 14
                        icon.color: alignButton.selected ? "#E7E7E7"
                            : alignButton.hovered ? "#d4d4d4" : "#8a8a8a"

                        background: Rectangle {
                            radius: 4
                            color: alignButton.selected ? "#414141"
                                : alignButton.hovered ? "#2C2C2C" : "transparent"
                        }

                        ToolTip.visible: hovered
                        ToolTip.delay: 600
                        ToolTip.text: modelData.title

                        onClicked: root.apply("text_align", modelData.value)
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
        }
    }

    component ColorRow: RowLayout {
        id: colorRow

        property alias label: colorLabel.text
        property string key
        readonly property bool selected: root.colorKey === colorRow.key

        Layout.fillWidth: true
        Layout.preferredHeight: root.rowHeight
        spacing: 12

        opacity: colorRow.enabled ? 1.0 : 0.4

        RowLabel {
            id: colorLabel
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            radius: 6
            color: "#242424"
            border.width: 1
            border.color: colorRow.selected ? "#75A0FF"
                : colorMouse.containsMouse ? "#3a3a3a" : "#2C2C2C"

            Behavior on border.color {
                ColorAnimation { duration: 120 }
            }

            Rectangle {
                id: swatch

                anchors.left: parent.left
                anchors.leftMargin: 7
                anchors.verticalCenter: parent.verticalCenter

                width: 18
                height: 18

                radius: 4
                color: root.style[colorRow.key]
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.15)
            }

            OText {
                anchors.left: swatch.right
                anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter

                text: String(root.style[colorRow.key]).toUpperCase()
                font.pixelSize: 12
                font.features: ({ "tnum": 1 })
                color: "#d4d4d4"
            }

            MouseArea {
                id: colorMouse

                anchors.fill: parent

                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onClicked: root.colorKey = colorRow.key
            }
        }
    }

    Item {
        id: content

        width: parent.width
        height: implicitHeight
        implicitHeight: layout.implicitHeight + layout.anchors.bottomMargin

        ColumnLayout {
            id: layout

            anchors.fill: parent
            anchors.margins: 16
            anchors.topMargin: 0

            spacing: 24

            Section {
                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 24

                    SectionHeader {
                        text: "Preview"
                    }

                    OButton {
                        id: btnReset

                        implicitWidth: resetText.implicitWidth + 20
                        implicitHeight: 24

                        ToolTip.visible: hovered
                        ToolTip.delay: 600
                        ToolTip.text: "Reset style to defaults"

                        contentItem: OText {
                            id: resetText

                            text: "Reset"
                            font.pixelSize: 11
                            color: btnReset.hovered ? "#d4d4d4" : "#8a8a8a"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            radius: 6
                            color: btnReset.hovered ? "#262626" : "transparent"
                            border.width: 1
                            border.color: "#2C2C2C"
                        }

                        onClicked: {
                            Backend.Settings.reset("text_viewer_style");
                            root.style = Qt.binding(() => root.savedStyle);
                        }
                    }
                }

                TextViewerStylePreview {
                    Layout.fillWidth: true
                    Layout.preferredHeight: implicitHeight

                    textStyle: root.style
                }
            }

            RowLayout {
                Layout.fillWidth: true

                spacing: 24

                ColumnLayout {
                    id: controls

                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop

                    spacing: 20

                    Section {
                        SectionHeader {
                            text: "Text"
                        }

                        SliderRow {
                            label: "Size"
                            valueText: root.style.font_size + "px"

                            slider.from: 10
                            slider.to: 48
                            slider.stepSize: 1
                            slider.value: root.style.font_size

                            slider.onMoved: {
                                root.preview("font_size", Math.round(slider.value));
                                if (!slider.pressed)
                                    root.commit();
                            }
                            slider.onPressedChanged: {
                                if (!slider.pressed)
                                    root.commit();
                            }
                        }

                        AlignRow {}

                        ColorRow {
                            label: "Color"
                            key: "text_color"
                        }
                    }

                    Section {
                        RowLayout {
                            Layout.fillWidth: true

                            SectionHeader {
                                text: "Outline"
                            }

                            OSwitch {
                                id: switchOutline

                                checked: root.style.outline_enabled

                                onToggled: {
                                    root.apply("outline_enabled", switchOutline.checked);
                                    switchOutline.checked = Qt.binding(() => root.style.outline_enabled);
                                }
                            }
                        }

                        ColorRow {
                            label: "Color"
                            key: "outline_color"
                            enabled: root.style.outline_enabled
                        }
                    }

                    Section {
                        SectionHeader {
                            text: "Background"
                        }

                        ColorRow {
                            label: "Color"
                            key: "background_color"
                        }

                        SliderRow {
                            label: "Opacity"
                            valueText: Math.round(root.style.background_opacity * 100) + "%"

                            slider.from: 0
                            slider.to: 1
                            slider.stepSize: 0.01
                            slider.value: root.style.background_opacity

                            slider.onMoved: {
                                root.preview(
                                    "background_opacity",
                                    Math.round(slider.value * 100) / 100
                                );
                                if (!slider.pressed)
                                    root.commit();
                            }
                            slider.onPressedChanged: {
                                if (!slider.pressed)
                                    root.commit();
                            }
                        }
                    }
                }

                Section {
                    Layout.fillWidth: false
                    Layout.preferredWidth: 220
                    Layout.fillHeight: true

                    SectionHeader {
                        text: root.colorLabels[root.colorKey]
                    }

                    ColorPicker {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        enabled: root.colorKey !== "outline_color" || root.style.outline_enabled
                        opacity: enabled ? 1.0 : 0.4

                        value: root.style[root.colorKey]

                        onMoved: (value) => root.preview(root.colorKey, value)
                        onPicked: (value) => root.apply(root.colorKey, value)
                    }
                }
            }
        }
    }
}
