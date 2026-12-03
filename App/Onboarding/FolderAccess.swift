import AppKit

// Sandboxed, a folder the user picked stays readable after relaunch only through its saved bookmark.
@MainActor
enum FolderAccess {
    enum Result {
        case granted, cancelled, wrongFolder
    }

    private static let bookmarksKey = "folderAccess.bookmarks"
    private static var openedPaths: Set<String> = []

    static func restore() {
        let bookmarks = UserDefaults.standard.array(forKey: bookmarksKey) as? [Data] ?? []
        let kept = bookmarks.map { bookmark in
            var isStale = false
            // A drive that is not mounted fails to resolve; its bookmark is kept for when it is back.
            guard let url = try? URL(resolvingBookmarkData: bookmark, options: .withSecurityScope, bookmarkDataIsStale: &isStale) else {
                return bookmark
            }
            open(url)
            guard isStale, let fresh = try? url.bookmarkData(options: .withSecurityScope) else { return bookmark }
            return fresh
        }
        UserDefaults.standard.set(kept, forKey: bookmarksKey)
    }

    static func remember(_ url: URL) {
        guard !covers(url), let bookmark = try? url.bookmarkData(options: .withSecurityScope) else { return }
        var bookmarks = UserDefaults.standard.array(forKey: bookmarksKey) as? [Data] ?? []
        bookmarks.append(bookmark)
        UserDefaults.standard.set(bookmarks, forKey: bookmarksKey)
        open(url)
    }

    static func covers(_ url: URL) -> Bool {
        let path = canonicalPath(url)
        return openedPaths.contains { isSameOrInside(path, root: $0) }
    }

    static func requestIfNeeded(_ url: URL) -> Result {
        guard !covers(url) else { return .granted }
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.directoryURL = url
        panel.message = "Choose \(url.lastPathComponent) so DevDuster can scan it."
        panel.prompt = "Allow"
        guard panel.runModal() == .OK, let picked = panel.url else { return .cancelled }
        guard isSameOrInside(canonicalPath(url), root: canonicalPath(picked)) else { return .wrongFolder }
        remember(picked)
        return .granted
    }

    private static func open(_ url: URL) {
        let path = canonicalPath(url)
        // The sandbox extension belongs to the URL the bookmark or panel returned, so that URL is the one started.
        guard !openedPaths.contains(path), url.startAccessingSecurityScopedResource() else { return }
        openedPaths.insert(path)
    }

    private static func canonicalPath(_ url: URL) -> String {
        url.resolvingSymlinksInPath().path
    }

    private static func isSameOrInside(_ path: String, root: String) -> Bool {
        path == root || path.hasPrefix(root.hasSuffix("/") ? root : root + "/")
    }
}
