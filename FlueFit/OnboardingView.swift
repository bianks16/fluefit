//
//  OnboardingView.swift
//  FlueFit
//
//  4-screen "draught-rise" onboarding. Each screen has a unique gesture
//  (tap-burst, drag, gyro parallax, long-press) and sets up the first install.
//

import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void
    @EnvironmentObject var appState: AppState

    @State private var page = 0

    // Choices captured during onboarding
    @State private var appliance: ApplianceType = .woodStove
    @State private var fuel: FuelType = .wood
    @State private var flueDiameter: Double = 125
    @State private var flueHeight: Double = 4.5
    @State private var wallClear: Double = 150
    @State private var heatShield = false
    @State private var stoveTitle = "Living Room Stove"

    var body: some View {
        ZStack {
            FF.bgGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar: skip + dots
                HStack {
                    pageDots
                    Spacer()
                    Button("Skip") { finish(seedSample: false, createEmpty: false) }
                        .font(.ffBody(15)).foregroundColor(FF.onCardInactive)
                }
                .padding(.horizontal, 22).padding(.top, 12)

                // Pages
                ZStack {
                    switch page {
                    case 0: OB1(appliance: $appliance, fuel: $fuel).transition(.opacity)
                    case 1: OB2(diameter: $flueDiameter, height: $flueHeight, output: 8).transition(.opacity)
                    case 2: OB3(wallClear: $wallClear, heatShield: $heatShield).transition(.opacity)
                    default: OB4(title: $stoveTitle,
                                 onCreate: { finish(seedSample: false, createEmpty: false) },
                                 onSample: { finish(seedSample: true, createEmpty: false) },
                                 onEmpty: { finish(seedSample: false, createEmpty: true) })
                            .transition(.opacity)
                    }
                }
                .frame(maxHeight: .infinity)

                // Bottom controls
                if page < 3 {
                    PrimaryButton(title: nextTitle, icon: "arrow.right") {
                        withAnimation(.ffSpring) { page += 1 }
                    }
                    .padding(.horizontal, 22).padding(.bottom, 24)
                }
            }
        }
    }

    private var nextTitle: String {
        switch page {
        case 0: return "Enter \(appliance.rawValue)"
        case 1: return "Set Flue"
        case 2: return "Set Clearances"
        default: return "Next"
        }
    }

    private var pageDots: some View {
        HStack(spacing: 7) {
            ForEach(0..<4, id: \.self) { i in
                Capsule()
                    .fill(i == page ? FF.primary : FF.onCardInactive.opacity(0.4))
                    .frame(width: i == page ? 22 : 8, height: 8)
                    .animation(.ffSpring, value: page)
            }
        }
    }

    private func finish(seedSample: Bool, createEmpty: Bool) {
        if seedSample {
            appState.add(AppState.sampleProject())
        } else if createEmpty {
            appState.add(StoveProject())
        } else {
            var p = StoveProject()
            p.title = stoveTitle.isEmpty ? "New Stove" : stoveTitle
            p.appliance = appliance
            p.fuel = fuel
            p.chosenDiameter = flueDiameter
            p.outletDiameter = min(flueDiameter, p.outletDiameter)
            p.totalHeight = flueHeight
            p.wallClearance = wallClear
            p.heatShield = heatShield
            appState.add(p)
        }
        onFinish()
    }
}

// MARK: - O1: Appliance & Fuel (tap-burst)

private struct OB1: View {
    @Binding var appliance: ApplianceType
    @Binding var fuel: FuelType
    @State private var burst = false
    @State private var burstID = 0

