import AppKit
import Foundation

let canvasSize: CGFloat = 1024

func color(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> CGColor {
    NSColor(srgbRed: red, green: green, blue: blue, alpha: alpha).cgColor
}

func drawIcon() -> NSImage {
    let image = NSImage(size: NSSize(width: canvasSize, height: canvasSize))
    image.lockFocus()

    guard let context = NSGraphicsContext.current?.cgContext else {
        fatalError("Unable to create drawing context")
    }

    context.setAllowsAntialiasing(true)
    context.setShouldAntialias(true)

    let tileRect = CGRect(x: 64, y: 64, width: 896, height: 896)
    let tilePath = CGPath(
        roundedRect: tileRect,
        cornerWidth: 214,
        cornerHeight: 214,
        transform: nil
    )

    context.saveGState()
    context.setShadow(offset: CGSize(width: 0, height: -18), blur: 34, color: color(0, 0.16, 0.42, 0.30))
    context.addPath(tilePath)
    context.setFillColor(color(0.05, 0.42, 0.92))
    context.fillPath()
    context.restoreGState()

    context.saveGState()
    context.addPath(tilePath)
    context.clip()

    let background = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
        colors: [
            color(0.03, 0.79, 0.96),
            color(0.02, 0.55, 0.98),
            color(0.08, 0.31, 0.91)
        ] as CFArray,
        locations: [0, 0.58, 1]
    )!
    context.drawLinearGradient(
        background,
        start: CGPoint(x: 512, y: 960),
        end: CGPoint(x: 512, y: 64),
        options: []
    )

    let highlight = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
        colors: [color(1, 1, 1, 0.23), color(1, 1, 1, 0)] as CFArray,
        locations: [0, 1]
    )!
    context.drawLinearGradient(
        highlight,
        start: CGPoint(x: 512, y: 940),
        end: CGPoint(x: 512, y: 560),
        options: []
    )
    context.restoreGState()

    context.addPath(tilePath)
    context.setStrokeColor(color(1, 1, 1, 0.48))
    context.setLineWidth(6)
    context.strokePath()

    let chevron = CGMutablePath()
    chevron.move(to: CGPoint(x: 292, y: 704))
    chevron.addLine(to: CGPoint(x: 492, y: 512))
    chevron.addLine(to: CGPoint(x: 292, y: 320))

    context.saveGState()
    context.setShadow(offset: CGSize(width: 0, height: -12), blur: 18, color: color(0, 0.22, 0.62, 0.36))
    context.addPath(chevron)
    context.setStrokeColor(color(1, 1, 1, 0.94))
    context.setLineWidth(88)
    context.setLineCap(.round)
    context.setLineJoin(.round)
    context.strokePath()
    context.restoreGState()

    context.addPath(chevron)
    context.setStrokeColor(color(1, 1, 1, 0.38))
    context.setLineWidth(55)
    context.setLineCap(.round)
    context.setLineJoin(.round)
    context.strokePath()

    let badgeRect = CGRect(x: 566, y: 132, width: 326, height: 326)
    let badgePath = CGPath(ellipseIn: badgeRect, transform: nil)

    context.saveGState()
    context.setShadow(offset: CGSize(width: 0, height: -14), blur: 28, color: color(0, 0.17, 0.46, 0.34))
    context.addPath(badgePath)
    context.setFillColor(color(0.72, 0.88, 1))
    context.fillPath()
    context.restoreGState()

    context.saveGState()
    context.addPath(badgePath)
    context.clip()
    let badgeGradient = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
        colors: [color(1, 1, 1), color(0.72, 0.87, 1)] as CFArray,
        locations: [0, 1]
    )!
    context.drawLinearGradient(
        badgeGradient,
        start: CGPoint(x: 729, y: 458),
        end: CGPoint(x: 729, y: 132),
        options: []
    )
    context.restoreGState()

    context.addPath(badgePath)
    context.setStrokeColor(color(1, 1, 1, 0.82))
    context.setLineWidth(8)
    context.strokePath()

    let route = CGMutablePath()
    route.move(to: CGPoint(x: 646, y: 230))
    route.addCurve(
        to: CGPoint(x: 748, y: 342),
        control1: CGPoint(x: 646, y: 310),
        control2: CGPoint(x: 684, y: 342)
    )
    route.addLine(to: CGPoint(x: 808, y: 342))

    context.saveGState()
    context.setShadow(offset: CGSize(width: 0, height: -5), blur: 8, color: color(0.04, 0.25, 0.72, 0.24))
    context.addPath(route)
    context.setStrokeColor(color(0.04, 0.40, 0.95))
    context.setLineWidth(28)
    context.setLineCap(.round)
    context.setLineJoin(.round)
    context.strokePath()
    context.restoreGState()

    let startDot = CGPath(ellipseIn: CGRect(x: 626, y: 210, width: 40, height: 40), transform: nil)
    context.addPath(startDot)
    context.setFillColor(color(0.04, 0.40, 0.95))
    context.fillPath()

    let arrow = CGMutablePath()
    arrow.move(to: CGPoint(x: 800, y: 386))
    arrow.addLine(to: CGPoint(x: 846, y: 342))
    arrow.addLine(to: CGPoint(x: 800, y: 298))
    context.addPath(arrow)
    context.setStrokeColor(color(0.04, 0.40, 0.95))
    context.setLineWidth(28)
    context.setLineCap(.round)
    context.setLineJoin(.round)
    context.strokePath()

    image.unlockFocus()
    return image
}

guard CommandLine.arguments.count == 2 else {
    fatalError("Usage: generate_icon.swift <output.png>")
}

let outputURL = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(
    at: outputURL.deletingLastPathComponent(),
    withIntermediateDirectories: true
)

let image = drawIcon()
guard let tiff = image.tiffRepresentation,
      let bitmap = NSBitmapImageRep(data: tiff),
      let png = bitmap.representation(using: .png, properties: [:]) else {
    fatalError("Unable to encode icon")
}
try png.write(to: outputURL, options: .atomic)
