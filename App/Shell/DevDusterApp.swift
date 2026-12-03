import SwiftUI

@main
struct DevDusterApp: App {
    @Environment(\.openWindow) private var openWindow
    @State private var selection: SidebarSection? = .dashboard
    @State private var cleanerModel = CleanerModel()
    @State private var settingsModel = SettingsModel()
    @State private var volumeMonitor = VolumeMonitorModel()
    #if APP_STORE
    init() {
        FolderAccess.restore()
    }
    #else
    @State private var updater = UpdaterModel()
    #endif

    var body: some Scene {
        Window("DevDuster", id: "main") {
            RootView(selection: $selection, cleanerModel: cleanerModel, volumeMonitor: volumeMonitor)
                .frame(minWidth: 820, minHeight: 540)
                .task {
                    #if !APP_STORE
                    settingsModel.applySchedule()
                    #endif
                    StatsSharing.sync()
                }
        }
        .defaultSize(width: 980, height: 660)
        #if APP_STORE
        .commands {
            CommandGroup(replacing: .help) {
                Link("DevDuster Website", destination: URL(string: "https://devduster.com")!)
            }
        }
        #else
        .commands {
            CommandGroup(after: .appInfo) {
                Button("Check for Updates…", action: updater.checkForUpdates)
                    .disabled(!updater.canCheckForUpdates)
            }
        }
        #endif

        MenuBarExtra(isInserted: $settingsModel.menuBarEnabled) {
            MenuBarContent(model: volumeMonitor, onOpen: openMainWindow, onScan: scanNow)
        } label: {
            MenuBarLabel(model: volumeMonitor)
        }

        Settings {
            SettingsView(model: settingsModel)
        }
    }

    private func openMainWindow() {
        openWindow(id: "main")
        NSApplication.shared.activate()
    }

    private func scanNow() {
        selection = .cleaner
        cleanerModel.startScan()
        openMainWindow()
    }
}
