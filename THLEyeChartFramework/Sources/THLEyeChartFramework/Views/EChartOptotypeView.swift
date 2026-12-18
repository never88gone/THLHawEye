import SwiftUI

/// 严格按国标 5×5 等比例网格绘制的 E 字视标（默认朝右，旋转匹配四个方向）
public struct EChartOptotypeView: View {
    public let direction: OptotypeDirection
    public let sizePoints: CGFloat
    public var inkColor: Color = Color(red: 0.06, green: 0.07, blue: 0.09)

    public init(
        direction: OptotypeDirection,
        sizePoints: CGFloat,
        inkColor: Color = Color(red: 0.06, green: 0.07, blue: 0.09)
    ) {
        self.direction = direction
        self.sizePoints = sizePoints
        self.inkColor = inkColor
    }

    public var body: some View {
        Canvas { context, size in
            let s = min(size.width, size.height)
            let unit = s / 5.0
            var path = Path()
            // 左侧竖笔
            path.addRect(CGRect(x: 0, y: 0, width: unit, height: s))
            // 上横笔
            path.addRect(CGRect(x: 0, y: 0, width: s, height: unit))
            // 中横笔
            path.addRect(CGRect(x: 0, y: unit * 2.0, width: s, height: unit))
            // 下横笔
            path.addRect(CGRect(x: 0, y: unit * 4.0, width: s, height: unit))
            context.fill(path, with: .color(inkColor))
        }
        .frame(width: max(2, sizePoints), height: max(2, sizePoints))
        .rotationEffect(.degrees(direction.rotationDegrees))
        .accessibilityLabel(direction.title)
    }
}
