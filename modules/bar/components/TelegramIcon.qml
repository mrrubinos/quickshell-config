import qs.ds
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    property string iconName
    readonly property bool attention: iconName.includes("-attention-")
    readonly property bool muted: iconName.includes("-mute-")
    readonly property real unit: width / 16

    Shape {
        anchors.fill: parent
        asynchronous: true
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            joinStyle: ShapePath.RoundJoin
            scale: Qt.size(root.unit, root.unit)
            strokeColor: "white"
            strokeWidth: 1

            PathSvg {
                path: "M0.6 7.8 L15 2 L13 13.9 L7.1 10.2 L11.2 5.5 L3.9 9.6 Z"
            }
        }
    }

    Rectangle {
        color: root.attention ? Foundations.palette.base08 : Foundations.palette.base05
        height: 4.4 * root.unit
        radius: height / 2
        visible: root.attention || root.muted
        width: height
        x: 1.7 * root.unit
        y: 11.2 * root.unit
    }
}
