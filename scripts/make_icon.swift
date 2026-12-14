import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon.png"
let size = 1024
let cs = CGColorSpaceCreateDeviceRGB()
guard let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                          space: cs, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { exit(1) }

func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(red: r, green: g, blue: b, alpha: a)
}

// Nền chàm -> xanh ngọc
let bg = [rgb(0.20, 0.18, 0.62), rgb(0.12, 0.62, 0.80)] as CFArray
let grad = CGGradient(colorsSpace: cs, colors: bg, locations: [0, 1])!
ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: 1024), end: CGPoint(x: 1024, y: 0), options: [])

// Bóng mờ dưới cuốn sách
ctx.setFillColor(rgb(0, 0, 0, 0.18))
ctx.fillEllipse(in: CGRect(x: 200, y: 190, width: 624, height: 90))

// Hai trang sách mở (gốc toạ độ ở dưới-trái)
func page(_ pts: [CGPoint], _ c: CGColor) {
    ctx.setFillColor(c)
    ctx.move(to: pts[0])
    for p in pts.dropFirst() { ctx.addLine(to: p) }
    ctx.closePath()
    ctx.fillPath()
}
page([CGPoint(x: 512, y: 250), CGPoint(x: 180, y: 300), CGPoint(x: 180, y: 720), CGPoint(x: 512, y: 680)], rgb(1, 1, 1))
page([CGPoint(x: 512, y: 250), CGPoint(x: 844, y: 300), CGPoint(x: 844, y: 720), CGPoint(x: 512, y: 680)], rgb(0.93, 0.95, 1))

// Gáy sách
ctx.setStrokeColor(rgb(0.20, 0.18, 0.62, 0.35))
ctx.setLineWidth(10)
ctx.move(to: CGPoint(x: 512, y: 255)); ctx.addLine(to: CGPoint(x: 512, y: 675)); ctx.strokePath()

// Các dòng chữ trên trang
ctx.setStrokeColor(rgb(0.20, 0.18, 0.62, 0.25))
ctx.setLineWidth(18)
ctx.setLineCap(.round)
for i in 0..<4 {
    let y = CGFloat(380 + i * 75)
    ctx.move(to: CGPoint(x: 240, y: y + 6)); ctx.addLine(to: CGPoint(x: 450, y: y - 18)); ctx.strokePath()
}
for i in 0..<2 {
    let y = CGFloat(530 + i * 75)
    ctx.move(to: CGPoint(x: 574, y: y - 18)); ctx.addLine(to: CGPoint(x: 784, y: y + 6)); ctx.strokePath()
}

// Huy hiệu tích xanh lá
ctx.setFillColor(rgb(0.18, 0.80, 0.45))
ctx.fillEllipse(in: CGRect(x: 600, y: 290, width: 210, height: 210))
ctx.setStrokeColor(rgb(1, 1, 1))
ctx.setLineWidth(30)
ctx.setLineCap(.round)
ctx.setLineJoin(.round)
ctx.move(to: CGPoint(x: 650, y: 398))
ctx.addLine(to: CGPoint(x: 692, y: 352))
ctx.addLine(to: CGPoint(x: 762, y: 440))
ctx.strokePath()

// Ngôi sao vàng
func star(cx: CGFloat, cy: CGFloat, r: CGFloat) {
    ctx.setFillColor(rgb(1, 0.82, 0.25))
    for i in 0..<10 {
        let a = CGFloat(i) * .pi / 5 + .pi / 2
        let rr = i % 2 == 0 ? r : r * 0.45
        let p = CGPoint(x: cx + cos(a) * rr, y: cy + sin(a) * rr)
        if i == 0 { ctx.move(to: p) } else { ctx.addLine(to: p) }
    }
    ctx.closePath()
    ctx.fillPath()
}
star(cx: 512, cy: 840, r: 95)

guard let img = ctx.makeImage(),
      let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: out) as CFURL,
                                                 UTType.png.identifier as CFString, 1, nil) else { exit(1) }
CGImageDestinationAddImage(dest, img, nil)
CGImageDestinationFinalize(dest)
print("Icon saved to \(out)")
