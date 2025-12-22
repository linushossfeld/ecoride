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
    case http(status: Int, bodySnippet: String)
    case decodingFailed
    case unknownError

    var displayName: String {
        switch self {
        case .invalidURL:
            return "Invalid Request-URL"
        case .http(let status, _):
            return "Overpass HTTP Error \(status)"
        case .decodingFailed:
            return "Decoding of Data Failed"
        case .unknownError:
            return "Unknown Error"
        }
    }
}

// OverpassAPI.swift

struct OverpassAPI {

    private let baseURL: URL

    init(baseURL: URL = URL(string: "https://overpass-api.de/api/interpreter")!) {
        self.baseURL = baseURL
    }

    func fetchMapData(for bbox: BoundingBox) async throws -> OverpassResponse {
        let query = """
        [out:json][timeout:25];
        (
          way["highway"]
             ["highway"!~"^(motorway|motorway_link|trunk|trunk_link|primary|primary_link)$"]
             ["access"!="no"]["bicycle"!="no"]
             (\(bbox.south),\(bbox.west),\(bbox.north),\(bbox.east));
        );
        (._;>;);
        out body;
        """

        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw OverpassError.invalidURL
        }

        components.queryItems = [ URLQueryItem(name: "data", value: query) ]
        guard let url = components.url else { throw OverpassError.invalidURL }

        var request = URLRequest(url: url)
        request.timeoutInterval = 30
        request.setValue("EcoRide/1.0 (iOS)", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw OverpassError.unknownError
        }

        guard http.statusCode == 200 else {
            let snippet = String(data: data, encoding: .utf8)?
                .prefix(400)
                .replacingOccurrences(of: "\n", with: " ") ?? ""
            throw OverpassError.http(status: http.statusCode, bodySnippet: String(snippet))
        }

        do {
            return try JSONDecoder().decode(OverpassResponse.self, from: data)
        } catch {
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



