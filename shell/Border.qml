pragma ComponentBehavior: Bound

import qs.services
import qs.ds
import QtQuick
import QtQuick.Shapes

Shape {
    id: root

    required property Item bar
    required property int margin
    required property int radius

    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: Qt.alpha(Foundations.palette.base01, 0.95)
        fillRule: ShapePath.OddEvenFill
        strokeWidth: -1

        PathRectangle {
            height: root.height
            width: root.width
        }
        PathRectangle {
            height: root.height - root.bar.implicitHeight - root.margin
            radius: root.radius
            width: root.width - root.margin * 2
            x: root.margin
            y: root.bar.implicitHeight
        }
    }
}
