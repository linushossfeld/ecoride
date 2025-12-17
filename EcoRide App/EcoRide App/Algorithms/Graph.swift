//
//  Graph.swift
//  EcoRide App
//
//  Created by Linus on 01.12.25.
//
import MapKit

struct Node {
    let id: Int64
    let coord: CLLocationCoordinate2D
    var edges: [Edge]
    var costSoFar: Double = .infinity
}

// Defines the Edges of the graph
struct Edge {
    let to: Int64
    let distance: Double
}

struct Graph {
    var nodes: [Int64: Node]
}

// MARK: - GraphBuilder

struct GraphBuilder {

    /// Baut aus Overpass-Rohdaten einen gefilterten Fahrrad-Graphen.
    func buildBikeGraph(from response: OverpassResponse) -> Graph {
        // 1. Nodes sammeln
        var nodeCoords: [Int64: CLLocationCoordinate2D] = [:]

        for element in response.elements where element.type == .node {
            if let lat = element.lat, let lon = element.lon {
                nodeCoords[element.id] = CLLocationCoordinate2D(latitude: lat, longitude: lon)
            }
        }

        // 2. Roh-Nodes initialisieren
        var nodes: [Int64: Node] = [:]
        for (id, coord) in nodeCoords {
            nodes[id] = Node(id: id, coord: coord, edges: [])
        }

        // 3. Ways in Edges umwandeln (nur fahrradtaugliche)
        for element in response.elements where element.type == .way {
            guard let nodeIds = element.nodes, nodeIds.count >= 2 else { continue }
            let tags = element.tags ?? [:]

            // Prüfen, ob der Way fürs Fahrrad nutzbar ist
            if !isBikeFriendly(tags: tags) { continue }

            // Einbahn-Straßen-Logik (extrem vereinfacht)
            let isOneway = tags["oneway"] == "yes" && tags["oneway:bicycle"] != "no"

            // Für alle Knotenpaare (n[i] -> n[i+1]) Kanten anlegen
            for i in 0..<(nodeIds.count - 1) {
                let fromId = nodeIds[i]
                let toId = nodeIds[i + 1]

                guard let fromCoord = nodeCoords[fromId],
                      let toCoord = nodeCoords[toId] else { continue }

                let dist = haversineDistance(from: fromCoord, to: toCoord)

                // vorwärts-Kante
                if var fromNode = nodes[fromId] {
                    fromNode.edges.append(Edge(to: toId, distance: dist))
                    nodes[fromId] = fromNode
                }

                // rückwärts-Kante nur, wenn nicht oneway
                if !isOneway {
                    if var toNode = nodes[toId] {
                        toNode.edges.append(Edge(to: fromId, distance: dist))
                        nodes[toId] = toNode
                    }
                }
            }
        }

        // 4. isolierte Knoten entfernen (ohne Edges)
        nodes = nodes.filter { !$0.value.edges.isEmpty }

        return Graph(nodes: nodes)
    }

    /// Sehr einfache Heuristik: Way für’s Bike nutzbar?
    private func isBikeFriendly(tags: [String:String]) -> Bool {
           guard let highway = tags["highway"] else {
               return false
           }

           // 1. Harte Ausschlüsse: Autobahnen etc.
           let forbiddenHighways: Set<String> = [
               "motorway", "motorway_link",
               "trunk", "trunk_link", "primary"
           ]
           if forbiddenHighways.contains(highway) {
               return false
           }
           return true
       }

    /// einfache Distanzberechnung in Metern (Haversine)
    private func haversineDistance(from: CLLocationCoordinate2D,
                                   to: CLLocationCoordinate2D) -> Double {
        let R = 6_371_000.0 // Erdradius in Metern
        let dLat = (to.latitude - from.latitude) * .pi / 180
        let dLon = (to.longitude - from.longitude) * .pi / 180
        let lat1 = from.latitude * .pi / 180
        let lat2 = to.latitude * .pi / 180

        let a = sin(dLat/2) * sin(dLat/2)
              + sin(dLon/2) * sin(dLon/2) * cos(lat1) * cos(lat2)
        let c = 2 * atan2(sqrt(a), sqrt(1-a))
        return R * c
    }
}



