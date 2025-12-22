//
//  CollapsingListView.swift
//  EcoRide App
//
//  Created by Linus on 03.11.25.
//
import SwiftUI
import SwiftData

struct CollapsingListView: View {
    
    @Query private var bikes: [Bike]
    
    var body: some View {
            ScrollView (showsIndicators: false){
                VStack(spacing: 16) {

                    ExpandableSection(title: "Fleet") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(bikes) { bike in
                                    NavigationLink {
                                        BikeView(bike: bike)
                                    } label: {
                                        VStack (spacing: 8) {
                                            Image(systemName: "bicycle")
                                                .font(.largeTitle)
                                            Text(bike.name)
                                                .bold()
                                        }
                                        .frame(width: 200, height: 100)
                                        .background(.thinMaterial)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                        }
                    }


                }

            }
        }
}

/// Reusable Accordion/Section
struct ExpandableSection<Content: View>: View {
    let title: String
    let initiallyExpanded: Bool
    @ViewBuilder var content: Content

    @State private var isExpanded: Bool

    init(title: String, initiallyExpanded: Bool = true, @ViewBuilder content: () -> Content) {
        self.title = title
        self.initiallyExpanded = initiallyExpanded
        self.content = content()
        _isExpanded = State(initialValue: initiallyExpanded)
    }

    var body: some View {
        VStack(spacing: 0) {
            Button(action: toggle) {
                HStack(spacing: 12) {
                    Image(systemName: "chevron.right")
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                        .animation(.easeInOut(duration: 0.18), value: isExpanded)
                    Text(title).font(.headline)
                    Spacer()
                }
                .contentShape(Rectangle())
                .padding(.horizontal)
                .padding(.vertical, 12)
            }
            .buttonStyle(.plain)
            Divider()

            Group {
                if isExpanded {
                    VStack(alignment: .leading, spacing: 0) {
                        // dein Sektionen-Inhalt
                        content
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                }
            }
            .animation(.snappyOrSpring, value: isExpanded)
        }
        .background(.bar)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(.separator.opacity(0.25), lineWidth: 1)
        )
    }

    private func toggle() {
        withAnimation(.snappyOrSpring) { isExpanded.toggle() }
    }
}

private extension Animation {
    static var snappyOrSpring: Animation {
        if #available(iOS 17.0, *) { return .snappy(duration: 0.25) }
        return .spring(response: 0.3, dampingFraction: 0.9, blendDuration: 0.2)
    }
}
