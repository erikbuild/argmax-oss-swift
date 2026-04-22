// Argmax-modification: VisitHelper fork replaces the URLSession-based downloader with a
// stub that throws on use. VisitHelper ships with models bundled inside the signed .app
// and enforces "no network symbols" via a post-build assertion; keeping the original
// URLSession-using implementation would fail that assertion.
//
// The public surface (`Downloader`, `DownloadError`, `DownloadState`) is preserved so
// HubApi.swift's call sites compile unchanged. Any attempt to actually download a file
// at runtime throws `DownloadError.networkDisabled`.

import Foundation

final class Downloader: NSObject, Sendable {
    enum DownloadState {
        case notStarted
        case downloading(Double, Double?)
        case completed(URL)
        case failed(Error)
    }

    enum DownloadError: Error {
        case invalidDownloadLocation
        case unexpectedError
        case tempFileNotFound
        case networkDisabled
    }

    init(
        to destination: URL,
        incompleteDestination: URL,
        inBackground: Bool = false,
        chunkSize: Int = 10 * 1024 * 1024
    ) {
        // Values are accepted so HubApi.swift compiles unchanged; none of them are used.
        _ = destination
        _ = incompleteDestination
        _ = inBackground
        _ = chunkSize
    }

    func download(
        from url: URL,
        using authToken: String? = nil,
        headers: [String: String]? = nil,
        expectedSize: Int? = nil,
        timeout: TimeInterval = 10,
        numRetries: Int = 5
    ) async -> AsyncStream<DownloadState> {
        _ = url
        _ = authToken
        _ = headers
        _ = expectedSize
        _ = timeout
        _ = numRetries
        return AsyncStream { continuation in
            continuation.yield(.failed(DownloadError.networkDisabled))
            continuation.finish()
        }
    }

    func cancel() async {
        // No-op — nothing to cancel in the stub.
    }

    static func incompleteFileSize(at url: URL) -> Int {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = attributes[.size] as? Int
        else {
            return 0
        }
        return size
    }
}
