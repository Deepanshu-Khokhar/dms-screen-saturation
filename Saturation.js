.pragma library

var minimum = 0;
var maximum = 200;
var step = 5;
var normal = 100;

function isLevel(value) {
    return typeof value === "number" && value >= minimum && value <= maximum && value % step === 0;
}

function savedLevel(data) {
    return isLevel(data.percent) ? data.percent : normal;
}
