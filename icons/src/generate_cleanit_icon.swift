#!/usr/bin/swift
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let size = 1024
let outputDirectory = CommandLine.arguments.dropFirst().first ?? "icons"
let outputURL = URL(fileURLWithPath: outputDirectory, isDirectory: true)
try FileManager.default.createDirectory(at: outputURL, withIntermediateDirectories: true)

enum Appearance { case normal, dark, tinted }

func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [r, g, b, a])!
}

func gradient(_ context: CGContext, _ rect: CGRect, _ colors: [CGColor], from start: CGPoint, to end: CGPoint) {
    let stops = [CGFloat](repeating: 0, count: colors.count).enumerated().map { CGFloat($0.offset) / CGFloat(max(1, colors.count - 1)) }
    let g = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!, colors: colors as CFArray, locations: stops)!
    context.drawLinearGradient(g, start: start, end: end, options: [])
}

func fill(_ context: CGContext, path: CGPath, colors: [CGColor], start: CGPoint, end: CGPoint) {
    context.saveGState()
    context.addPath(path)
    context.clip()
    gradient(context, CGRect(x: 0, y: 0, width: size, height: size), colors, from: start, to: end)
    context.restoreGState()
}

func sparkle(_ context: CGContext, center: CGPoint, radius: CGFloat, shade: CGColor) {
    let p = CGMutablePath()
    p.move(to: CGPoint(x: center.x, y: center.y + radius))
    p.addQuadCurve(to: CGPoint(x: center.x + radius, y: center.y), control: center)
    p.addQuadCurve(to: CGPoint(x: center.x, y: center.y - radius), control: center)
    p.addQuadCurve(to: CGPoint(x: center.x - radius, y: center.y), control: center)
    p.addQuadCurve(to: CGPoint(x: center.x, y: center.y + radius), control: center)
    p.closeSubpath()
    context.addPath(p)
    context.setFillColor(shade)
    context.fillPath()
}

