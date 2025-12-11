//
//  BirdClassifier.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 6/11/25.
//

import SwiftUI
import Foundation
import Vision
import CoreML

/// Clase aislada al MainActor que contiene el modelo Core ML.
/// Evita que MLModel cruce executors (no necesita ser Sendable).
@MainActor
final class BirdClassifier {
    private let model: VNCoreMLModel

    init() throws {
        // Crea el MLModel y el VNCoreMLModel en el MainActor.
        let configuration = MLModelConfiguration()
        let coreMLModel = try AvesClassifier(configuration: configuration).model
        self.model = try VNCoreMLModel(for: coreMLModel)
    }

    /// Clasifica la imagen (se ejecuta en MainActor).
    /// Si quieres evitar bloqueos largos, envuelve llamadas pesadas fuera del MainActor con cuidado.
    func classify(image: CGImage) async throws -> Bird? {
        try await withCheckedThrowingContinuation { continuation in
            var didResume = false

            let request = VNCoreMLRequest(model: model) { request, error in
                guard !didResume else { return }
                didResume = true

                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }

                guard let results = request.results as? [VNClassificationObservation],
                      let top = results.first else {
                    continuation.resume(returning: nil)
                    return
                }

                continuation.resume(returning: Bird(name: top.identifier,
                                                    confidence: Double(top.confidence)))
            }

            // Ejecutar el handler en background para no bloquear el MainActor
            Task {
                let handler = VNImageRequestHandler(cgImage: image)
                do {
                    try handler.perform([request])
                } catch {
                    if !didResume {
                        didResume = true
                        continuation.resume(throwing: error)
                    }
                }
            }
        }
    }
}
