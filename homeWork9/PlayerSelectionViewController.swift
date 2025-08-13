import UIKit

protocol PlayerSelectionDelegate: AnyObject {
    func didSelectGameMode(_ session: GameSession)
}

class PlayerSelectionViewController: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var playersTableView: UITableView!
    @IBOutlet weak var addPlayerButton: UIButton!
    @IBOutlet weak var casualModeButton: UIButton!
    
    weak var delegate: PlayerSelectionDelegate?
    private var players: [Player] = []
    private var selectedPlayer: Player?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadPlayers()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadPlayers()
    }
    
    private func setupUI() {
        title = "選擇遊戲模式"
        
        playersTableView.delegate = self
        playersTableView.dataSource = self
        playersTableView.register(UITableViewCell.self, forCellReuseIdentifier: "PlayerCell")
        
        addPlayerButton.layer.cornerRadius = 8
        casualModeButton.layer.cornerRadius = 8
    }
    
    private func loadPlayers() {
        players = ChipSystemManager.shared.players
        playersTableView.reloadData()
    }
    
    
    @IBAction func addPlayerTapped(_ sender: UIButton) {
        let alert = UIAlertController(title: "新增玩家", message: "請輸入玩家名稱", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "玩家名稱"
        }
        
        let addAction = UIAlertAction(title: "新增", style: .default) { [weak self] _ in
            guard let name = alert.textFields?.first?.text, !name.isEmpty else { return }
            
            let newPlayer = ChipSystemManager.shared.addPlayer(name: name)
            self?.loadPlayers()
            
            if let index = self?.players.firstIndex(where: { $0.id == newPlayer.id }) {
                let indexPath = IndexPath(row: index, section: 0)
                self?.playersTableView.selectRow(at: indexPath, animated: true, scrollPosition: .none)
                self?.selectedPlayer = newPlayer
                
                // 直接進入籌碼模式遊戲
                let session = GameSession(playerId: newPlayer.id, betAmount: 10, isChipMode: true)
                self?.performSegue(withIdentifier: "showGameView", sender: session)
            }
        }
        
        alert.addAction(addAction)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        
        present(alert, animated: true)
    }
    
    @IBAction func casualModeTapped(_ sender: UIButton) {
        let session = GameSession(isChipMode: false)
        performSegue(withIdentifier: "showGameView", sender: session)
    }
    
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "確定", style: .default))
        present(alert, animated: true)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showGameView",
           let gameViewController = segue.destination as? ViewController,
           let session = sender as? GameSession {
            gameViewController.gameSession = session
        }
    }
}

extension PlayerSelectionViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return players.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "PlayerCell", for: indexPath)
        let player = players[indexPath.row]
        
        let statusIcon = player.isActive ? "💰" : "💸"
        cell.textLabel?.text = "\(statusIcon) \(player.name) - \(player.chips)籌碼"
        cell.detailTextLabel?.text = "勝率: \(String(format: "%.1f", player.winRate))% (\(player.gamesWon)/\(player.gamesPlayed))"
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedPlayer = players[indexPath.row]
        
        // 檢查玩家是否有足夠籌碼
        let player = players[indexPath.row]
        if player.chips <= 0 {
            let alert = UIAlertController(
                title: "籌碼不足",
                message: "此玩家籌碼已用完，是否要重置籌碼到1000？",
                preferredStyle: .alert
            )
            
            alert.addAction(UIAlertAction(title: "重置籌碼", style: .default) { [weak self] _ in
                ChipSystemManager.shared.resetPlayerChips(player.id)
                self?.loadPlayers()
                
                // 重置後直接進入遊戲
                let session = GameSession(playerId: player.id, betAmount: 10, isChipMode: true)
                self?.performSegue(withIdentifier: "showGameView", sender: session)
            })
            
            alert.addAction(UIAlertAction(title: "取消", style: .cancel) { [weak self] _ in
                self?.playersTableView.deselectRow(at: indexPath, animated: true)
            })
            
            present(alert, animated: true)
        } else {
            // 直接進入籌碼模式遊戲
            let session = GameSession(playerId: player.id, betAmount: 10, isChipMode: true)
            performSegue(withIdentifier: "showGameView", sender: session)
        }
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let player = players[indexPath.row]
            var currentPlayers = ChipSystemManager.shared.players
            currentPlayers.removeAll { $0.id == player.id }
            ChipSystemManager.shared.players = currentPlayers
            loadPlayers()
            
            if selectedPlayer?.id == player.id {
                selectedPlayer = nil
            }
        }
    }
}