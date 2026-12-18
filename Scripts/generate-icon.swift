import AppKit
import Foundation

guard CommandLine.arguments.count == 2 else {
    fputs("Usage: generate-icon.swift <output.png>\n", stderr)
    exit(2)
}

let outputURL = URL(fileURLWithPath: CommandLine.arguments[1])
let size = 1024
let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: size,
    pixelsHigh: size,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
)!

NSGraphicsContext.saveGraphicsState()
let context = NSGraphicsContext(bitmapImageRep: bitmap)!
NSGraphicsContext.current = context
context.imageInterpolation = .high

let bounds = NSRect(x: 0, y: 0, width: size, height: size)
let background = NSBezierPath(roundedRect: bounds, xRadius: 224, yRadius: 224)
NSGradient(colors: [
    NSColor(calibratedRed: 0.10, green: 0.15, blue: 0.34, alpha: 1),
    NSColor(calibratedRed: 0.19, green: 0.24, blue: 0.52, alpha: 1)
])!.draw(in: background, angle: 135)

let dialRect = NSRect(x: 190, y: 190, width: 644, height: 644)
let dial = NSBezierPath(ovalIn: dialRect)
dial.lineWidth = 22
NSColor(calibratedWhite: 1, alpha: 0.18).setStroke()
dial.stroke()

let progress = NSBezierPath()
progress.appendArc(
    withCenter: NSPoint(x: 512, y: 512),
    radius: 322,
    startAngle: -90,
    endAngle: 194,
    clockwise: false
)
progress.lineWidth = 30
progress.lineCapStyle = .round
NSColor(calibratedRed: 1, green: 0.62, blue: 0.35, alpha: 1).setStroke()
progress.stroke()

let markers = [
    NSPoint(x: 512, y: 750),
    NSPoint(x: 750, y: 512),
    NSPoint(x: 512, y: 274),
    NSPoint(x: 274, y: 512)
]
NSColor(calibratedWhite: 1, alpha: 0.72).setFill()
for marker in markers {
    NSBezierPath(ovalIn: NSRect(x: marker.x - 7, y: marker.y - 7, width: 14, height: 14))
        .fill()
}

let hands = NSBezierPath()
hands.lineWidth = 34
hands.lineCapStyle = .round
hands.move(to: NSPoint(x: 512, y: 512))
hands.line(to: NSPoint(x: 512, y: 690))
hands.move(to: NSPoint(x: 512, y: 512))
hands.line(to: NSPoint(x: 650, y: 430))
NSColor(calibratedWhite: 1, alpha: 0.96).setStroke()
hands.stroke()

NSColor(calibratedRed: 1, green: 0.72, blue: 0.46, alpha: 1).setFill()
NSBezierPath(ovalIn: NSRect(x: 482, y: 482, width: 60, height: 60)).fill()

context.flushGraphics()
NSGraphicsContext.restoreGraphicsState()

guard let png = bitmap.representation(using: .png, properties: [:]) else {
    fputs("Unable to encode app icon as PNG\n", stderr)
    exit(1)
}
try png.write(to: outputURL, options: .atomic)