    var body: some View {
        VStack(spacing: 22) {
            sceneHeader(title: "Flue Fit Entry",
                        subtitle: "Turn a stove install into a clear flue plan.")

            // Tappable appliance scene
            ZStack {
                Circle().fill(FF.bgSoft).frame(width: 150, height: 150)
                    .overlay(Circle().stroke(FF.primary.opacity(0.4), lineWidth: 2))
                Image(systemName: appliance.icon)
                    .font(.system(size: 60))
                    .foregroundColor(FF.primary)
                    .scaleEffect(burst ? 1.15 : 1)

                // Burst particles
                ForEach(0..<8, id: \.self) { i in
                    Circle().fill(FF.smoke)
                        .frame(width: 8, height: 8)
                        .offset(x: burst ? cos(Double(i) / 8 * 2 * .pi) * 90 : 0,
                                y: burst ? sin(Double(i) / 8 * 2 * .pi) * 90 : 0)
                        .opacity(burst ? 0 : 1)
                }
                .id(burstID)
            }
            .contentShape(Circle())
            .onTapGesture {
                burstID += 1
                burst = false
                withAnimation(.easeOut(duration: 0.6)) { burst = true }
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
            Text("Tap the stove to spark it").font(.ffCaption(12)).foregroundColor(FF.onCardInactive)

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    CardLabel(text: "Appliance")
                    ChipRow(items: ApplianceType.allCases, label: { $0.rawValue }, selection: $appliance)
                    CardLabel(text: "Fuel")
                    ChipRow(items: FuelType.allCases, label: { $0.rawValue }, selection: $fuel)
                }
            }
            .padding(.horizontal, 22)
            Spacer()
        }
        .padding(.top, 10)
    }
}

// MARK: - O2: Flue size & height (drag)

private struct OB2: View {
    @Binding var diameter: Double
    @Binding var height: Double
    let output: Double
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        // small diameter for big output reddens
        let undersized = diameter < 125
        let strength = min(100, (height / 4.5) * (undersized ? 55 : 85))

        return VStack(spacing: 20) {
            sceneHeader(title: "Flue Size & Height",
                        subtitle: "Set flue diameter and height for draught.")

            HStack(spacing: 24) {
                // Draught indicator (live)
                DraughtIndicatorView(strength: strength)
                    .frame(width: 70, height: 230)

                VStack(spacing: 10) {
                    Text("\(String(format: "%.1f", height)) m")
                        .font(.ffNumber(26)).foregroundColor(FF.heading)
                    Text("Flue height").font(.ffCaption(11)).foregroundColor(FF.onCardInactive)

                    // Drag knob
                    ZStack {
                        Capsule().fill(FF.bgSoft).frame(width: 56, height: 150)
                            .overlay(Capsule().stroke(FF.divider, lineWidth: 1))
                        Circle().fill(FF.primary)
                            .frame(width: 44, height: 44)
                            .shadow(color: FF.fireGlow, radius: 8)
                            .overlay(Image(systemName: "arrow.up.arrow.down").foregroundColor(FF.bg))
                            .offset(y: dragOffset)
                            .gesture(DragGesture()
                                .onChanged { v in
                                    let clamped = max(-55, min(55, v.translation.height))
                                    dragOffset = clamped
                                    height = max(2.5, min(7.0, 4.5 - (clamped / 55) * 2.5))
                                }
                                .onEnded { _ in withAnimation(.ffSpring) { dragOffset = 0 } })
                    }
                    Text("Drag to raise").font(.ffCaption(10)).foregroundColor(FF.onCardInactive)
                }
            }

            Card {
                VStack(alignment: .leading, spacing: 12) {
                    CardLabel(text: "Flue Diameter")
                    ChipRow(items: [100.0, 125.0, 150.0, 175.0],
                            label: { "\(Int($0)) mm" }, selection: $diameter)
                    if undersized {
                        Label("Small Ø for this output — risk of poor draught.",
                              systemImage: "exclamationmark.triangle.fill")
                            .font(.ffCaption(11)).foregroundColor(FF.danger)
                    }
                }
            }
            .padding(.horizontal, 22)
            Spacer()
        }
        .padding(.top, 10)
    }
}

// MARK: - O3: Clearances (gyro parallax)

private struct OB3: View {
    @Binding var wallClear: Double
    @Binding var heatShield: Bool
    @StateObject private var motion = MotionManager()

