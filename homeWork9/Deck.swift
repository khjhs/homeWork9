import Foundation

class Deck {
    private var cards: [Card] = []
    
    init() {
        resetDeck()
        shuffle()
    }
    
    func resetDeck() {
        cards.removeAll()
        for suit in Suit.allCases {
            for rank in Rank.allCases {
                cards.append(Card(suit: suit, rank: rank))
            }
        }
    }
    
    func shuffle() {
        cards.shuffle()
    }
    
    func dealCard() -> Card? {
        return cards.isEmpty ? nil : cards.removeLast()
    }
    
    var cardsRemaining: Int {
        return cards.count
    }
}