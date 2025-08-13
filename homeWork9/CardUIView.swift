import UIKit

class CardUIView: UIView {
    private var card: Card?
    private var isCardHidden: Bool = false
    
    private let topLeftLabel = UILabel()
    private let topLeftSymbol = UILabel()
    private let centerLabel = UILabel()
    private let centerSymbol = UILabel()
    private let bottomRightLabel = UILabel()
    private let bottomRightSymbol = UILabel()
    private let hiddenLabel = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        backgroundColor = .white
        layer.cornerRadius = 8
        layer.borderWidth = 1
        layer.borderColor = UIColor.black.cgColor
        
        setupLabels()
        setupConstraints()
    }
    
    private func setupLabels() {
        topLeftLabel.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        topLeftLabel.textAlignment = .left
        
        topLeftSymbol.font = UIFont.systemFont(ofSize: 10)
        topLeftSymbol.textAlignment = .left
        
        centerLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        centerLabel.textAlignment = .center
        
        centerSymbol.font = UIFont.systemFont(ofSize: 20)
        centerSymbol.textAlignment = .center
        
        bottomRightLabel.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        bottomRightLabel.textAlignment = .right
        bottomRightLabel.transform = CGAffineTransform(rotationAngle: .pi)
        
        bottomRightSymbol.font = UIFont.systemFont(ofSize: 10)
        bottomRightSymbol.textAlignment = .right
        bottomRightSymbol.transform = CGAffineTransform(rotationAngle: .pi)
        
        hiddenLabel.text = "?"
        hiddenLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        hiddenLabel.textAlignment = .center
        hiddenLabel.textColor = .blue
        hiddenLabel.isHidden = true
        
        [topLeftLabel, topLeftSymbol, centerLabel, centerSymbol, bottomRightLabel, bottomRightSymbol, hiddenLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            topLeftLabel.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            topLeftLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            
            topLeftSymbol.topAnchor.constraint(equalTo: topLeftLabel.bottomAnchor, constant: 1),
            topLeftSymbol.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            
            centerLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            centerLabel.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -8),
            
            centerSymbol.topAnchor.constraint(equalTo: centerLabel.bottomAnchor, constant: 2),
            centerSymbol.centerXAnchor.constraint(equalTo: centerXAnchor),
            
            bottomRightSymbol.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),
            bottomRightSymbol.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
            
            bottomRightLabel.bottomAnchor.constraint(equalTo: bottomRightSymbol.topAnchor, constant: -1),
            bottomRightLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
            
            hiddenLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            hiddenLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    
    func configure(with card: Card, isHidden: Bool = false) {
        self.card = card
        self.isCardHidden = isHidden
        
        if isHidden {
            showHiddenCard()
        } else {
            showCard(card)
        }
    }
    
    private func showHiddenCard() {
        hiddenLabel.isHidden = false
        [topLeftLabel, topLeftSymbol, centerLabel, centerSymbol, bottomRightLabel, bottomRightSymbol].forEach {
            $0.isHidden = true
        }
    }
    
    private func showCard(_ card: Card) {
        hiddenLabel.isHidden = true
        [topLeftLabel, topLeftSymbol, centerLabel, centerSymbol, bottomRightLabel, bottomRightSymbol].forEach {
            $0.isHidden = false
        }
        
        let color = card.suit.color == "red" ? UIColor.red : UIColor.black
        let suitSymbol = getSuitSymbol(card.suit)
        
        topLeftLabel.text = card.rank.name
        topLeftLabel.textColor = color
        
        topLeftSymbol.text = suitSymbol
        topLeftSymbol.textColor = color
        
        centerLabel.text = card.rank.name
        centerLabel.textColor = color
        
        centerSymbol.text = suitSymbol
        centerSymbol.textColor = color
        
        bottomRightLabel.text = card.rank.name
        bottomRightLabel.textColor = color
        
        bottomRightSymbol.text = suitSymbol
        bottomRightSymbol.textColor = color
    }
    
    private func getSuitSymbol(_ suit: Suit) -> String {
        switch suit {
        case .hearts: return "♥"
        case .diamonds: return "♦"
        case .clubs: return "♣"
        case .spades: return "♠"
        }
    }
}