    var body: some View {
        let ok = wallClear >= (heatShield ? 75 : 150)
        return VStack(spacing: 20) {
            sceneHeader(title: "Clearances",
                        subtitle: "Set clearances to combustibles.")

            // Parallax clearance scene
            ZStack {
                RoundedRectangle(cornerRadius: 18).fill(FF.bgSoft)
                    .frame(height: 230)
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(FF.divider, lineWidth: 1))

                ClearanceDiagramView(wallOK: ok, beamOK: ok, shielded: heatShield)
                    .frame(height: 200)
                    .padding(.horizontal, 30)
                    .offset(x: CGFloat(motion.roll) * 22, y: CGFloat(motion.pitch) * 14)
            }
            .padding(.horizontal, 22)
            Text("Tilt your phone — zones flash when too tight")
                .font(.ffCaption(11)).foregroundColor(FF.onCardInactive)

            Card {
                VStack(alignment: .leading, spacing: 14) {
                    CardLabel(text: "Wall Distance: \(Int(wallClear)) mm")
                    Slider(value: $wallClear, in: 25...600, step: 25)
                        .accentColor(FF.primary)
                    ToggleRow(title: "Heat Shield (reduces clearance)", isOn: $heatShield)
                    HStack {
                        Image(systemName: ok ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                            .foregroundColor(ok ? FF.ok : FF.danger)
                        Text(ok ? "Safe clearance" : "Too close — add gap or shield")
                            .font(.ffCaption(12)).foregroundColor(ok ? FF.ok : FF.danger)
                    }
                }
            }
            .padding(.horizontal, 22)
            Spacer()
        }
        .padding(.top, 10)
        .onAppear { motion.start() }
        .onDisappear { motion.stop() }
    }
}

// MARK: - O4: First record (long-press)

private struct OB4: View {
    @Binding var title: String
    let onCreate: () -> Void
    let onSample: () -> Void
    let onEmpty: () -> Void
    @State private var pressProgress: CGFloat = 0

    var body: some View {
        VStack(spacing: 18) {
            sceneHeader(title: "First Stove Record",
                        subtitle: "Create one install now or start empty.")

            ZStack {
                Circle().fill(FF.bgSoft).frame(width: 130, height: 130)
                Circle().trim(from: 0, to: pressProgress)
                    .stroke(FF.secondary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 130, height: 130)
                    .rotationEffect(.degrees(-90))
                Image(systemName: "doc.badge.plus")
                    .font(.system(size: 46)).foregroundColor(FF.secondary)
            }
            .gesture(LongPressGesture(minimumDuration: 0.7)
                .onChanged { _ in withAnimation(.linear(duration: 0.7)) { pressProgress = 1 } }
                .onEnded { _ in onSample() })
            Text("Hold to load a sample install")
                .font(.ffCaption(12)).foregroundColor(FF.onCardInactive)

            Card {
                VStack(alignment: .leading, spacing: 12) {
                    LabeledField(label: "Stove Title", placeholder: "Living Room Stove", text: $title)
                }
            }
            .padding(.horizontal, 22)

            VStack(spacing: 10) {
                PrimaryButton(title: "Create Stove Record", icon: "plus") { onCreate() }
                HStack(spacing: 10) {
                    SecondaryButton(title: "Use Sample") { onSample() }
                    GhostButton(title: "Start Empty") { onEmpty() }
                }
            }
            .padding(.horizontal, 22)
            Spacer()
        }
        .padding(.top, 10)
    }
}

// MARK: - Shared scene header

private func sceneHeader(title: String, subtitle: String) -> some View {
    VStack(spacing: 8) {
        Text(title).font(.ffTitle(26)).foregroundColor(.white)
        Text(subtitle).font(.ffBody(14)).foregroundColor(FF.onCardInactive)
            .multilineTextAlignment(.center)
    }
    .padding(.horizontal, 24)
}
