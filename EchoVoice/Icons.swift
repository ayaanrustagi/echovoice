import SwiftUI

/// Hand-translated from the original design's inline SVG paths (viewBox 0 0 24
/// 24 unless noted), so the icons are pixel-faithful to the web app rather than
/// approximated with SF Symbols.
enum EchoIcon {
    /// Water drop — Water tile.
    static func drop() -> Path {
        Path { p in
            p.move(to: CGPoint(x: 12, y: 2))
            p.addCurve(to: CGPoint(x: 5, y: 15.5), control1: CGPoint(x: 12, y: 2), control2: CGPoint(x: 5, y: 11))
            p.addCurve(to: CGPoint(x: 12, y: 23), control1: CGPoint(x: 5, y: 19.6), control2: CGPoint(x: 8.4, y: 23))
            p.addCurve(to: CGPoint(x: 19, y: 15.5), control1: CGPoint(x: 15.6, y: 23), control2: CGPoint(x: 19, y: 19.6))
            p.addCurve(to: CGPoint(x: 12, y: 2), control1: CGPoint(x: 19, y: 11), control2: CGPoint(x: 12, y: 2))
            p.closeSubpath()
        }
    }

    /// Person figure — Bathroom tile.
    static func figure() -> Path {
        Path { p in
            p.addEllipse(in: CGRect(x: 9, y: 2, width: 6, height: 6))
            p.move(to: CGPoint(x: 6, y: 22))
            p.addLine(to: CGPoint(x: 8, y: 10))
            p.addLine(to: CGPoint(x: 16, y: 10))
            p.addLine(to: CGPoint(x: 18, y: 22))
            p.addLine(to: CGPoint(x: 14.5, y: 22))
            p.addLine(to: CGPoint(x: 13.5, y: 14))
            p.addLine(to: CGPoint(x: 10.5, y: 14))
            p.addLine(to: CGPoint(x: 9.5, y: 22))
            p.closeSubpath()
        }
    }

    /// A plain drawn face (stroked): round outline, dot eyes, and a mouth that
    /// bends from a smile at `distress` 0 to a deep frown at 1, with brows that
    /// pinch in over the upper half. Drawn for this app — the Pain tile and the
    /// 1-10 pain choice — and deliberately not a copy of any published scale.
    static func face(distress: CGFloat) -> Path {
        let t = min(max(distress, 0), 1)
        return Path { p in
            p.addEllipse(in: CGRect(x: 2, y: 2, width: 20, height: 20))
            p.addEllipse(in: CGRect(x: 8.1, y: 9.6, width: 1, height: 1))
            p.addEllipse(in: CGRect(x: 14.9, y: 9.6, width: 1, height: 1))
            let mouthY = 14.2 + 3 * t
            p.move(to: CGPoint(x: 7.6, y: mouthY))
            p.addQuadCurve(to: CGPoint(x: 16.4, y: mouthY), control: CGPoint(x: 12, y: mouthY + 4.6 - 9.2 * t))
            // Inner ends lift as the brows pinch: hurting, not angry.
            let pinch = max(0, t - 0.45) / 0.55 * 2.2
            if pinch > 0 {
                p.move(to: CGPoint(x: 6.2, y: 7 + pinch / 2)); p.addLine(to: CGPoint(x: 10, y: 7 - pinch / 2))
                p.move(to: CGPoint(x: 17.8, y: 7 + pinch / 2)); p.addLine(to: CGPoint(x: 14, y: 7 - pinch / 2))
            }
        }
    }

    /// Queasy face (stroked): the same outline with a wavy mouth — Nausea tile.
    static func queasyFace() -> Path {
        Path { p in
            p.addEllipse(in: CGRect(x: 2, y: 2, width: 20, height: 20))
            p.addEllipse(in: CGRect(x: 8.1, y: 8.6, width: 1, height: 1))
            p.addEllipse(in: CGRect(x: 14.9, y: 8.6, width: 1, height: 1))
            p.move(to: CGPoint(x: 6.6, y: 15.4))
            p.addQuadCurve(to: CGPoint(x: 10.2, y: 15.4), control: CGPoint(x: 8.4, y: 12.4))
            p.addQuadCurve(to: CGPoint(x: 13.8, y: 15.4), control: CGPoint(x: 12, y: 18.4))
            p.addQuadCurve(to: CGPoint(x: 17.4, y: 15.4), control: CGPoint(x: 15.6, y: 12.4))
        }
    }

