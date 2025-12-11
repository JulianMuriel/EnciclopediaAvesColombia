//
//  SpeciesDetailView.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 6/11/25.
//

import SwiftUI

struct SpeciesDetailView: View {
    let scientificName: String
    let commonName: String
    
    @State private var descriptionText: String = String(localized: "descripcion_cargando")
    @State private var remotePhotos: [URL] = []
    @State private var currentIndex: Int = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                let localPreviews = PreviewImageProvider.loadPreviewImages(for: scientificName)
                let allPhotos = localPreviews.map { _ in URL(string: "")! } + remotePhotos
                
                if !allPhotos.isEmpty {
                    #if os(iOS) || os(tvOS) || targetEnvironment(macCatalyst)
                    // iOS: TabView con estilo page
                    TabView {
                        ForEach(Array(allPhotos.enumerated()), id: \.offset) { index, url in
                            if url.absoluteString.isEmpty {
                                localPreviews[index]
                                    .resizable()
                                    .scaledToFit()
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .shadow(radius: 5)
                                    .padding()
                            } else {
                                AsyncImage(url: url) { image in
                                    image.resizable().scaledToFit()
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                        .shadow(radius: 5)
                                } placeholder: {
                                    ProgressView()
                                }
                                .padding()
                            }
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .automatic))
                    .frame(height: 300)
                    #else
                    // macOS: Carrusel con botones de navegación
                    VStack {
                        if !allPhotos.isEmpty {
                            if allPhotos[currentIndex].absoluteString.isEmpty {
                                localPreviews[currentIndex]
                                    .resizable()
                                    .scaledToFit()
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                    .shadow(radius: 5)
                                    .frame(height: 300)
                                    .animation(.easeInOut, value: currentIndex)
                            } else {
                                AsyncImage(url: allPhotos[currentIndex]) { image in
                                    image
                                        .resizable()
                                        .scaledToFit()
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                        .shadow(radius: 5)
                                } placeholder: {
                                    ProgressView()
                                        .frame(height: 250)
                                }
                                .frame(height: 300)
                                .animation(.easeInOut, value: currentIndex)
                            }

                            HStack(spacing: 20) {
                                Button("◀︎") {
                                    if currentIndex > 0 { currentIndex -= 1 }
                                }
                                .buttonStyle(.borderedProminent)
                                .disabled(currentIndex == 0)

                                Text("\(currentIndex + 1) / \(allPhotos.count)")
                                    .font(.headline)

                                Button("▶︎") {
                                    if currentIndex < allPhotos.count - 1 { currentIndex += 1 }
                                }
                                .buttonStyle(.borderedProminent)
                                .disabled(currentIndex == allPhotos.count - 1)
                            }
                            .padding(.top, 8)
                        }
                    }
                    .frame(height: 360)
                    #endif
                } else {
                    // 📸 Imagen local de respaldo
#if os(macOS)
                    if let nsImage = NSImage(named: scientificName) {
                        Image(nsImage: nsImage)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(radius: 5)
                            .padding()
                    } else {
                        placeholderView
                    }
#else
                    if let uiImage = UIImage(named: scientificName) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(radius: 5)
                            .padding()
                    } else {
                        placeholderView
                    }
#endif
                }

                VStack(spacing: 4) {
                    Text(commonName)
                        .font(.largeTitle)
                        .bold()

                    Text(scientificName)
                        .font(.title3)
                        .italic()
                        .foregroundStyle(.secondary)
                }

                Text(descriptionText)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal)

                Spacer()
            }
            .padding()
        }
        .navigationTitle(commonName)
        .task {
            await loadRemoteData()
        }
    }

    // MARK: - Función de carga de datos
    private func loadRemoteData() async {
        do {
            // Descripción desde Wikipedia
            descriptionText = try await WikipediaService.fetchDescription(for: scientificName)

            // Fotos desde iNaturalist
            remotePhotos = try await INaturalistService.fetchRandomPhotos(for: scientificName)
        } catch {
            descriptionText = String(localized: "descripcion_error") + ":\(error.localizedDescription)"
        }
    }

    private var placeholderView: some View {
        VStack {
            Image(systemName: "photo")
                .resizable()
                .scaledToFit()
                .frame(height: 200)
                .foregroundColor(.secondary)
            Text("sin_imagen_disponible")
                .font(.headline)
                .foregroundColor(.secondary)
                .padding(.top)
        }
        .padding()
    }
}

#Preview {
    SpeciesDetailView(
        scientificName: "Colibri coruscans",
        commonName: "Colibrí Rutilante"
    )
}
