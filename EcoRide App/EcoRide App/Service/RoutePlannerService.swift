import Foundation
import MapKit
import Combine

final class RoutePlannerService: ObservableObject {
    @Published private(set) var currentResult: RoutePlanningResult?

    private let settingsStore: SettingsStore

    private let overpassEndpoints: [URL] = [
        URL(string: "https://overpass-api.de/api/interpreter")!,
        URL(string: "https://overpass.kumi.systems/api/interpreter")!,
        URL(string: "https://overpass.nchc.org.tw/api/interpreter")!
    ]

    // OSM / Graph
    private let overpassAPI = OverpassAPI()
    private let graphBuilder = GraphBuilder()
    private var graph: Graph?                 // gecachter Graph
    private var currentBBox: BoundingBox?     // zuletzt verwendete BoundingBox

    init(settingsStore: SettingsStore) {
        self.settingsStore = settingsStore
    }

    // MARK: - Öffentliche API

    func calculateRoute(
        from start: CLLocationCoordinate2D,
        to end: CLLocationCoordinate2D,
        completion: @escaping (Result<RoutePlanningResult, Error>) -> Void
    ) {
        let selectedType = settingsStore.algorithmType
        print("Gewählter Algorithmus: ", selectedType.rawValue)

        switch selectedType {
        case .eco:
            // Dein bisheriger MapKit-/Eco-Algorithmus
            let algo = EcoAlgorithm()
            algo.calculateRoute(from: start, to: end) { [weak self] result in
                DispatchQueue.main.async {
                    if case .success(let routeResult) = result {
                        self?.currentResult = routeResult
                    }
                    completion(result)
                }
            }

        case .astar:
            // A* mit eigenem OSM-Graphen
            Task {
                do {
                    let graph = try await self.ensureGraphLoaded(around: start, and: end)
                    let algo = AStarAlgorithm(graph: graph)

                    algo.calculateRoute(from: start, to: end) { [weak self] result in
                        DispatchQueue.main.async {
                            if case .success(let routeResult) = result {
                                self?.currentResult = routeResult
                            }
                            completion(result)
                        }
                    }
                } catch {
                    DispatchQueue.main.async {
                        print("A*-Routing Fehler: \(error)")
                        completion(.failure(error))
                    }
                }
            }
        }
    }

    // MARK: - Graph Laden & BoundingBox-Logik

    private func ensureGraphLoaded(
        around start: CLLocationCoordinate2D,
        and end: CLLocationCoordinate2D
    ) async throws -> Graph {

        let newBBox = makeBoundingBox(around: start, and: end)

        // Wenn es noch keinen Graph + BBox gibt → neu laden
        guard let existingBBox = currentBBox, let existingGraph = graph else {
            return try await loadGraph(for: newBBox)
        }

        // Wenn die neue Route NICHT komplett innerhalb der alten BBox liegt → neu laden
        if !bbox(existingBBox, fullyContains: newBBox) {
            return try await loadGraph(for: newBBox)
        }

        // Sonst: vorhandenen Graph weiterverwenden
        return existingGraph
    }

    private func loadGraph(for bbox: BoundingBox) async throws -> Graph {
        print("Lade OSM-Daten für BoundingBox:",
              "N=\(bbox.north), S=\(bbox.south), E=\(bbox.east), W=\(bbox.west)")

        var lastError: Error?

        // pro Endpoint 2 Versuche mit Backoff
        for endpoint in overpassEndpoints {
            let api = OverpassAPI(baseURL: endpoint)

            for attempt in 0..<2 {
                do {
                    let response = try await api.fetchMapData(for: bbox)
                    let newGraph = graphBuilder.buildBikeGraph(from: response)

                    print("Graph gebaut: \(newGraph.nodes.count) Nodes (endpoint: \(endpoint.host ?? ""))")

                    self.graph = newGraph
                    self.currentBBox = bbox
                    return newGraph
                } catch {
                    lastError = error

                    // kleines Backoff (z.B. 0.6s, dann 1.2s)
                    let delayNs = UInt64(600_000_000 * (attempt == 0 ? 1 : 2))
                    try? await Task.sleep(nanoseconds: delayNs)

                    print("Overpass failed (endpoint: \(endpoint.host ?? "")) attempt \(attempt+1): \(error)")
                }
            }
        }

        throw lastError ?? OverpassError.unknownError
    }

    /// Erzeugt aus Start- und Zielkoordinate eine BoundingBox mit Puffer
    private func makeBoundingBox(
        around start: CLLocationCoordinate2D,
        and end: CLLocationCoordinate2D
    ) -> BoundingBox {
        // Distanz grob (Meter)
        let dist = CLLocation(latitude: start.latitude, longitude: start.longitude)
            .distance(from: CLLocation(latitude: end.latitude, longitude: end.longitude))

        // Margin: 20% der Distanz, mind. 800m, max. 5000m
        let margin = min(5_000, max(800, dist * 0.2))

        // Meter -> Grad (näherungsweise)
        let metersPerDegLat = 111_000.0
        let metersPerDegLon = 111_000.0 * cos(start.latitude * .pi / 180)

        let padLat = margin / metersPerDegLat
        let padLon = margin / metersPerDegLon

        let minLat = min(start.latitude, end.latitude)
        let maxLat = max(start.latitude, end.latitude)
        let minLon = min(start.longitude, end.longitude)
        let maxLon = max(start.longitude, end.longitude)

        return BoundingBox(
            north: maxLat + padLat,
            east:  maxLon + padLon,
            south: minLat - padLat,
            west:  minLon - padLon
        )
    }


    /// Prüft, ob outer die inner-BoundingBox komplett enthält (mit kleinem Sicherheitsabstand)
    private func bbox(_ outer: BoundingBox, fullyContains inner: BoundingBox) -> Bool {
        let epsilon = 0.001

        return inner.north <= outer.north + epsilon &&
               inner.south >= outer.south - epsilon &&
               inner.east  <= outer.east  + epsilon &&
               inner.west  >= outer.west  - epsilon
    }
}