    /// Spiral (stroked) — Dizzy tile.
    static func spiral() -> Path {
        Path { p in
            let turns = 2.4, steps = 72
            for step in 0...steps {
                let f = Double(step) / Double(steps)
                let angle = f * turns * 2 * .pi
                let point = CGPoint(x: 12 + 10 * f * cos(angle), y: 12 + 10 * f * sin(angle))
                if step == 0 { p.move(to: point) } else { p.addLine(to: point) }
            }
        }
    }

    /// Heart — I Love You tile.
    static func heart() -> Path {
        Path { p in
            p.move(to: CGPoint(x: 12, y: 21))
            p.addCurve(to: CGPoint(x: 3, y: 8.8), control1: CGPoint(x: 12, y: 21), control2: CGPoint(x: 3, y: 14.8))
            p.addCurve(to: CGPoint(x: 8.5, y: 3.2), control1: CGPoint(x: 3, y: 5.6), control2: CGPoint(x: 5.5, y: 3.2))
            p.addCurve(to: CGPoint(x: 12, y: 5.1), control1: CGPoint(x: 10.1, y: 3.2), control2: CGPoint(x: 11.4, y: 4))
            p.addCurve(to: CGPoint(x: 15.5, y: 3.2), control1: CGPoint(x: 12.6, y: 4), control2: CGPoint(x: 13.9, y: 3.2))
            p.addCurve(to: CGPoint(x: 21, y: 8.8), control1: CGPoint(x: 18.5, y: 3.2), control2: CGPoint(x: 21, y: 5.6))
            p.addCurve(to: CGPoint(x: 12, y: 21), control1: CGPoint(x: 21, y: 14.8), control2: CGPoint(x: 12, y: 21))
            p.closeSubpath()
        }
    }

    /// TV — TV tile.
    static func tv() -> Path {
        Path { p in
            p.addRoundedRect(in: CGRect(x: 2, y: 4, width: 20, height: 13), cornerSize: CGSize(width: 3, height: 3))
            p.addRoundedRect(in: CGRect(x: 9, y: 19, width: 6, height: 2.4), cornerSize: CGSize(width: 1.2, height: 1.2))
        }
    }

    /// Snowflake (three crossing lines, stroked) — Cold tile.
    static func snowflake() -> Path {
        Path { p in
            p.move(to: CGPoint(x: 12, y: 2)); p.addLine(to: CGPoint(x: 12, y: 22))
            p.move(to: CGPoint(x: 4, y: 7)); p.addLine(to: CGPoint(x: 20, y: 17))
            p.move(to: CGPoint(x: 20, y: 7)); p.addLine(to: CGPoint(x: 4, y: 17))
        }
    }

    /// Cross (stroked) — No tile.
    static func xmark() -> Path {
        Path { p in
            p.move(to: CGPoint(x: 6, y: 6)); p.addLine(to: CGPoint(x: 18, y: 18))
            p.move(to: CGPoint(x: 18, y: 6)); p.addLine(to: CGPoint(x: 6, y: 18))
        }
    }

    /// Folded blanket (stroked) — Blanket tile. An outline with the top-left
    /// corner turned down, which reads as folded fabric; stacked bars read as a
    /// sandwich instead.
    static func blanket() -> Path {
        Path { p in
            p.addRoundedRect(in: CGRect(x: 3.5, y: 5, width: 17, height: 14), cornerSize: CGSize(width: 2.5, height: 2.5))
            // Turned-down corner
            p.move(to: CGPoint(x: 3.5, y: 11))
            p.addLine(to: CGPoint(x: 10, y: 11))
            p.addLine(to: CGPoint(x: 10, y: 5))
        }
    }

    /// Upward arrow (stroked) — Sit Me Up tile.
    static func arrowUp() -> Path {
        Path { p in
            p.move(to: CGPoint(x: 12, y: 21)); p.addLine(to: CGPoint(x: 12, y: 4))
            p.move(to: CGPoint(x: 5, y: 11)); p.addLine(to: CGPoint(x: 12, y: 4))
            p.addLine(to: CGPoint(x: 19, y: 11))
        }
    }

    /// Musical note — Music tile.
    static func note() -> Path {
        Path { p in
            p.addEllipse(in: CGRect(x: 4, y: 15.5, width: 6, height: 5))
            p.addEllipse(in: CGRect(x: 14, y: 13.5, width: 6, height: 5))
            // Stems + the bar joining them
            p.move(to: CGPoint(x: 10, y: 18))
            p.addLine(to: CGPoint(x: 10, y: 6))
            p.addLine(to: CGPoint(x: 20, y: 4))
            p.addLine(to: CGPoint(x: 20, y: 16))
            p.closeSubpath()
        }
    }

