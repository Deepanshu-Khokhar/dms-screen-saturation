import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import vm from "node:vm";

const read = path => readFileSync(new URL(path, import.meta.url), "utf8");
const slider = vm.createContext();
vm.runInContext(read("../Saturation.js").replace(/^\.pragma library\s*/, ""), slider);

function rules(file, effect) {
    return Array.from(
        read(`../niri/${file}.kdl`).matchAll(
            new RegExp(`match namespace="([^"]+)"\\n    background-effect \\{[^}]+${effect} ([\\d.]+);`, "g")
        ),
        ([, pattern, value]) => [new RegExp(pattern), Number(value)]
    );
}

test("each slider combination selects only its corresponding filter rules", () => {
    const saturation = rules("screen-saturation", "saturation");
    const sharpness = rules("screen-sharpness", "sharpness");
    const { minimum, maximum, normal, sharpnessMaximum, step } = slider;
    assert.equal(saturation.length, (maximum - minimum) / step);
    assert.equal(sharpness.length, (sharpnessMaximum - normal) / step);
    for (let color = minimum; color <= maximum; color += step) {
        for (let edge = normal; edge <= sharpnessMaximum; edge += step) {
            const namespace = slider.layerNamespace(color, edge);
            assert.equal(namespace === "", color === normal && edge === normal);
            for (const [level, list] of [[color, saturation], [edge, sharpness]]) {
                assert.deepEqual(
                    list.filter(([pattern]) => pattern.test(namespace)).map(([, value]) => value),
                    level === normal ? [] : [level / 100],
                    namespace
                );
            }
            if (edge === normal && color !== normal)
                assert.equal(namespace, `dms-screen-saturation-${color}`);
        }
    }
});

test("legacy and invalid settings cannot activate sharpness", () => {
    assert.equal(slider.savedLevel({ percent: 95 }), 95);
    assert.equal(slider.savedSharpness({ percent: 95 }), 100);
    for (const sharpnessEnabled of [undefined, false, "true", 1])
        assert.equal(slider.savedSharpness({ sharpnessEnabled, sharpnessPercent: 125 }), 100);
    for (const sharpnessPercent of [95, 101, 151, "125", Infinity, NaN])
        assert.equal(slider.savedSharpness({ sharpnessEnabled: true, sharpnessPercent }), 100);
    assert.equal(slider.savedSharpness({ sharpnessEnabled: true, sharpnessPercent: 125 }), 125);
});
