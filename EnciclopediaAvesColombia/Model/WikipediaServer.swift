//
//  WikipediaServer.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 7/11/25.
//

import Foundation

/// Servicio que obtiene una breve descripción desde Wikipedia usando el nombre científico.
struct WikipediaService {
    static func fetchDescription(for scientificName: String) async throws -> String {
        // Codifica el nombre para usarlo en una URL
        let encodedName = scientificName.replacingOccurrences(of: " ", with: "_")
        let urlString = "https://es.wikipedia.org/api/rest_v1/page/summary/\(encodedName)"
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        struct WikiResponse: Decodable {
            let extract: String?
        }

        let result = try JSONDecoder().decode(WikiResponse.self, from: data)
        return result.extract ?? "No se encontró una descripción en Wikipedia."
    }
}
