import Foundation
import AppKit

// Generates an original 1024x1024 AppIcon.png and a standard AppIcon.icns
// using CoreGraphics — no external image service or asset required.
// Design: warm coral rounded-square, a cream speech bubble with a jade-green
// stylized "粵" seal / wave motif, simple and recognizable at small sizes.

let size: CGFloat = 1024
let outDir = CommandLine.arguments.count > 1
    ? URL(fileURLWithPath: CommandLine.arguments[1])
    : URL(fileURLWithPath: FileManager.default.currentDirectoryPath)

let colorSpace = CGColorSpaceCreateDeviceRGB()
guard let ctx = CGContext(data: nil, width: Int(size), height: Int(size),
                          bitsPerComponent: 8, bytesPerRow: 0, space: colorSpace,
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
    fatalError("failed to create context")
}

func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> CGColor {
    CGColor(red: r/255, green: g/255, blue: b/255, alpha: 1)
}

// Background: warm coral gradient
let bg = CGGradient(colorsSpace: colorSpace,
                    colors: [rgb(247, 128, 106), rgb(232, 93, 84)] as CFArray,
                    locations: [0, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: size), end: CGPoint(x: size, y: 0), options: [])

// Rounded square mask (macOS icon convention ~22% corner radius)
let pad: CGFloat = 0
let rect = CGRect(x: pad, y: pad, width: size - 2*pad, height: size - 2*pad)
let radius: CGFloat = size * 0.225
let maskPath = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
ctx.addPath(maskPath)
ctx.clip()

// Subtle warm glow in the upper-left
let glow = CGGradient(colorsSpace: colorSpace,
                      colors: [CGColor(red: 1, green: 1, blue: 1, alpha: 0.22),
                               CGColor(red: 1, green: 1, blue: 1, alpha: 0)] as CFArray,
                      locations: [0, 1])!
ctx.drawRadialGradient(glow, startCenter: CGPoint(x: size*0.28, y: size*0.78), startRadius: 0,
                       endCenter: CGPoint(x: size*0.28, y: size*0.78), endRadius: size*0.7, options: [])

// Cream speech bubble
let bubbleRect = CGRect(x: size*0.12, y: size*0.22, width: size*0.76, height: size*0.56)
let bubbleR: CGFloat = size*0.13
let bubblePath = CGMutablePath()
bubblePath.addRoundedRect(in: bubbleRect, cornerWidth: bubbleR, cornerHeight: bubbleR)
// Tail at bottom-left
let tail = CGMutablePath()
tail.move(to: CGPoint(x: size*0.28, y: size*0.24))
tail.addLine(to: CGPoint(x: size*0.17, y: size*0.10))
tail.addLine(to: CGPoint(x: size*0.44, y: size*0.24))
tail.closeSubpath()
bubblePath.addPath(tail)
ctx.addPath(bubblePath)
ctx.setFillColor(rgb(255, 248, 236))
ctx.fillPath()

// Draw a large black serif "粤" character centered inside the cream bubble.
let glyphCenter = CGPoint(x: size*0.50, y: size*0.515)
let glyphPointSize = size * 0.50
let serifFont = NSFont(name: "Songti SC", size: glyphPointSize)
    ?? NSFont(name: "STSong", size: glyphPointSize)
    ?? NSFont.systemFont(ofSize: glyphPointSize)
let attributes: [NSAttributedString.Key: Any] = [
    .font: serifFont,
    .foregroundColor: NSColor.black,
]
let glyph = NSAttributedString(string: "粤", attributes: attributes)
let glyphSize = glyph.size()
let glyphOrigin = CGPoint(x: glyphCenter.x - glyphSize.width / 2,
                          y: glyphCenter.y - glyphSize.height / 2)
// NSString/NSAttributedString draw in AppKit coordinates (origin bottom-left),
// which matches our CGContext here (no flip applied).
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
glyph.draw(at: glyphOrigin)
NSGraphicsContext.restoreGraphicsState()

// Render image
guard let cgImage = ctx.makeImage() else { fatalError("failed to make image") }
let rep = NSBitmapImageRep(cgImage: cgImage)
rep.size = NSSize(width: size, height: size)
guard let png = rep.representation(using: .png, properties: [:]) else { fatalError("png fail") }
try png.write(to: outDir.appendingPathComponent("AppIcon.png"))
print("wrote \(outDir.appendingPathComponent("AppIcon.png").path)")
