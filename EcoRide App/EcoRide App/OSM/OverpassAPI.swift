//
//  OverpassAPI.swift
//  EcoRide App
//
//  Created by Linus on 28.11.25.
//
import Foundation
import Combine

// Defines the Boundaries of the selected Map Boundings
struct BoundingBox {
    
    let north: Double
    let east: Double
    let south: Double
    let west: Double
    
}

// Defines the Error-Types possible by Overpass
enum OverpassError: Error {
    case invalidURL
    case invalidResponse
    case decodingFailed
    case unknownError
    
    var displayName: String {
        switch self {
        case .invalidURL:
            return "Invalid Request-URL"
        case .invalidResponse:
            return "Invalid Response from Overpass"
        case .decodingFailed:
            return "Decoding of Data Failed"
        case .unknownError:
            return "Unknown Error"
        }
    }
}

struct OverpassAPI {

    /// Basis-Endpoint; du kannst später z.B. einen anderen Overpass-Server wählen
    private let baseURL = URL(string: "https://overpass-api.de/api/interpreter")!

    /// Lädt OSM-Daten als JSON für eine Bounding Box.
    /// Achtung: Das ist bewusst minimal gehalten.
    func fetchMapData(for bbox: BoundingBox) async throws -> OverpassResponse {
        let query = """
        [out:json];
        (
          way["highway"](\(bbox.south),\(bbox.west),\(bbox.north),\(bbox.east));
        );
        (._;>;);
        out body;
        """

        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw OverpassError.invalidURL
        }

        components.queryItems = [
            URLQueryItem(name: "data", value: query)
        ]

        guard let url = components.url else {
            throw OverpassError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw OverpassError.invalidResponse
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .useDefaultKeys

        do {
            let result = try decoder.decode(OverpassResponse.self, from: data)
            return result
        } catch {
            print("Decoding error:", error)
            throw OverpassError.decodingFailed
        }
    }
}

// MARK: - Overpass Response Models

struct OverpassResponse: Decodable {
    let elements: [OverpassElement]
}

enum OverpassElementType: String, Decodable {
    case node
    case way
    case relation
}

struct OverpassElement: Decodable {
    let type: OverpassElementType
    let id: Int64

    // nur für Nodes
    let lat: Double?
    let lon: Double?

    // nur für Ways
    let nodes: [Int64]?

    // generische Tags
    let tags: [String:String]?
}



