//
//  FavoritesManager.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 11/11/25.
//

import SwiftUI
import Combine

@MainActor
final class FavoritesManager: ObservableObject {
    private let favoritesKey = "favoriteSpecies"
    @Published private(set) var favorites: Set<String> = []

    init() {
        loadFavorites()
    }

    func toggleFavorite(for species: KnownSpecies) {
        if favorites.contains(species.scientificName) {
            favorites.remove(species.scientificName)
        } else {
            favorites.insert(species.scientificName)
        }
        saveFavorites()
    }

    func isFavorite(_ species: KnownSpecies) -> Bool {
        favorites.contains(species.scientificName)
    }

    private func saveFavorites() {
        if let data = try? JSONEncoder().encode(Array(favorites)) {
            UserDefaults.standard.set(data, forKey: favoritesKey)
        }
    }

    private func loadFavorites() {
        if let data = UserDefaults.standard.data(forKey: favoritesKey),
           let decoded = try? JSONDecoder().decode([String].self, from: data) {
            favorites = Set(decoded)
        }
    }
}
