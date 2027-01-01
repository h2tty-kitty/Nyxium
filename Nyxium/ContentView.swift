import SwiftUI

private enum NyxiumTab: String, CaseIterable {
    case home = "Home"
    case environment = "Environment"
    case packages = "Packages"
    case settings = "Settings"

    var symbol: String {
        switch self {
        case .home: return "square.grid.2x2.fill"
        case .environment: return "desktopcomputer"
        case .packages: return "shippingbox.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct ContentView: View {
    @State private var selectedTab: NyxiumTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem { Label("Home", systemImage: "square.grid.2x2.fill") }
                .tag(NyxiumTab.home)
            EnvironmentView()
                .tabItem { Label("Environment", systemImage: "desktopcomputer") }
                .tag(NyxiumTab.environment)
            PackagesView()
                .tabItem { Label("Packages", systemImage: "shippingbox.fill") }
                .tag(NyxiumTab.packages)
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(NyxiumTab.settings)
        }
        .tint(.cyan)
    }
}

private struct Screen: View {
    let title: String
    let subtitle: String
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    content
                }
                .padding()
            }
            .background(Color(uiColor: .systemBackground))
            .navigationTitle(title)
        }
    }
    @ViewBuilder var content: some View { EmptyView() }
}

private struct HomeView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("NYXIUM").font(.system(size: 13, weight: .bold, design: .rounded)).tracking(3).foregroundStyle(.cyan)
                        Text("Your device.
Your workspace.")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                        Text("A native iOS workspace shell.")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 18)

                    statusCard

                    HStack(spacing: 12) {
                        quickCard("Environment", detail: "Runtime status", icon: "desktopcomputer")
                        quickCard("Packages", detail: "Package centre", icon: "shippingbox")
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Getting started").font(.headline)
                        Text("Nyxium is currently an app shell. A compatible virtualised operating-system runtime and package services have not been integrated.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
                }
                .padding()
            }
            .background(Color(uiColor: .systemBackground))
            .navigationBarHidden(true)
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Nyxium status", systemImage: "circle.dotted")
                    .font(.headline)
                Spacer()
                Text("EARLY BUILD")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.cyan)
            }
            Text("No virtual OS is running")
                .font(.title3.weight(.semibold))
            Text("This build does not claim jailbreak, root, or CloudOS access.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.cyan.opacity(0.10), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.cyan.opacity(0.25)))
    }

    private func quickCard(_ title: String, detail: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon).font(.title2).foregroundStyle(.cyan)
            Text(title).font(.headline)
            Text(detail).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 105, alignment: .leading)
        .padding()
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct EnvironmentView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Runtime") {
                    LabeledContent("Virtual machine", value: "Not integrated")
                    LabeledContent("CloudOS", value: "Unavailable")
                    LabeledContent("Device access", value: "App sandbox")
                }
                Section {
                    Text("An iOS app cannot independently grant itself system-level privileges. A real CloudOS integration needs a documented runtime that supports this device and iOS version.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Environment")
        }
    }
}

private struct PackagesView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label("No package source connected", systemImage: "shippingbox")
            } description: {
                Text("A real package manager needs a compatible runtime and package backend. Sileo is not bundled in this build.")
            }
            .navigationTitle("Packages")
        }
    }
}

private struct SettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("About") {
                    LabeledContent("App", value: "Nyxium")
                    LabeledContent("Version", value: "0.1.0")
                    LabeledContent("Build", value: "Development")
                }
                Section("Transparency") {
                    Text("Nyxium currently runs as a normal, sandboxed iOS application. It does not jailbreak iOS or modify the host operating system.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
        }
    }
}
