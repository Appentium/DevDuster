import AppKit
import DusterCore
import SwiftUI

struct RootView: View {
    @Binding var selection: SidebarSection?
    let cleanerModel: CleanerModel
    let volumeMonitor: VolumeMonitorModel
    #if APP_STORE
    @State private var isHomeAccessPresented = !FolderAccess.covers(AppSandbox.userHome)
    #else
    @State private var fdaModel = FullDiskAccessModel()
    #endif
    @State private var dashboardModel = DashboardModel()
    #if !APP_STORE
    @State private var uninstallerModel = UninstallerModel()
    @State private var relocateModel = RelocateModel()
    @State private var systemModel = SystemModel()
    #endif
    @State private var developerCleanerModel = CleanerModel(developerOnly: true)
    @State private var devStorageModel = DevStorageModel()
    @State private var projectsModel = ProjectsModel()
    @State private var diskMapModel = DiskMapModel()
    @State private var largeFilesModel = LargeFilesModel()

    var body: some View {
        NavigationSplitView {
            List(SidebarSection.allCases, selection: $selection) { section in
                Label(section.rawValue, systemImage: section.systemImage)
                    .tag(section)
            }
            .navigationSplitViewColumnWidth(min: 180, ideal: 210)
        } detail: {
            detailView
        }
        .task {
            #if !APP_STORE
            fdaModel.check()
            #endif
            volumeMonitor.start()
        }
        #if APP_STORE
        .sheet(isPresented: $isHomeAccessPresented) {
            HomeAccessSheet(isPresented: $isHomeAccessPresented)
        }
        #else
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            fdaModel.check()
        }
        .sheet(isPresented: $fdaModel.isSheetPresented) {
            FullDiskAccessSheet(model: fdaModel)
        }
        #endif
    }

    @ViewBuilder
    private var detailView: some View {
        switch selection {
        case .dashboard:
            DashboardView(
                model: dashboardModel,
                cleaner: cleanerModel,
                onScan: {
                    selection = .cleaner
                    cleanerModel.startScan()
                },
                onOpen: { selection = $0 }
            )
        case .cleaner:
            CleanerView(model: cleanerModel)
        #if !APP_STORE
        case .uninstaller:
            UninstallerView(model: uninstallerModel)
        case .moveTools:
            RelocateView(model: relocateModel)
        case .system:
            SystemView(model: systemModel)
        #endif
        case .developerTools:
            DeveloperToolsView(cleaner: developerCleanerModel, storage: devStorageModel)
        case .projects:
            ProjectsView(model: projectsModel)
        case .diskMap:
            DiskMapView(model: diskMapModel)
        case .largeFiles:
            LargeFilesView(model: largeFilesModel)
        case nil:
            ContentUnavailableView("Select a Section", systemImage: "sidebar.left")
        }
    }
}
