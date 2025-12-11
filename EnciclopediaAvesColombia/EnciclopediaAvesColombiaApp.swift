//
//  EnciclopediaAvesColombiaApp.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 6/11/25.
//

import SwiftUI
import CoreML

import SwiftUI

@main
struct EnciclopediaAvesColombiaApp: App {
    @StateObject private var classifierVM = BirdClassifierViewModel()
    @StateObject private var favorites = FavoritesManager()

    var body: some Scene {
        WindowGroup {
            BirdListView()
                .environmentObject(classifierVM)
                .environmentObject(favorites)
        }
    }
}

//let model: AvesClassifier = {
//    do {
//        return try AvesClassifier(configuration: MLModelConfiguration())
//    } catch {
//        fatalError("Failed to initialize AvesClassifier: \(error)")
//    }
//}()
