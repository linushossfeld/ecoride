import Foundation
import MapKit
import Combine

final class RoutePlannerService: ObservableObject {
    @Published private(set) var currentResult: RoutePlanningResult?

    private let settingsStore: SettingsStore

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

        let response = try await overpassAPI.fetchMapData(for: bbox)
        let newGraph = graphBuilder.buildBikeGraph(from: response)

        print("Graph gebaut: \(newGraph.nodes.count) Nodes")

        self.graph = newGraph
        self.currentBBox = bbox
        return newGraph
    }

    /// Erzeugt aus Start- und Zielkoordinate eine BoundingBox mit Puffer
    private func makeBoundingBox(
        around start: CLLocationCoordinate2D,
        and end: CLLocationCoordinate2D
    ) -> BoundingBox {
        let minLat = min(start.latitude, end.latitude)
        let maxLat = max(start.latitude, end.latitude)
        let minLon = min(start.longitude, end.longitude)
        let maxLon = max(start.longitude, end.longitude)

        // Puffer in Grad (~0.05 ≈ ein paar km, je nach Breitengrad)
        let padding = 0.05

        let north = maxLat + padding
        let south = minLat - padding
        let east  = maxLon + padding
        let west  = minLon - padding

        return BoundingBox(
            north: north,
            east: east,
            south: south,
            west: west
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
