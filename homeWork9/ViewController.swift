import UIKit

class ViewController: UIViewController {
    
    @IBOutlet weak var dealerCardsScrollView: UIScrollView!
    @IBOutlet weak var dealerScoreLabel: UILabel!
    @IBOutlet weak var playerCardsScrollView: UIScrollView!
    @IBOutlet weak var playerScoreLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var startButton: UIButton!
    @IBOutlet weak var hitButton: UIButton!
    @IBOutlet weak var standButton: UIButton!
    @IBOutlet weak var chipSelectionView: UIView!
    @IBOutlet weak var chipSegmentedControl: UISegmentedControl!
    
    private var gameManager = BlackjackGameManager()
    private var dealerCardViews: [CardUIView] = []
    private var playerCardViews: [CardUIView] = []
    var gameSession: GameSession?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupGame()
    }
    
    private func setupGame() {
        gameManager.delegate = self
        
        if let session = gameSession {
            gameManager.setupGame(with: session)
            
            // 只在籌碼模式下顯示籌碼選擇視圖
            chipSelectionView.isHidden = !session.isChipMode
            
            if session.isChipMode {
                // 設定籌碼選擇控制器的初始值
                setupChipSegmentedControl()
            }
        } else {
            // 沒有session時隱藏籌碼選擇視圖
            chipSelectionView.isHidden = true
        }
        
        updateButtonStates()
        updateUI()
    }
    
    private func setupChipSegmentedControl() {
        // 檢查控制器是否存在
        guard chipSegmentedControl != nil else {
            print("❌ chipSegmentedControl is nil!")
            return
        }
        
        print("✅ chipSegmentedControl exists, numberOfSegments: \(chipSegmentedControl.numberOfSegments)")
        
        // 不需要重新創建segments，Storyboard中已經設置好了
        // 只需要設置初始選中的下注金額
        if let session = gameSession, session.isChipMode {
            if let currentBetIndex = BetAmount.allCases.firstIndex(where: { $0.rawValue == session.betAmount }) {
                chipSegmentedControl.selectedSegmentIndex = currentBetIndex
                print("✅ 設置初始選中索引: \(currentBetIndex)")
            }
        } else {
            chipSegmentedControl.selectedSegmentIndex = 0
            print("✅ 設置預設選中索引: 0")
        }
        
        updateChipSegmentedControlState()
    }
    
    private func updateChipSegmentedControlState() {
        guard let session = gameSession, 
              session.isChipMode,
              chipSegmentedControl != nil else { return }
        
        // 在遊戲進行中，禁用比當前下注金額小的選項
        if gameManager.gameState == .playerTurn || gameManager.gameState == .dealerTurn {
            for (index, bet) in BetAmount.allCases.enumerated() {
                let isEnabled = bet.rawValue >= session.betAmount
                chipSegmentedControl.setEnabled(isEnabled, forSegmentAt: index)
            }
        } else {
            // 遊戲未開始或結束時，所有選項都可用
            for index in 0..<BetAmount.allCases.count {
                chipSegmentedControl.setEnabled(true, forSegmentAt: index)
            }
        }
    }
    
    @IBAction func startGameTapped(_ sender: UIButton) {
        gameManager.startNewGame()
    }
    
    @IBAction func hitTapped(_ sender: UIButton) {
        gameManager.hit()
    }
    
    @IBAction func standTapped(_ sender: UIButton) {
        gameManager.stand()
    }
    
    @IBAction func chipAmountChanged(_ sender: UISegmentedControl) {
        guard let session = gameSession, session.isChipMode else { return }
        
        let newBetAmount = BetAmount.allCases[sender.selectedSegmentIndex]
        
        // 檢查是否嘗試降低下注金額（只有在遊戲開始後才限制）
        if gameManager.gameState == .playerTurn || gameManager.gameState == .dealerTurn {
            if newBetAmount.rawValue < session.betAmount {
                // 重置回原來的下注金額
                if let currentBetIndex = BetAmount.allCases.firstIndex(where: { $0.rawValue == session.betAmount }) {
                    sender.selectedSegmentIndex = currentBetIndex
                }
                
                let alert = UIAlertController(
                    title: "無法降低下注",
                    message: "遊戲進行中不可降低下注金額，只能加碼",
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "確定", style: .default))
                present(alert, animated: true)
                return
            }
        }
        
        // 計算玩家可用的總籌碼（當前籌碼 + 目前已下注的金額）
        if let player = gameManager.currentPlayer {
            let availableChips = player.chips + session.betAmount
            
            // 檢查玩家是否有足夠的籌碼
            if availableChips < newBetAmount.rawValue {
                // 如果籌碼不足，重置選擇到玩家能負擔的最大金額
                var maxBetIndex = 0
                for (index, bet) in BetAmount.allCases.enumerated() {
                    if availableChips >= bet.rawValue {
                        maxBetIndex = index
                    }
                }
                sender.selectedSegmentIndex = maxBetIndex
                
                let alert = UIAlertController(title: "籌碼不足", message: "您的籌碼不足以下注\(newBetAmount.rawValue)籌碼", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "確定", style: .default))
                present(alert, animated: true)
                return
            }
        }
        
        // 更新遊戲session的下注金額
        gameManager.updateBetAmount(newBetAmount.rawValue)
        updateUI()
    }
    
    private func updateButtonStates() {
        switch gameManager.gameState {
        case .waiting, .gameOver:
            startButton.isHidden = false
            hitButton.isHidden = true
            standButton.isHidden = true
        case .playerTurn:
            startButton.isHidden = true
            hitButton.isHidden = false
            standButton.isHidden = false
        case .dealerTurn:
            startButton.isHidden = true
            hitButton.isHidden = true
            standButton.isHidden = true
        }
    }
    
    private func updateUI() {
        dealerScoreLabel.text = "分數: \(gameManager.dealerVisibleScore)"
        playerScoreLabel.text = "分數: \(gameManager.playerScore)"
        messageLabel.text = gameManager.message
        updateButtonStates()
        updateCardViews()
        updateChipSegmentedControlState()
    }
    
    private func updateCardViews() {
        updateDealerCards()
        updatePlayerCards()
    }
    
    private func updateDealerCards() {
        dealerCardViews.forEach { $0.removeFromSuperview() }
        dealerCardViews.removeAll()
        
        let cardWidth: CGFloat = 60
        let cardHeight: CGFloat = 84
        let cardSpacing: CGFloat = 8
        
        for (index, card) in gameManager.dealerCards.enumerated() {
            let cardView = CardUIView()
            let shouldHide = index == 1 && gameManager.gameState == .playerTurn
            cardView.configure(with: card, isHidden: shouldHide)
            
            cardView.frame = CGRect(
                x: CGFloat(index) * (cardWidth + cardSpacing),
                y: 0,
                width: cardWidth,
                height: cardHeight
            )
            
            dealerCardsScrollView.addSubview(cardView)
            dealerCardViews.append(cardView)
        }
        
        let contentWidth = CGFloat(gameManager.dealerCards.count) * (cardWidth + cardSpacing) - cardSpacing
        dealerCardsScrollView.contentSize = CGSize(width: max(contentWidth, dealerCardsScrollView.frame.width), height: cardHeight)
    }
    
    private func updatePlayerCards() {
        playerCardViews.forEach { $0.removeFromSuperview() }
        playerCardViews.removeAll()
        
        let cardWidth: CGFloat = 60
        let cardHeight: CGFloat = 84
        let cardSpacing: CGFloat = 8
        
        for (index, card) in gameManager.playerCards.enumerated() {
            let cardView = CardUIView()
            cardView.configure(with: card)
            
            cardView.frame = CGRect(
                x: CGFloat(index) * (cardWidth + cardSpacing),
                y: 0,
                width: cardWidth,
                height: cardHeight
            )
            
            playerCardsScrollView.addSubview(cardView)
            playerCardViews.append(cardView)
        }
        
        let contentWidth = CGFloat(gameManager.playerCards.count) * (cardWidth + cardSpacing) - cardSpacing
        playerCardsScrollView.contentSize = CGSize(width: max(contentWidth, playerCardsScrollView.frame.width), height: cardHeight)
    }
}

extension ViewController: BlackjackGameManagerDelegate {
    func gameDidUpdate(_ manager: BlackjackGameManager) {
        DispatchQueue.main.async {
            self.updateUI()
        }
    }
    
    func gameDidEnd(_ manager: BlackjackGameManager, result: GameResult) {
        DispatchQueue.main.async {
            self.updateUI()
        }
    }
}

