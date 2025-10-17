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
    private(set) var discardPile: [Card] = []
    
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
        
        for index in cardsOnTable.indices {
            cardsOnTable[index].isFaceUp = true
        }
    }
    
    mutating func discardMatchingSet() {
        discardPile += selectedCards
        cardsOnTable.removeAll(where: {card in
            selectedCards.contains(where: { card.id == $0.id })
        })
        selectedCards.removeAll()
    }
    
    mutating func dealThreeMoreCards() {
        if isSet(selectedCards) {
            replaceMatchingCards()
        } else {
            var newCards = Array(otherCards.prefix(3))
            for index in newCards.indices {
                newCards[index].isFaceUp = true
            }
            cardsOnTable += newCards
            otherCards.removeFirst(min(3, otherCards.count))
        }
    }
    
    private mutating func replaceMatchingCards() {
        var newCards = Array(otherCards.prefix(3))
        for index in newCards.indices {
            newCards[index].isFaceUp = true
        }
        otherCards.removeFirst(min(3, otherCards.count))
        for cardToReplace in selectedCards {
            if let index = cardsOnTable.firstIndex(where: { $0.id == cardToReplace.id }) {
                if !newCards.isEmpty {
                    cardsOnTable[index] = newCards.removeFirst()
                }
            }
        }
        discardPile += selectedCards
        selectedCards.removeAll()
    }
    
    mutating func choose (_ card: Card) {
        if let index = selectedCards.firstIndex(where: { $0.id == card.id }) {
                selectedCards.remove(at: index)
        } else {
            if selectedCards.count == 3 {
                if isSet(selectedCards) {
                    discardMatchingSet()
                }
                selectedCards.removeAll()
            }
            selectedCards.append(card)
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
    
    mutating func shuffle() {
        cardsOnTable.shuffle()
    }
        
}

struct Card: Identifiable {
    var id = UUID()
    var isFaceUp = false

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
