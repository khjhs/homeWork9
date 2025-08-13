import Foundation

enum Suit: String, CaseIterable {
    case hearts = "suit.heart.fill"
    case diamonds = "suit.diamond.fill"
    case clubs = "suit.club.fill"
    case spades = "suit.spade.fill"
    
    var color: String {
        switch self {
        case .hearts, .diamonds:
            return "red"
        case .clubs, .spades:
            return "black"
        }
    }
    
    var name: String {
        switch self {
        case .hearts: return "紅心"
        case .diamonds: return "方塊"
        case .clubs: return "梅花"
        case .spades: return "黑桃"
        }
    }
}

enum Rank: Int, CaseIterable {
    case ace = 1
    case two = 2, three = 3, four = 4, five = 5, six = 6, seven = 7, eight = 8, nine = 9, ten = 10
    case jack = 11, queen = 12, king = 13
    
    var name: String {
        switch self {
        case .ace: return "A"
        case .jack: return "J"
        case .queen: return "Q"
        case .king: return "K"
        default: return String(rawValue)
        }
    }
    
    var blackjackValue: Int {
        switch self {
        case .ace: return 11
        case .jack, .queen, .king: return 10
        default: return rawValue
        }
    }
}

struct Card {
    let suit: Suit
    let rank: Rank
    
    var description: String {
        return "\(suit.name)\(rank.name)"
    }
    
    var value: Int {
        return rank.blackjackValue
    }
}