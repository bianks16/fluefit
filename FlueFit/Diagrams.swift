//
//  Diagrams.swift
//  FlueFit
//
//  Signature schematic views: flue + draught, clearances, hearth,
//  and a full install cross-section. All Shape/Path based.
//

import SwiftUI

// MARK: - Draught indicator (vertical strength bar with rising stream)

struct DraughtIndicatorView: View {
    var strength: Double          // 0...100
    var animateStream: Bool = true
    @State private var rise = false

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            let fill = CGFloat(max(0, min(100, strength)) / 100)
            let color: Color = strength >= 70 ? FF.ok : (strength >= 45 ? FF.attention : FF.danger)

            ZStack(alignment: .bottom) {
                // Chimney channel
                RoundedRectangle(cornerRadius: 8)
                    .fill(FF.bgSoft)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(FF.chimney.opacity(0.5), lineWidth: 1.5))

                // Draught fill
                RoundedRectangle(cornerRadius: 8)
                    .fill(LinearGradient(colors: [color.opacity(0.25), color],
                                         startPoint: .bottom, endPoint: .top))
                    .frame(height: h * fill)
                    .animation(.ffSpring, value: strength)

                // Rising particles
                if animateStream {
                    ForEach(0..<4, id: \.self) { i in
                        Circle()
                            .fill(color.opacity(0.7))
                            .frame(width: 7, height: 7)
                            .offset(x: i % 2 == 0 ? -7 : 7, y: rise ? -h * fill + 10 : -6)
                            .opacity(rise ? 0 : 0.8)
                            .animation(.linear(duration: 1.4).repeatForever(autoreverses: false)
                                .delay(Double(i) * 0.3), value: rise)
                    }
                }
            }
            .onAppear { rise = true }
            .onDisappear { rise = false }
        }
    }
}

// MARK: - Flue diameter diagram

struct FlueDiagramView: View {
    var outlet: Double
    var chosen: Double
    var verdict: Verdict

    var body: some View {
        GeometryReader { geo in
            let maxD = max(outlet, chosen, 1)
            let outletW = CGFloat(outlet / maxD) * geo.size.width * 0.5
            let chosenW = CGFloat(chosen / maxD) * geo.size.width * 0.5

            VStack(spacing: 4) {
                // Chosen flue (top)
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(verdict.color.opacity(0.85))
                        .frame(width: max(18, chosenW), height: geo.size.height * 0.45)
                    Text("\(Int(chosen))")
                        .font(.ffCaption(11)).foregroundColor(.white)
                }
                // Spigot / outlet (bottom)
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(FF.chimney)
                        .frame(width: max(18, outletW), height: geo.size.height * 0.4)
                    Text("\(Int(outlet))")
                        .font(.ffCaption(11)).foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - Clearances diagram (stove with orange zones)

struct ClearanceDiagramView: View {
    var wallOK: Bool
    var beamOK: Bool
    var shielded: Bool
    @State private var flash = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Wall (left)
                Rectangle().fill(FF.bgSoft).frame(width: 14).position(x: 7, y: h / 2)

                // Clearance zone (wall)
                Rectangle()
                    .fill(FF.clearanceZone.opacity(wallOK ? 0.18 : (flash ? 0.5 : 0.2)))
                    .frame(width: w * 0.32)
                    .position(x: w * 0.30, y: h / 2)

                // Beam (top)
                RoundedRectangle(cornerRadius: 3).fill(FF.cardBorder)
                    .frame(width: w * 0.5, height: 14)
                    .position(x: w * 0.6, y: 12)

                // Beam clearance zone
                Rectangle()
                    .fill(FF.clearanceZone.opacity(beamOK ? 0.18 : (flash ? 0.5 : 0.2)))
                    .frame(width: w * 0.18, height: h * 0.4)
                    .position(x: w * 0.6, y: h * 0.28)

                // Stove
                VStack(spacing: 0) {
                    Rectangle().fill(FF.chimney).frame(width: 12, height: h * 0.4) // flue
                    RoundedRectangle(cornerRadius: 6)
                        .fill(LinearGradient(colors: [FF.onCard, Color.black],
                                             startPoint: .top, endPoint: .bottom))
                        .frame(width: w * 0.26, height: h * 0.3)
                        .overlay(Image(systemName: "flame.fill").foregroundColor(FF.primary).font(.system(size: 18)))
                }
                .position(x: w * 0.62, y: h * 0.55)

                if shielded {
                    Image(systemName: "shield.lefthalf.filled")
                        .foregroundColor(FF.ok)
                        .position(x: w * 0.44, y: h * 0.55)
                }
            }
            .onAppear {
                if !wallOK || !beamOK {
                    withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                        flash = true
                    }
                }
            }
            .onDisappear { flash = false }
        }
    }
}

// MARK: - Hearth diagram (top-down)

struct HearthDiagramView: View {
    var width: Double
    var depth: Double
    var frontProjection: Double
    var ok: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Hearth slab
                RoundedRectangle(cornerRadius: 6)
                    .fill(FF.hearth.opacity(0.85))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(ok ? FF.ok : FF.danger, lineWidth: 2))
                    .frame(width: w * 0.82, height: h * 0.82)

                // Stove footprint
                RoundedRectangle(cornerRadius: 5)
                    .fill(FF.onCard)
                    .frame(width: w * 0.34, height: h * 0.34)
                    .overlay(Image(systemName: "flame.fill").foregroundColor(FF.primary))
                    .offset(y: -h * 0.12)

                // Front projection label
                Text("front \(Int(frontProjection))mm")
                    .font(.ffCaption(9)).foregroundColor(FF.onCard)
                    .offset(y: h * 0.30)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - Full install cross-section (Layout Board)

struct LayoutCrossSectionView: View {
    var items: [LayoutItem]
    var aboveRidge: Double
    var draughtStrength: Double

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Sky
                FF.bgSoft

                // Roof
                RoofShape()
                    .fill(FF.bg)
                    .overlay(RoofShape().stroke(FF.chimney, lineWidth: 2))
                    .frame(height: h * 0.45)
                    .position(x: w / 2, y: h * 0.42)

                // Flue through roof + smoke
                Rectangle().fill(FF.chimney)
                    .frame(width: 16, height: h * 0.7)
                    .position(x: w / 2, y: h * 0.46)

                ForEach(0..<3, id: \.self) { i in
                    Circle().fill(FF.smoke.opacity(0.6))
                        .frame(width: CGFloat(8 + i * 3))
                        .position(x: w / 2 + CGFloat(i % 2 == 0 ? -8 : 8), y: h * (0.12 - Double(i) * 0.03))
                }

                // Cowl
                Image(systemName: "umbrella.fill")
                    .foregroundColor(FF.secondary)
                    .position(x: w / 2, y: h * 0.12)

                // Stove + hearth
                VStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(FF.onCard)
                        .frame(width: w * 0.22, height: h * 0.18)
                        .overlay(Image(systemName: "flame.fill").foregroundColor(FF.primary).font(.system(size: 20)))
                    Rectangle().fill(FF.hearth).frame(width: w * 0.34, height: 12)
                }
                .position(x: w / 2, y: h * 0.82)
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

private struct RoofShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}
