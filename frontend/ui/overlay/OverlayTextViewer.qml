import QtQuick
import QtQuick.Controls
import App.Backend
import App.Gui
import "qrc:/qml/ui/common/controls"
import "qrc:/qml/ui/overlay/components/textviewer"

Rectangle {
    id: root

    property bool extended: false
    property bool controlsVisible: false
    property bool fitToSelectionAvailable: false

    readonly property int minimumWidth: 72
    readonly property int minimumHeight: 72

    property int dragMargin: 16
    readonly property bool dragging: mouse.drag.active || mouseResize.drag.active

    readonly property var textStyle: Backend.Settings.values.text_viewer_style

    property int maxHistorySize: 4
    property real previousOpacity: 0.5
    property int previousLifetime: 3000
    property int fadeDuration: 400

    readonly property ListModel history: ListModel {}

    signal closeRequested()
    signal fitToSelectionRequested()

    clip: true

    x: dragMargin
    y: dragMargin

    implicitWidth: 500
    implicitHeight: 120

    radius: 15
    color: root.controlsVisible
        ? Qt.rgba(0.024, 0.024, 0.024, 0.7)
        : Qt.alpha(root.textStyle.background_color, root.textStyle.background_opacity)
    border.width: 1
    border.color: (
        mouse.containsMouse || mouse.drag.active ||
        mouseResize.containsMouse || mouseResize.drag.active
    )
        ? Qt.rgba(0.3, 0.3, 0.3, 1.0)
        : Qt.rgba(0.3, 0.3, 0.3, 0.0)

    Column {
        id: entries

        width: parent.width - (anchors.margins * 2)

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.margins: 16
        anchors.bottom: parent.bottom

        Repeater {
            model: root.history

            delegate: Text {
                required property int index
                required property string entry
                readonly property bool isPrevious: index < root.history.count - 1

                id: entryText

                width: entries.width
                text: entry

                font.family: "Segoe UI"
                font.weight: 600
                font.pixelSize: root.textStyle.font_size
                color: root.textStyle.text_color
                style: root.textStyle.outline_enabled ? Text.Outline : Text.Normal
                styleColor: root.textStyle.outline_color
                wrapMode: Text.WordWrap
                textFormat: Text.RichText
                horizontalAlignment: ({
                    "left": Text.AlignLeft,
                    "center": Text.AlignHCenter,
                    "right": Text.AlignRight,
                })[root.textStyle.text_align] ?? Text.AlignLeft

                opacity: isPrevious ? root.previousOpacity : 1

                Timer {
                    interval: root.previousLifetime
                    running: isPrevious
                    onTriggered: fadeOut.start()
                }

                NumberAnimation {
                    id: fadeOut

                    target: entryText
                    property: "opacity"
                    to: 0
                    duration: root.fadeDuration
                    easing.type: Easing.OutQuad

                    onFinished: Qt.callLater(root.removeEntry, entryText.index)
                }
            }
        }
    }

    MouseArea {
        id: mouse

        visible: root.extended
        enabled: root.extended

        anchors.fill: parent

        hoverEnabled: true
        cursorShape: Qt.SizeAllCursor

        drag.target: parent
        drag.axis: Drag.XAndYAxis
        drag.minimumX: root.dragMargin
        drag.minimumY: root.dragMargin
        drag.maximumX: parent.parent.width - parent.width - root.dragMargin
        drag.maximumY: parent.parent.height - parent.height - root.dragMargin
    }

    OButton {
        width: 20
        height: 20

        visible: root.extended
        enabled: root.extended

        anchors.right: parent.right
        anchors.bottom: parent.bottom

        icon.source: "qrc:/qml/resources/icons/resize_angle.svg"
        icon.width: 16
        icon.height: 16
        icon.color: "#414141"

        background: Item {}

        MouseArea {
            id: mouseResize

            property point startPos: Qt.point(0, 0)

            anchors.fill: parent

            hoverEnabled: true
            cursorShape: Qt.SizeFDiagCursor

            onPressed: {
                startPos = Qt.point(mouseX, mouseY);
            }

            onMouseXChanged: {
                if (!pressed)
                    return

                let expWidth = root.width + mouseX - startPos.x;
                if (expWidth < root.minimumWidth)
                    expWidth = root.minimumWidth;

                let maxWidth = root.parent.width - root.x - root.dragMargin;
                expWidth = root.clampTo(expWidth, 0, maxWidth);

                root.width = expWidth;
            }

            onMouseYChanged: {
                if (!pressed)
                    return

                let expHeight = root.height + mouseY - startPos.y;
                if (expHeight < root.minimumHeight)
                    expHeight = root.minimumHeight;

                let maxHeight = root.parent.height - root.y - root.dragMargin;
                expHeight = root.clampTo(expHeight, 0, maxHeight);

                root.height = expHeight;
            }
        }
    }

    OButton {
        id: btnClose

        visible: root.extended

        width: 28
        height: 28

        anchors.top: parent.top
        anchors.topMargin: 8
        anchors.right: parent.right
        anchors.rightMargin: 8

        icon.source: "qrc:/qml/resources/icons/close.svg"
        icon.width: 12
        icon.height: 12
        icon.color: "#E2E2E2"

        background: Item {}

        onClicked: root.closeRequested()
    }

    OButton {
        id: btnStyle

        visible: root.extended

        width: 28
        height: 28

        anchors.top: parent.top
        anchors.topMargin: 8
        anchors.right: btnClose.left

        icon.source: "qrc:/qml/resources/icons/palette.svg"
        icon.width: 14
        icon.height: 14
        icon.color: "#E2E2E2"

        background: Item {}

        onClicked: Gui.showWindowPopup(styleMenu)
    }

    OButton {
        id: btnFitToSelection

        visible: root.extended
        enabled: root.fitToSelectionAvailable
        opacity: enabled ? 1.0 : 0.4

        width: 28
        height: 28

        anchors.top: parent.top
        anchors.topMargin: 8
        anchors.right: btnStyle.left

        icon.source: "qrc:/qml/resources/icons/fit_selection.svg"
        icon.width: 14
        icon.height: 14
        icon.color: "#E2E2E2"

        background: Item {}

        ToolTip.visible: hovered
        ToolTip.delay: 600
        ToolTip.text: "Fit to selection area"

        onClicked: root.fitToSelectionRequested()
    }

    TextViewerStyleMenu {
        id: styleMenu

        visible: false
    }

    function removeEntry(index) {
        if (index < history.count)
            history.remove(index)
    }

    function clear() {
        root.history.clear()
    }

    // One-time geometry set (no binding); rect is in parent coordinates
    function fitTo(rect) {
        let maxWidth = root.parent.width - root.dragMargin * 2;
        let maxHeight = root.parent.height - root.dragMargin * 2;

        root.width = clampTo(rect.width, root.minimumWidth, maxWidth);
        root.height = clampTo(rect.height, root.minimumHeight, maxHeight);

        root.x = clampTo(rect.x, root.dragMargin, root.parent.width - root.width - root.dragMargin);
        root.y = clampTo(rect.y, root.dragMargin, root.parent.height - root.height - root.dragMargin);
    }

    function clampTo(value, min, max) {
        return Math.min(Math.max(value, min), max);
    }

    Connections {
        target: Backend.Processor
        enabled: root.visible

        function onResultReceived(json) {
            let data = JSON.parse(json)
            let text = data.translated_text

            let last = root.history.count - 1
            if (last >= 0 && text === root.history.get(last).entry)
                return

            if (root.history.count >= root.maxHistorySize)
                root.history.remove(0)
            root.history.append({ entry: text })
        }
    }
}
