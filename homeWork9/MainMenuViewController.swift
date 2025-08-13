import UIKit

class MainMenuViewController: UIViewController {
    
    @IBOutlet weak var leaderboardTableView: UITableView!
    @IBOutlet weak var leaderboardTitleLabel: UILabel!
    
    private var leaderboardPlayers: [Player] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupLeaderboard()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateLeaderboard()
    }
    
    private func setupUI() {
        title = "遊戲選單"
        navigationController?.navigationBar.prefersLargeTitles = true
    }
    
    private func setupLeaderboard() {
        leaderboardTableView.delegate = self
        leaderboardTableView.dataSource = self
        leaderboardTableView.register(UITableViewCell.self, forCellReuseIdentifier: "LeaderboardCell")
        leaderboardTableView.layer.cornerRadius = 12
        leaderboardTableView.backgroundColor = UIColor.systemGray6
        updateLeaderboard()
    }
    
    private func updateLeaderboard() {
        leaderboardPlayers = ChipSystemManager.shared.getLeaderboard().prefix(5).map { $0 }
        leaderboardTableView.reloadData()
        
        leaderboardTitleLabel.text = leaderboardPlayers.isEmpty ? "排行榜 (暫無資料)" : "🏆 籌碼排行榜"
    }
    
    @IBAction func blackjackButtonTapped(_ sender: UIButton) {
        performSegue(withIdentifier: "showBlackjack", sender: self)
    }
    
    @IBAction func rockPaperScissorsButtonTapped(_ sender: UIButton) {
        performSegue(withIdentifier: "showRockPaperScissors", sender: self)
    }
}

extension MainMenuViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return max(leaderboardPlayers.count, 1)
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LeaderboardCell", for: indexPath)
        
        if leaderboardPlayers.isEmpty {
            cell.textLabel?.text = "暫無玩家資料"
            cell.textLabel?.textAlignment = .center
            cell.textLabel?.textColor = .secondaryLabel
            cell.detailTextLabel?.text = nil
            cell.selectionStyle = .none
        } else {
            let player = leaderboardPlayers[indexPath.row]
            let rank = indexPath.row + 1
            let medal = rank <= 3 ? ["🥇", "🥈", "🥉"][rank - 1] : "\(rank)."
            
            cell.textLabel?.text = "\(medal) \(player.name)"
            cell.textLabel?.textAlignment = .left
            cell.textLabel?.textColor = player.isActive ? .label : .secondaryLabel
            
            let statusEmoji = player.isActive ? "💰" : "💸"
            let winRateText = player.gamesPlayed > 0 ? String(format: "%.1f%%", player.winRate) : "--"
            cell.detailTextLabel?.text = "\(statusEmoji) \(player.chips)籌碼 | 勝率: \(winRateText)"
            cell.selectionStyle = .none
        }
        
        cell.backgroundColor = .clear
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
}