import Foundation

enum SidebarSection: String, CaseIterable, Identifiable, Hashable {
    case dashboard = "Dashboard"
    case cleaner = "Cleaner"
    #if !APP_STORE
    case uninstaller = "Uninstaller"
    #endif
    case projects = "Projects"
    case largeFiles = "Large Files"
    case developerTools = "Developer Tools"
    #if !APP_STORE
    case moveTools = "Move Tools"
    #endif
    case diskMap = "Disk Map"
    #if !APP_STORE
    case system = "System"
    #endif

    var id: Self { self }

    var systemImage: String {
        switch self {
        case .dashboard: "internaldrive"
        case .cleaner: "sparkles"
        #if !APP_STORE
        case .uninstaller: "trash.square"
        case .moveTools: "externaldrive.badge.plus"
        case .system: "gearshape.2"
        #endif
        case .developerTools: "hammer"
        case .projects: "wrench.and.screwdriver"
        case .diskMap: "square.grid.3x3.square"
        case .largeFiles: "doc.badge.ellipsis"
        }
    }
}
