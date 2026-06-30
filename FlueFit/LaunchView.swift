//
//  LaunchView.swift
//  FlueFit
//
//  Thematic splash: a blue chimney with an orange draught stream rising
//  past the roof ridge; a draught indicator fills and turns green.
//  "Good draught, safe clearances."
//
//  3+ simultaneous animated layers; all loop state reset on disappear.
//

import SwiftUI

struct LaunchView: View {
    let onFinish: () -> Void

    // Animation flags
    @State private var isVisible = true
    @State private var bgShift = false          // layer 1
    @State private var smokeRise = false         // layer 2
    @State private var draughtFill: CGFloat = 0  // layer 3 indicator
    @State private var logoIn = false
    @State private var titleIn = false
    @State private var indicatorGreen = false

    @State private var timer: Timer?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Layer 1 — shifting background gradient
                LinearGradient(
                    colors: [FF.bgDeep, FF.bg, bgShift ? FF.bgSoft : FF.bgDeep],
                    startPoint: bgShift ? .topLeading : .bottomTrailing,
                    endPoint: bgShift ? .bottomTrailing : .topLeading
                )
                .ignoresSafeArea()

                // Roof ridge line
                RoofRidge()
                    .stroke(FF.chimney, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: geo.size.width * 0.8, height: 90)
                    .offset(y: geo.size.height * 0.10)
                    .opacity(0.85)

                // Layer 2 — chimney + rising draught stream
                ZStack(alignment: .bottom) {
                    // Chimney pipe
                    RoundedRectangle(cornerRadius: 6)
                        .fill(FF.chimneyGradient)
                        .frame(width: 46, height: 230)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(FF.chimney.opacity(0.5), lineWidth: 1)
                        )

                    // Draught / smoke particles
                    ForEach(0..<6, id: \.self) { i in
                        SmokePuff(index: i, rising: smokeRise)
                    }
                }
                .frame(height: 280)
                .offset(y: -geo.size.height * 0.04)

                // Layer 3 — logo, title, draught indicator
                VStack(spacing: 18) {
                    Spacer()

                    ZStack {
                        Circle()
                            .fill(FF.bgSoft)
                            .frame(width: 96, height: 96)
                            .overlay(Circle().stroke(FF.primary.opacity(0.5), lineWidth: 2))
                            .shadow(color: FF.fireGlow, radius: 24)
                        Image(systemName: "flame.fill")
                            .font(.system(size: 46, weight: .bold))
                            .foregroundColor(FF.primary)
                    }
                    .scaleEffect(logoIn ? 1 : 0.4)
                    .opacity(logoIn ? 1 : 0)

                    VStack(spacing: 6) {
                        Text("Flue Fit")
                            .font(.ffTitle(34))
                            .foregroundColor(.white)
                        Text("Good draught, safe clearances.")
                            .font(.ffBody(14))
                            .foregroundColor(FF.onCardInactive)
                    }
                    .opacity(titleIn ? 1 : 0)
                    .offset(y: titleIn ? 0 : 12)

                    // Draught indicator (fills, turns green)
                    ZStack(alignment: .leading) {
                        Capsule().fill(FF.bgSoft)
                            .frame(width: 170, height: 12)
                            .overlay(Capsule().stroke(FF.divider, lineWidth: 1))
                        Capsule()
                            .fill(indicatorGreen ? FF.ok : FF.primary)
                            .frame(width: 170 * draughtFill, height: 12)
                            .shadow(color: indicatorGreen ? FF.ok.opacity(0.6) : FF.fireGlow, radius: 8)
                    }
                    .opacity(titleIn ? 1 : 0)

                    Spacer().frame(height: 50)
                }
                .padding()
            }
            .scaleEffect(isVisible ? 1 : 1.25)
            .opacity(isVisible ? 1 : 0)
        }
        .onAppear(perform: start)
        .onDisappear(perform: cleanup)
    }

    // MARK: - Sequence

    private func start() {
        // Phase 1 (0-0.6): background builds in
        withAnimation(.linear(duration: 2.4).repeatForever(autoreverses: true)) {
            bgShift = true
        }
        // Phase 2 (0.6-1.4): smoke / draught rises
        withAnimation(.linear(duration: 1.6).repeatForever(autoreverses: false)) {
            smokeRise = true
        }
        withAnimation(.easeInOut(duration: 1.4).delay(0.5)) {
            draughtFill = 1
        }
        // Phase 3 (1.4-2.2): logo + title spring entrance
        withAnimation(.spring(response: 0.6, dampingFraction: 0.6).delay(1.0)) {
            logoIn = true
        }
        withAnimation(.easeOut(duration: 0.5).delay(1.4)) {
            titleIn = true
        }
        withAnimation(.easeInOut(duration: 0.5).delay(1.9)) {
            indicatorGreen = true
        }

        // Phase 4 (2.2-2.6): hold, then designed exit (single coordinator timer)
        timer = Timer.scheduledTimer(withTimeInterval: 2.6, repeats: false) { _ in
            withAnimation(.easeIn(duration: 0.45)) {
                isVisible = false
            }
            Timer.scheduledTimer(withTimeInterval: 0.45, repeats: false) { _ in
                onFinish()
            }
        }
    }

    private func cleanup() {
        timer?.invalidate()
        timer = nil
        isVisible = true
        bgShift = false
        smokeRise = false
        draughtFill = 0
        logoIn = false
        titleIn = false
        indicatorGreen = false
    }
}

// MARK: - Roof ridge shape

private struct RoofRidge: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.midX, y: 0))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        return p
    }
}

// MARK: - Smoke puff particle

private struct SmokePuff: View {
    let index: Int
    let rising: Bool

    var body: some View {
        let baseDelay = Double(index) * 0.26
        let sizeFactor = CGFloat(8 + index * 3)
        let xWobble: CGFloat = index % 2 == 0 ? -14 : 14

        Circle()
            .fill(FF.smoke.opacity(0.55))
            .frame(width: sizeFactor, height: sizeFactor)
            .offset(x: rising ? xWobble : 0, y: rising ? -230 : -10)
            .opacity(rising ? 0 : 0.9)
            .blur(radius: 1)
            .animation(.linear(duration: 1.6).repeatForever(autoreverses: false).delay(baseDelay), value: rising)
    }
}
