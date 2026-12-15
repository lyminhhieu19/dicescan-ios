import Foundation
import CoreGraphics

struct DiceDetection {
    let dice: [Int]
    let total: Int
    let triple: Bool
    let result: String
}

enum DiceDetector {
    static let brightLevel: UInt8 = 190
    static let darkLevel: UInt8 = 130

    struct Component {
        let x: Int
        let y: Int
        let w: Int
        let h: Int
        let area: Int
    }

    struct Candidate {
        let x: Int
        let y: Int
        let w: Int
        let h: Int
        let fill: Double
    }

    // MARK: - Entry

    static func analyze(gray: [UInt8], W: Int, H: Int) -> DiceDetection? {
        guard W > 10, H > 10, gray.count >= W * H else { return nil }

        // 1. mask trang + bo 35% phia tren (vung status bar / chuong trinh)
        var mask = [UInt8](repeating: 0, count: W * H)
        let topCut = Int(Double(H) * 0.35)
        var y = topCut
        while y < H {
            let row = y * W
            var x = 0
            while x < W {
                mask[row + x] = gray[row + x] > brightLevel ? 1 : 0
                x += 1
            }
            y += 1
        }

        // 2. morphology close (dilate -> erode) de gom o xuc xac thanh 1 khoi
        let r = max(2, Int((Double(W) * 0.008).rounded()))
        var closed = dilate(mask, W, H, r)
        closed = erode(closed, W, H, r)

        // 3. loc ung vien: hinh vuong, kich thuoc hop ly, do dac cao
        let comps = connectedComponents(closed, W, H)
        var cands: [Candidate] = []
        let minArea = max(60.0, 0.004 * Double(W * W))
        let minSide = 0.07 * Double(W)
        let maxSide = 0.30 * Double(W)
        for c in comps {
            let area = Double(c.area)
            if area < minArea { continue }
            if Double(c.w) < minSide || Double(c.w) > maxSide { continue }
            if Double(c.h) < minSide || Double(c.h) > maxSide { continue }
            let ar = Double(c.w) / Double(c.h)
            if ar < 0.78 || ar > 1.28 { continue }
            let fill = area / Double(c.w * c.h)
            if fill < 0.70 { continue }
            cands.append(Candidate(x: c.x, y: c.y, w: c.w, h: c.h, fill: fill))
        }
        if cands.isEmpty { return nil }

        // 4. gom thanh nhom 3 o cung hang, cung co
        var groups: [[Candidate]] = []
        for c in cands {
            var placed = false
            for gi in 0..<groups.count {
                let ref = groups[gi][0]
                let sameRow = abs(ref.y - c.y) < Int(0.05 * Double(W))
                let sameSize = abs(ref.w - c.w) < Int(0.22 * Double(c.w))
                if sameRow && sameSize {
                    groups[gi].append(c)
                    placed = true
                    break
                }
            }
            if !placed { groups.append([c]) }
        }

        var bestScore = -1.0
        var bestGroup: [Candidate]? = nil
        for grp in groups where grp.count == 3 {
            let sorted = grp.sorted { $0.x < $1.x }
            var ok = true
            for k in 0..<2 {
                let gap = Double(sorted[k + 1].x - (sorted[k].x + sorted[k].w))
                let bw = Double(sorted[k].w)
                if gap < 0.04 * bw || gap > 0.40 * bw { ok = false; break }
            }
            if !ok { continue }
            let score = sorted[0].fill + sorted[1].fill + sorted[2].fill
            if score > bestScore {
                bestScore = score
                bestGroup = sorted
            }
        }
        guard let boxes = bestGroup else { return nil }

        // 5. dem cham tung con
        var dice: [Int] = []
        for b in boxes {
            let v = readDie(gray: gray, W: W, H: H, x: b.x, y: b.y, w: b.w, h: b.h)
            if v < 1 || v > 6 { return nil }
            dice.append(v)
        }

        let total = dice.reduce(0, +)
        let triple = dice.count == 3 && dice[0] == dice[1] && dice[1] == dice[2]
        let result = triple ? "Bộ ba" : (total >= 11 ? "Tài" : "Xỉu")
        return DiceDetection(dice: dice, total: total, triple: triple, result: result)
    }

    // MARK: - Dem cham tren mot o xuc xac

