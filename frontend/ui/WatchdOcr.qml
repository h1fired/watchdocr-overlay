import QtQuick
import App.Backend
import App.System
import App.Utils
import "qrc:/qml/ui/overlay"
import "qrc:/qml/ui/overlay/components"
import "qrc:/qml/ui/common/components"

Item {
    id: root

    property bool controlsVisible: true
    readonly property string mode: Backend.Mode.mode
    readonly property var unavailable: Backend.Mode.unavailable

    MouseArea {
        anchors.fill: parent
    }

    OverlayScreensPreview {
        id: screensPreview

        active: (
            root.controlsVisible && controlPanel.screensPreviewActive &&
            !root.unavailable.screens_preview
        )
    }

    OverlaySelectionArea {
        id: selectionArea

        visible: root.controlsVisible && !screensPreview.grabbing

        anchors.fill: parent

        mouseSelectionActive: controlPanel.selectionToolActive

        Connections {
            target: selectionArea.area

            function onBoxSelected() {
                visualHints.offset = Qt.point(
                    selectionArea.area.box.x,
                    selectionArea.area.box.y
                );
                visualHints.clear();

                controlPanel.selectionToolActive = false;
            }
        }
    }

    OverlayVisualHints {
        id: visualHints

        visible: (
            !root.unavailable.visual_hints && root.controlsVisible &&
            !selectionArea.loading && !selectionArea.selecting && selectionArea.boxValid
        )

        anchors.fill: parent
    }

    OverlaySelectionAreaHint {
        visible: !root.controlsVisible && selectionArea.boxValid

        x: selectionArea.area.box.x
        y: selectionArea.area.box.y
        width: selectionArea.area.box.width
        height: selectionArea.area.box.height
    }

    ScreenArea {
        id: textViewerScreenArea

        monitor: mouseTrackedMonitor
        enableMonitorMouseTracking: textViewer.dragging

        z: textViewer.dragging ? 10 : 0

        OverlayTextViewer {
            id: textViewer

            visible: Backend.Settings.values.text_viewer_show && !root.unavailable.text_viewer
            opacity: (
                (!controlPanel.selectionToolActive || !root.controlsVisible) &&
                !selectionArea.selecting
            ) ? 1.0 : 0.5

            controlsVisible: root.controlsVisible
            extended: root.controlsVisible
            fitToSelectionAvailable: selectionArea.boxValid

            onCloseRequested: {
                Backend.Settings.set("text_viewer_show", false);
            }

            onFitToSelectionRequested: {
                fitToSelection();
            }

            onVisibleChanged: {
                if (!visible)
                    return;

                if (selectionArea.boxValid) {
                    fitToSelection();
                } else {
                    width = implicitWidth;
                    height = implicitHeight;
                    x = parent.width / 2 - width / 2;
                    y = parent.height / 2 - height / 2;
                }
            }

            function fitToSelection() {
                let area = selectionArea.area;
                let box = area.box;

                let center = area.mapToGlobal(box.x + box.width / 2, box.y + box.height / 2);
                let monitor = textViewerScreenArea.monitorAt(center);
                if (monitor !== -1)
                    textViewerScreenArea.mouseTrackedMonitor = monitor;

                let pos = area.mapToItem(textViewerScreenArea, box.x, box.y);
                textViewer.fitTo(Qt.rect(pos.x, pos.y, box.width, box.height));
            }
        }
    }

    ScreenArea {
        id: screenArea

        visible: root.controlsVisible

        monitor: 0

        OverlayControlPanel {
            id: controlPanel

            y: 20

            anchors.horizontalCenter: parent.horizontalCenter

            height: 44

            onScreensPreviewActiveChanged: {
                if (screensPreviewActive) {
                    screensPreview.updatePreview(true);
                }
            }
        }

        OverlayTextConsole {
            id: textConsole

            visible: (
                Backend.Settings.values.text_console_show && !root.unavailable.text_console &&
                !selectionArea.selecting
            )
            opacity: controlPanel.selectionToolActive ? 0.5 : 1.0

            enableProcessingStageLoader: true

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 20

            translationInfo.sourceLanguage: controlPanel.translationSelector.sourceLanguageName
            translationInfo.targetLanguage: controlPanel.translationSelector.targetLanguageName
        }
    }

    onControlsVisibleChanged: {
        if (!controlsVisible) {
            modeController.cleanUp();
        }
    }

    onModeChanged: {
        visualHints.clear();
        textConsole.clear();
        textViewer.clear();
        controlPanel.screensPreviewActive = false;
    }

    Item {
        id: modeController

        state: "onetime"
        states: [
            State {
                name: "onetime"
                when: root.mode === "onetime"

                PropertyChanges {
                    target: selectionArea
                    loading: Backend.Processor.recognizerStatus === 1
                }

                PropertyChanges {
                    target: System
                    windowTransparentForCapture: false
                }
            },
            State {
                name: "live"
                when: root.mode === "live"

                PropertyChanges {
                    target: selectionArea
                    loading: !Backend.Mode.paused
                }

                PropertyChanges {
                    target: System
                    windowTransparentForCapture: true
                }
            },
        ]

        function cleanUp() {
            if (root.mode === "onetime") {
                selectionArea.cleanUp();
                controlPanel.selectionToolActive = true;
                textConsole.clear();
            }
            visualHints.clear();
        }
    }

    Connections {
        target: Backend.Settings

        property string previousHotkey: ""
        property string previousLivePauseHotkey: ""

        function onSettingsChanged() {
            let hotkey = Backend.Settings.values.overlay_toggle_hotkey;
            if (hotkey !== previousHotkey) {
                Backend.Hotkey.changeOverlayToggleHotkey(hotkey);
                previousHotkey = hotkey;
            }

            let livePauseHotkey = Backend.Settings.values.live_pause_hotkey;
            if (livePauseHotkey !== previousLivePauseHotkey) {
                Backend.Hotkey.changeLivePauseHotkey(livePauseHotkey);
                previousLivePauseHotkey = livePauseHotkey;
            }
        }
    }

    Connections {
        target: Backend.Hotkey

        function onLivePauseToggleRequested() {
            Backend.Mode.togglePause();
        }
    }

    Component.onCompleted: {
        modeController.cleanUp();
    }
}
