import AppKit
import SwiftUI

private struct AboutView: View {
    private let version =
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""

    private func row(_ name: String, _ text: String, _ url: String? = nil) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(name).foregroundStyle(.primary).frame(width: 72, alignment: .trailing)
            Group {
                if let url {
                    Link(text, destination: URL(string: url)!).foregroundStyle(Color.accentColor)
                } else {
                    Text(text).foregroundStyle(.secondary)
                }
            }.frame(maxWidth: .infinity, alignment: .leading).fixedSize(horizontal: false, vertical: true)
        }.font(.system(size: 11))
    }

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: "eye.fill")
                .font(.system(size: 40, weight: .medium)).foregroundStyle(.white)
                .frame(width: 84, height: 84)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.85, green: 0.56, blue: 0.27), Color(red: 0.50, green: 0.27, blue: 0.12)],
                        startPoint: .top, endPoint: .bottom),
                    in: RoundedRectangle(cornerRadius: 19, style: .continuous))
            Text("LookAway").font(.system(size: 22, weight: .bold)).padding(.top, 12)
            Text("Version \(version)").font(.system(size: 11)).foregroundStyle(.secondary).padding(.top, 2)
            VStack(spacing: 6) {
                row("Homepage", "lookaway.caramel.dog", "https://lookaway.caramel.dog")
                row("Source", "pub.dog/caramel/LookAway", "https://pub.dog/caramel/LookAway")
            }.padding(.top, 14)

            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    Image(systemName: "cat.fill").font(.system(size: 18)).foregroundStyle(
                        Color(red: 0.80, green: 0.50, blue: 0.22)
                    )
                    .frame(width: 38, height: 38).background(.quaternary, in: Circle())
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Caramel").font(.system(size: 13, weight: .semibold))
                        Text("she/her/it/its").font(.system(size: 11)).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                Text("Gay linux nerd cat. Fluent in breaking things, bad at fixing them.")
                    .font(.system(size: 11)).fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Divider()
                VStack(spacing: 6) {
                    row("Into", "Homelabs, systems architecting, telecoms")
                    row("Website", "caramel.dog", "https://caramel.dog")
                    row("Bluesky", "@caramel.dog", "https://bsky.app/profile/caramel.dog")
                    row("GitHub", "@caramelpony", "https://github.com/caramelpony")
                }
            }
            .padding(12)
            .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.top, 18)

            Text("© 2026 Caramel").font(.system(size: 10)).foregroundStyle(.tertiary).padding(.top, 14)
        }
        .padding(.horizontal, 20).padding(.top, 36).padding(.bottom, 16)
        .frame(width: 280)
    }
}

/// A slim window in the style of About This Mac.
final class AboutWindow: NSWindow {
    init() {
        let hostingView = NSHostingView(rootView: AboutView().ignoresSafeArea())
        super.init(
            contentRect: NSRect(origin: .zero, size: hostingView.fittingSize),
            styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
        title = "About LookAway"
        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        isMovableByWindowBackground = true
        isReleasedWhenClosed = false
        standardWindowButton(.miniaturizeButton)?.isHidden = true
        standardWindowButton(.zoomButton)?.isHidden = true
        contentView = hostingView
        setContentSize(hostingView.fittingSize)
        center()
    }
}
