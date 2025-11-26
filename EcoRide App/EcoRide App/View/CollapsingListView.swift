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
    @Query private var places: [Place]
    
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
                    
                    ExpandableSection(title: "Saved Places"){
                        ScrollView(showsIndicators: false){
                            ForEach(places) {place in
                                NavigationLink {
                                    //TODO: PlaceView(place: place)
                                } label: {
                                    HStack (){
                                        Text(place.name)
                                            .bold()
                                        Spacer()
                                        Image(systemName: "mappin")
                                            .font(.largeTitle)
                                    }
                                    .padding(.horizontal)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .frame(height: 75)
                                    .background(.thinMaterial)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                            }
                        }
                    }
                    
                    ExpandableSection(title: "Recent") {
                        ScrollView(showsIndicators: false){
                            ForEach(1...3, id: \.self) {i in //TODO: echte Liste von letzten Orten (max. 5 I guess)
                                HStack (){
                                    Text("\(i). Destination")
                                        .bold()
                                    Spacer()
                                    Image(systemName: "clock")
                                        .font(.largeTitle)
                                }
                                .padding(.horizontal)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .frame(height: 75)
                                .background(.thinMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                        }
                    }
                    
                    ExpandableSection(title: "Statistics") {
                        ScrollView(.horizontal, showsIndicators: false){
                            HStack(spacing: 12) {
                                ForEach(1...3, id: \.self) { i in
                                    VStack (spacing: 8) {
                                        Text("Stat \(i)")
                                            .bold()
                                        Image(systemName: "chart.bar")
                                            .font(.largeTitle)
                                    }
                                    .frame(width: 200, height: 100)
                                    .background(.thinMaterial)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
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

    init(title: String, initiallyExpanded: Bool = false, @ViewBuilder content: () -> Content) {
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
