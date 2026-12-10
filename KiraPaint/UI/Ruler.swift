//
//  Ruler.swift
//  KiraPaint
//
//  Paint's pixel rulers along the top and left edge of the workspace. They
//  follow the zoom and scrolling and mark the mouse position.
//

import SwiftUI

struct Ruler: View {
    enum Axis { case horizontal, vertical }

    /// Thickness of a ruler in points.
    static let thickness: CGFloat = 20

    let axis: Axis
    let zoom: Double
    /// How far the workspace is scrolled along this axis, in points.
    let scrollOffset: CGFloat
    /// The picture pixel under the mouse along this axis, if any.
    let marker: Int?

    var body: some View {
        Canvas { context, size in
            let length = axis == .horizontal ? size.width : size.height
            let step = Self.labelStep(zoom: zoom)
            let minorStep = max(step / 5, 1)
            let first = Int((scrollOffset / zoom).rounded(.down)) / minorStep * minorStep
            let last = Int(((scrollOffset + length) / zoom).rounded(.up))

            var ticks = Path()
            for pixel in stride(from: max(first, 0), through: last, by: minorStep) {
                let position = CGFloat(pixel) * zoom - scrollOffset
                let isMajor = pixel % step == 0
                let tick = isMajor ? Self.thickness * 0.6 : Self.thickness * 0.25
                ticks.addPath(line(at: position, length: tick))
                if isMajor {
                    let label = Text("\(pixel)").font(.system(size: 9).monospacedDigit())
                    let resolved = context.resolve(label.foregroundStyle(Theme.textMuted))
                    switch axis {
                    case .horizontal:
                        context.draw(resolved, at: CGPoint(x: position + 2, y: 1), anchor: .topLeading)
                    case .vertical:
                        var rotated = context
                        rotated.translateBy(x: 1, y: position + 2)
                        rotated.rotate(by: .degrees(90))
                        rotated.draw(resolved, at: .zero, anchor: .bottomLeading)
                    }
                }
            }
            context.stroke(ticks, with: .color(Theme.textMuted), lineWidth: 1)

            if let marker {
                let position = (CGFloat(marker) + 0.5) * zoom - scrollOffset
                context.stroke(line(at: position, length: Self.thickness), with: .color(Theme.accent), lineWidth: 1)
            }
        }
        .frame(
            width: axis == .vertical ? Self.thickness : nil,
            height: axis == .horizontal ? Self.thickness : nil
        )
        .background(Theme.bgSurface)
        .clipped()
        .accessibilityHidden(true)
    }

    /// A tick from the inner edge (next to the workspace) outwards.
    private func line(at position: CGFloat, length: CGFloat) -> Path {
        var path = Path()
        switch axis {
        case .horizontal:
            path.move(to: CGPoint(x: position + 0.5, y: Self.thickness))
            path.addLine(to: CGPoint(x: position + 0.5, y: Self.thickness - length))
        case .vertical:
            path.move(to: CGPoint(x: Self.thickness, y: position + 0.5))
            path.addLine(to: CGPoint(x: Self.thickness - length, y: position + 0.5))
        }
        return path
    }

    /// Pixels between two numbered ticks: the smallest "round" step that
    /// leaves at least 50 points between the numbers.
    static func labelStep(zoom: Double) -> Int {
        let steps = [1, 2, 5, 10, 20, 50, 100, 200, 500, 1000, 2000]
        return steps.first { Double($0) * zoom >= 50 } ?? 2000
    }
}
