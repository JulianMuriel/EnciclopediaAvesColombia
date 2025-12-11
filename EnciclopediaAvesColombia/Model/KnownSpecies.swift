//
//  KnownSpecies.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 7/11/25.
//

import Foundation

/// Representa una especie conocida por el modelo de IA.
// MARK: - Modelo de datos para especies conocidas (decodificado desde JSON)
struct KnownSpecies: Identifiable, Codable, Hashable {
    let id = UUID()
    let scientificName: String
    let commonNames: [String: String]

    enum CodingKeys: String, CodingKey {
        case scientificName = "scientific_name"
        case commonNames = "common_names"
    }
    
    var localizedCommonName: String {
        let languageCode = Locale.current.language.languageCode?.identifier ?? "en"
        if let name = commonNames[languageCode] {
            return name
        }
        if let nameEn = commonNames["en"] {
            return nameEn
        }
        // fallback al nombre científico
        return scientificName
    }
}