    static func readDie(gray: [UInt8], W: Int, H: Int, x: Int, y: Int, w: Int, h: Int) -> Int {
        let m = Int((Double(w) * 0.16).rounded())
        let x0 = x + m
        let y0 = y + m
        let x1 = x + w - m
        let y1 = y + h - m
        if x1 <= x0 || y1 <= y0 { return 0 }
        if x0 < 0 || y0 < 0 || x1 > W || y1 > H { return 0 }
        let iw = x1 - x0
        let ih = y1 - y0

        var inner = [UInt8](repeating: 0, count: iw * ih)
        var yy = 0
        while yy < ih {
            let sr = (y0 + yy) * W + x0
            let dr = yy * iw
            var xx = 0
            while xx < iw {
                inner[dr + xx] = gray[sr + xx] < darkLevel ? 1 : 0
                xx += 1
            }
            yy += 1
        }

        let comps = connectedComponents(inner, iw, ih)
        let th = max(5.0, Double(w * h) * 0.0025)
        var areas: [Double] = []
        for c in comps where Double(c.area) >= th {
            areas.append(Double(c.area))
        }
        if areas.isEmpty { return 0 }

        let totalArea = areas.reduce(0, +)
        let base = areas.min() ?? 1.0
        let a1 = totalArea / max(base, 1.0)
        let a2 = totalArea / (0.0314 * Double(w) * Double(w))
        let cnt = Int((abs(a1 - a2) < 1.0 ? a1 : a2).rounded())
        if cnt < 1 || cnt > 6 { return 0 }
        return cnt
    }

    // MARK: - Connected components (8 huong)

    static func connectedComponents(_ mask: [UInt8], _ W: Int, _ H: Int) -> [Component] {
        var visited = [Bool](repeating: false, count: W * H)
        var out: [Component] = []
        var queue = [Int]()
        queue.reserveCapacity(4096)

        var start = 0
        let total = W * H
        while start < total {
            if mask[start] == 0 || visited[start] {
                start += 1
                continue
            }
            visited[start] = true
            queue.removeAll(keepingCapacity: true)
            queue.append(start)
            var head = 0
            var minX = W
            var maxX = -1
            var minY = H
            var maxY = -1
            var area = 0
            while head < queue.count {
                let idx = queue[head]
                head += 1
                let y = idx / W
                let x = idx - y * W
                area += 1
                if x < minX { minX = x }
                if x > maxX { maxX = x }
                if y < minY { minY = y }
                if y > maxY { maxY = y }
                var dy = -1
                while dy <= 1 {
                    let ny = y + dy
                    if ny >= 0 && ny < H {
                        var dx = -1
                        while dx <= 1 {
                            if !(dx == 0 && dy == 0) {
                                let nx = x + dx
                                if nx >= 0 && nx < W {
                                    let ni = ny * W + nx
                                    if mask[ni] != 0 && !visited[ni] {
                                        visited[ni] = true
                                        queue.append(ni)
                                    }
                                }
                            }
                            dx += 1
                        }
                    }
                    dy += 1
                }
            }
            out.append(Component(x: minX, y: minY, w: maxX - minX + 1, h: maxY - minY + 1, area: area))
            start += 1
        }
        return out
    }

    // MARK: - Morphology (separable max / min filter)

    static func dilate(_ src: [UInt8], _ W: Int, _ H: Int, _ r: Int) -> [UInt8] {
        var tmp = [UInt8](repeating: 0, count: W * H)
        var dst = [UInt8](repeating: 0, count: W * H)

        var y = 0
        while y < H {
            let row = y * W
            var x = 0
            while x < W {
                let a = max(0, x - r)
                let b = min(W - 1, x + r)
                var v: UInt8 = 0
                var xx = a
                while xx <= b {
                    let s = src[row + xx]
                    if s > v { v = s }
                    xx += 1
                }
                tmp[row + x] = v
                x += 1
            }
            y += 1
        }

        y = 0
        while y < H {
            let a = max(0, y - r)
            let b = min(H - 1, y + r)
            let row = y * W
            var x = 0
            while x < W {
                var v: UInt8 = 0
                var yy = a
                while yy <= b {
                    let s = tmp[yy * W + x]
                    if s > v { v = s }
                    yy += 1
                }
                dst[row + x] = v
                x += 1
            }
            y += 1
        }
        return dst
    }

    static func erode(_ src: [UInt8], _ W: Int, _ H: Int, _ r: Int) -> [UInt8] {
        var tmp = [UInt8](repeating: 1, count: W * H)
        var dst = [UInt8](repeating: 1, count: W * H)

        var y = 0
        while y < H {
            let row = y * W
            var x = 0
            while x < W {
                let a = max(0, x - r)
                let b = min(W - 1, x + r)
                var v: UInt8 = 1
                var xx = a
                while xx <= b {
                    let s = src[row + xx]
                    if s < v { v = s }
                    xx += 1
                }
                tmp[row + x] = v
                x += 1
            }
            y += 1
        }

        y = 0
        while y < H {
            let a = max(0, y - r)
            let b = min(H - 1, y + r)
            let row = y * W
            var x = 0
            while x < W {
                var v: UInt8 = 1
                var yy = a
                while yy <= b {
                    let s = tmp[yy * W + x]
                    if s < v { v = s }
                    yy += 1
                }
                dst[row + x] = v
                x += 1
            }
            y += 1
        }
        return dst
    }
}
