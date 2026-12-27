import Testing
@testable import chopit

@MainActor
struct ParentalGateTests {
    @Test func codeIsThreeDifferentDigits() {
        for _ in 0..<200 {
            let code = ParentalGate().code
            #expect(code.count == 3)
            #expect(Set(code).count == 3)
            #expect(code.allSatisfy { (0...9).contains($0) })
        }
    }

    @Test func codeChangesFromVisitToVisit() {
        #expect(Set((0..<50).map { _ in ParentalGate().code }).count > 1)
    }

    @Test func wordsSpellTheCode() {
        let names = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
        let gate = ParentalGate()
        #expect(gate.words.components(separatedBy: ", ").map { names.firstIndex(of: $0) } == gate.code)
    }

    @Test func rightNumbersPass() {
        var gate = ParentalGate()
        let code = gate.code
        let passed = gate.check(code)
        #expect(passed)
        #expect(gate.code == code)
    }

    @Test func wrongNumbersPickNewOnes() {
        var gate = ParentalGate()
        let old = gate.code
        let passed = gate.check(old.reversed())
        #expect(!passed)
        #expect(gate.code != old)
    }

    @Test func linksGoToTheProjectPage() {
        for page in [PrivacyText.policyPage, PrivacyText.issuesPage] {
            #expect(page.absoluteString.hasPrefix("https://github.com/dsuresh-ap/chop-it/"))
        }
    }

    @Test func policySaysWhatMatters() {
        let policy = ([PrivacyText.effective, PrivacyText.summary] + PrivacyText.points).joined(separator: " ")
        for word in ["December 27, 2026", "difficulty", "age range", "collects nothing", "offline", "ads", "analytics", "accounts", "purchases", "only links", "Deleting the app"] {
            #expect(policy.contains(word), "\(word)")
        }
    }
}
