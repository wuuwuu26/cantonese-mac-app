import Foundation
import AppKit

// Generates an original 1024x1024 AppIcon.png for 粤学粤爱.
// Design rationale (Apple App Icon guidelines):
//  - 1024x1024 canvas; rounded-square background with ~22% corner radius.
//  - Soft coral gradient background for warmth and contrast.
//  - A generously rounded cream speech bubble centered on the canvas;
//    its short, balanced tail sits bottom-left with a smooth join.
//  - A large black serif "粤" (Songti SC) centered by its ACTUAL ink bounds
//    (measured from rendered pixels), occupying ~68% of the bubble's width.
//  - Generous, even margins; no clutter, no extra badges.

let size: CGFloat = 1024
let outDir = CommandLine.arguments.count > 1
    ? URL(fileURLWithPath: CommandLine.arguments[1])
    : URL(fileURLWithPath: FileManager.default.currentDirectoryPath)

let colorSpace = CGColorSpaceCreateDeviceRGB()
func makeContext() -> CGContext {
    CGContext(data: nil, width: Int(size), height: Int(size),
              bitsPerComponent: 8, bytesPerRow: 0, space: colorSpace,
              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
}
func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(red: r/255, green: g/255, blue: b/255, alpha: a)
}

// MARK: - Render the glyph alone to measure its true ink bounds
let glyphPointSize: CGFloat = 470
let font = NSFont(name: "Songti SC", size: glyphPointSize)
    ?? NSFont(name: "STSong", size: glyphPointSize)
    ?? NSFont.systemFont(ofSize: glyphPointSize)

let measureCtx = makeContext()
measureCtx.clear(CGRect(x: 0, y: 0, width: size, height: size))
let attrs: [NSAttributedString.Key: Any] = [
    .font: font,
    .foregroundColor: NSColor.black,
]
let glyph = NSAttributedString(string: "粤", attributes: attrs)
let gSize = glyph.size()
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(cgContext: measureCtx, flipped: false)
glyph.draw(at: CGPoint(x: (size - gSize.width)/2, y: (size - gSize.height)/2))
NSGraphicsContext.restoreGraphicsState()

var minX = size, maxX: CGFloat = 0, minY = size, maxY: CGFloat = 0
if let buf = measureCtx.data?.bindMemory(to: UInt8.self, capacity: Int(size*size*4)) {
    let w = Int(size), h = Int(size), bpr = measureCtx.bytesPerRow
    for y in 0..<h {
        for x in 0..<w {
            let alpha = buf[y*bpr + x*4 + 3]
            if alpha > 16 {
                if CGFloat(x) < minX { minX = CGFloat(x) }
                if CGFloat(x) > maxX { maxX = CGFloat(x) }
                if CGFloat(y) < minY { minY = CGFloat(y) }
                if CGFloat(y) > maxY { maxY = CGFloat(y) }
            }
        }
    }
}
let inkW = maxX - minX
let inkH = maxY - minY
let inkCenterX = (minX + maxX) / 2
let inkCenterY = (minY + maxY) / 2
print("glyph ink: \(inkW)x\(inkH) center=(\(inkCenterX),\(inkCenterY))")

// MARK: - Main icon
let ctx = makeContext()
// Warm coral gradient
let bg = CGGradient(colorsSpace: colorSpace,
                    colors: [rgb(248, 137, 112), rgb(228, 88, 79)] as CFArray,
                    locations: [0, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: size), end: CGPoint(x: size, y: 0), options: [])

// Rounded-square clip (~22% radius) — system also masks icons, but this
// keeps previews and exported PNG consistent.
let corner = size * 0.225
ctx.addPath(CGPath(roundedRect: CGRect(x: 0, y: 0, width: size, height: size),
                   cornerWidth: corner, cornerHeight: corner, transform: nil))
ctx.clip()

// Soft top-left light for depth
let glow = CGGradient(colorsSpace: colorSpace,
                      colors: [rgb(255, 255, 255, 0.20), rgb(255, 255, 255, 0)] as CFArray,
                      locations: [0, 1])!
ctx.drawRadialGradient(glow, startCenter: CGPoint(x: size*0.26, y: size*0.80), startRadius: 0,
                       endCenter: CGPoint(x: size*0.26, y: size*0.80), endRadius: size*0.75, options: [])

// Speech bubble: balanced proportions with generous margins (~14% each side)
let bubbleRect = CGRect(x: size*0.145, y: size*0.235, width: size*0.71, height: size*0.53)
let bubbleR: CGFloat = size * 0.145
let bubble = CGMutablePath()
bubble.addRoundedRect(in: bubbleRect, cornerWidth: bubbleR, cornerHeight: bubbleR)
// Short, smooth tail at bottom-left
let tail = CGMutablePath()
tail.move(to: CGPoint(x: size*0.285, y: size*0.245))
tail.addLine(to: CGPoint(x: size*0.205, y: size*0.125))
tail.addLine(to: CGPoint(x: size*0.425, y: size*0.245))
tail.closeSubpath()
bubble.addPath(tail)
ctx.addPath(bubble)
ctx.setFillColor(rgb(255, 250, 241))
ctx.fillPath()

// Center the "粤" ink inside the bubble (slightly above geometric center to
// optically balance the tail below). Target ink width ~66% of bubble width.
let targetInkW = bubbleRect.width * 0.66
let scale = targetInkW / inkW
let finalPointSize = glyphPointSize * scale
let finalFont = NSFont(name: "Songti SC", size: finalPointSize)
    ?? NSFont(name: "STSong", size: finalPointSize)
    ?? NSFont.systemFont(ofSize: finalPointSize)
let finalAttrs: [NSAttributedString.Key: Any] = [
    .font: finalFont,
    .foregroundColor: NSColor(red: 26/255, green: 26/255, blue: 28/255, alpha: 1),
]
let finalGlyph = NSAttributedString(string: "粤", attributes: finalAttrs)
let fSize = finalGlyph.size()
// The ink center of the glyph at origin (0,0) is (inkCenterX, inkCenterY)
// relative to the glyph box drawn at that origin; scale ink offsets accordingly.
let targetCenter = CGPoint(x: bubbleRect.midX,
                           y: bubbleRect.midY + size*0.012)
let drawOrigin = CGPoint(x: targetCenter.x - inkCenterX * scale,
                         y: targetCenter.y - inkCenterY * scale)
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
finalGlyph.draw(at: drawOrigin)
NSGraphicsContext.restoreGraphicsState()

guard let cgImage = ctx.makeImage() else { fatalError("failed to make image") }
let rep = NSBitmapImageRep(cgImage: cgImage)
rep.size = NSSize(width: size, height: size)
guard let png = rep.representation(using: .png, properties: [:]) else { fatalError("png fail") }
try png.write(to: outDir.appendingPathComponent("AppIcon.png"))
print("wrote \(outDir.appendingPathComponent("AppIcon.png").path), final font size=\(finalPointSize)")
