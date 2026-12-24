import AppKit
import Foundation

guard CommandLine.arguments.count == 2 else { fatalError("Usage: generate_icon.swift <iconset>") }
let destination = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)

// The same open-page gesture as StudioGuideMark, with the selected cobalt and peach icon palette.
func render(_ pixels: Int, name: String) throws {
    let space = CGColorSpaceCreateDeviceRGB()
    guard let canvas = CGContext(data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { fatalError("Could not create icon canvas") }
    canvas.scaleBy(x: CGFloat(pixels), y: CGFloat(pixels))
    let tileRect = CGRect(x: 0.092, y: 0.092, width: 0.816, height: 0.816)
    let tile = CGPath(roundedRect: tileRect, cornerWidth: 0.184, cornerHeight: 0.184, transform: nil)
    canvas.setFillColor(CGColor(red: 0.15, green: 0.25, blue: 0.56, alpha: 1))
    canvas.addPath(tile)
    canvas.fillPath()
    // Convert the shared top-down normalized mark coordinates to Core Graphics.
    canvas.translateBy(x: 0.19, y: 0.81)
    canvas.scaleBy(x: 0.62, y: -0.62)
    canvas.setLineCap(.round); canvas.setLineJoin(.round)
    canvas.setStrokeColor(CGColor(red: 0.98, green: 0.97, blue: 0.93, alpha: 1))
    canvas.setLineWidth(0.065)
    canvas.move(to: CGPoint(x: 0.16, y: 0.30))
    canvas.addLine(to: CGPoint(x: 0.16, y: 0.60))
    canvas.addQuadCurve(to: CGPoint(x: 0.50, y: 0.70), control: CGPoint(x: 0.33, y: 0.54))
    canvas.addQuadCurve(to: CGPoint(x: 0.84, y: 0.60), control: CGPoint(x: 0.67, y: 0.54))
    canvas.addLine(to: CGPoint(x: 0.84, y: 0.30))
    canvas.strokePath()
    canvas.setFillColor(CGColor(red: 1.00, green: 0.75, blue: 0.54, alpha: 1))
    canvas.fillEllipse(in: CGRect(x: 0.78, y: 0.09, width: 0.10, height: 0.10))
    guard let image = canvas.makeImage(), let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else { fatalError("Could not encode icon") }
    try data.write(to: destination.appendingPathComponent(name))
}
for size in [16, 32, 128, 256, 512] {
    try render(size, name: "icon_\(size)x\(size).png")
    try render(size * 2, name: "icon_\(size)x\(size)@2x.png")
}
