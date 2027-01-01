import SwiftUI

private enum NyxiumTab: String, CaseIterable {
    case home = "Home"
    case files = "Files"
    case terminal = "Terminal"
    case packages = "Packages"
    case settings = "Settings"
}

struct ContentView: View {
    @State private var selectedTab: NyxiumTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem { Label("Home", systemImage: "square.grid.2x2.fill") }
                .tag(NyxiumTab.home)
            FileManagerView()
                .tabItem { Label("Files", systemImage: "folder.fill") }
                .tag(NyxiumTab.files)
            TerminalView()
                .tabItem { Label("Terminal", systemImage: "terminal.fill") }
                .tag(NyxiumTab.terminal)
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

private struct HomeView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("NYXIUM")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .tracking(3)
                            .foregroundStyle(.cyan)
                        Text("Your device.\nYour workspace.")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                        Text("A native workspace for iPhone.")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 18)

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("Nyxium status", systemImage: "checkmark.circle.fill")
                                .font(.headline)
                            Spacer()
                            Text("LOCAL MODE")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.green)
                        }
                        Text("Workspace ready")
                            .font(.title3.weight(.semibold))
                        Text("Files and terminal tools run inside Nyxium's normal iOS app sandbox.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.cyan.opacity(0.10), in: RoundedRectangle(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(.cyan.opacity(0.25)))

                    HStack(spacing: 12) {
                        infoCard("Files", detail: "Manage local documents", icon: "folder.fill")
                        infoCard("Terminal", detail: "Run workspace commands", icon: "terminal.fill")
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("About this build").font(.headline)
                        Text("Nyxium is a sandboxed iOS workspace. CloudOS virtualisation, Sileo and host-system modification are not integrated. The app does not claim jailbreak or root access.")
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
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func infoCard(_ title: String, detail: String, icon: String) -> some View {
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

private struct FileManagerView: View {
    @State private var files: [URL] = []
    @State private var showingCreateAlert = false
    @State private var newFileName = "notes.txt"
    @State private var errorMessage: String?

    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label("Nyxium Documents", systemImage: "folder.fill")
                        .foregroundStyle(.cyan)
                    Text(documentsURL.lastPathComponent)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Section("Your files") {
                    if files.isEmpty {
                        ContentUnavailableView("No files yet", systemImage: "doc", description: Text("Create a text file to get started."))
                    } else {
                        ForEach(files, id: \.absoluteString) { url in
                            NavigationLink {
                                TextFileView(fileURL: url)
                            } label: {
                                Label(url.lastPathComponent, systemImage: url.hasDirectoryPath ? "folder" : "doc.text")
                            }
                            .swipeActions {
                                Button(role: .destructive) { delete(url) } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Files")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingCreateAlert = true } label: { Image(systemName: "plus") }
                }
            }
            .onAppear(perform: refresh)
            .alert("New text file", isPresented: $showingCreateAlert) {
                TextField("File name", text: $newFileName)
                Button("Create", action: createFile)
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("The file will be saved inside Nyxium's private Documents folder.")
            }
            .alert("File error", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "Unknown error")
            }
        }
    }

    private func refresh() {
        do {
            files = try FileManager.default.contentsOfDirectory(
                at: documentsURL,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: [.skipsHiddenFiles]
            ).sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func createFile() {
        let trimmed = newFileName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.contains("/") else {
            errorMessage = "Enter a valid file name."
            return
        }
        let destination = documentsURL.appendingPathComponent(trimmed)
        guard !FileManager.default.fileExists(atPath: destination.path) else {
            errorMessage = "A file with that name already exists."
            return
        }
        do {
            try Data().write(to: destination)
            newFileName = "notes.txt"
            refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func delete(_ url: URL) {
        do {
            try FileManager.default.removeItem(at: url)
            refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct TextFileView: View {
    let fileURL: URL
    @State private var contents = ""
    @State private var message: String?

    var body: some View {
        TextEditor(text: $contents)
            .font(.system(.body, design: .monospaced))
            .navigationTitle(fileURL.lastPathComponent)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save", action: save)
                }
            }
            .onAppear(perform: load)
            .alert("File", isPresented: Binding(
                get: { message != nil },
                set: { if !$0 { message = nil } }
            )) {
                Button("OK", role: .cancel) { message = nil }
            } message: {
                Text(message ?? "")
            }
    }

    private func load() {
        do {
            contents = try String(contentsOf: fileURL, encoding: .utf8)
        } catch {
            contents = ""
            message = "This file could not be opened as UTF-8 text."
        }
    }

    private func save() {
        do {
            try contents.write(to: fileURL, atomically: true, encoding: .utf8)
            message = "Saved."
        } catch {
            message = error.localizedDescription
        }
    }
}

private struct TerminalView: View {
    @State private var command = ""
    @State private var output = "Nyxium Workspace Terminal\nType 'help' to see available commands.\n"
    private let prompt = "nyxium $ "

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    Text(output)
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundStyle(.green)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                        .padding()
                }
                Divider()
                HStack(spacing: 8) {
                    Text(prompt).font(.system(.caption, design: .monospaced)).foregroundStyle(.cyan)
                    TextField("command", text: $command)
                        .font(.system(.body, design: .monospaced))
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .onSubmit(runCommand)
                    Button(action: runCommand) {
                        Image(systemName: "arrow.up.circle.fill").font(.title2)
                    }
                    .disabled(command.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding()
            }
            .background(Color.black)
            .navigationTitle("Terminal")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    private func runCommand() {
        let value = command.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        let parts = value.split(separator: " ").map(String.init)
        let name = parts.first ?? ""
        let result: String
        switch name {
        case "help":
            result = "Available commands:\n  help     Show this help\n  pwd      Show workspace path\n  ls       List workspace files\n  date     Show current date\n  whoami   Show app identity\n  clear    Clear terminal\n\nCommands run only within Nyxium's app sandbox."
        case "pwd":
            result = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].path
        case "ls":
            let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            result = ((try? FileManager.default.contentsOfDirectory(atPath: url.path)) ?? []).joined(separator: "\n")
        case "date":
            result = Date.now.formatted(date: .complete, time: .standard)
        case "whoami":
            result = "nyxium-app (sandboxed)"
        case "clear":
            output = "Nyxium Workspace Terminal\n"
            command = ""
            return
        default:
            result = "Command not found: \(name)\nType 'help' for available commands."
        }
        output += "\n\(prompt)\(value)\n\(result)\n"
        command = ""
    }
}

private struct PackagesView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label("Package backend not connected", systemImage: "shippingbox")
                        .font(.headline)
                    Text("No repository or package is being presented as installable until a compatible package backend is integrated and tested.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("Compatibility") {
                    LabeledContent("Sileo", value: "Not integrated")
                    LabeledContent("CloudOS runtime", value: "Not integrated")
                    LabeledContent("Host iOS changes", value: "Not available")
                }
                Section {
                    Text("This screen is intentionally transparent: it does not pretend that packages are installed or that the iPhone is jailbroken.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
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
                    LabeledContent("Version", value: "0.2.0")
                    LabeledContent("Build", value: "Workspace preview")
                }
                Section("Device") {
                    LabeledContent("Execution", value: "iOS app sandbox")
                    LabeledContent("System access", value: "Not available")
                }
                Section("Transparency") {
                    Text("Nyxium is a normal iOS application. It does not jailbreak iOS, grant root access, or modify the host operating system.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
        }
    }
}
