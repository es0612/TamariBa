import SwiftUI

/// 真上から見た部屋の図。床と家具だけを描く。
struct RoomCanvas: View {
    let room: Room

    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / room.width, y: size.height / room.height)
            drawFloor(in: context)
            // 敷く物を先に描き、ほかの家具を上に重ねる。
            for item in room.furniture.filter(\.kind.isUnderlay) + room.furniture.filter({ !$0.kind.isUnderlay }) {
                draw(item, in: context)
            }
        }
        .aspectRatio(room.width / room.height, contentMode: .fit)
        .clipShape(.rect(cornerRadius: 12))
        .accessibilityHidden(true)
    }

    private func drawFloor(in context: GraphicsContext) {
        let bounds = CGRect(x: 0, y: 0, width: room.width, height: room.height)
        let floor = bounds.insetBy(dx: Room.wall, dy: Room.wall)
        context.fill(Path(bounds), with: .color(.wall))
        context.fill(Path(floor), with: .color(.floor))

        var seams = Path()
        for (row, y) in stride(from: floor.minY, to: floor.maxY, by: 18).enumerated() {
            seams.move(to: CGPoint(x: floor.minX, y: y))
            seams.addLine(to: CGPoint(x: floor.maxX, y: y))
            for x in stride(from: floor.minX + (row.isMultiple(of: 2) ? 50 : 105), to: floor.maxX, by: 110) {
                seams.move(to: CGPoint(x: x, y: y))
                seams.addLine(to: CGPoint(x: x, y: min(y + 18, floor.maxY)))
            }
        }
        context.stroke(seams, with: .color(.floorSeam), lineWidth: 1)
    }

    private func draw(_ item: Furniture, in context: GraphicsContext) {
        var turned = context
        turned.translateBy(x: item.center.x, y: item.center.y)
        turned.rotate(by: .degrees(item.facing.degrees))
        drawBody(of: item.kind, in: turned)
        // 名前は、家具を回しても読める向きのまま描く。
        drawName(of: item, in: context)
    }

    /// 下を向いた家具を、原点を中心に描く。
    private func drawBody(of kind: Furniture.Kind, in context: GraphicsContext) {
        let size = kind.size
        let frame = CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height)

        func fill(_ rect: CGRect, _ color: Color, radius: Double = 0) {
            context.fill(Path(roundedRect: rect, cornerRadius: radius), with: .color(color))
        }

        switch kind {
        case .entrance:
            fill(frame, .floor)
        case .rug:
            fill(frame, .rug, radius: 8)
            context.stroke(
                Path(roundedRect: frame.insetBy(dx: 6, dy: 6), cornerRadius: 5),
                with: .color(.white), style: StrokeStyle(lineWidth: 2, dash: [5, 4])
            )
        case .television:
            fill(frame, .darkWood, radius: 2)
            fill(CGRect(x: frame.minX + 16, y: frame.minY + 1, width: frame.width - 32, height: 5), .screen)
        case .lowTable:
            fill(frame, .tableEdge, radius: 6)
            fill(frame.divided(atDistance: 5, from: .maxYEdge).remainder, .tableTop, radius: 6)
        case .sofa:
            fill(frame, .sofa, radius: 9)
            let seat = frame.divided(atDistance: 13, from: .minYEdge).remainder.insetBy(dx: 10, dy: 0)
            let halves = seat.divided(atDistance: seat.width / 2, from: .minXEdge)
            fill(halves.slice.insetBy(dx: 1, dy: 0), .cushion, radius: 5)
            fill(halves.remainder.insetBy(dx: 1, dy: 0), .cushion, radius: 5)
        case .diningTable:
            for x in [frame.minX + 12, frame.maxX - 36] {
                for y in [frame.minY - 12, frame.maxY - 8] {
                    fill(CGRect(x: x, y: y, width: 24, height: 20), .darkWood, radius: 5)
                }
            }
            fill(frame, .tableEdge, radius: 7)
            fill(frame.divided(atDistance: 6, from: .maxYEdge).remainder, .tableTop, radius: 7)
        case .shelf:
            fill(frame, .darkWood)
            let spines: [Color] = [.bookRed, .bookBlue, .bookYellow]
            for (index, x) in stride(from: frame.minX + 3, to: frame.maxX - 10, by: 12).enumerated() {
                fill(CGRect(x: x, y: frame.minY + 3, width: 10, height: frame.height - 6), spines[index % spines.count])
            }
        case .box:
            fill(frame, .box, radius: 4)
            fill(CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: 7), .boxLid, radius: 3)
        }
    }

    /// 家具の上に収まる名前だけを描く。箱と入口は小さいので、外に出す。
    private func drawName(of item: Furniture, in context: GraphicsContext) {
        func resolve(_ color: Color) -> GraphicsContext.ResolvedText {
            context.resolve(
                Text(item.name).font(.system(size: 11, weight: .bold, design: .rounded)).foregroundStyle(color)
            )
        }
        let (width, height) = item.size
        let center = CGPoint(x: item.center.x, y: item.center.y)

        switch item.kind {
        case .television, .sofa, .diningTable:
            let text = resolve(item.kind == .diningTable ? .woodInk : .white)
            guard text.measure(in: CGSize(width: 1_000, height: 100)).width <= width - 2 else { return }
            // テレビは画面と、ソファは背もたれと重ならないように、正面へ寄せる。
            let shift = item.kind == .diningTable ? 0 : 3.0
            let direction = item.facing.direction
            context.draw(text, at: CGPoint(x: center.x + direction.x * shift, y: center.y + direction.y * shift))
        case .box:
            // 壁ぎわの箱でも、名前が壁にかからないように端をそろえる。
            let isRight = center.x > room.width / 2
            let isLow = center.y + height / 2 + 16 > room.height - Room.wall
            context.draw(
                resolve(.woodInk),
                at: CGPoint(
                    x: center.x + (isRight ? width : -width) / 2,
                    y: center.y + (isLow ? -1 : 1) * (height / 2 + 9)
                ),
                anchor: isRight ? .trailing : .leading
            )
        case .entrance:
            let text = resolve(.woodInk)
            let half = item.facing.isSideways ? text.measure(in: CGSize(width: 1_000, height: 100)).width / 2 : 5
            let point = item.front(gap: half + 3)
            context.draw(text, at: CGPoint(x: point.x, y: point.y))
        case .lowTable, .shelf, .rug:
            break
        }
    }
}

