//
//  ContentView.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 6/11/25.
//

#if os(macOS)
import AppKit
typealias PlatformImage = NSImage
#else
import UIKit
typealias PlatformImage = UIImage
#endif
import SwiftUI
import PhotosUI

struct ContentView: View {
    @EnvironmentObject private var classifierVM: BirdClassifierViewModel
    @State private var selectedItem: PhotosPickerItem?
    @State private var image: Image?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Group {
                    if let image {
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 300)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(radius: 5)
                    } else {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.secondary.opacity(0.2))
                            .frame(height: 300)
                            .overlay(
                                VStack {
                                    Image(systemName: "photo.on.rectangle")
                                        .font(.largeTitle)
                                    Text("Selecciona una foto de un ave")
                                        .font(.headline)
                                        .padding(.top, 4)
                                }
                                .foregroundColor(.secondary)
                            )
                    }
                }

                PhotosPicker("Elegir imagen", selection: $selectedItem, matching: .images)
                    .buttonStyle(.borderedProminent)

                if classifierVM.isLoading {
                    ProgressView("Clasificando...")
                }

                if let bird = classifierVM.currentBird {
                    VStack(spacing: 6) {
                        Text("Especie: \(bird.name)")
                            .font(.title2)
                        Text("Confianza: \(bird.confidence * 100, specifier: "%.1f")%")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top)
                }

                if let error = classifierVM.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Enciclopedia de Aves")
            .task(id: selectedItem) {
                guard let item = selectedItem,
                      let data = try? await item.loadTransferable(type: Data.self) else { return }

                #if os(macOS)
                guard let platformImage = PlatformImage(data: data),
                      let cgImage = platformImage.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return }

                image = Image(nsImage: platformImage)
                #else
                guard let platformImage = PlatformImage(data: data),
                      let cgImage = platformImage.cgImage else { return }

                image = Image(uiImage: platformImage)
                #endif

                await classifierVM.classify(cgImage)
            }
        }
    }
}
