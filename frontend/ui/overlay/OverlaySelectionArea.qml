import QtQuick
import QtQuick.Controls
import App.Backend
import "qrc:/qml/ui/overlay/components"

Item {
    id: root

    property SelectionArea area: area
    property alias loading: area.loading
    readonly property alias selecting: area.selecting
    readonly property bool boxValid: area.boxValid
    property alias mouseSelectionActive: area.mouseSelectionActive

    SelectionArea {
        id: area

        anchors.fill: parent

        onSelectingChanged: {
            if (selecting) {
                Backend.Mode.startSelection();
            }
        }

        onBoxSelected: {
            let absoluteBox = area.relativeToAbsoluteBox(area.box);
            Backend.Mode.releaseSelection(absoluteBox);
        }
    }

    function cleanUp() {
        area.clear();
        Backend.Mode.releaseSelection(Qt.rect(0, 0, 0, 0));
    }
}
