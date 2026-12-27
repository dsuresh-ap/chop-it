import Foundation

/// Three random digits, shown as words, so passing needs reading.
struct ParentalGate {
    private(set) var code = Self.randomCode()

    var words: String {
        let names = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
        return code.map { names[$0] }.joined(separator: ", ")
    }

    /// A wrong try quietly picks new numbers.
    mutating func check(_ digits: [Int]) -> Bool {
        if digits == code { return true }
        let old = code
        while code == old { code = Self.randomCode() }
        return false
    }

    /// Three different digits, so tapping one key again and again never works.
    private static func randomCode() -> [Int] { Array((0...9).shuffled().prefix(3)) }
}
