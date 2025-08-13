import SwiftUI

struct BlackjackGameView: View {
    @StateObject private var game = BlackjackGame()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("21點撲克牌遊戲")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.top)
            
            VStack(spacing: 15) {
                HStack {
                    Text("莊家")
                        .font(.headline)
                    Spacer()
                    Text("分數: \(game.dealerVisibleScore)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                HStack(spacing: 8) {
                    ForEach(Array(game.dealerCards.enumerated()), id: \.offset) { index, card in
                        let shouldHide = index == 1 && game.gameState == .playerTurn
                        CardView(card: card, isHidden: shouldHide)
                    }
                    Spacer()
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
            
            VStack(spacing: 15) {
                HStack {
                    Text("玩家")
                        .font(.headline)
                    Spacer()
                    Text("分數: \(game.playerScore)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                HStack(spacing: 8) {
                    ForEach(Array(game.playerCards.enumerated()), id: \.offset) { index, card in
                        CardView(card: card)
                    }
                    Spacer()
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
            
            Text(game.message)
                .font(.title2)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .padding()
            
            HStack(spacing: 20) {
                if game.gameState == .waiting || game.gameState == .gameOver {
                    Button("開始遊戲") {
                        game.startNewGame()
                    }
                    .buttonStyle(GameButtonStyle(color: .blue))
                } else if game.gameState == .playerTurn {
                    Button("要牌") {
                        game.hit()
                    }
                    .buttonStyle(GameButtonStyle(color: .green))
                    
                    Button("停牌") {
                        game.stand()
                    }
                    .buttonStyle(GameButtonStyle(color: .orange))
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
    }
}

struct GameButtonStyle: ButtonStyle {
    let color: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(.white)
            .font(.headline)
            .padding(.horizontal, 30)
            .padding(.vertical, 12)
            .background(color)
            .cornerRadius(25)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct BlackjackGameView_Previews: PreviewProvider {
    static var previews: some View {
        BlackjackGameView()
    }
}