func render(_ appearance: Appearance) -> CGImage {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                            bytesPerRow: size * 4, space: space,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.setAllowsAntialiasing(true)
    context.setShouldAntialias(true)
    context.interpolationQuality = .high

    let dark = appearance != .tinted
    let backgroundTop = appearance == .tinted ? color(0.035, 0.035, 0.045) : color(0.018, 0.008, 0.055)
    let backgroundBottom = appearance == .tinted ? color(0.0, 0.0, 0.0) : color(0.075, 0.018, 0.20)
    gradient(context, CGRect(x: 0, y: 0, width: size, height: size),
             [backgroundTop, backgroundBottom], from: CGPoint(x: 0, y: size), to: CGPoint(x: size, y: 0))

    if dark {
        let glow = CGGradient(colorsSpace: space,
                              colors: [color(0.04, 0.38, 0.98, appearance == .dark ? 0.22 : 0.28), color(0.47, 0.12, 1.0, 0)] as CFArray,
                              locations: [0, 1])!
        context.drawRadialGradient(glow, startCenter: CGPoint(x: 140, y: 900), startRadius: 10,
                                   endCenter: CGPoint(x: 140, y: 900), endRadius: 640, options: [])
        context.setStrokeColor(color(0.05, 0.30, 0.88, 0.28))
        context.setLineWidth(3)
        context.addEllipse(in: CGRect(x: 640, y: 560, width: 600, height: 600))
        context.strokePath()
        context.setStrokeColor(color(0.22, 0.58, 1.0, 0.18))
        context.setLineWidth(2)
        context.addEllipse(in: CGRect(x: -220, y: -180, width: 800, height: 800))
        context.strokePath()
    }

    let handle = CGMutablePath()
    handle.move(to: CGPoint(x: 700, y: 870))
    handle.addQuadCurve(to: CGPoint(x: 470, y: 485), control: CGPoint(x: 575, y: 680))
    context.addPath(handle)
    context.setLineCap(.round)
    context.setLineWidth(88)
    context.setStrokeColor(appearance == .tinted ? color(0.86, 0.86, 0.9) : color(0.43, 0.75, 1.0))
    context.strokePath()
    context.addPath(handle)
    context.setLineWidth(30)
    context.setStrokeColor(appearance == .tinted ? color(1, 1, 1) : color(1.0, 0.92, 1.0, 0.72))
    context.strokePath()

    let bristles = CGMutablePath()
    bristles.move(to: CGPoint(x: 520, y: 500))
    bristles.addCurve(to: CGPoint(x: 165, y: 210), control1: CGPoint(x: 420, y: 405), control2: CGPoint(x: 270, y: 175))
    bristles.addCurve(to: CGPoint(x: 540, y: 300), control1: CGPoint(x: 365, y: 150), control2: CGPoint(x: 480, y: 245))
    bristles.closeSubpath()
    fill(context, path: bristles,
         colors: appearance == .tinted ? [color(1, 1, 1), color(0.55, 0.55, 0.6)] :
            [color(1.0, 0.96, 1.0), color(0.12, 0.48, 0.95)],
         start: CGPoint(x: 500, y: 510), end: CGPoint(x: 230, y: 180))

    // Fine bristle grooves make the brush read clearly at small Home Screen sizes.
    for offset in [CGFloat(0), 1, 2] {
        let strand = CGMutablePath()
        strand.move(to: CGPoint(x: 495 - offset * 34, y: 455 - offset * 18))
        strand.addCurve(to: CGPoint(x: 240 + offset * 68, y: 230 - offset * 8),
                        control1: CGPoint(x: 420 - offset * 40, y: 355),
                        control2: CGPoint(x: 330 + offset * 55, y: 205))
        context.addPath(strand)
        context.setLineWidth(5)
        context.setStrokeColor(appearance == .tinted ? color(0.42, 0.42, 0.47, 0.55) : color(0.04, 0.30, 0.78, 0.58))
        context.strokePath()
    }

    let ferrule = CGMutablePath()
    ferrule.move(to: CGPoint(x: 515, y: 535))
    ferrule.addLine(to: CGPoint(x: 425, y: 445))
    ferrule.addQuadCurve(to: CGPoint(x: 515, y: 350), control: CGPoint(x: 545, y: 415))
    ferrule.addLine(to: CGPoint(x: 600, y: 445))
    ferrule.closeSubpath()
    fill(context, path: ferrule,
         colors: appearance == .tinted ? [color(0.65, 0.65, 0.7), color(0.92, 0.92, 0.95)] :
            [color(0.25, 0.58, 1.0), color(0.96, 0.86, 1.0)],
         start: CGPoint(x: 440, y: 520), end: CGPoint(x: 600, y: 350))

    sparkle(context, center: CGPoint(x: 255, y: 705), radius: 92,
            shade: appearance == .tinted ? color(1, 1, 1) : color(0.66, 0.85, 1.0))
    sparkle(context, center: CGPoint(x: 825, y: 400), radius: 28,
            shade: appearance == .tinted ? color(0.75, 0.75, 0.8) : color(0.35, 0.68, 1.0, 0.8))

    return context.makeImage()!
}

func writePNG(_ image: CGImage, name: String) throws {
    let url = outputURL.appendingPathComponent(name)
    guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        throw NSError(domain: "CleanItIcon", code: 1, userInfo: [NSLocalizedDescriptionKey: "Cannot create \(url.path)"])
    }
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else {
        throw NSError(domain: "CleanItIcon", code: 2, userInfo: [NSLocalizedDescriptionKey: "Cannot write \(url.path)"])
    }
}

try writePNG(render(.normal), name: "AppIcon1024.png")
try writePNG(render(.dark), name: "AppIcon1024-dark.png")
try writePNG(render(.tinted), name: "AppIcon1024-tinted.png")
print("Generated CleanIt icon variants in \(outputURL.path)")
