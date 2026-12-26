// Draws Resources/AppIcon.icns. Run with: swift scripts/make-icon.swift

import AppKit
import SwiftUI

struct Eyelids: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addCurve(
                to: CGPoint(x: rect.maxX, y: rect.midY),
                control1: CGPoint(x: rect.minX + rect.width * 0.25, y: rect.minY - rect.height * 0.17),
                control2: CGPoint(x: rect.minX + rect.width * 0.75, y: rect.minY - rect.height * 0.17))
            path.addCurve(
                to: CGPoint(x: rect.minX, y: rect.midY),
                control1: CGPoint(x: rect.minX + rect.width * 0.75, y: rect.maxY + rect.height * 0.17),
                control2: CGPoint(x: rect.minX + rect.width * 0.25, y: rect.maxY + rect.height * 0.17))
            path.closeSubpath()
        }
    }
}

/// A cat's eye on a caramel tile, on Apple's 1024-point icon grid.
struct Icon: View {
    private let light = Color(red: 0.91, green: 0.62, blue: 0.32)
    private let dark = Color(red: 0.47, green: 0.24, blue: 0.10)
    private let cream = Color(red: 1.00, green: 0.97, blue: 0.92)
    private let ink = Color(red: 0.14, green: 0.08, blue: 0.06)
    private let amber = Color(red: 0.98, green: 0.73, blue: 0.27)
    private let copper = Color(red: 0.80, green: 0.42, blue: 0.13)

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 185, style: .continuous)
                .fill(LinearGradient(colors: [light, dark], startPoint: .top, endPoint: .bottom))
                .frame(width: 824, height: 824)
                .shadow(color: .black.opacity(0.3), radius: 14, y: 12)
            ZStack {
                cream
                Circle()
                    .fill(RadialGradient(colors: [amber, copper], center: .center, startRadius: 40, endRadius: 172))
                    .overlay(Circle().strokeBorder(ink, lineWidth: 20))
                    .frame(width: 344, height: 344)
                Ellipse().fill(ink).frame(width: 150, height: 268)
                Circle().fill(.white).frame(width: 66, height: 66).offset(x: 58, y: -74)
            }
            .frame(width: 640, height: 372)
            .clipShape(Eyelids())
            .compositingGroup()
            .shadow(color: ink.opacity(0.35), radius: 18, y: 12)
        }
        .frame(width: 1024, height: 1024)
    }
}

let iconset = FileManager.default.temporaryDirectory.appendingPathComponent("AppIcon-\(getpid()).iconset")
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: iconset) }

for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let image = MainActor.assumeIsolated {
            let renderer = ImageRenderer(content: Icon())
            renderer.scale = CGFloat(points * scale) / 1024
            return renderer.cgImage!
        }
        let suffix = scale == 2 ? "@2x" : ""
        let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])!
        try png.write(to: iconset.appendingPathComponent("icon_\(points)x\(points)\(suffix).png"))
    }
}

let iconutil = try Process.run(
    URL(fileURLWithPath: "/usr/bin/iconutil"),
    arguments: ["-c", "icns", iconset.path, "-o", "Resources/AppIcon.icns"])
iconutil.waitUntilExit()
exit(iconutil.terminationStatus)
