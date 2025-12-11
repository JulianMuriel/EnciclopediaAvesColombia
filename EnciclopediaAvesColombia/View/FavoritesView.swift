//
//  FavoritesView.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 11/11/25.
//

import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject private var classifierVM: BirdClassifierViewModel
    @EnvironmentObject private var favorites: FavoritesManager

    var favoriteSpecies: [KnownSpecies] {
        classifierVM.knownSpecies.filter { favorites.isFavorite($0) }
    }

    var body: some View {
        List {
            if favoriteSpecies.isEmpty {
                ContentUnavailableView(
                    label: {
                        Label("sin_favoritos", systemImage: "star")
                    },
                    description: {
                        Text("descripcion_sin_favoritos")
                    }
                )
            } else {
                ForEach(favoriteSpecies) { species in
                    NavigationLink(destination: SpeciesDetailView(
                        scientificName: species.scientificName,
                        commonName: species.localizedCommonName
                    )) {
                        VStack(alignment: .leading) {
                            Text(species.localizedCommonName)
                                .font(.headline)
                            Text(species.scientificName)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(Text("titulo_favoritos"))
    }
}
