//
//  SetViewModel.swift
//  Set
//
//  Created by Кирилл on 08.10.2025.
//

import SwiftUI

class SetViewModel: ObservableObject {
    @Published var setModel: SetGameModel
    
    var cardsOnTable: [Card] { setModel.cardsOnTable }
    
    var otherCards: [Card] { setModel.otherCards }
    
    var selectedCards: [Card] { setModel.selectedCards }
    
    var discardPile: [Card] { setModel.discardPile }
    
    func choose (_ card: Card) { setModel.choose(card) }
    
    func newGame() { setModel.newGame() }
    
    func dealThreeMoreCards() { setModel.dealThreeMoreCards() }
    
    func shuffle() { setModel.shuffle() }
    
    
    func status(for card: Card) -> CardView.SetStatus? {
        if selectedCards.count == 3 && selectedCards.contains(where: { $0.id == card.id }) {
            if setModel.isSet(selectedCards) {
                return .isMatching
            } else {
                return .notMatching
            }
        }
        return nil
    }
    
    init(setModel: SetGameModel) {
        self.setModel = setModel
    }
}

