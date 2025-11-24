//
//  BottomSheetView.swift
//  EcoRide App
//
//  Created by Linus on 04.11.25.
//
//  Handling of the bottom sheet on the main page
import SwiftUI

struct BottomSheet<Header: View, Content: View>: View {
    @Binding var snap: SheetSnap
    var onSnapChange: ((SheetSnap) -> Void)? = nil
    let header: () -> Header     // header of sheet
    let content: () -> Content   // content of sheet

    // Drag-Handling
    @State private var translation: CGFloat = 0

    var body: some View {
        
        GeometryReader { geo in
            let height = geo.size.height
            let currentY = sheetY(for: height)

            VStack(spacing: 8){
                // Grabber + Header
                
                    Capsule()
                        .frame(width: 36, height: 5)
                        .opacity(0.2)
                        .padding(.top, 8)
                    header()
                        .padding(.horizontal, 12)
                        .padding(.bottom, 6)
                
                Divider().opacity(0.5)

                //MARK: - Main Content
                content()
                    .padding(.horizontal, 12)
                    .padding(.top, 12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .contentShape(Rectangle())
                    
            }
            .frame(width: geo.size.width, height: height * SheetSnap.expanded.rawValue + 24, alignment: .top)
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 32).stroke(.separator.opacity(0.15), lineWidth: 1)
            )
            .shadow(radius: 12)
            .offset(y: currentY)
            .gesture(
                DragGesture(minimumDistance: 5, coordinateSpace: .global)
                    .onChanged { value in translation = value.translation.height }
                    .onEnded { value in
                        let velocity = value.predictedEndTranslation.height
                        let newSnap = nearestSnap(from: height, drag: translation + velocity * 0.1)
                        if newSnap != snap {
                            snap = newSnap
                            onSnapChange?(newSnap)   // <-- Callback aufrufen, wenn sich die Snap-Position geändert hat
                        }
                        translation = 0
                    }
            )
            .animation(.snappy(duration: 0.25), value: snap)
            .animation(.snappy(duration: 0.20), value: translation)
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private func sheetY(for height: CGFloat) -> CGFloat {
        
        let base = height * (1 - snap.rawValue)
        let y = base + translation
        // keep the snap in the displayed area
        let minY = height * (1 - SheetSnap.expanded.rawValue)
        let maxY = height * (1 - SheetSnap.collapsed.rawValue)
        return min(max(y, minY), maxY)
    }

    private func nearestSnap(from height: CGFloat, drag: CGFloat) -> SheetSnap {
        
        let y = sheetY(for: height)
        
        // compare the posible snap positions
        let candidates = SheetSnap.allCases
            .map { ($0, abs(y - height * (1 - $0.rawValue))) }
            .sorted { $0.1 < $1.1 }

        // If enough force is applied, the snap after the next snap is used
        if drag > 80, let lower = nextSnap(from: snap, direction: -1) { return lower }
        if drag < -80, let higher = nextSnap(from: snap, direction: 1) { return higher }
        return candidates.first?.0 ?? snap
    }
    

    private func nextSnap(from snap: SheetSnap, direction: Int) -> SheetSnap? {
        guard let index = SheetSnap.allCases.firstIndex(of: snap) else { return nil }
        let newIndex = index + direction
        guard SheetSnap.allCases.indices.contains(newIndex) else { return nil }
        return SheetSnap.allCases[newIndex]
    }
}

/// Positions for the sheet to snap
enum SheetSnap: CGFloat, CaseIterable {
    case collapsed = 0.12   // only searchbar
    case peek      = 0.3   // standard
    case expanded  = 0.8   // full size
}
