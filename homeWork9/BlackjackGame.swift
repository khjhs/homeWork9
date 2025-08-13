import Foundation

enum GameState {
    case waiting
    case playerTurn
    case dealerTurn
    case gameOver
}

enum GameResult {
    case playerWin
    case dealerWin
    case tie
    case none
}

class BlackjackGame: ObservableObject {
    @Published var playerCards: [Card] = []
    @Published var dealerCards: [Card] = []
    @Published var gameState: GameState = .waiting
    @Published var gameResult: GameResult = .none
    @Published var message: String = "點擊「開始遊戲」來開始"
    
    private var deck: Deck = Deck()
    
    var playerScore: Int {
        return calculateScore(cards: playerCards)
    }
    
    var dealerScore: Int {
        return calculateScore(cards: dealerCards)
    }
    
    var dealerVisibleScore: Int {
        guard !dealerCards.isEmpty else { return 0 }
        if gameState == .playerTurn {
            return dealerCards[0].value
        } else {
            return dealerScore
        }
    }
    
    func startNewGame() {
        deck = Deck()
        playerCards.removeAll()
        dealerCards.removeAll()
        gameState = .playerTurn
        gameResult = .none
        
        playerCards.append(deck.dealCard()!)
        dealerCards.append(deck.dealCard()!)
        playerCards.append(deck.dealCard()!)
        dealerCards.append(deck.dealCard()!)
        
        message = "你的分數: \(playerScore)"
        
        if playerScore == 21 {
            stand()
        }
    }
    
    func hit() {
        guard gameState == .playerTurn else { return }
        
        if let card = deck.dealCard() {
            playerCards.append(card)
            
            if playerScore > 21 {
                message = "爆牌！你輸了"
                gameResult = .dealerWin
                gameState = .gameOver
            } else if playerScore == 21 {
                stand()
            } else {
                message = "你的分數: \(playerScore)"
            }
        }
    }
    
    func stand() {
        guard gameState == .playerTurn else { return }
        gameState = .dealerTurn
        
        while dealerScore < 17 {
            if let card = deck.dealCard() {
                dealerCards.append(card)
            }
        }
        
        determineWinner()
    }
    
    private func determineWinner() {
        gameState = .gameOver
        
        if dealerScore > 21 {
            gameResult = .playerWin
            message = "莊家爆牌！你贏了！"
        } else if playerScore > dealerScore {
            gameResult = .playerWin
            message = "你贏了！"
        } else if dealerScore > playerScore {
            gameResult = .dealerWin
            message = "莊家贏了"
        } else {
            gameResult = .tie
            message = "平手"
        }
    }
    
    private func calculateScore(cards: [Card]) -> Int {
        var score = 0
        var aces = 0
        
        for card in cards {
            if card.rank == .ace {
                aces += 1
                score += 11
            } else {
                score += card.value
            }
        }
        
        while score > 21 && aces > 0 {
            score -= 10
            aces -= 1
        }
        
        return score
    }
}