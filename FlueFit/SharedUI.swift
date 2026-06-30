//
//  SharedUI.swift
//  FlueFit
//
//  Shared screen scaffolding and the reusable project list used by tabs.
//

import SwiftUI

// MARK: - Dark screen scaffold

struct Screen<Content: View>: View {
    var title: String? = nil
    let content: Content
    init(title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    var body: some View {
        ZStack {
            FF.bgGradient.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    content
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
            }
        }
    }
}

// MARK: - Save confirmation overlay modifier

struct SaveToast: ViewModifier {
    @Binding var show: Bool
    var text: String = "Saved"
    func body(content: Content) -> some View {
        ZStack {
            content
            if show {
                VStack {
                    Spacer()
                    SavedBanner(text: text).padding(.bottom, 40)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }
}

extension View {
    func saveToast(_ show: Binding<Bool>, text: String = "Saved") -> some View {
        modifier(SaveToast(show: show, text: text))
    }
    func flashToast(_ binding: Binding<Bool>) {
        withAnimation(.ffSpring) { binding.wrappedValue = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            withAnimation(.ffSpring) { binding.wrappedValue = false }
        }
    }
}

// MARK: - Verdict banner

struct VerdictBanner: View {
    let verdict: Verdict
    let message: String
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: verdict.icon)
                .foregroundColor(verdict.color)
                .font(.system(size: 20))
            VStack(alignment: .leading, spacing: 2) {
                Text(verdict.rawValue.uppercased())
                    .font(.ffCaption(11)).foregroundColor(verdict.color)
                Text(message).font(.ffBody(13)).foregroundColor(FF.onCard)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(14)
        .background(verdict.color.opacity(0.12))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(verdict.color.opacity(0.4), lineWidth: 1))
        .cornerRadius(14)
    }
}

// MARK: - Next-screen link button (orange CTA that pushes)

struct NavCTA<Destination: View>: View {
    let title: String
    var icon: String = "arrow.right"
    let destination: Destination
    init(_ title: String, icon: String = "arrow.right", @ViewBuilder destination: () -> Destination) {
        self.title = title
        self.icon = icon
        self.destination = destination()
    }
    var body: some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 8) {
                Text(title).font(.ffHeading(16))
                Spacer()
                Image(systemName: icon)
            }
            .foregroundColor(FF.bg)
            .padding(.vertical, 15).padding(.horizontal, 18)
            .frame(maxWidth: .infinity)
            .background(FF.fireGradient)
            .cornerRadius(15)
            .shadow(color: FF.fireGlow, radius: 12, x: 0, y: 5)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Reusable project list used by Stoves/Flue/Clearances/Hearth tabs

struct ProjectListScreen<Destination: View>: View {
    let navTitle: String
    let heading: String
    let subtitle: String
    let emptyIcon: String
    let destination: (Binding<StoveProject>) -> Destination

    @EnvironmentObject var appState: AppState

    var body: some View {
        ZStack {
            FF.bgGradient.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    SectionHeader(title: heading, subtitle: subtitle)

                    if appState.projects.isEmpty {
                        EmptyHint(icon: emptyIcon,
                                  title: "No stoves yet",
                                  message: "Add a stove to start planning the flue, clearances and hearth.")
                    } else {
                        ForEach(appState.projects) { project in
                            NavigationLink(destination: destination(appState.binding(for: project))) {
                                StoveRow(project: project)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
                .padding(.horizontal, 18).padding(.vertical, 16)
            }
        }
        .navigationBarTitle(navTitle, displayMode: .inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    let p = StoveProject()
                    appState.add(p)
                }) {
                    Image(systemName: "plus.circle.fill").foregroundColor(FF.primary)
                }
            }
        }
    }
}

// MARK: - Stove row card

struct StoveRow: View {
    let project: StoveProject
    var body: some View {
        let health = HealthEngine.health(project)
        return Card {
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(FF.bgSoft).frame(width: 52, height: 52)
                    Image(systemName: project.appliance.icon)
                        .foregroundColor(FF.primary).font(.system(size: 22))
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(project.title).font(.ffHeading(16)).foregroundColor(FF.onCard)
                        .lineLimit(1)
                    Text("\(Fmt.kw(project.outputKW)) · \(project.fuel.rawValue) · Ø\(Int(project.chosenDiameter))mm")
                        .font(.ffCaption(11)).foregroundColor(FF.onCardSecondary)
                    HStack(spacing: 6) {
                        StatusPill(text: project.status.rawValue, color: project.status.color)
                        StatusPill(text: "\(health)% ready", color: HealthEngine.color(health))
                    }
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundColor(FF.onCardInactive)
            }
        }
    }
}
