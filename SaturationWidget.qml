import QtQuick
import qs.Common
import qs.DCommon.Widgets
import qs.Modules.Plugins
import qs.Services
import "Saturation.js" as Saturation

PluginComponent {
    id: root

    readonly property int percent: Saturation.savedLevel(pluginData)
    readonly property bool supported: CompositorService.isNiri

    ccWidgetIcon: "palette"
    ccWidgetPrimaryText: "Saturation"
    ccWidgetSecondaryText: supported ? percent + "%" : "Requires Niri"
    ccWidgetIsActive: supported && percent !== Saturation.normal
    ccWidgetIsToggle: false
    ccDetailHeight: 132

    function applyLevel(level) {
        if (supported && pluginService && Saturation.isLevel(level) && level !== percent)
            pluginService.savePluginData(pluginId, "percent", level);
    }

    ccDetailContent: Component {
        Column {
            spacing: Theme.spacingS

            StyledText {
                width: parent.width
                text: root.supported ? "0% grayscale · 100% normal · 200% vivid" : "Screen saturation requires Niri."
                wrapMode: Text.WordWrap
            }

            DSlider {
                id: slider
                width: parent.width
                enabled: root.supported
                visible: root.supported
                Accessible.name: "Screen saturation"
                minimum: Saturation.minimum
                maximum: Saturation.maximum
                step: Saturation.step
                unit: "%"
                alwaysShowValue: true

                Binding {
                    slider.value: root.percent
                    when: !slider.isDragging
                    restoreMode: Binding.RestoreNone
                }

                onSliderDragFinished: finalValue => root.applyLevel(finalValue)
            }

            DButton {
                text: "Reset to 100%"
                variant: "outlined"
                visible: root.supported
                enabled: root.percent !== Saturation.normal
                onClicked: root.applyLevel(Saturation.normal)
            }
        }
    }
}
