import SwiftUI

struct CardView: View {
    let card: Card
    let isHidden: Bool
    
    init(card: Card, isHidden: Bool = false) {
        self.card = card
        self.isHidden = isHidden
    }
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.black, lineWidth: 1)
                )
                .frame(width: 60, height: 84)
            
            if isHidden {
                VStack(spacing: 4) {
                    Image(systemName: "questionmark")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            } else {
                VStack(spacing: 0) {
                    HStack {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(card.rank.name)
                                .font(.caption)
                                .fontWeight(.bold)
                            Image(systemName: card.suit.rawValue)
                                .font(.caption2)
                        }
                        Spacer()
                    }
                    .padding(.leading, 4)
                    .padding(.top, 4)
                    
                    Spacer()
                    
                    VStack(spacing: 2) {
                        Text(card.rank.name)
                            .font(.title2)
                            .fontWeight(.bold)
                        Image(systemName: card.suit.rawValue)
                            .font(.title3)
                    }
                    
                    Spacer()
                    
                    HStack {
                        Spacer()
                        VStack(alignment: .trailing, spacing: 1) {
                            Image(systemName: card.suit.rawValue)
                                .font(.caption2)
                                .rotationEffect(.degrees(180))
                            Text(card.rank.name)
                                .font(.caption)
                                .fontWeight(.bold)
                                .rotationEffect(.degrees(180))
                        }
                    }
                    .padding(.trailing, 4)
                    .padding(.bottom, 4)
                }
                .foregroundColor(card.suit.color == "red" ? .red : .black)
            }
        }
    }
}