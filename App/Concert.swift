import Foundation

struct Concert: Decodable {
    let lines: [String: String]
    let questions: [Question]
    let songs: [Song]

    struct Question: Decodable {
        let id: String
        let text: String
        let choices: [String]
        let words: [[String]]
    }

    struct Song: Decodable {
        let id: String
        let title: String
        let style: String
        let intro: String
    }

    static func choice(in transcript: String, matching words: [[String]]) -> Int? {
        let tokens = Set(transcript.lowercased().split { !$0.isLetter }.map(String.init))
        let matches = words.indices.filter { !tokens.isDisjoint(with: words[$0]) }
        return matches.count == 1 ? matches[0] : nil
    }
}

/// Deals three questions per round. Only the current call has a deck.
struct QuestionDeck {
    let ids: [Int]
    private var remaining: [Int] = []
    private var lastRound: [Int] = []

    init(count: Int) { ids = Array(0..<count) }

    mutating func draw() -> [Int] {
        if remaining.count < 3 {
            remaining = lastRound.shuffled() + ids.filter { !lastRound.contains($0) }.shuffled()
        }
        lastRound = Array(remaining.suffix(3))
        remaining.removeLast(3)
        return lastRound
    }
}
