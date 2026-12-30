// Adapted from Packages/FilaKit/Tests/FilaRemoteTests/LocalService.swift
// Changes: renamed from LocalService, and the test-only job delay is removed.

import FilaFileOps
import FilaProtocol
import FilaRemote
import Foundation

/// Serves files directly from this process, with whatever access the process has.
final class LocalFileService: RemoteFileService, @unchecked Sendable {
    private let operations = FileOperations(bootstrapRoot: "")

    func list(_ directory: String) async throws -> [FileNode] {
        let listings = ListingRegistry()
        defer { listings.closeAll() }
        var entries: [FileNode] = [], cursor: UInt64 = 0
        repeat {
            let page = try listings.page(directory: directory, cursor: cursor)
            entries.append(contentsOf: page.entries)
            cursor = page.cursor
        } while cursor != 0
        return entries
    }

    func details(of path: String) async throws -> FileDetails { try operations.details(of: path) }
    func open(_ path: String, flags: Int32, mode: mode_t) async throws -> Int32 { try operations.open(path, flags: flags, mode: mode) }
    func create(_ template: NodeTemplate, at path: String) async throws { try operations.create(template, at: path) }
    func setAttributes(_ change: AttributeChange, at path: String) async throws { try operations.setAttributes(change, at: path) }
    func rename(_ source: String, to destination: String, exclusive: Bool) async throws { try operations.rename(source, to: destination, exclusive: exclusive) }
    func replaceItem(at target: String, withTemporary temporary: String) async throws { try operations.replaceItem(at: target, withTemporary: temporary) }

    func run(_ job: JobRequest) async throws {
        let operations = operations
        let failure = await withCheckedContinuation { continuation in
            Thread { continuation.resume(returning: FileJob(request: job, operations: operations).run(report: { _ in })) }.start()
        }
        guard failure.code == .success else { throw failure }
    }
}
