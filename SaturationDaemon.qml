import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Modules.Plugins
import qs.Services
import "Saturation.js" as Saturation

PluginComponent {
    id: root

    readonly property int percent: Saturation.savedLevel(pluginData)

    // A new namespace needs a new layer surface. Recreate the screen set only
    // when the committed level changes. At 100% there is no layer at all.
    Variants {
        model: CompositorService.isNiri && root.percent !== Saturation.normal ? [root.percent] : []

        delegate: Variants {
            id: level
            required property int modelData
            model: Quickshell.screens

            delegate: PanelWindow {
                required property var modelData
                screen: modelData
                color: "transparent"
                mask: Region {}
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "dms-screen-saturation-" + level.modelData
                WlrLayershell.exclusionMode: ExclusionMode.Ignore
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
            }
        }
    }

    IpcHandler {
        target: "screenSaturation"

        function status(): string {
            return CompositorService.isNiri ? root.percent + "%" : "Requires Niri";
        }

        function set(value: string): string {
            if (!CompositorService.isNiri || !root.pluginService)
                return "Screen Saturation is not available";
            const percent = Number(value);
            if (!/^\d{1,3}$/.test(value) || !Saturation.isLevel(percent))
                return `Use a multiple of ${Saturation.step} from ${Saturation.minimum} to ${Saturation.maximum}`;
            if (percent !== root.percent)
                root.pluginService.savePluginData(root.pluginId, "percent", percent);
            return percent + "%";
        }
    }
}
