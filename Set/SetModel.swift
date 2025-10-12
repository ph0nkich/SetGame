//
//  SetModel.swift
//  Set
//
//  Created by Кирилл on 08.10.2025.
//

import Foundation

struct SetGameModel {
    
    private(set) var cardsOnTable: [Card] = []
    private(set) var otherCards: [Card] = []
    private(set) var selectedCards: [Card] = []
    
    init() {
        newGame()
    }
    
    private var canDealMoreCards: Bool {
        otherCards.count >= 3
    }
    
    private var gameIsOver: Bool {
        cardsOnTable.count == 0
    }
    
    mutating func newGame() {
        var deck: [Card] = []
        
        for shape in Card.CardShape.allCases {
            for shade in Card.CardShade.allCases {
                for color in Card.CardColor.allCases {
                    for count in 1...3 {
                        deck.append(Card(shape: shape, shade: shade, color: color, numberOfFigures: count))
                    }
                }
            }
        }
        
        deck.shuffle()
        
        cardsOnTable = Array(deck.prefix(12))
        otherCards = Array(deck.dropFirst(12))
        selectedCards = []
    }
    
    mutating func giveMe3Cards() {
        if selectedCards.count == 3 && isSet(selectedCards) {
            replaceMatchingCards()
        } else {
            if otherCards.count >= 3 {
                cardsOnTable += otherCards.prefix(3)
                otherCards.removeFirst(3)
            }
        }
    }
    
    mutating func choose (_ card: Card) {
        if let index = selectedCards.firstIndex(where: {$0.id == card.id}) {
            if selectedCards.count < 3 {
                selectedCards.remove(at: index)
            }
        } else {
            if selectedCards.count == 3 {
                if isSet(selectedCards) {
                    let cardWasInSet = selectedCards.contains(where: {$0.id == card.id})
                    replaceMatchingCards()
                    selectedCards.removeAll()
                    if !cardWasInSet {
                        selectedCards.append(card)
                    }
                } else {
                    selectedCards.removeAll()
                    selectedCards.append(card)
                }
            } else {
                selectedCards.append(card)
            }
            
        }
    }
    
    mutating func replaceMatchingCards() {
        cardsOnTable.removeAll { card in
            selectedCards.contains { $0.id == card.id }
        }
        
        if !otherCards.isEmpty {
            cardsOnTable += otherCards.prefix(3)
            otherCards.removeFirst(min(3, otherCards.count))
        }
    }
    
    func isSet(_ cards: [Card]) -> Bool {
        guard cards.count == 3 else {return false}
        
        let isShapeSet = Set(cards.map { $0.shape }).count != 2
        let isShadeSet = Set(cards.map { $0.shade }).count != 2
        let isColorSet = Set(cards.map { $0.color }).count != 2
        let isNumberSet = Set(cards.map { $0.numberOfFigures }).count != 2
        
        return isShapeSet && isShadeSet && isColorSet && isNumberSet
        }
        
}

struct Card: Identifiable {
    var id = UUID()
    
    let shape: CardShape
    let shade: CardShade
    let color: CardColor
    let numberOfFigures: Int
    
    
    enum CardShape: Int, CaseIterable {
        case wave
        case rectangle
        case oval
    }
    
    enum CardShade: Int, CaseIterable {
        case transparent
        case striped
        case solid
    }
    
    enum CardColor: Int, CaseIterable {
        case red
        case green
        case blue
    }
    
}
