// Deterministic rasterizer for the approved SVG's paths/rect/ellipses.
// Uses macOS CoreGraphics; no browser, network or modification of the source.
import Foundation
import CoreGraphics
import ImageIO

enum RenderError: Error { case unsupported(String) }
func color(_ hex: String) -> CGColor {
  let n = UInt64(hex.replacingOccurrences(of: "#", with: ""), radix: 16)!
  return CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [CGFloat((n >> 16) & 255) / 255, CGFloat((n >> 8) & 255) / 255, CGFloat(n & 255) / 255, 1])!
}
func path(_ source: String) throws -> CGPath {
  let expression = try NSRegularExpression(pattern: "[a-zA-Z]|[-+]?(?:[0-9]*\\.)?[0-9]+(?:[eE][-+]?[0-9]+)?")
  let ns = source as NSString
  let tokens = expression.matches(in: source, range: NSRange(location: 0, length: ns.length)).map { ns.substring(with: $0.range) }
  var i = 0, command = "", point = CGPoint.zero, start = CGPoint.zero
  var lastCubicControl: CGPoint?
  let result = CGMutablePath()
  func number() throws -> CGFloat {
    guard i < tokens.count, let value = Double(tokens[i]) else { throw RenderError.unsupported("Invalid path number") }
    i += 1
    return CGFloat(value)
  }
  func pair(_ relative: Bool) throws -> CGPoint {
    let x = try number(), y = try number()
    return CGPoint(x: x + (relative ? point.x : 0), y: y + (relative ? point.y : 0))
  }
  while i < tokens.count {
    if tokens[i].first!.isLetter { command = tokens[i]; i += 1 }
    let relative = command == command.lowercased()
    if command.uppercased() != "C" && command.uppercased() != "S" { lastCubicControl = nil }
    switch command.uppercased() {
    case "M": point = try pair(relative); result.move(to: point); start = point; command = relative ? "l" : "L"
    case "L": point = try pair(relative); result.addLine(to: point)
    case "H": let x = try number(); point.x = x + (relative ? point.x : 0); result.addLine(to: point)
    case "V": let y = try number(); point.y = y + (relative ? point.y : 0); result.addLine(to: point)
    case "C":
      let a = try pair(relative), b = try pair(relative), end = try pair(relative)
      result.addCurve(to: end, control1: a, control2: b); point = end; lastCubicControl = b
    case "S":
      let a = lastCubicControl.map { CGPoint(x: 2*point.x-$0.x, y: 2*point.y-$0.y) } ?? point
      let b = try pair(relative), end = try pair(relative)
      result.addCurve(to: end, control1: a, control2: b); point = end; lastCubicControl = b
    case "Q":
      let a = try pair(relative), end = try pair(relative)
      result.addQuadCurve(to: end, control: a); point = end
    case "Z": result.closeSubpath(); point = start; command = ""
    default: throw RenderError.unsupported("SVG command \(command)")
    }
  }
  return result
}
class Brand: NSObject, XMLParserDelegate {
  var shapes: [(CGPath, CGColor)] = []
  var failure: Error?
  func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?, attributes a: [String: String]) {
    func n(_ key: String) -> CGFloat { CGFloat(Double(a[key] ?? "0") ?? 0) }
    do {
      let shape: CGPath
      switch name {
      case "svg": return
      case "path": shape = try path(a["d"]!)
      case "rect": shape = CGPath(roundedRect: CGRect(x: n("x"), y: n("y"), width: n("width"), height: n("height")), cornerWidth: n("rx"), cornerHeight: n("rx"), transform: nil)
      case "ellipse": shape = CGPath(ellipseIn: CGRect(x: n("cx")-n("rx"), y: n("cy")-n("ry"), width: n("rx")*2, height: n("ry")*2), transform: nil)
      default: throw RenderError.unsupported("SVG element \(name)")
      }
      guard let fill = a["fill"], fill.count == 7 else { throw RenderError.unsupported("SVG fill") }
      shapes.append((shape, color(fill)))
    } catch { failure = error; parser.abortParsing() }
  }
}
let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let source = root.appendingPathComponent("assets/brand/penguin-mark-proposal.svg")
let brand = Brand(), parser = XMLParser(data: try Data(contentsOf: source))
parser.delegate = brand
guard parser.parse(), brand.failure == nil, brand.shapes.count == 6 else { fatalError("Approved SVG could not be parsed: \(String(describing: brand.failure)); refusing to replace icons") }
let folder = root.appendingPathComponent("ios/Runner/Assets.xcassets/AppIcon.appiconset")
let entries = try FileManager.default.contentsOfDirectory(atPath: folder.path).filter { $0.hasSuffix(".png") }
let pattern = try NSRegularExpression(pattern: "Icon-App-([0-9.]+)x[0-9.]+@([0-9])x\\.png")
for file in entries {
  let ns = file as NSString
  guard let m = pattern.firstMatch(in: file, range: NSRange(location: 0, length: ns.length)) else { fatalError("Unknown icon filename") }
  let size = Int(Double(ns.substring(with: m.range(at: 1)))! * Double(ns.substring(with: m.range(at: 2)))!)
  let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
  context.setFillColor(color("#163633")); context.fill(CGRect(x: 0, y: 0, width: size, height: size))
  context.translateBy(x: 0, y: CGFloat(size))
  context.scaleBy(x: CGFloat(size)/1024, y: -CGFloat(size)/1024)
  for (shape, fill) in brand.shapes { context.setFillColor(fill); context.addPath(shape); context.fillPath() }
  let destination = CGImageDestinationCreateWithURL(folder.appendingPathComponent(file) as CFURL, "public.png" as CFString, 1, nil)!
  CGImageDestinationAddImage(destination, context.makeImage()!, nil)
  guard CGImageDestinationFinalize(destination) else { fatalError("PNG export failed") }
}
print("Generated \(entries.count) opaque iOS icons from unchanged approved SVG.")
