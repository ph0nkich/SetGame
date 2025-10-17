//
//  ContentView.swift
//  Set
//
//  Created by Кирилл on 08.10.2025.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var setViewModel: SetViewModel
    @Namespace private var dealingNameSpace
    
    var body: some View {
        VStack {
            AspectVGrid(items: setViewModel.cardsOnTable, aspectRatio: 2/3) { card in
                cardOnTable(card)
            }
            HStack {
                newGameButton
                Spacer()
                deckWithNewCards
                Spacer()
                discardPile
                Spacer()
                shuffleButton
            }
            .padding(.horizontal)
        }
    }
    
    private var deckWithNewCards: some View {
        ZStack {
            ForEach(setViewModel.otherCards) { card in
                CardView(card: card, isSelected: false, setStatus: nil)
                    .matchedGeometryEffect(id: card.id, in: dealingNameSpace)
            }
        }
        .frame(width: 50, height: 80)
        .onTapGesture {
            withAnimation {
                setViewModel.dealThreeMoreCards()
            }
        }
    }
    
    private var discardPile: some View {
        ZStack {
            ForEach(setViewModel.discardPile) { card in
                CardView(card: card, isSelected: false, setStatus: nil)
                    .matchedGeometryEffect(id: card.id, in: dealingNameSpace)
            }
        }
        .frame(width: 50, height: 80)
    }
    
    private func cardOnTable(_ card: Card) -> some View {
        CardView(
            card: card,
            isSelected: setViewModel.selectedCards.contains(where: {$0.id == card.id}),
            setStatus: setViewModel.status(for: card))
        .matchedGeometryEffect(id: card.id, in: dealingNameSpace)
        .onTapGesture {
            withAnimation {
                setViewModel.choose(card)
            }
        }
        .padding(3)
    }
    
    private var newGameButton: some View {
        Button("New game") {
            setViewModel.newGame()
        }
    }
    
    private var shuffleButton: some View {
        Button("Shuffle") {
            withAnimation {
                setViewModel.shuffle()
            }
        }
    }
}

struct CardView: View {
    let card: Card
    let isSelected: Bool
    let setStatus: SetStatus?
    
    enum SetStatus {
        case isMatching
        case notMatching
    }
    
    private var borderColor: Color {
        switch setStatus {
        case .isMatching: .green
        case .notMatching: .red
        case .none:
            if isSelected {
                .blue
            } else {
                .gray
            }
        }
    }
    
    var body: some View {
        if !card.isFaceUp {
            RoundedRectangle(cornerRadius: 15)
                .fill(.black)
        } else {
                ZStack {
                    let shape = RoundedRectangle(cornerRadius: 15)
                    shape.fill(Color.white)
                    shape.strokeBorder(borderColor, lineWidth: 2)
                    VStack {
                        ForEach(0..<card.numberOfFigures, id: \.self) { _ in
                            shapeView()
                        }
                    }
                    .padding()
                    .font(.largeTitle)
                    .minimumScaleFactor(0.1)
                }
                .scaleEffect( setStatus == .isMatching ? 1.20 : 1.00 )
                .offset(x: setStatus == .notMatching ? 5 : 0)
                .animation(
                    setStatus == .notMatching
                    ? .linear(duration: 0.1).repeatForever()
                    : .easeInOut(duration: 0.5),
                    value: setStatus)
        }
    }
    
    @ViewBuilder
    private func shapeView() -> some View {
        switch card.shape {
        case .oval: applyShading(to: Capsule())
        case .rectangle: applyShading(to: Rectangle())
        case .wave: applyShading(to: Diamond())
        }
    }
    
    private var color: Color {
        switch card.color {
        case .red:
                .red
        case .green:
                .green
        case .blue:
                .blue
        }
    }
    
    @ViewBuilder
    private func applyShading(to shape: some Shape) -> some View {
        switch card.shade {
        case .solid: shape.fill(color)
        case .striped: shape.fill(color).opacity(0.3)
        case .transparent: shape.stroke(color, lineWidth: 2)
        }
    }
    
    struct Diamond: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
            path.closeSubpath()
            
            return path
        }
    }
}

#Preview {
    ContentView(setViewModel: SetViewModel(setModel: SetGameModel()))
}

