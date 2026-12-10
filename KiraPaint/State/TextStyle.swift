//
//  TextStyle.swift
//  KiraPaint
//
//  Font and size of the Text tool, chosen in the ribbon's Text bar.
//

nonisolated struct TextStyle: Equatable, Sendable {
    /// Paint's font size list, in points.
    static let pointSizes = [8, 9, 10, 11, 12, 14, 16, 18, 20, 22, 24, 26, 28, 36, 48, 72]

    /// Provisional default; Paint uses Calibri 11, which a Mac usually lacks.
    static let standard = TextStyle(fontFamily: "Arial", pointSize: 12)

    var fontFamily: String
    var pointSize: Int

    /// The size in canvas pixels. Paint measures text at 96 dpi, so one
    /// point is 4/3 pixel.
    var pixelSize: Double { Double(pointSize) * 4 / 3 }
}