/// 部屋の図の中の色。絵なので、暗い画面でも変えない。
private extension Color {
    static let wall = Color(red: 0.294, green: 0.208, blue: 0.125)
    static let floor = Color(red: 0.902, green: 0.698, blue: 0.478)
    static let floorSeam = Color(red: 0.812, green: 0.584, blue: 0.353)
    static let woodInk = Color(red: 0.290, green: 0.173, blue: 0.047)
    static let rug = Color(red: 0.561, green: 0.780, blue: 0.757)
    static let darkWood = Color(red: 0.486, green: 0.306, blue: 0.125)
    static let screen = Color(red: 0.110, green: 0.145, blue: 0.153)
    static let tableEdge = Color(red: 0.659, green: 0.416, blue: 0.173)
    static let tableTop = Color(red: 0.827, green: 0.584, blue: 0.314)
    static let sofa = Color(red: 0.145, green: 0.310, blue: 0.490)
    static let cushion = Color(red: 0.227, green: 0.427, blue: 0.651)
    static let box = Color(red: 0.106, green: 0.541, blue: 0.573)
    static let boxLid = Color(red: 0.055, green: 0.380, blue: 0.408)
    static let bookRed = Color(red: 0.847, green: 0.263, blue: 0.169)
    static let bookBlue = Color(red: 0.184, green: 0.498, blue: 0.820)
    static let bookYellow = Color(red: 0.949, green: 0.710, blue: 0.114)
}
