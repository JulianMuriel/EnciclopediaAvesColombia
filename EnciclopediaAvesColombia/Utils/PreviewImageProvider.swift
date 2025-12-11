//
//  PreviewImageProvider.swift
//  EnciclopediaAvesColombia
//
//  Created by Julián Muriel Ospina on 12/11/25.
//

import SwiftUI
import Foundation

/// Proveedor de imágenes locales representativas de cada especie.
/// Compatible con iOS, macOS y iPadOS.
/// Utiliza la carpeta azul `preview_images` dentro del bundle principal.
enum PreviewImageProvider {
    
    /// Carga todas las imágenes de vista previa disponibles para una especie dada.
    /// - Parameter scientificName: Nombre científico de la especie (e.g., "Rupicola peruvianus").
    /// - Returns: Un arreglo de `Image` listo para usar en SwiftUI.
    static func loadPreviewImages(for scientificName: String) -> [Image] {
        let sanitizedName = scientificName.replacingOccurrences(of: " ", with: "_")
        let folderPath = "preview_images/\(sanitizedName)"
        
        print("📂 Bundle path:", Bundle.main.bundlePath)
        print("🔍 Bundle resourceURL:", Bundle.main.resourceURL ?? "nil")

        if let resourceURL = Bundle.main.resourceURL {
            do {
                let fileURLs = try FileManager.default.contentsOfDirectory(at: resourceURL,
                    includingPropertiesForKeys: nil,
                    options: [.skipsHiddenFiles])
                print("📁 Items in bundle root:")
                for url in fileURLs {
                    print("   •", url.lastPathComponent)
                }
            } catch {
                print("⚠️ Error enumerating bundle root:", error)
            }
        }
        print("📂 Contenido preview_images:", Bundle.main.paths(forResourcesOfType: nil, inDirectory: "preview_images"))
        
        guard let folderURL = Bundle.main.url(forResource: folderPath, withExtension: nil) else {
            print("⚠️ Carpeta no encontrada en el bundle: \(folderPath)")
            return []
        }
        
        do {
            // Filtramos solo imágenes válidas (.jpg, .png, etc.)
            let files = try FileManager.default.contentsOfDirectory(at: folderURL, includingPropertiesForKeys: nil)
            let imageFiles = files.filter { ["jpg", "jpeg", "png"].contains($0.pathExtension.lowercased()) }
            
            // Cargamos cada imagen de forma segura según la plataforma
            return imageFiles.compactMap { url in
                #if os(iOS) || os(tvOS)
                if let uiImage = UIImage(contentsOfFile: url.path) {
                    return Image(uiImage: uiImage)
                }
                #elseif os(macOS)
                if let nsImage = NSImage(contentsOf: url) {
                    return Image(nsImage: nsImage)
                }
                #endif
                return nil
            }
        } catch {
            print("⚠️ Error al cargar imágenes desde \(folderPath): \(error.localizedDescription)")
            return []
        }
    }
}
