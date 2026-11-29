import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import App.Backend
import App.Gui
import "qrc:/qml/ui/common/controls"
import "qrc:/qml/ui/overlay/components"

Rectangle {
    id: root

    property alias selectionToolActive: btnToolSelection.checked
    property alias screensPreviewActive: btnScreensPreview.checked
    property TranslationSelector translationSelector: translationSelector

    implicitWidth: row.implicitWidth + (row.anchors.leftMargin * 2)

    radius: 15
    color: "#1A1A1A"
    border.width: 1
    border.color: "#353535"

    component HDivider: Rectangle {
        width: 2

        Layout.fillHeight: true
        Layout.topMargin: 8
        Layout.bottomMargin: 8

        color: "#2F2F2F"
    }

    MouseArea {
        anchors.fill: parent
    }

    RowLayout {
        id: row

        anchors.fill: parent
        anchors.margins: 6
        anchors.leftMargin: 12
        anchors.rightMargin: 12

        spacing: 8

        ActivityBar {
            id: activityBar

            state: Backend.Mode.active ? "live" : (Backend.Mode.paused ? "paused" : "idle")

            Layout.fillHeight: true
            Layout.topMargin: 4
            Layout.bottomMargin: 4
        }

        HDivider {}

        TranslationSelector {
            id: translationSelector

            Layout.fillHeight: true
            Layout.topMargin: 4
            Layout.bottomMargin: 4

            sourceLanguages: Backend.Translation.sourceLanguages
            targetLanguages: Backend.Translation.targetLanguages

            onSourceLanguageChanged: {
                Backend.Translation.setSourceLanguage(sourceLanguage);
            }

            onTargetLanguageChanged: {
                Backend.Translation.setTargetLanguage(targetLanguage);
            }

            onSearchQueryChanged: {
                Backend.Translation.setLanguageSearchQuery(searchQuery);
            }
        }

        HDivider {}

        ModeSelector {
            id: modeSelector

            Layout.fillHeight: true

            currentMode: Backend.Mode.mode

            onModeRequested: (mode) => {
                Backend.Mode.setMode(mode);
            }
        }

        ControlPanelToolButton {
            id: btnLivePause

            Layout.fillHeight: true
            Layout.preferredWidth: height

            feature: "pause"

            icon.source: Backend.Mode.paused
                ? "qrc:/qml/resources/icons/play.svg"
                : "qrc:/qml/resources/icons/pause.svg"
            icon.width: 16
            icon.height: 16

            ToolTip.text: Backend.Mode.paused ? "Resume recognition" : "Pause recognition"

            onClicked: {
                Backend.Mode.togglePause();
            }
        }

        HDivider {
            visible: false
        }

        ControlPanelToolButton {
            id: btnToolSelection

            Layout.fillHeight: true
            Layout.preferredWidth: height

            checkable: true
            icon.source: "qrc:/qml/resources/icons/selection.svg"

            ToolTip.text: "Selection tool"

            onClicked: {
                checked = !checked;
            }
        }

        HDivider {}

        ControlPanelToolButton {
            id: btnScreensPreview

            Layout.fillHeight: true
            Layout.preferredWidth: height

            feature: "screens_preview"

            icon.source: "qrc:/qml/resources/icons/eye.svg"
            icon.width: 20
            icon.height: 20

            ToolTip.text: "Toggle preview"

            onClicked: {
                checked = !checked;
            }

            onCheckedChanged: {
                Backend.Settings.set("screens_preview_enabled", checked);
            }
        }

        HDivider {}

        ControlPanelToolButton {
            id: btnTextConsole

            Layout.fillHeight: true
            Layout.preferredWidth: height

            feature: "text_console"
            checked: Backend.Settings.values.text_console_show

            icon.source: "qrc:/qml/resources/icons/visual_hint.svg"
            icon.width: 20
            icon.height: 20

            ToolTip.text: "Toggle text console visibility"

            onClicked: {
                Backend.Settings.set("text_console_show", !checked);
            }
        }

        ControlPanelToolButton {
            id: btnTextViewer

            Layout.fillHeight: true
            Layout.preferredWidth: height

            feature: "text_viewer"
            checked: Backend.Settings.values.text_viewer_show

            icon.source: "qrc:/qml/resources/icons/text_viewer.svg"
            icon.width: 14
            icon.height: 14

            ToolTip.text: "Toggle text viewer visibility"

            onClicked: {
                Backend.Settings.set("text_viewer_show", !checked);
            }
        }

        HDivider {}

        ControlPanelToolButton {
            id: btnSettings

            Layout.fillHeight: true
            Layout.preferredWidth: height

            icon.source: "qrc:/qml/resources/icons/settings.svg"
            icon.width: 20
            icon.height: 20

            ToolTip.text: "Settings"

            onClicked: {
                Gui.showWindowPopup(settingsMenu);
            }
        }

        Item {
            Layout.fillWidth: true
        }
    }

    SettingsMenu {
        id: settingsMenu

        visible: false
    }

    Connections {
        target: translationSelector

        function onSourceLanguageChanged() {
            Backend.Settings.set("source_language", translationSelector.sourceLanguage);
        }

        function onTargetLanguageChanged() {
            Backend.Settings.set("target_language", translationSelector.targetLanguage);
        }
    }

    Connections {
        target: Backend.Settings

        function onSettingsChanged() {
            btnScreensPreview.checked = Backend.Settings.values.screens_preview_enabled;
        }
    }

    Component.onCompleted: {
        btnScreensPreview.checked = Backend.Settings.values.screens_preview_enabled;
        translationSelector.sourceLanguage = Backend.Settings.values.source_language;
        translationSelector.targetLanguage = Backend.Settings.values.target_language;
    }
}
