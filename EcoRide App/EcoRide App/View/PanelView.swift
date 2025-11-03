//
//  PanelView.swift
//  EcoRide App
//
//  Created by Linus on 03.11.25.
//
import SwiftUI
import Foundation

struct PanelView: View {
    @State private var panelHeight: CGFloat = 120        // Start-Höhe (eingeklappt)
    private let minHeight: CGFloat = 120                 // eingeklappt
    private let midHeight: CGFloat = 320                 // mittel
    private let maxHeight: CGFloat = 560                 // ausgeklappt

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                // Deine Karte hier (Platzhalter)
                Color.blue.opacity(0.15).ignoresSafeArea()

                SnapPanel(
                    height: $panelHeight,
                    minHeight: minHeight,
                    midHeight: midHeight,
                    maxHeight: min(maxHeight, geo.size.height * 0.9)
                ) {
                    // <- Panel-Inhalt (innen darfst du natürlich padding benutzen)
                    VStack(spacing: 12) {
                        // kleiner Grabber
                        
                        HStack {
                            Text("EcoRide – Ziele in Reichweite")
                                .font(.headline)
                            Spacer()
                            Button("Start") { /* Action */ }
                        }
                        .padding(.horizontal)

                        Divider()

                        ScrollView {
                            VStack(alignment: .leading, spacing: 12) {
                                
                            }
                            .padding(.bottom, 12)
                        }
                    }
                }
                // WICHTIG: KEIN .padding(.horizontal) hier!
                // Optional: etwas Abstand, falls kein Home-Indicator
                .padding(.bottom, geo.safeAreaInsets.bottom == 0 ? 0 : 0)
                .frame(maxWidth: .infinity) // volle Breite
                .ignoresSafeArea(.container, edges: .horizontal) // kante-zu-kante
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }
}

struct SnapPanel<Content: View>: View {
    @Binding var height: CGFloat
    let minHeight: CGFloat
    let midHeight: CGFloat
    let maxHeight: CGFloat
    @ViewBuilder var content: Content

    @State private var dragOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 8) {
            // Griff
            Capsule()
                .frame(width: 40, height: 6)
                .opacity(0.25)
                .padding(.top, 8)

            // Inhalt
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.bottom, 10)
        }
        .frame(height: height + dragOffset, alignment: .top)
        .background(.regularMaterial) // Apple-Maps-ähnlich
        .clipShape(panelShape)        // nur oben gerundet
        .shadow(radius: 8)
        .gesture(
            DragGesture(minimumDistance: 4)
                .onChanged { value in
                    let proposed = -value.translation.height // nach oben = größer
                    dragOffset = proposed
                }
                .onEnded { value in
                    let final = height + (-value.translation.height)

                    // zum nächsten Snap-Punkt runden
                    let stops = [minHeight, midHeight, maxHeight]
                    let nearest = stops.min(by: { abs($0 - final) < abs($1 - final) }) ?? minHeight

                    withAnimation(.spring(response: 0.35, dampingFraction: 0.86)) {
                        height = max(min(nearest, maxHeight), minHeight)
                        dragOffset = 0
                    }
                }
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Andock-Panel")
    }

    // MARK: - nur oben runden (wie Apple Karten)
    private var panelShape: some Shape {
        if #available(iOS 17.0, *) {
            return UnevenRoundedRectangle(
                topLeadingRadius: 16,
                topTrailingRadius: 16
            )
        } else {
            // Fallback: unten „abflachen“, indem wir unten keine Rundung masken
            return TopRoundedRectangle(radius: 16)
        }
    }
}

// Fallback-Shape für iOS < 17: nur oben gerundet
struct TopRoundedRectangle: Shape {
    var radius: CGFloat = 16
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let r = min(radius, min(rect.width, rect.height) / 2)

        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        path.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY),
                          control: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + r),
                          control: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
