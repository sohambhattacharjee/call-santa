import Foundation

let url = URL(fileURLWithPath: "App/Media/concert.json")
let concert = try JSONDecoder().decode(Concert.self, from: Data(contentsOf: url))
precondition(concert.songs.count == 4)
precondition(concert.questions.count >= 6 && concert.questions.count.isMultiple(of: 3))
for question in concert.questions {
    precondition(question.choices.count == 2 && question.words.count == 2)
    for i in 0..<2 {
        precondition(Concert.choice(in: question.choices[i], matching: question.words) == i)
    }
    precondition(Concert.choice(in: question.choices.joined(separator: " or "), matching: question.words) == nil)
}
precondition(Concert.choice(in: "snowman", matching: [["no"], ["yes"]]) == nil)
precondition(Concert.choice(in: "No, thank you.", matching: [["yes"], ["no"]]) == 1)
var deck = QuestionDeck(count: concert.questions.count)
var previous = Set<Int>()
for _ in 0..<50 {
    let next = Set(deck.draw())
    precondition(next.count == 3 && next.isDisjoint(with: previous))
    previous = next
}
print("Choice matching and question rotation passed.")
