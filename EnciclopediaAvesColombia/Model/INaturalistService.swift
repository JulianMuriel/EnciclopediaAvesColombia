//
//  INaturalistService.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 10/11/25.
//

import Foundation

struct INaturalistService {
    struct Observation: Decodable {
        let photos: [Photo]
    }
    
    struct Photo: Decodable {
        let url: String
    }
    
    static func fetchRandomPhotos(for scientificName: String, limit: Int = 5) async throws -> [URL] {
        let encodedName = scientificName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? scientificName
        let urlString = """
        https://api.inaturalist.org/v1/observations?taxon_name=\(encodedName)&photos=true&verifiable=true&quality_grade=research&order_by=votes&order=desc&per_page=\(limit)
        """
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let result = try JSONDecoder().decode(Response.self, from: data)
        let allPhotos = result.results.flatMap(\.photos)
        let shuffledPhotos = allPhotos.shuffled().prefix(limit)
        return shuffledPhotos.compactMap { URL(string: $0.url.replacingOccurrences(of: "square", with: "large")) }
    }
    
    private struct Response: Decodable {
        let results: [Observation]
    }
}
