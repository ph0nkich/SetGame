//
//  ContentView.swift
//  Set
//
//  Created by Кирилл on 08.10.2025.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var setViewModel: SetViewModel // 123
    
    var body: some View {
        VStack {
            AspectVGrid(items: setViewModel.cardsOnTable, aspectRatio: 2/3) { card in
                CardView(
                    card: card,
                    isSelected: setViewModel.selectedCards.contains(where: {$0.id == card.id}),
                    setStatus: setViewModel.status(for: card))
                    .onTapGesture {
                        setViewModel.choose(card)
                    }
                    .padding(4)
            }
            HStack {
                Button("New game") {
                    setViewModel.newGame()
                }
                
                Spacer()
                
                Button("Add more cards") {
                    setViewModel.giveMe3Cards()
                }
                .disabled(setViewModel.otherCards.isEmpty)
            }
            .padding(.horizontal)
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

