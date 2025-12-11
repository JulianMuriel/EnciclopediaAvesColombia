//
//  BirdDetailView.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 6/11/25.
//

import SwiftUI

struct BirdDetailView: View {
    let bird: Bird

    var body: some View {
        VStack(spacing: 16) {
            Text(bird.name)
                .font(.largeTitle)
                .bold()

            Text("Confianza del modelo: \(bird.confidence * 100, specifier: "%.1f")%")
                .foregroundStyle(.secondary)

            Spacer()
        }
        .padding()
        .navigationTitle(bird.name)
    }
}
