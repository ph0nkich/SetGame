//
//  SetApp.swift
//  Set
//
//  Created by Кирилл on 08.10.2025.
//

import SwiftUI

@main
struct SetApp: App {
    private let game = SetViewModel(setModel: SetGameModel())
    
    var body: some Scene {
        WindowGroup {
            ContentView(setViewModel: game)
        }
    }
}
