import FilaRemote
import SwiftUI

struct ConsoleView: View {
    @EnvironmentObject private var share: Share
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    /// The reminder about authentication appears once each time the app is opened.
    @State private var hasRemindedAboutAuthentication = false
    @State private var isRemindingAboutAuthentication = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(share.statusText)
                .font(.system(.headline, design: .monospaced))
                .accessibilityIdentifier("status")
            console
            controls
        }
        .padding()
        .onChange(of: scenePhase) { if $0 == .background { share.stopForBackground() } }
        .alert("Share without authentication?", isPresented: $isRemindingAboutAuthentication) {
            Button("Set Up Authentication") {
                share.settings.requiresAuthentication = true
                if share.settings.password.isEmpty { share.settings.password = ShareSettings.randomPassword() }
            }
            Button("Start Anyway", role: .destructive) { share.start() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Anyone on this network will be able to \(share.settings.isReadOnly ? "read" : "read, change and delete") the files on this device.")
        }
    }

    private var console: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 2) {
                    ForEach(share.log) { entry in
                        ConsoleLine(entry: entry).id(entry.id)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onChange(of: share.log.last?.id) { if let last = $0 { proxy.scrollTo(last, anchor: .bottom) } }
        }
    }

    private var isWide: Bool {
        #if os(tvOS)
            true
        #else
            horizontalSizeClass == .regular
        #endif
    }

    @ViewBuilder private var controls: some View {
        VStack(alignment: .leading, spacing: 12) {
            Group {
                if isWide {
                    HStack(spacing: 24) { shareControls }
                    if share.settings.requiresAuthentication { HStack(spacing: 24) { credentialControls } }
                } else {
                    shareControls
                    if share.settings.requiresAuthentication { credentialControls }
                }
            }
            .disabled(share.isActive)

            Button(action: toggleSharing) {
                Text(share.isActive ? "Stop" : "Start").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(share.isActive ? .red : .accentColor)
            .accessibilityIdentifier("startStop")
        }
    }

    @ViewBuilder private var shareControls: some View {
        field("Port", text: $share.settings.port).keyboardType(.numbersAndPunctuation)
        Toggle("Read-Only", isOn: $share.settings.isReadOnly)
        Toggle("Authentication", isOn: $share.settings.requiresAuthentication)
    }

    @ViewBuilder private var credentialControls: some View {
        field("User Name", text: $share.settings.username)
        // Shown in the clear so that it can be copied from the screen to another device.
        field("Password", text: $share.settings.password)
        Button("Random Password") { share.settings.password = ShareSettings.randomPassword() }
    }

    private func field(_ title: String, text: Binding<String>) -> some View {
        HStack {
            Text(title)
            TextField(title, text: text)
                .font(.system(.body, design: .monospaced))
                .disableAutocorrection(true)
                .textInputAutocapitalization(.never)
            #if !os(tvOS)
                .textFieldStyle(.roundedBorder)
            #endif
        }
    }

    private func toggleSharing() {
        if share.isActive {
            share.stop()
        } else if !share.settings.requiresAuthentication, !hasRemindedAboutAuthentication {
            hasRemindedAboutAuthentication = true
            isRemindingAboutAuthentication = true
        } else {
            share.start()
        }
    }
}

private struct ConsoleLine: View {
    let entry: WebDAVServer.LogEntry

    var body: some View {
        let time = entry.date.formatted(date: .omitted, time: .standard)
        let line = Text("\(Text(time).foregroundColor(.secondary)) \(entry.text)")
            .font(.system(.caption, design: .monospaced))
            .frame(maxWidth: .infinity, alignment: .leading)
        #if os(tvOS)
            // The remote can only scroll by moving focus from line to line.
            line.focusable()
        #else
            line.textSelection(.enabled)
        #endif
    }
}
