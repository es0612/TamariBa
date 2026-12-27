import SwiftUI

/// 物の種類の絵。白い丸の上に描き、部屋の図の印と、種類を選ぶボタンの両方で使う。
struct ItemIcon: View {
    let kind: ItemKind

    /// 絵を描く座標の幅。中心が原点。
    private static let canvasSize = 38.0

    var body: some View {
        Canvas { context, size in
            context.translateBy(x: size.width / 2, y: size.height / 2)
            context.scaleBy(x: size.width / Self.canvasSize, y: size.height / Self.canvasSize)
            draw(in: context)
        }
        .aspectRatio(1, contentMode: .fit)
        .background(.white, in: .circle)
        .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext) {
        switch kind {
        case .toy:
            context.fill(box(-11, -1, 12, 12, radius: 2), with: .color(.toyBlue))
            context.fill(box(1, 1, 10, 10, radius: 2), with: .color(.toyYellow))
            context.fill(polygon((-6, -1), (0, -12), (6, -1)), with: .color(.toyRed))
        case .clothes:
            var shirt = Path()
            shirt.addLines([
                (5, -10), (12, -5), (9, 1), (6, -1), (6, 11), (-6, 11), (-6, -1), (-9, 1), (-12, -5), (-5, -10),
            ].map { CGPoint(x: $0.0, y: $0.1) })
            shirt.addQuadCurve(to: CGPoint(x: 5, y: -10), control: CGPoint(x: 0, y: -5))
            context.fill(shirt, with: .color(.shirt))
        case .bag:
            var handle = Path()
            handle.addLines([(-4, -8), (-4, -12), (4, -12), (4, -8)].map { CGPoint(x: $0.0, y: $0.1) })
            context.stroke(handle, with: .color(.bagDark), lineWidth: 2.4)
            context.fill(box(-10, -9, 20, 20, radius: 6), with: .color(.bag))
            context.fill(box(-6, 1, 12, 7, radius: 2), with: .color(.bagDark))
        case .paper:
            var back = context
            back.rotate(by: .degrees(-9))
            back.fill(box(-10, -8, 15, 18), with: .color(.white))
            back.stroke(box(-10, -8, 15, 18), with: .color(.paperLine), lineWidth: 1)
            var front = context
            front.rotate(by: .degrees(8))
            front.fill(box(-4, -9, 14, 18), with: .color(.paper))
            front.stroke(box(-4, -9, 14, 18), with: .color(.paperLine), lineWidth: 1)
            for y in [-4.0, 0, 4] {
                front.fill(box(-1, y, 8, 1), with: .color(.paperLine))
            }
        }
    }

    private func box(_ x: Double, _ y: Double, _ width: Double, _ height: Double, radius: Double = 0) -> Path {
        Path(roundedRect: CGRect(x: x, y: y, width: width, height: height), cornerRadius: radius)
    }

    private func polygon(_ points: (Double, Double)...) -> Path {
        var path = Path()
        path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
        path.closeSubpath()
        return path
    }
}

private extension Color {
    static let toyBlue = Color(red: 0.184, green: 0.498, blue: 0.820)
    static let toyYellow = Color(red: 0.949, green: 0.710, blue: 0.114)
    static let toyRed = Color(red: 0.847, green: 0.263, blue: 0.169)
    static let shirt = Color(red: 0.478, green: 0.345, blue: 0.722)
    static let bag = Color(red: 0.710, green: 0.196, blue: 0.302)
    static let bagDark = Color(red: 0.486, green: 0.122, blue: 0.200)
    static let paper = Color(red: 0.875, green: 0.941, blue: 1)
    static let paperLine = Color(red: 0.357, green: 0.420, blue: 0.420)
}
