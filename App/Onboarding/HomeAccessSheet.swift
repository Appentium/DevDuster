import DusterCore
import SwiftUI

struct HomeAccessSheet: View {
    @Binding var isPresented: Bool
    @State private var pickedWrongFolder = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "folder.badge.person.crop")
                    .font(.largeTitle)
                    .foregroundStyle(.tint)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Allow Access to Your Home Folder")
                        .font(.title3.bold())
                    Text("DevDuster finds developer caches such as Xcode DerivedData, Gradle and pub caches inside your Home folder. macOS asks you to choose it once.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            if pickedWrongFolder {
                Text("Please choose your Home folder, \(AppSandbox.userHome.lastPathComponent).")
                    .font(.callout)
                    .foregroundStyle(.red)
            }

            HStack {
                Button("Not Now") { isPresented = false }
                Spacer()
                Button("Choose Home Folder…", action: chooseHome)
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 480)
    }

    private func chooseHome() {
        switch FolderAccess.requestIfNeeded(AppSandbox.userHome) {
        case .granted: isPresented = false
        case .wrongFolder: pickedWrongFolder = true
        case .cancelled: break
        }
    }
}
