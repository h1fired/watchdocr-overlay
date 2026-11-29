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
    readonly property string mode: controlPanel.mode

    MouseArea {
        anchors.fill: parent
    }

    OverlayScreensPreview {
        id: screensPreview

        active: root.controlsVisible && controlPanel.screensPreviewActive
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
        monitor: mouseTrackedMonitor
        enableMonitorMouseTracking: textViewer.dragging

        z: textViewer.dragging ? 10 : 0

        OverlayTextViewer {
            id: textViewer

            visible: Backend.Settings.values.text_viewer_show
            opacity: (
                (!controlPanel.selectionToolActive || !root.controlsVisible) &&
                !selectionArea.selecting
            ) ? 1.0 : 0.5

            controlsVisible: root.controlsVisible
            extended: root.controlsVisible && !controlPanel.selectionToolActive

            onCloseRequested: {
                Backend.Settings.set("text_viewer_show", false);
            }

            onVisibleChanged: {
                if (visible) {
                    x = parent.width / 2 - width / 2;
                    y = parent.height / 2 - height / 2;
                }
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

            opacity: controlPanel.selectionToolActive ? 0.5 : 1.0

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

    Item {
        id: modeController

        state: "onetime"
        states: [
            State {
                name: "onetime"
                when: root.mode === "onetime"

                PropertyChanges {
                    target: visualHints
                    visible: (
                        !selectionArea.loading && !selectionArea.selecting && selectionArea.boxValid &&
                        (!root.controlsVisible && Backend.Settings.values.visual_hints_show_as_overlay ||
                        root.controlsVisible && Backend.Settings.values.visual_hints_show)
                    )
                }

                PropertyChanges {
                    target: selectionArea
                    loading: Backend.Processor.recognizerStatus === 1
                }

                PropertyChanges {
                    target: textConsole
                    visible: !selectionArea.selecting && Backend.Settings.values.text_console_show
                    enableProcessingStageLoader: true
                }

                PropertyChanges {
                    target: controlPanel
                    btnScreensPreview.enabled: true
                    btnScreensPreview.checked: false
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
                    target: visualHints
                    visible: (
                        !selectionArea.selecting && selectionArea.boxValid &&
                        (!root.controlsVisible && Backend.Settings.values.visual_hints_show_as_overlay ||
                        root.controlsVisible && Backend.Settings.values.visual_hints_show)
                    )
                }

                PropertyChanges {
                    target: selectionArea
                    loading: true
                }

                PropertyChanges {
                    target: textConsole
                    visible: !selectionArea.selecting && Backend.Settings.values.text_console_show
                    enableProcessingStageLoader: false
                }

                PropertyChanges {
                    target: controlPanel
                    btnScreensPreview.enabled: false
                    btnScreensPreview.checked: false
                }

                PropertyChanges {
                    target: System
                    windowTransparentForCapture: true
                }
            },
        ]

        function cleanUp() {
            if (state == "onetime") {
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

        function onSettingsChanged() {
            let hotkey = Backend.Settings.values.overlay_toggle_hotkey;
            if (hotkey !== previousHotkey) {
                Backend.General.changeOverlayToggleHotkey(hotkey);
                previousHotkey = hotkey;
            }
        }
    }

    Component.onCompleted: {
        modeController.cleanUp();
    }
}
