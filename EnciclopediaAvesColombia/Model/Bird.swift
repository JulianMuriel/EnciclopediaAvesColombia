//
//  Bird.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 6/11/25.
//

import Foundation

/// Representa una especie de ave reconocida por el modelo.
struct Bird: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let confidence: Double
}
