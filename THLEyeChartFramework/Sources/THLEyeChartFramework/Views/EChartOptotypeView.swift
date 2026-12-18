import SwiftUI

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
            path.addRect(CGRect(x: 0, y: 0, width: unit, height: s))
            path.addRect(CGRect(x: 0, y: 0, width: s, height: unit))
            path.addRect(CGRect(x: 0, y: unit * 2.0, width: s, height: unit))
            path.addRect(CGRect(x: 0, y: unit * 4.0, width: s, height: unit))
            context.fill(path, with: .color(inkColor))
        }
        .frame(width: max(2, sizePoints), height: max(2, sizePoints))
        .rotationEffect(.degrees(direction.rotationDegrees))
        .accessibilityLabel(direction.accessibilityTitle)
    }
}
