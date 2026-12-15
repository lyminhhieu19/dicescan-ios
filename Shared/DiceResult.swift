import Foundation

struct DiceResult: Codable, Identifiable, Equatable {
    let id: String
    let time: Date
    let dice: [Int]
    let total: Int
    let triple: Bool
    let result: String   // "Tài" | "Xỉu" | "Bộ ba"

    var diceText: String {
        dice.map { String($0) }.joined(separator: "-")
    }
}

struct SessionSnapshot: Codable {
    var running: Bool = false
    var results: [DiceResult] = []
    var updated: Date = Date()
}
