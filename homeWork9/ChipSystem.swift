import Foundation

struct Player: Codable {
    let id: UUID
    var name: String
    var chips: Int
    var gamesPlayed: Int
    var gamesWon: Int
    var lastPlayDate: Date
    
    init(name: String, chips: Int = 1000) {
        self.id = UUID()
        self.name = name
        self.chips = chips
        self.gamesPlayed = 0
        self.gamesWon = 0
        self.lastPlayDate = Date()
    }
    
    var winRate: Double {
        guard gamesPlayed > 0 else { return 0.0 }
        return Double(gamesWon) / Double(gamesPlayed) * 100
    }
    
    mutating func recordGame(won: Bool, chipChange: Int) {
        gamesPlayed += 1
        if won {
            gamesWon += 1
        }
        chips += chipChange
        lastPlayDate = Date()
    }
    
    var isActive: Bool {
        return chips > 0
    }
}

class ChipSystemManager {
    static let shared = ChipSystemManager()
    private let userDefaults = UserDefaults.standard
    private let playersKey = "SavedPlayers"
    
    private init() {}
    
    var players: [Player] {
        get {
            guard let data = userDefaults.data(forKey: playersKey),
                  let players = try? JSONDecoder().decode([Player].self, from: data) else {
                return []
            }
            return players
        }
        set {
            guard let data = try? JSONEncoder().encode(newValue) else { return }
            userDefaults.set(data, forKey: playersKey)
        }
    }
    
    func addPlayer(name: String) -> Player {
        let newPlayer = Player(name: name)
        var currentPlayers = players
        currentPlayers.append(newPlayer)
        players = currentPlayers
        return newPlayer
    }
    
    func updatePlayer(_ player: Player) {
        var currentPlayers = players
        if let index = currentPlayers.firstIndex(where: { $0.id == player.id }) {
            currentPlayers[index] = player
            players = currentPlayers
        }
    }
    
    func getPlayer(by id: UUID) -> Player? {
        return players.first { $0.id == id }
    }
    
    func resetPlayerChips(_ playerId: UUID) {
        var currentPlayers = players
        if let index = currentPlayers.firstIndex(where: { $0.id == playerId }) {
            currentPlayers[index].chips = 1000
            players = currentPlayers
        }
    }
    
    func getLeaderboard() -> [Player] {
        return players.sorted { (player1, player2) in
            if player1.chips != player2.chips {
                return player1.chips > player2.chips
            }
            return player1.winRate > player2.winRate
        }
    }
}

enum BetAmount: Int, CaseIterable {
    case ten = 10
    case twenty = 20
    case fifty = 50
    case hundred = 100
    
    var description: String {
        return "\(rawValue)籌碼"
    }
}

struct GameSession {
    let playerId: UUID?
    let betAmount: Int
    let isChipMode: Bool
    
    init(playerId: UUID? = nil, betAmount: Int = 0, isChipMode: Bool = false) {
        self.playerId = playerId
        self.betAmount = betAmount
        self.isChipMode = isChipMode
    }
}