import Foundation
import UIKit

protocol BlackjackGameManagerDelegate: AnyObject {
    func gameDidUpdate(_ manager: BlackjackGameManager)
    func gameDidEnd(_ manager: BlackjackGameManager, result: GameResult)
}

class BlackjackGameManager {
    weak var delegate: BlackjackGameManagerDelegate?
    
    private(set) var playerCards: [Card] = []
    private(set) var dealerCards: [Card] = []
    private(set) var gameState: GameState = .waiting
    private(set) var gameResult: GameResult = .none
    private(set) var message: String = "點擊「開始遊戲」來開始"
    
    private var deck: Deck = Deck()
    var gameSession: GameSession?
    var currentPlayer: Player?
    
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
        
        // 在籌碼模式下，遊戲開始時先扣除下注金額
        if let session = gameSession, session.isChipMode, var player = currentPlayer {
            player.chips -= session.betAmount
            ChipSystemManager.shared.updatePlayer(player)
            currentPlayer = player
        }
        
        playerCards.append(deck.dealCard()!)
        dealerCards.append(deck.dealCard()!)
        playerCards.append(deck.dealCard()!)
        dealerCards.append(deck.dealCard()!)
        
        updateMessage()
        
        delegate?.gameDidUpdate(self)
        
        if playerScore == 21 {
            stand()
        }
    }
    
    private func updateMessage() {
        var msg = "你的分數: \(playerScore)"
        
        if let session = gameSession, session.isChipMode, let player = currentPlayer {
            msg += "\n下注籌碼: \(session.betAmount)"
            msg += "\n剩餘籌碼: \(player.chips)"
        }
        
        message = msg
    }
    
    func setupGame(with session: GameSession) {
        self.gameSession = session
        
        if session.isChipMode, let playerId = session.playerId {
            self.currentPlayer = ChipSystemManager.shared.getPlayer(by: playerId)
        }
        
        if session.isChipMode {
            message = "籌碼模式 - 準備開始遊戲"
        } else {
            message = "休閒模式 - 點擊「開始遊戲」來開始"
        }
    }
    
    func updateBetAmount(_ amount: Int) {
        guard let session = gameSession, session.isChipMode, var player = currentPlayer else { return }
        
        // 如果遊戲已經開始，需要調整玩家的籌碼
        if gameState != .waiting {
            // 先退回之前的下注金額
            player.chips += session.betAmount
            // 再扣除新的下注金額
            player.chips -= amount
            ChipSystemManager.shared.updatePlayer(player)
            currentPlayer = player
        }
        
        // 創建新的GameSession來更新下注金額
        self.gameSession = GameSession(playerId: session.playerId, betAmount: amount, isChipMode: session.isChipMode)
        
        // 更新訊息
        updateMessage()
    }
    
    func hit() {
        guard gameState == .playerTurn else { return }
        
        if let card = deck.dealCard() {
            playerCards.append(card)
            
            if playerScore > 21 {
                message = "爆牌！你輸了"
                gameResult = .dealerWin
                gameState = .gameOver
                delegate?.gameDidEnd(self, result: gameResult)
            } else if playerScore == 21 {
                stand()
            } else {
                updateMessage()
                delegate?.gameDidUpdate(self)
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
        
        let playerWon: Bool
        if dealerScore > 21 {
            gameResult = .playerWin
            message = "莊家爆牌！你贏了！"
            playerWon = true
        } else if playerScore > dealerScore {
            gameResult = .playerWin
            message = "你贏了！"
            playerWon = true
        } else if dealerScore > playerScore {
            gameResult = .dealerWin
            message = "莊家贏了"
            playerWon = false
        } else {
            gameResult = .tie
            message = "平手"
            playerWon = false
        }
        
        // 處理籌碼變化（只在贏或平手時給予籌碼）
        if let session = gameSession, session.isChipMode, var player = currentPlayer {
            let chipReward: Int
            switch gameResult {
            case .playerWin:
                chipReward = session.betAmount * 2  // 贏了拿回本金 + 獎金
            case .dealerWin:
                chipReward = 0  // 輸了什麼都沒有（已經在開始時扣除）
            case .tie:
                chipReward = session.betAmount  // 平手拿回本金
            case .none:
                chipReward = 0
            }
            
            if chipReward > 0 {
                player.chips += chipReward
            }
            
            player.gamesPlayed += 1
            if playerWon {
                player.gamesWon += 1
            }
            player.lastPlayDate = Date()
            
            ChipSystemManager.shared.updatePlayer(player)
            currentPlayer = player
            
            if session.isChipMode {
                let displayChange = chipReward - session.betAmount
                if displayChange != 0 {
                    message += "\n籌碼變化: \(displayChange > 0 ? "+" : "")\(displayChange)"
                }
                message += "\n剩餘籌碼: \(player.chips)"
                
                if player.chips <= 0 {
                    message += "\n籌碼用完！遊戲結束"
                }
            }
        }
        
        delegate?.gameDidEnd(self, result: gameResult)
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