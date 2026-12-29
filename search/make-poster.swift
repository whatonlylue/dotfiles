// Draws the Search new-tab poster: swift make-poster.swift
// Writes poster-dark.svg and poster-light.svg next to this file.
//
// Search scales the picture to fill the window and crops what is left over,
// so the canvas is square and everything that matters sits in the middle
// 1440 x 1440 ("core"), which survives both wide and tall windows. Only
// rules and crosshairs run out to the edges. The centre stays empty for the
// address field. Letters are drawn as shapes, so no font is needed to show it.
import AppKit

let side = 2560.0
let left = 640.0, right = 1920.0, top = 640.0, bottom = 1920.0
let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent()

struct Paper { let name, paper, rule, ink, dim, big: String }
let papers = [
  Paper(name: "dark", paper: "#282828", rule: "#3a3837", ink: "#cdc5b6", dim: "#77706b", big: "#4d4a48"),
  Paper(name: "light", paper: "#f2efe0", rule: "#dcd6c7", ink: "#3b3837", dim: "#8c847d", big: "#cbc5b9"),
]
let signal = "#d4f03c", signalInk = "#222222"

func f(_ v: Double) -> String { String(format: "%g", (v * 10).rounded() / 10) }
func box(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ c: String) -> String {
  "<rect x=\"\(f(x))\" y=\"\(f(y))\" width=\"\(f(w))\" height=\"\(f(h))\" fill=\"\(c)\"/>\n"
}
func cross(_ x: Double, _ y: Double, _ c: String) -> String {
  box(x - 16, y - 1, 32, 2, c) + box(x - 1, y - 16, 2, 32, c)
}

/// Text as one path. x is its left edge (or right, when `flush`), y its baseline.
func text(_ s: String, _ x: Double, _ y: Double, _ fontName: String, _ size: Double, _ c: String,
          kern: Double = 0, flush: Bool = false) -> String {
  guard let font = NSFont(name: fontName, size: size) else { fatalError("missing font \(fontName)") }
  let line = CTLineCreateWithAttributedString(NSAttributedString(string: s,
    attributes: [.font: font, .kern: kern, .ligature: 0]))
  let width = CTLineGetTypographicBounds(line, nil, nil, nil)
  let start = flush ? x - width : x
  var d = ""
  for run in CTLineGetGlyphRuns(line) as! [CTRun] {
    let n = CTRunGetGlyphCount(run)
    var glyphs = [CGGlyph](repeating: 0, count: n), spots = [CGPoint](repeating: .zero, count: n)
    CTRunGetGlyphs(run, CFRange(), &glyphs); CTRunGetPositions(run, CFRange(), &spots)
    for i in 0..<n {
      guard let path = CTFontCreatePathForGlyph(font, glyphs[i], nil) else { continue }
      func p(_ q: CGPoint) -> String { "\(f(start + spots[i].x + q.x)) \(f(y - q.y))" }
      path.applyWithBlock { e in
        let q = e.pointee.points
        switch e.pointee.type {
        case .moveToPoint: d += "M\(p(q[0]))"
        case .addLineToPoint: d += "L\(p(q[0]))"
        case .addQuadCurveToPoint: d += "Q\(p(q[0])) \(p(q[1]))"
        case .addCurveToPoint: d += "C\(p(q[0])) \(p(q[1])) \(p(q[2]))"
        case .closeSubpath: d += "Z"
        @unknown default: break
        }
      }
    }
  }
  return "<path d=\"\(d)\" fill=\"\(c)\"/>\n"
}

let mono = "FiraCodeNFM-Reg", monoBold = "FiraCodeNFM-Bold"

for p in papers {
  var s = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"2560\" height=\"2560\" viewBox=\"0 0 2560 2560\">\n"
  s += box(0, 0, side, side, p.paper)

  // Rules to the edges, crosshairs on a grid
  s += box(0, 1500, side, 2, p.rule) + box(right, 0, 2, side, p.rule)
  for x in [213.0, left, 1280, right, 2347] { for y in [213.0, top, bottom, 2347] { s += cross(x, y, p.dim) } }

  // Labels
  s += text("SPACE / 01", left + 34, top + 58, monoBold, 26, p.ink)
  s += text("PAPER + INK", left + 34, top + 94, mono, 22, p.dim)
  s += text("N 00.000", right - 34, top + 58, mono, 22, p.dim, flush: true)
  s += text("E 00.000", right - 34, top + 92, mono, 22, p.dim, flush: true)
  s += text("R 01", right - 34, top + 126, mono, 22, p.dim, flush: true)

  // Oversized number, bottom left of the core
  s += text("01", left + 24, 1880, "HelveticaNeue-CondensedBlack", 440, p.big, kern: -14)

  // Signal block
  s += box(1180, 1812, right - 1180, 68, signal)
  s += text("SIGNAL //", 1204, 1857, monoBold, 32, signalInk)
  s += text("SEARCH", right - 24, 1857, monoBold, 32, signalInk, flush: true)

  // Dot matrix
  for r in 0..<5 { for c in 0..<9 {
    let on = (r * 7 + c * 5 + r * c) % 4 == 0, size = on ? 12.0 : 5.0, inset = (12 - size) / 2
    s += box(1180 + Double(c) * 32 + inset, 1566 + Double(r) * 32 + inset, size, size,
             r == 2 && c == 6 ? signal : on ? p.dim : p.rule)
  } }

  // Barcode
  var x = 1604.0
  for (i, b) in [3, 1, 2, 1, 4, 1, 1, 3, 2, 1, 1, 4, 2, 1, 3, 1, 2, 2, 1, 4, 1, 3, 1, 2].enumerated() {
    let w = Double(b) * 3.4
    s += box(x, 1566, w, 62, p.dim)
    x += w + Double(i % 3 + 1) * 3
  }

  s += "</svg>\n"
  let out = folder.appendingPathComponent("poster-\(p.name).svg")
  try! s.write(to: out, atomically: true, encoding: .utf8)
  print(out.path)
}
