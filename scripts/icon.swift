import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

// swift scripts/icon.swift build/AppIcon.iconset Resources/MenuIcon.png
let folder = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
let space = CGColorSpace(name: CGColorSpace.sRGB)!
func color(_ hex: Int, _ opacity: CGFloat = 1) -> CGColor {
    let rgb = [16, 8, 0].map { CGFloat((hex >> $0) & 255) / 255 }
    return CGColor(colorSpace: space, components: rgb + [opacity])!
}

func render(_ pixels: Int, to url: URL, menu: Bool = false) throws {
    let context = CGContext(data: nil, width: pixels, height: pixels, bitsPerComponent: 8,
        bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let scale = CGFloat(pixels) / 1024
    context.scaleBy(x: scale, y: scale)
    let margin: CGFloat = menu ? 32 : 100
    let box = CGRect(x: margin, y: margin, width: 1024-2*margin, height: 1024-2*margin)
    let shape = CGPath(roundedRect: box, cornerWidth: 191, cornerHeight: 191, transform: nil)
    context.saveGState()
    if !menu {
        context.setShadow(offset: CGSize(width: 0, height: -14*scale), blur: 20*scale, color: color(0x041f21, 0.26))
    }
    context.addPath(shape)
    context.setFillColor(color(menu ? 0 : 0x124441))
    context.fillPath()
    context.restoreGState()
    if !menu {
        context.addPath(shape)
        context.clip()
        let jade = CGGradient(colorsSpace: space, colors: [color(0x468e80),color(0x1e625d),color(0x0d3b40)] as CFArray,
                              locations: [0,0.48,1])!
        context.drawLinearGradient(jade, start: CGPoint(x: 278, y: 924), end: CGPoint(x: 746, y: 100),
            options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        context.addPath(shape)
        context.setStrokeColor(color(0xe3f9db,0.26))
        context.setLineWidth(10)
        context.strokePath()
    }
    let small = menu || pixels <= 32
    let face = small ? "PingFangSC-Semibold" : "STSongti-SC-Black"
    let font = CTFontCreateWithName(face as CFString, 1000, nil)
    var char = "诗".utf16.first!
    var glyph: CGGlyph = 0
    precondition(CTFontGetGlyphsForCharacters(font, &char, &glyph, 1))
    let path = CTFontCreatePathForGlyph(font, glyph, nil)!
    let b = path.boundingBoxOfPath
    let factor = (menu ? 780 : (small ? 642 : 592)) / max(b.width, b.height)
    context.translateBy(x: 512, y: 512)
    context.scaleBy(x: factor, y: factor)
    context.translateBy(x: -b.midX, y: -b.midY)
    if menu { context.setBlendMode(.clear) }
    else if !small { context.setShadow(offset: CGSize(width: 0, height: -5*scale), blur: 6*scale, color: color(0x0c2822,0.4)) }
    context.addPath(path)
    context.setFillColor(color(0xfff3d8))
    context.fillPath()
    let output = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(output, context.makeImage()!, nil)
    precondition(CGImageDestinationFinalize(output))
}
for side in [16, 32, 128, 256, 512] {
    for scale in [1,2] {
        let name = "icon_\(side)x\(side)" + (scale == 1 ? "" : "@2x") + ".png"
        try render(side*scale, to: folder.appendingPathComponent(name))
    }
}
try render(32, to: URL(fileURLWithPath: CommandLine.arguments[2]), menu: true)
