.pragma library

var minimum = 0;
var maximum = 200;
var step = 5;
var normal = 100;
var sharpnessMaximum = 150;

function isLevel(value) {
    return typeof value === "number" && value >= minimum && value <= maximum && value % step === 0;
}

function savedLevel(data) {
    return isLevel(data.percent) ? data.percent : normal;
}

function isSharpness(value) {
    return isLevel(value) && value >= normal && value <= sharpnessMaximum;
}

function savedSharpness(data) {
    return data.sharpnessEnabled === true && isSharpness(data.sharpnessPercent) ? data.sharpnessPercent : normal;
}

function layerNamespace(percent, sharpness) {
    if (percent === normal && sharpness === normal)
        return "";
    const base = "dms-screen-saturation-" + percent;
    return sharpness === normal ? base : base + "-sharpness-" + sharpness;
}
