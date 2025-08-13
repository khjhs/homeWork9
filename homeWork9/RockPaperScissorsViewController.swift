import UIKit

enum GameChoice: String, CaseIterable {
    case rock = "✊"
    case paper = "✋"
    case scissors = "✌️"
    
    var name: String {
        switch self {
        case .rock: return "石頭"
        case .paper: return "布"
        case .scissors: return "剪刀"
        }
    }
}

enum RPSGameResult {
    case win, lose, tie
    
    var message: String {
        switch self {
        case .win: return "你贏了！"
        case .lose: return "你輸了！"
        case .tie: return "平手！"
        }
    }
}

class RockPaperScissorsViewController: UIViewController {
    
    @IBOutlet weak var playerChoiceLabel: UILabel!
    @IBOutlet weak var computerChoiceLabel: UILabel!
    @IBOutlet weak var resultLabel: UILabel!
    @IBOutlet weak var scoreLabel: UILabel!
    @IBOutlet weak var rockButton: UIButton!
    @IBOutlet weak var paperButton: UIButton!
    @IBOutlet weak var scissorsButton: UIButton!
    
    private var playerScore = 0
    private var computerScore = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        resetGame()
    }
    
    private func setupUI() {
        title = "剪刀石頭布"
        
        [rockButton, paperButton, scissorsButton].forEach { button in
            button?.layer.cornerRadius = 25
            button?.layer.borderWidth = 2
            button?.layer.borderColor = UIColor.systemBlue.cgColor
        }
    }
    
    private func resetGame() {
        playerChoiceLabel.text = "❓"
        computerChoiceLabel.text = "❓"
        resultLabel.text = "選擇你的出拳！"
        updateScoreLabel()
    }
    
    private func updateScoreLabel() {
        scoreLabel.text = "玩家: \(playerScore) - 電腦: \(computerScore)"
    }
    
    @IBAction func choiceTapped(_ sender: UIButton) {
        guard let choice = getChoiceFromButton(sender) else { return }
        playGame(playerChoice: choice)
    }
    
    private func getChoiceFromButton(_ button: UIButton) -> GameChoice? {
        switch button {
        case rockButton: return .rock
        case paperButton: return .paper
        case scissorsButton: return .scissors
        default: return nil
        }
    }
    
    private func playGame(playerChoice: GameChoice) {
        let computerChoice = GameChoice.allCases.randomElement()!
        
        playerChoiceLabel.text = playerChoice.rawValue
        computerChoiceLabel.text = computerChoice.rawValue
        
        let result = determineWinner(player: playerChoice, computer: computerChoice)
        resultLabel.text = result.message
        
        switch result {
        case .win:
            playerScore += 1
        case .lose:
            computerScore += 1
        case .tie:
            break
        }
        
        updateScoreLabel()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.resetChoices()
        }
    }
    
    private func resetChoices() {
        playerChoiceLabel.text = "❓"
        computerChoiceLabel.text = "❓"
        resultLabel.text = "選擇你的出拳！"
    }
    
    private func determineWinner(player: GameChoice, computer: GameChoice) -> RPSGameResult {
        if player == computer {
            return .tie
        }
        
        switch (player, computer) {
        case (.rock, .scissors), (.paper, .rock), (.scissors, .paper):
            return .win
        default:
            return .lose
        }
    }
    
    @IBAction func resetScoreTapped(_ sender: UIButton) {
        playerScore = 0
        computerScore = 0
        updateScoreLabel()
        resetChoices()
    }
}