    /// Speaker + sound waves (stroked accent) — "Speaking…" toast, tab icon.
    static func speaker() -> (fill: Path, stroke: Path) {
        let fill = Path { p in
            p.move(to: CGPoint(x: 4, y: 9)); p.addLine(to: CGPoint(x: 4, y: 15))
            p.addLine(to: CGPoint(x: 8, y: 15)); p.addLine(to: CGPoint(x: 14, y: 20))
            p.addLine(to: CGPoint(x: 14, y: 4)); p.addLine(to: CGPoint(x: 8, y: 9))
            p.closeSubpath()
        }
        let stroke = Path { p in
            p.move(to: CGPoint(x: 17, y: 9))
            p.addCurve(to: CGPoint(x: 17, y: 15), control1: CGPoint(x: 18.5, y: 10.5), control2: CGPoint(x: 18.5, y: 13.5))
        }
        return (fill, stroke)
    }

    /// Exclamation-in-circle — HELP button.
    static func exclaim() -> Path {
        Path { p in
            p.addRoundedRect(in: CGRect(x: 10.4, y: 6, width: 3.2, height: 8), cornerSize: CGSize(width: 1.6, height: 1.6))
            p.addEllipse(in: CGRect(x: 10.2, y: 15.7, width: 3.6, height: 3.6))
        }
    }

    /// Checkmark — "I'm Okay" button, dashboard status dot.
    static func check() -> Path {
        Path { p in
            p.move(to: CGPoint(x: 4, y: 12.5))
            p.addLine(to: CGPoint(x: 9.5, y: 18))
            p.addLine(to: CGPoint(x: 20, y: 5))
        }
    }
}

/// A shape helper that scales 24x24 SVG vector paths into any frame rect dead-center.
struct VectorIconShape: Shape {
    let rawPath: Path

    func path(in rect: CGRect) -> Path {
        let scaleX = rect.width / 24.0
        let scaleY = rect.height / 24.0
        return rawPath.applying(CGAffineTransform(scaleX: scaleX, y: scaleY))
    }
}

/// A phrase-tile icon glyph: fill-based icons use `fillPath`, stroke-based
/// icons (Pain, Cold, TV screen accent) use `strokePath`. Matches the mixed
/// fill/stroke styling of the original SVGs exactly.
struct PhraseGlyph: View {
    let symbol: Phrase.Symbol
    let color: Color

    var body: some View {
        ZStack {
            switch symbol {
            case .water:
                VectorIconShape(rawPath: EchoIcon.drop()).fill(color)
            case .bathroom:
                VectorIconShape(rawPath: EchoIcon.figure()).fill(color)
            case .pain:
                VectorIconShape(rawPath: EchoIcon.face(distress: 0.9)).stroke(color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
            case .nausea:
                VectorIconShape(rawPath: EchoIcon.queasyFace()).stroke(color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
            case .dizzy:
                VectorIconShape(rawPath: EchoIcon.spiral()).stroke(color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
            case .reposition:
                artwork("SymbolReposition")
            case .suction:
                artwork("SymbolSuction")
            case .love:
                VectorIconShape(rawPath: EchoIcon.heart()).fill(color)
            case .tv:
                VectorIconShape(rawPath: EchoIcon.tv()).fill(color)
            case .cold:
                VectorIconShape(rawPath: EchoIcon.snowflake()).stroke(color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            case .yes:
                VectorIconShape(rawPath: EchoIcon.check()).stroke(color, style: StrokeStyle(lineWidth: 2.8, lineCap: .round, lineJoin: .round))
            case .no:
                VectorIconShape(rawPath: EchoIcon.xmark()).stroke(color, style: StrokeStyle(lineWidth: 2.8, lineCap: .round))
            case .blanket:
                VectorIconShape(rawPath: EchoIcon.blanket()).stroke(color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
            case .sitUp:
                VectorIconShape(rawPath: EchoIcon.arrowUp()).stroke(color, style: StrokeStyle(lineWidth: 2.6, lineCap: .round, lineJoin: .round))
            case .music:
                VectorIconShape(rawPath: EchoIcon.note()).fill(color)
            case .custom:
                let (fill, stroke) = EchoIcon.speaker()
                ZStack {
                    VectorIconShape(rawPath: fill).fill(color)
                    VectorIconShape(rawPath: stroke).stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                }
            default:
                if let systemImage = symbol.systemImage {
                    Image(systemName: systemImage)
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(color)
                        .accessibilityHidden(true)
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(width: 22, height: 22)
    }

    /// Template artwork from the asset catalog, so it takes the tile's colour.
    /// Drawn a little larger than the line icons: these show a whole scene.
    private func artwork(_ name: String) -> some View {
        Image(name)
            .resizable()
            .scaledToFit()
            .foregroundStyle(color)
            .scaleEffect(1.3)
            .accessibilityHidden(true)
    }
}
