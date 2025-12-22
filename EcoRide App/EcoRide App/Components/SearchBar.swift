//
//  SearchBar.swift
//  EcoRide App
//
//  Created by Linus on 04.11.25.
//
import SwiftUI

struct SearchBar: View {
    @Binding var query: String
    @StateObject var viewModel = HomeViewService()
    var placeholder: String = "Search for destination"

    /// Wird aufgerufen, sobald das Textfeld fokussiert wird
    var onFocus: (() -> Void)? = nil
    
    /// Wird aufgerufen, wenn der User die Suche „abschickt“ (Return/Enter)
    var onSubmit: (() -> Void)? = nil
    
    var onClear: (() -> Void)? = nil

    @FocusState private var isTextFieldFocused: Bool
    @Binding var isFocusedExternally: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
            TextField(placeholder, text: $query)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .focused($isTextFieldFocused)
                .onSubmit {
                    onSubmit?()
                }
                // Sobald Fokus aktiv: Parent kann das Sheet auf .expanded setzen
                .onChange(of: isTextFieldFocused) { oldValue, newValue in
                    if newValue { onFocus?() }
                    isFocusedExternally = newValue
                }

            if !query.isEmpty {
                Button {
                    query = ""
                    viewModel.clearRouteAndDestination()
                } label: {
                    Image(systemName: "xmark.circle").symbolRenderingMode(.palette)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(10)
        .background(.bar)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .onChange(of: isFocusedExternally) { oldValue, newValue in
            // Falls der Parent den Fokus auf false setzt -> TextField verliert Fokus
            if !newValue { isTextFieldFocused = false }
        }
    }
}


