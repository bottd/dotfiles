import QtQuick

// Layer effect that prints a surface onto the screen through the same 8x8
// Bayer dither the wallpaper is quantised with (../print-shader.nix), led by
// a fringe of the accent plate. progress runs 0 -> 1 for both directions.
ShaderEffect {
    property real progress: 1
    property real closing: 0
    property size extent: Qt.size(width, height)

    fragmentShader: Qt.resolvedUrl("press-print.frag.qsb")
}
