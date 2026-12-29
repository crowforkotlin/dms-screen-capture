import QtQuick
import Quickshell
import qs.Common
import qs.Modules.Plugins
import qs.Services
import qs.Widgets
import qs.DCommon.Widgets

PluginComponent {
    id: root

    layerNamespacePlugin: "screen-capture"

    property int langIndex: pluginData.langIndex !== undefined ? pluginData.langIndex : 0
    property bool hideCursor: pluginData.hideCursor || false
    readonly property bool isZh: root.langIndex === 0
    readonly property var t: ({
        "zh": { "title": "截图", "area": "区域截图", "screen": "全屏截图", "window": "窗口截图", "hideCursor": "隐藏鼠标" },
        "en": { "title": "Screenshot", "area": "Area", "screen": "Full Screen", "window": "Window", "hideCursor": "Hide Cursor" }
    })[root.isZh ? "zh" : "en"]

    property string pendingScreenshot: ""
    Timer { id: screenshotTimer; interval: 300; onTriggered: root.execScreenshot() }

    function save(key, value) {
        if (root.pluginService) root.pluginService.savePluginData(root.pluginId, key, value);
    }

    function takeScreenshot(mode) {
        root.pendingScreenshot = mode;
        screenshotTimer.start();
    }

    function execScreenshot() {
        var cmd = ["niri", "msg", "action", root.pendingScreenshot];
        if (root.hideCursor) {
            cmd.push("-p", "false");
        }
        Quickshell.execDetached(cmd);
    }

    horizontalBarPill: Component {
        DIcon { name: "photo_camera"; size: root.iconSize; color: Theme.widgetIconColor; anchors.centerIn: parent }
    }

    verticalBarPill: Component {
        DIcon { name: "photo_camera"; size: root.iconSize; color: Theme.widgetIconColor; anchors.horizontalCenter: parent.horizontalCenter }
    }

    popoutContent: Component {
        PopoutComponent {
            id: popoutColumn
            headerText: root.t.title

            Item {
                width: parent.width
                implicitHeight: menuColumn.implicitHeight + Theme.spacingXS

                Column { id: menuColumn; width: parent.width; spacing: 1

                    StyledRect { width: parent.width; height: 32; radius: Theme.cornerRadius; color: areaMouse.containsMouse ? Theme.surfaceContainerHighest : "transparent"
                        Row { anchors.fill: parent; anchors.leftMargin: Theme.spacingXS; spacing: Theme.spacingXS
                            DIcon { anchors.verticalCenter: parent.verticalCenter; name: "crop_free"; size: 16; color: Theme.surfaceText }
                            StyledText { anchors.verticalCenter: parent.verticalCenter; text: root.t.area; font.pixelSize: Theme.fontSizeSmall; color: Theme.surfaceText }
                        }
                        MouseArea { id: areaMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { popoutColumn.closePopout(); root.takeScreenshot("screenshot"); } }
                    }

                    StyledRect { width: parent.width; height: 32; radius: Theme.cornerRadius; color: screenMouse.containsMouse ? Theme.surfaceContainerHighest : "transparent"
                        Row { anchors.fill: parent; anchors.leftMargin: Theme.spacingXS; spacing: Theme.spacingXS
                            DIcon { anchors.verticalCenter: parent.verticalCenter; name: "desktop_windows"; size: 16; color: Theme.surfaceText }
                            StyledText { anchors.verticalCenter: parent.verticalCenter; text: root.t.screen; font.pixelSize: Theme.fontSizeSmall; color: Theme.surfaceText }
                        }
                        MouseArea { id: screenMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { popoutColumn.closePopout(); root.takeScreenshot("screenshot-screen"); } }
                    }

                    StyledRect { width: parent.width; height: 32; radius: Theme.cornerRadius; color: windowMouse.containsMouse ? Theme.surfaceContainerHighest : "transparent"
                        Row { anchors.fill: parent; anchors.leftMargin: Theme.spacingXS; spacing: Theme.spacingXS
                            DIcon { anchors.verticalCenter: parent.verticalCenter; name: "window"; size: 16; color: Theme.surfaceText }
                            StyledText { anchors.verticalCenter: parent.verticalCenter; text: root.t.window; font.pixelSize: Theme.fontSizeSmall; color: Theme.surfaceText }
                        }
                        MouseArea { id: windowMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { popoutColumn.closePopout(); root.takeScreenshot("screenshot-window"); } }
                    }

                    // Hide cursor toggle
                    StyledRect { width: parent.width; height: 32; radius: Theme.cornerRadius; color: hideMouseArea.containsMouse ? Theme.surfaceContainerHighest : "transparent"
                        Row { anchors.fill: parent; anchors.leftMargin: Theme.spacingXS; spacing: Theme.spacingXS
                            DIcon { anchors.verticalCenter: parent.verticalCenter; name: root.hideCursor ? "visibility_off" : "visibility"; size: 16; color: root.hideCursor ? Theme.primary : Theme.surfaceText }
                            StyledText { anchors.verticalCenter: parent.verticalCenter; text: root.t.hideCursor; font.pixelSize: Theme.fontSizeSmall; color: Theme.surfaceText }
                        }
                        Rectangle { width: 32; height: 18; radius: 9; anchors.right: parent.right; anchors.rightMargin: Theme.spacingXS; anchors.verticalCenter: parent.verticalCenter; color: root.hideCursor ? Theme.primary : Theme.outlineVariant
                            Rectangle { width: 14; height: 14; radius: 7; color: Theme.surface; anchors.verticalCenter: parent.verticalCenter; x: root.hideCursor ? parent.width - width - 2 : 2; Behavior on x { NumberAnimation { duration: 150 } } }
                        }
                        MouseArea { id: hideMouseArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.hideCursor = !root.hideCursor; root.save("hideCursor", root.hideCursor); } }
                    }

                    // Language toggle
                    StyledRect { width: parent.width; height: 32; radius: Theme.cornerRadius; color: langMouse.containsMouse ? Theme.surfaceContainerHighest : "transparent"
                        Row { anchors.fill: parent; anchors.leftMargin: Theme.spacingXS; spacing: Theme.spacingXS
                            DIcon { anchors.verticalCenter: parent.verticalCenter; name: "language"; size: 16; color: Theme.surfaceText }
                            StyledText { anchors.verticalCenter: parent.verticalCenter; text: root.isZh ? "中文" : "English"; font.pixelSize: Theme.fontSizeSmall; color: Theme.primary; font.weight: Font.Bold }
                        }
                        MouseArea { id: langMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.langIndex = root.isZh ? 1 : 0; root.save("langIndex", root.langIndex); } }
                    }
                }
            }
        }
    }

    popoutWidth: 200
    popoutHeight: 210
}
