//
//  SearchService.swift
//  EcoRide App
//
//  Created by Linus on 24.11.25.
//
import MapKit
import Combine

final class SearchService: NSObject, ObservableObject, MKLocalSearchCompleterDelegate {
    @Published var suggestions: [MKLocalSearchCompletion] = []

    private let completer = MKLocalSearchCompleter()

    override init() {
        super.init()
        completer.delegate = self
        completer.resultTypes = [.address, .pointOfInterest]
    }

    func updateQuery(_ query: String) {
        // Leere Query -> leere Vorschläge
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            suggestions = []
            completer.queryFragment = ""
        } else {
            completer.queryFragment = query
        }
    }

    func clear() {
        suggestions = []
        completer.queryFragment = ""
    }

    // MARK: - MKLocalSearchCompleterDelegate

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        DispatchQueue.main.async {
            self.suggestions = completer.results
        }
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        // Optional: Logging
        print("Search completer error:", error.localizedDescription)
    }
}

