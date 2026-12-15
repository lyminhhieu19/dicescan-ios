import SwiftUI

struct DiceFaceView: View {
    let value: Int
    var size: CGFloat = 44

    var body: some View {
        Canvas { context, sz in
            let rect = CGRect(origin: .zero, size: sz)
            let face = Path(roundedRect: rect.insetBy(dx: 1, dy: 1), cornerRadius: sz.width * 0.18)
            context.fill(face, with: .color(.white))
            context.stroke(face, with: .color(.black.opacity(0.15)), lineWidth: 1)

            let r = sz.width * 0.085
            for p in pipPositions(value) {
                let cx = sz.width * p.x
                let cy = sz.width * p.y
                let dot = Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
                context.fill(dot, with: .color(Color(red: 0.15, green: 0.15, blue: 0.22)))
            }
        }
        .frame(width: size, height: size)
    }

    private func pipPositions(_ v: Int) -> [CGPoint] {
        let a: CGFloat = 0.27
        let b: CGFloat = 0.5
        let c: CGFloat = 0.73
        switch v {
        case 1:
            return [CGPoint(x: b, y: b)]
        case 2:
            return [CGPoint(x: a, y: a), CGPoint(x: c, y: c)]
        case 3:
            return [CGPoint(x: a, y: a), CGPoint(x: b, y: b), CGPoint(x: c, y: c)]
        case 4:
            return [CGPoint(x: a, y: a), CGPoint(x: c, y: a), CGPoint(x: a, y: c), CGPoint(x: c, y: c)]
        case 5:
            return [CGPoint(x: a, y: a), CGPoint(x: c, y: a), CGPoint(x: b, y: b), CGPoint(x: a, y: c), CGPoint(x: c, y: c)]
        case 6:
            return [
                CGPoint(x: a, y: a), CGPoint(x: a, y: b), CGPoint(x: a, y: c),
                CGPoint(x: c, y: a), CGPoint(x: c, y: b), CGPoint(x: c, y: c)
            ]
        default:
            return []
        }
    }
}

func resultColor(_ result: String) -> Color {
    switch result {
    case "Tài":
        return .green
    case "Xỉu":
        return .red
    default:
        return .orange
    }
}

func shortClock(_ date: Date) -> String {
    let f = DateFormatter()
    f.dateFormat = "HH:mm:ss"
    return f.string(from: date)
}
