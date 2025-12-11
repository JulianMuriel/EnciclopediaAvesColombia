//
//  BirdListView.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 6/11/25.
//

import SwiftUI

struct BirdListViewOld: View {
    @State private var searchText: String = ""
    @EnvironmentObject private var classifierVM: BirdClassifierViewModel
    @EnvironmentObject private var favorites: FavoritesManager

    private var filteredSpecies: [KnownSpecies] {
        if searchText.isEmpty {
            return classifierVM.knownSpecies
        } else {
            return classifierVM.knownSpecies.filter {
                $0.localizedCommonName.localizedCaseInsensitiveContains(searchText) ||
                $0.scientificName.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    @ViewBuilder
    private func speciesCard(_ species: KnownSpecies) -> some View {
        NavigationLink {
            SpeciesDetailView(
                scientificName: species.scientificName,
                commonName: species.localizedCommonName
            )
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                let previews = PreviewImageProvider.loadPreviewImages(for: species.scientificName)
                ZStack(alignment: .topTrailing) {
                    if let firstImage = previews.first {
                        firstImage
                            .resizable()
//                            .scaledToFill()
                            .frame(height: 140)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .clipped()
                    } else {
                        Image(systemName: "photo")
                            .resizable()
//                            .scaledToFill()
                            .frame(height: 140)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .clipped()
                            .foregroundColor(.secondary)
                    }
                    Button {
                        favorites.toggleFavorite(for: species)
                    } label: {
                        Image(systemName: favorites.isFavorite(species) ? "star.fill" : "star")
                            .padding(6)
                            .background(.thinMaterial)
                            .clipShape(Circle())
                            .foregroundColor(favorites.isFavorite(species) ? .yellow : .gray)
                    }
                    .buttonStyle(.plain)
                    .padding(8)
                }
                Text(species.localizedCommonName)
                    .font(.headline)
                    .lineLimit(1)
                Text(species.scientificName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(radius: 2)
        }
        .buttonStyle(.plain)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 170), spacing: 16)
                ], spacing: 16) {
                    ForEach(filteredSpecies) { species in
                        speciesCard(species)
                    }
                }
                .padding()
            }
            .searchable(text: $searchText, placement: .automatic, prompt: Text("buscar_especie"))
            .navigationTitle(Text("titulo_detectadas"))
            .navigationDestination(for: Bird.self) { bird in
                BirdDetailView(bird: bird)
            }
            .toolbar {
                ToolbarItem(placement: .navigation) {
                    NavigationLink {
                        FavoritesView()
                    } label: {
                        Label("boton_favoritos", systemImage: "star.fill")
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    NavigationLink {
                        ContentView()
                    } label: {
                        Label("boton_clasificar", systemImage: "camera.fill")
                    }
                }
            }
        }
    }

    private func deleteItems(at offsets: IndexSet) {
        Task { @MainActor in
            classifierVM.detectedBirds.remove(atOffsets: offsets)
        }
    }
}

#Preview {
    BirdListView()
        .environmentObject(BirdClassifierViewModel())
}
