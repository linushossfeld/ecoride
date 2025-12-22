//
//  NavigationController.swift
//  EcoRide App
//
//  Created by Linus on 19.12.25.
//

import Foundation
import MapKit
import CoreLocation
import Combine

@MainActor
final class NavigationController: ObservableObject {

    struct Maneuver {
        let index: Int
        let type: Type

        enum `Type` { case left, right, straight }
    }

    @Published private(set) var isActive: Bool = false
    @Published private(set) var nextInstruction: String = ""
    @Published private(set) var distanceToNextManeuver: CLLocationDistance = 0
    @Published private(set) var remainingDistance: CLLocationDistance = 0

    /// Optional: HomeView kann hier Re-Routing auslösen
    var onRerouteRequested: ((CLLocationCoordinate2D) -> Void)?

    private var route: [CLLocationCoordinate2D] = []
    private var maneuvers: [Maneuver] = []
    private var currentIndex: Int = 0
    private var nextManeuverPointer: Int = 0

    // Off-route
    private var offRouteHits: Int = 0
    private let offRouteThresholdMeters: Double = 40
    private let offRouteHitsNeeded: Int = 3

    func start(with polyline: MKPolyline) {
        self.route = polyline.coordinates()
        self.maneuvers = buildManeuvers(route: route)
        self.currentIndex = 0
        self.nextManeuverPointer = 0
        self.offRouteHits = 0
        self.isActive = true

        updateOutputs(currentLocation: nil)
    }

    func stop() {
        isActive = false
        route = []
        maneuvers = []
        currentIndex = 0
        nextManeuverPointer = 0
        offRouteHits = 0

        nextInstruction = ""
        distanceToNextManeuver = 0
        remainingDistance = 0
    }

    func update(location: CLLocation) {
        guard isActive, route.count >= 2 else { return }

        // 1) “Match” Index entlang Route (Fenster-Suche für Performance)
        let matched = matchIndex(
            location: location.coordinate,
            route: route,
            startIndex: currentIndex,
            window: 40
        )
        currentIndex = matched

        // 2) Off-route check (Distanz zur Route)
        let distToRoute = distanceToRoute(location: location.coordinate, route: route, near: currentIndex)
        if distToRoute > offRouteThresholdMeters {
            offRouteHits += 1
        } else {
            offRouteHits = 0
        }

        if offRouteHits >= offRouteHitsNeeded {
            offRouteHits = 0
            onRerouteRequested?(location.coordinate)
        }

        // 3) Outputs aktualisieren
        updateOutputs(currentLocation: location.coordinate)
    }

    // MARK: - Outputs

    private func updateOutputs(currentLocation: CLLocationCoordinate2D?) {
        remainingDistance = remainingDistanceFrom(index: currentIndex, route: route)

        // next maneuver pointer vorziehen
        while nextManeuverPointer < maneuvers.count, maneuvers[nextManeuverPointer].index <= currentIndex {
            nextManeuverPointer += 1
        }

        guard nextManeuverPointer < maneuvers.count else {
            nextInstruction = "Ziel erreicht"
            distanceToNextManeuver = 0
            return
        }

        let next = maneuvers[nextManeuverPointer]
        distanceToNextManeuver = distanceBetween(route, from: currentIndex, to: next.index)

        switch next.type {
        case .left: nextInstruction = "Links abbiegen"
        case .right: nextInstruction = "Rechts abbiegen"
        case .straight: nextInstruction = "Geradeaus"
        }
    }

    // MARK: - Maneuvers (aus Winkeländerungen)

    private func buildManeuvers(route: [CLLocationCoordinate2D], thresholdDeg: Double = 35) -> [Maneuver] {
        guard route.count >= 3 else { return [] }
        var res: [Maneuver] = []

        for i in 1..<(route.count - 1) {
            let b1 = bearing(route[i-1], route[i])
            let b2 = bearing(route[i], route[i+1])
            let d = angleDelta(b1, b2)

            if abs(d) >= thresholdDeg {
                res.append(Maneuver(index: i, type: d > 0 ? .right : .left))
            }
        }
        return res
    }

    // MARK: - Matching + Distanzen

    private func matchIndex(location: CLLocationCoordinate2D, route: [CLLocationCoordinate2D], startIndex: Int, window: Int) -> Int {
        let lo = max(0, startIndex)
        let hi = min(route.count - 1, startIndex + window)

        var best = lo
        var bestD = Double.greatestFiniteMagnitude
        for i in lo...hi {
            let d = haversine(route[i], location)
            if d < bestD { bestD = d; best = i }
        }
        return best
    }

    /// Distanz von Position zur Route (sehr einfache Näherung: min Distanz zu Punkten im Umkreis)
    private func distanceToRoute(location: CLLocationCoordinate2D, route: [CLLocationCoordinate2D], near idx: Int) -> Double {
        let lo = max(0, idx - 20)
        let hi = min(route.count - 1, idx + 20)
        var best = Double.greatestFiniteMagnitude
        for i in lo...hi {
            best = min(best, haversine(route[i], location))
        }
        return best
    }

    private func remainingDistanceFrom(index: Int, route: [CLLocationCoordinate2D]) -> Double {
        guard route.count >= 2 else { return 0 }
        let start = max(0, min(index, route.count - 2))
        var sum = 0.0
        for i in start..<(route.count - 1) {
            sum += haversine(route[i], route[i+1])
        }
        return sum
    }

    private func distanceBetween(_ route: [CLLocationCoordinate2D], from: Int, to: Int) -> Double {
        guard route.count >= 2 else { return 0 }
        let s = max(0, min(from, route.count - 2))
        let e = max(0, min(to, route.count - 1))
        if e <= s { return 0 }
        var sum = 0.0
        for i in s..<e {
            sum += haversine(route[i], route[i+1])
        }
        return sum
    }

    // MARK: - Math

    private func haversine(_ a: CLLocationCoordinate2D, _ b: CLLocationCoordinate2D) -> Double {
        let R = 6_371_000.0
        let dLat = (b.latitude - a.latitude) * .pi / 180
        let dLon = (b.longitude - a.longitude) * .pi / 180
        let lat1 = a.latitude * .pi / 180
        let lat2 = b.latitude * .pi / 180
        let x = sin(dLat/2) * sin(dLat/2) + sin(dLon/2) * sin(dLon/2) * cos(lat1) * cos(lat2)
        let c = 2 * atan2(sqrt(x), sqrt(1-x))
        return R * c
    }

    private func bearing(_ a: CLLocationCoordinate2D, _ b: CLLocationCoordinate2D) -> Double {
        let lat1 = a.latitude * .pi / 180
        let lat2 = b.latitude * .pi / 180
        let dLon = (b.longitude - a.longitude) * .pi / 180
        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1)*sin(lat2) - sin(lat1)*cos(lat2)*cos(dLon)
        var brng = atan2(y, x) * 180 / .pi
        if brng < 0 { brng += 360 }
        return brng
    }

    private func angleDelta(_ b1: Double, _ b2: Double) -> Double {
        var d = b2 - b1
        while d > 180 { d -= 360 }
        while d < -180 { d += 360 }
        return d
    }
}
