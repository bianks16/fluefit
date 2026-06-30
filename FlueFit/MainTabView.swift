//
//  MainTabView.swift
//  FlueFit
//
//  Custom 5-tab shell: Stoves · Flue · Clearances · Hearth · Reports.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @State private var tab = Launch.startTab ?? 0

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case 0: stovesTab
                case 1: flueTab
                case 2: clearancesTab
                case 3: hearthTab
                default: reportsTab
                }
            }
            .padding(.bottom, 6)

            FFTabBar(selection: $tab)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    // MARK: - Tabs

    @State private var deepLinkActive = false

    private var stovesTab: some View {
        NavigationView {
            ZStack {
                ProjectListScreen(
                    navTitle: "Stoves",
                    heading: "Your Installs",
                    subtitle: "Every stove, flue and hearth plan — stored locally.",
                    emptyIcon: "flame.fill",
                    destination: { StoveDetailView(project: $0) }
                )
                deepLink
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    // Hidden launch-arg deep link into a stage editor (UI-test only).
    @ViewBuilder private var deepLink: some View {
        if let stage = Launch.openStage, let first = appState.projects.first {
            let b = appState.binding(for: first)
            NavigationLink(isActive: $deepLinkActive) {
                switch stage {
                case "flue": FlueSizingView(project: b)
                case "draught": FlueHeightDraughtView(project: b)
                case "clearances": ClearancesView(project: b)
                case "hearth": HearthView(project: b)
                case "cost": CostEstimateView(project: b)
                case "layout": LayoutBoardView(project: b)
                case "signoff": SafetyCheckSignoffView(project: b)
                default: StoveDetailView(project: b)
                }
            } label: { EmptyView() }
            .hidden()
            .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { deepLinkActive = true } }
        }
    }

    private var flueTab: some View {
        NavigationView {
            ProjectListScreen(
                navTitle: "Flue",
                heading: "Flue Sizing & Draught",
                subtitle: "Size the flue to the appliance and check the draught.",
                emptyIcon: "smoke.fill",
                destination: { FlueSizingView(project: $0) }
            )
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var clearancesTab: some View {
        NavigationView {
            ProjectListScreen(
                navTitle: "Clearances",
                heading: "Clearances to Combustibles",
                subtitle: "Keep safe distances to walls, beams and floors.",
                emptyIcon: "ruler.fill",
                destination: { ClearancesView(project: $0) }
            )
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var hearthTab: some View {
        NavigationView {
            ProjectListScreen(
                navTitle: "Hearth",
                heading: "Non-Combustible Hearth",
                subtitle: "Size the hearth slab and front projection.",
                emptyIcon: "square.dashed",
                destination: { HearthView(project: $0) }
            )
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private var reportsTab: some View {
        NavigationView {
            ReportsHubView()
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

// MARK: - Custom tab bar

struct FFTabBar: View {
    @Binding var selection: Int

    private let items: [(String, String)] = [
        ("Stoves", "flame.fill"),
        ("Flue", "smoke.fill"),
        ("Clearances", "ruler.fill"),
        ("Hearth", "square.dashed"),
        ("Reports", "doc.text.fill")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<items.count, id: \.self) { i in
                let active = selection == i
                Button(action: {
                    UISelectionFeedbackGenerator().selectionChanged()
                    withAnimation(.ffSpring) { selection = i }
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: items[i].1)
                            .font(.system(size: 18, weight: active ? .bold : .regular))
                            .scaleEffect(active ? 1.12 : 1)
                        Text(items[i].0).font(.ffCaption(9))
                    }
                    .foregroundColor(active ? FF.primary : FF.onCardInactive)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    .background(
                        active
                        ? Capsule().fill(FF.primary.opacity(0.12)).frame(height: 34).offset(y: -2)
                        : nil
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 22).padding(.top, 4)
        .background(
            FF.bgDeep
                .overlay(Rectangle().fill(FF.divider).frame(height: 1), alignment: .top)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
