import QtQuick
import qs.Common
import qs.DCommon.Widgets
import qs.Modules.Plugins
import qs.Services
import "Saturation.js" as Saturation

PluginComponent {
    id: root

    readonly property int percent: Saturation.savedLevel(pluginData)
    readonly property int sharpness: Saturation.savedSharpness(pluginData)
    readonly property bool supported: CompositorService.isNiri
    readonly property bool showSharpness: supported && pluginData.sharpnessEnabled === true
    property real detailContentHeight: 0

    ccWidgetIcon: "palette"
    ccWidgetPrimaryText: showSharpness ? "Display filters" : "Saturation"
    ccWidgetSecondaryText: !supported ? "Requires Niri" : showSharpness ? `Sat ${percent}% · Sharp ${sharpness}%` : percent + "%"
    ccWidgetIsActive: supported && (percent !== Saturation.normal || sharpness !== Saturation.normal)
    ccWidgetIsToggle: false
    ccDetailHeight: detailContentHeight || (showSharpness ? 300 : 156)

    function applyLevel(level) {
        if (supported && pluginService && Saturation.isLevel(level) && level !== percent)
            pluginService.savePluginData(pluginId, "percent", level);
    }

    function applySharpness(level) {
        if (showSharpness && pluginService && Saturation.isSharpness(level) && level !== sharpness)
            pluginService.savePluginData(pluginId, "sharpnessPercent", level);
    }

    ccDetailContent: Component {
        Column {
            id: detail
            spacing: Theme.spacingM

            Binding {
                target: root
                property: "detailContentHeight"
                value: detail.implicitHeight
            }

            StyledText {
                width: parent.width
                visible: !root.supported
                text: "Screen saturation requires Niri."
                wrapMode: Text.WordWrap
            }

            FilterControl {
                width: parent.width
                visible: root.supported
                label: "Saturation"
                hint: "0% grayscale · 100% normal · 200% vivid"
                lowest: Saturation.minimum
                highest: Saturation.maximum
                level: root.percent
                onApply: value => root.applyLevel(value)
            }

            FilterControl {
                width: parent.width
                visible: root.showSharpness
                label: "Sharpness"
                hint: "100% off · 150% strongest"
                lowest: Saturation.normal
                highest: Saturation.sharpnessMaximum
                level: root.sharpness
                onApply: value => root.applySharpness(value)
            }
        }
    }

    component FilterControl: Column {
        id: control
        required property string label
        required property string hint
        required property int lowest
        required property int highest
        required property int level
        signal apply(int value)
        spacing: Theme.spacingS

        StyledText {
            width: parent.width
            text: `${control.label} · ${Math.round(slider.value)}%`
            font.weight: Theme.fontWeightMedium
        }

        StyledText {
            width: parent.width
            text: control.hint
            color: Theme.surfaceVariantText
            wrapMode: Text.WordWrap
        }

        DSlider {
            id: slider
            width: parent.width
            Accessible.name: control.label
            minimum: control.lowest
            maximum: control.highest
            step: Saturation.step
            unit: "%"
            showValue: false

            Binding {
                slider.value: control.level
                when: !slider.isDragging
                restoreMode: Binding.RestoreNone
            }

            onSliderDragFinished: finalValue => control.apply(finalValue)
        }

        DButton {
            text: "Reset to 100%"
            Accessible.name: `Reset ${control.label.toLowerCase()} to 100%`
            variant: "outlined"
            enabled: control.level !== Saturation.normal
            onClicked: control.apply(Saturation.normal)
        }
    }
}
