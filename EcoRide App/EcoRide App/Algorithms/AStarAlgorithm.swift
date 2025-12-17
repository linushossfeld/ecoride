//
//  AStarAlgorithm.swift
//  EcoRide App
//
//  Created by Linus on 27.11.25.
//
import Foundation
import MapKit

final class AStarAlgorithm: RoutingAlgorithm {

    let type: AlgorithmType = .astar
    private let graph: Graph

    init(graph: Graph) {
        self.graph = graph
    }

    func calculateRoute(
        from start: CLLocationCoordinate2D,
        to end: CLLocationCoordinate2D,
        completion: @escaping (Result<RoutePlanningResult, Error>) -> Void
    ) {
        // 1. Nächstgelegene Knoten im Graph zu Start und Ziel finden
        guard let startId = nearestNodeId(to: start),
              let endId   = nearestNodeId(to: end) else {
            completion(.failure(NSError(
                domain: "AStarAlgorithm",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Kein passender Start/Zielknoten im Graph gefunden."]
            )))
            return
        }

        // 2. A* laufen lassen
        guard let pathIds = aStar(from: startId, to: endId) else {
            completion(.failure(NSError(
                domain: "AStarAlgorithm",
                code: -2,
                userInfo: [NSLocalizedDescriptionKey: "Kein Pfad gefunden."]
            )))
            return
        }

        // 3. Koordinaten aus dem Pfad bauen
        let coords: [CLLocationCoordinate2D] = pathIds.compactMap { graph.nodes[$0]?.coord }
        guard !coords.isEmpty else {
            completion(.failure(NSError(
                domain: "AStarAlgorithm",
                code: -3,
                userInfo: [NSLocalizedDescriptionKey: "Pfad ohne Koordinaten."]
            )))
            return
        }

        let polyline = MKPolyline(coordinates: coords, count: coords.count)

        // Distanz als Summe der Segmentlängen (gScore[goal] wäre auch möglich, falls du sie mittrackst)
        let distance = totalDistance(of: coords)

        let result = RoutePlanningResult(
            polyline: polyline,
            distance: distance,
            algorithm: type
        )
        completion(.success(result))
    }

    // MARK: - A* Kern

    private func aStar(from startId: Int64, to goalId: Int64) -> [Int64]? {
        var openSet = PriorityQueue<PriorityNode>(sort: { $0.fScore < $1.fScore })
        var gScore: [Int64: Double] = [:]   // bisherige Kosten
        var fScore: [Int64: Double] = [:]   // g + h
        var cameFrom: [Int64: Int64] = [:]
        var closed: Set<Int64> = []

        gScore[startId] = 0
        fScore[startId] = heuristicDistance(from: startId, to: goalId)

        openSet.enqueue(PriorityNode(id: startId, fScore: fScore[startId] ?? .infinity))

        while let current = openSet.dequeue() {
            let currentId = current.id

            if currentId == goalId {
                return reconstructPath(cameFrom: cameFrom, current: goalId)
            }

            if closed.contains(currentId) { continue }
            closed.insert(currentId)

            guard let node = graph.nodes[currentId] else { continue }

            for edge in node.edges {
                let neighborId = edge.to
                if closed.contains(neighborId) { continue }

                let tentativeG = (gScore[currentId] ?? .infinity) + edge.distance

                if tentativeG < (gScore[neighborId] ?? .infinity) {
                    cameFrom[neighborId] = currentId
                    gScore[neighborId] = tentativeG
                    let h = heuristicDistance(from: neighborId, to: goalId)
                    fScore[neighborId] = tentativeG + h
                    openSet.enqueue(
                        PriorityNode(id: neighborId, fScore: fScore[neighborId] ?? .infinity)
                    )
                }
            }
        }

        return nil // kein Pfad
    }

    private func reconstructPath(cameFrom: [Int64: Int64], current: Int64) -> [Int64] {
        var path: [Int64] = [current]
        var cur = current
        while let prev = cameFrom[cur] {
            path.append(prev)
            cur = prev
        }
        return path.reversed()
    }

    // MARK: - Heuristik & Distanz

    private func heuristicDistance(from nodeId: Int64, to goalId: Int64) -> Double {
        guard let fromNode = graph.nodes[nodeId],
              let toNode = graph.nodes[goalId] else {
            return 0
        }
        return haversineDistance(from: fromNode.coord, to: toNode.coord)
    }

    private func haversineDistance(from: CLLocationCoordinate2D,
                                   to: CLLocationCoordinate2D) -> Double {
        let R = 6_371_000.0
        let dLat = (to.latitude - from.latitude) * .pi / 180
        let dLon = (to.longitude - from.longitude) * .pi / 180
        let lat1 = from.latitude * .pi / 180
        let lat2 = to.latitude * .pi / 180

        let a = sin(dLat/2) * sin(dLat/2)
              + sin(dLon/2) * sin(dLon/2) * cos(lat1) * cos(lat2)
        let c = 2 * atan2(sqrt(a), sqrt(1-a))
        return R * c
    }

    private func totalDistance(of coords: [CLLocationCoordinate2D]) -> Double {
        guard coords.count >= 2 else { return 0 }
        var sum = 0.0
        for i in 0..<(coords.count - 1) {
            sum += haversineDistance(from: coords[i], to: coords[i + 1])
        }
        return sum
    }

    private func nearestNodeId(to coord: CLLocationCoordinate2D) -> Int64? {
        var bestId: Int64?
        var bestDist = Double.infinity

        for (id, node) in graph.nodes {
            let dist = haversineDistance(from: coord, to: node.coord)
            if dist < bestDist {
                bestDist = dist
                bestId = id
            }
        }
        return bestId
    }
}

// Für die PriorityQueue
private struct PriorityNode {
    let id: Int64
    let fScore: Double
}



