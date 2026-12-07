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
    readonly property int sharpness: Saturation.savedSharpness(pluginData)
    readonly property string effectNamespace: Saturation.layerNamespace(percent, sharpness)

    // A new namespace needs a new layer surface. Recreate the screen set only
    // when a committed level changes. When both are neutral, there is no layer.
    Variants {
        model: CompositorService.isNiri && root.effectNamespace !== "" ? [root.effectNamespace] : []

        delegate: Variants {
            id: level
            required property string modelData
            model: Quickshell.screens

            delegate: PanelWindow {
                required property var modelData
                screen: modelData
                color: "transparent"
                mask: Region {}
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: level.modelData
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

        function sharpnessStatus(): string {
            if (!CompositorService.isNiri)
                return "Requires Niri";
            return root.pluginData.sharpnessEnabled === true ? root.sharpness + "%" : "Enable Sharpness in the plugin settings first";
        }

        function setSharpness(value: string): string {
            if (!CompositorService.isNiri || !root.pluginService)
                return "Screen Sharpness is not available";
            if (root.pluginData.sharpnessEnabled !== true)
                return "Enable Sharpness in the plugin settings first";
            const sharpness = Number(value);
            if (!/^\d{3}$/.test(value) || !Saturation.isSharpness(sharpness))
                return `Use a multiple of ${Saturation.step} from ${Saturation.normal} to ${Saturation.sharpnessMaximum}`;
            if (sharpness !== root.sharpness)
                root.pluginService.savePluginData(root.pluginId, "sharpnessPercent", sharpness);
            return sharpness + "%";
        }
    }
}
