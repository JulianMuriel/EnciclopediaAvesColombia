//
//  BirdClassifierViewModel.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 6/11/25.
//

import Foundation
import SwiftUI
import Combine
import CoreML


// MARK: - ViewModel observable (principal)
@MainActor
final class BirdClassifierViewModel: ObservableObject {
    // Si tienes un wrapper / actor para el modelo ML, lo usas aquí.
    // Se asume que BirdClassifier está implementado en otro archivo.
    private var classifier: BirdClassifier?

    // UI bindings
    @Published var currentBird: Bird?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var detectedBirds: [Bird] = []
    @Published var knownSpecies: [KnownSpecies] = []

    init() {
        print("🔍 Language code:", Locale.current.language.languageCode?.identifier ?? "N/A")
        // Cargar especies desde JSON al crear el ViewModel
        Task {
            await loadSpeciesFromJSON()
            // opcional: inicializar el classifier aquí si quieres
            // do { self.classifier = try BirdClassifier() } catch { ... }
        }
    }

    // Carga el JSON incluido en el bundle y lo pone en `knownSpecies`
    @MainActor
    func loadSpeciesFromJSON() async {
        do {
            guard let url = Bundle.main.url(forResource: "colombian_species_multilang", withExtension: "json") else {
                print("❌ No se encontró el archivo colombian_species_multilang.json en el bundle.")
                return
            }
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode([KnownSpecies].self, from: data)
            // orden alfabético por nombre común
            knownSpecies = decoded.sorted { $0.localizedCommonName < $1.localizedCommonName }
            print("✅ \(knownSpecies.count) especies cargadas desde JSON.")
        } catch {
            print("⚠️ Error cargando especies desde JSON: \(error)")
            // opcional: asignar un mensaje para mostrar en UI
            errorMessage = "No se pudo cargar la lista de especies."
        }
    }

//    // Mantengo una función auxiliar (si la necesitas) que devuelve la lista
//    private func loadKnownSpecies() async throws -> [KnownSpecies] {
//        guard let url = Bundle.main.url(forResource: "colombian_species", withExtension: "json") else {
//            throw NSError(domain: "BirdClassifierViewModel",
//                          code: -1,
//                          userInfo: [NSLocalizedDescriptionKey: "No se encontró el archivo colombian_species.json"])
//        }
//        let data = try Data(contentsOf: url)
//        let decoder = JSONDecoder()
//        let speciesList = try decoder.decode([KnownSpecies].self, from: data)
//        return speciesList.sorted { $0.commonName.localizedCaseInsensitiveCompare($1.commonName) == .orderedAscending }
//    }

    // Ejemplo de función que usará tu objeto classifier (ya definido externamente)
    func classify(_ cgImage: CGImage) async {
        guard let classifier else {
            errorMessage = "Modelo no disponible."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            if let bird = try await classifier.classify(image: cgImage) {
                currentBird = bird
                detectedBirds.append(bird)
            }
        } catch {
            errorMessage = "Error al clasificar: \(error.localizedDescription)"
        }
    }


}
//    private let scientificNames: [String: String] = [
//        "Anisognathus_igniventris": "Anisognathus igniventris",
//        "Buteo_magnirostris": "Buteo magnirostris",
//        "Cathartes_aura": "Cathartes aura",
//        "Coeligena_coeligena": "Coeligena coeligena",
//        "Colibri_coruscans": "Colibri coruscans",
//        "Columbina_talpacoti": "Columbina talpacoti",
//        "Coragyps_atratus": "Coragyps atratus",
//        "Crotophaga_ani": "Crotophaga ani",
//        "Diglossa_humeralis": "Diglossa humeralis",
//        "Diglossa_lafresnayii": "Diglossa lafresnayii",
//        "Fulica_americana": "Fulica americana",
//        "Gallinula_galeata": "Gallinula galeata",
//        "Megaceryle_torquata": "Megaceryle torquata",
//        "Mimus_gilvus": "Mimus gilvus",
//        "Pygochelidon_cyanoleuca": "Pygochelidon cyanoleuca",
//        "Ramphastos_sulfuratus": "Ramphastos sulfuratus",
//        "Ramphocelus_dimidiatus": "Ramphocelus dimidiatus",
//        "Rupicola_peruvianus": "Rupicola peruvianus",
//        "Tangara_chilensis": "Tangara chilensis",
//        "Tangara_gyrola": "Tangara gyrola",
//        "Thraupis_episcopus": "Thraupis episcopus",
//        "Troglodytes_aedon": "Troglodytes aedon",
//        "Turdus_fuscater": "Turdus fuscater",
//        "Turdus_ignobilis": "Turdus ignobilis",
//        "Zonotrichia_capensis": "Zonotrichia capensis",
//    ]
//    
//    private let commonNames: [String: String] = [
//        "Anisognathus_igniventris": "Clarinero Escarlata",
//        "Buteo_magnirostris": "Gavilán Pollero",
//        "Cathartes_aura": "Guala Cabecirroja",
//        "Coeligena_coeligena": "Inca Bronceado",
//        "Colibri_coruscans": "Colibrí Rutilante",
//        "Columbina_talpacoti": "Tortolita Rojiza",
//        "Coragyps_atratus": "Chulo",
//        "Crotophaga_ani": "Garrapatero Pico Liso",
//        "Diglossa_humeralis": "Picaflor Negro",
//        "Diglossa_lafresnayii": "Diglosa Lustrosa",
//        "Fulica_americana": "Focha Americana Común",
//        "Gallinula_galeata": "Gallineta Frente Roja",
//        "Megaceryle_torquata": "Martín Pescador de Collar",
//        "Mimus_gilvus": "Sinsonte Común",
//        "Pygochelidon_cyanoleuca": "Golondrina Blanquiazul",
//        "Ramphastos_sulfuratus": "Tucán Pico Canoa",
//        "Ramphocelus_dimidiatus": "Toche Pico de Plata",
//        "Rupicola_peruvianus": "Gallito de Roca Andino",
//        "Tangara_chilensis": "Tángara Sietecolores",
//        "Tangara_gyrola": "Tángara Cabecirroja",
//        "Thraupis_episcopus": "Azulejo Común",
//        "Troglodytes_aedon": "Saltapared Común",
//        "Turdus_fuscater": "Mirla Patinaranja",
//        "Turdus_ignobilis": "Mayo",
//        "Zonotrichia_capensis": "Copetón",
//    ]

