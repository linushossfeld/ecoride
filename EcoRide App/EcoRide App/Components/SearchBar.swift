//
//  SearchBar.swift
//  EcoRide App
//
//  Created by Linus on 04.11.25.
//
import SwiftUI

struct SearchBar: View {
    @Binding var query: String
    var placeholder: String = "Search for destination"

    /// Wird aufgerufen, sobald das Textfeld fokussiert wird
    var onFocus: (() -> Void)? = nil

    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
            TextField(placeholder, text: $query)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .focused($isTextFieldFocused)
                // Sobald Fokus aktiv: Parent kann das Sheet auf .expanded setzen
                .onChange(of: isTextFieldFocused) { oldValue, newValue in
                    if newValue { onFocus?() }
                }

            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle").symbolRenderingMode(.palette)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(10)
        .background(.bar)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

