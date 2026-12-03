import Darwin
import Foundation

public enum AppSandbox {
    // Checked on this process, not an inherited environment variable, so a sandboxed parent can't flip it.
    public static let isActive = FileManager.default.homeDirectoryForCurrentUser.path.contains("/Library/Containers/")

    // Sandboxed, homeDirectoryForCurrentUser is the app's container, not the user's folder.
    public static let userHome: URL = {
        guard isActive, let entry = getpwuid(getuid()), let directory = entry.pointee.pw_dir else {
            return FileManager.default.homeDirectoryForCurrentUser
        }
        return URL(filePath: String(cString: directory), directoryHint: .isDirectory)
    }()
}
