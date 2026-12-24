import SwiftUI
import UniformTypeIdentifiers

private struct ProgressDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data
    init(data: Data = Data()) { self.data = data }
    init(configuration: ReadConfiguration) throws {
        guard let content = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        data = content
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

/// Explicit, local-only backup flow. Import is staged before confirmation and
/// StudyStore validates the full document before replacing progress.
struct DataManagementView: View {
    let palette: StudioPalette
    @EnvironmentObject private var store: StudyStore
    @State private var exporting = false
    @State private var importing = false
    @State private var confirmingImport = false
    @State private var document = ProgressDocument()
    @State private var stagedData: Data?
    @State private var status: String?
    @State private var errorMessage: String?
    private let maxBackupBytes = 10 * 1024 * 1024

    var body: some View {
        StudyPage(palette: palette) {
            StudyHeader(eyebrow: "Your study data", title: "Back up your progress.", subtitle: "Keep a local copy of your lessons, notes and reviews.", palette: palette)
            StudyRule(palette: palette)
            VStack(alignment: .leading, spacing: 9) {
                StudyEyebrow(text: "Export", palette: palette)
                Text("Save a backup").font(.system(size: 20, design: .serif))
                Text("Export your progress, answers, drafts, review items, timers and voice preference as a JSON file.")
                    .font(.system(size: 13)).foregroundStyle(palette.inkSecondary).fixedSize(horizontal: false, vertical: true)
                StudyButton(title: "Export progress…", palette: palette, primary: true) {
                    do { document = ProgressDocument(data: try store.exportBackup()); exporting = true }
                    catch { errorMessage = error.localizedDescription }
                }
            }.padding(.vertical, 6)
            StudyRule(palette: palette)
            VStack(alignment: .leading, spacing: 9) {
                StudyEyebrow(text: "Import", palette: palette)
                Text("Restore a backup").font(.system(size: 20, design: .serif))
                Text("Choose a backup made by this Mac app. Import replaces the current progress on this Mac; a copy of the previous progress is kept locally.")
                    .font(.system(size: 13)).foregroundStyle(palette.inkSecondary).fixedSize(horizontal: false, vertical: true)
                StudyButton(title: "Choose backup…", palette: palette) { importing = true }
            }.padding(.vertical, 6)
            StudyRule(palette: palette)
            Text("Browser and Android progress use separate storage and are not automatically imported.")
                .font(.system(size: 12, design: .serif)).italic().foregroundStyle(palette.inkSecondary)
            if let status {
                Text(status).font(.system(size: 12, weight: .medium)).foregroundStyle(palette.sage)
                    .accessibilityLabel(status)
            }
        }
        .fileExporter(isPresented: $exporting, document: document, contentType: .json, defaultFilename: "deutsch-progress") { result in
            switch result {
            case .success: status = "Backup exported."
            case .failure(let error): errorMessage = "Could not export backup: \(error.localizedDescription)"
            }
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
            do {
                let url = try result.get()
                let accessed = url.startAccessingSecurityScopedResource()
                defer { if accessed { url.stopAccessingSecurityScopedResource() } }
                let handle = try FileHandle(forReadingFrom: url)
                defer { try? handle.close() }
                var data = Data()
                while data.count <= maxBackupBytes {
                    let remaining = maxBackupBytes + 1 - data.count
                    let chunk = try handle.read(upToCount: min(64 * 1024, remaining)) ?? Data()
                    if chunk.isEmpty { break }
                    data.append(chunk)
                }
                guard data.count <= maxBackupBytes else {
                    throw BackupError.tooLarge
                }
                stagedData = data
                confirmingImport = true
            } catch { errorMessage = "Could not read backup: \(error.localizedDescription)" }
        }
        .alert("Replace current progress?", isPresented: $confirmingImport) {
            Button("Cancel", role: .cancel) { stagedData = nil }
            Button("Replace progress", role: .destructive) {
                defer { stagedData = nil }
                guard let data = stagedData else { return }
                do {
                    try store.importBackup(data)
                    status = "Backup restored. Your previous progress was kept on this Mac."
                } catch { errorMessage = "Could not restore backup: \(error.localizedDescription)" }
            }
        } message: {
            Text("This replaces the current Mac app progress with the selected backup. The previous progress file will be retained locally.")
        }
        .alert("Backup unavailable", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: { Text(errorMessage ?? "") }
    }
}

private enum BackupError: LocalizedError {
    case tooLarge
    var errorDescription: String? { "The selected backup exceeds the 10 MB limit." }
}
