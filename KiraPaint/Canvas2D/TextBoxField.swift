//
//  TextBoxField.swift
//  KiraPaint
//
//  The typing field of an open text box. Its own letters are invisible: the
//  canvas shows the text pixel-exact on the preview overlay (architecture
//  invariant 4), so this view only provides keyboard input (including
//  accents), the cursor, the selection and line wrapping.
//

import AppKit

final class TextBoxField: NSTextView {
    /// Called after every change of the text.
    var onChange: (() -> Void)?
    /// Called when Esc is pressed.
    var onEscape: (() -> Void)?

    /// A field filling `box` (canvas pixels); it wraps at the box width and
    /// grows downwards when the text needs more room.
    init(box: PixelRect) {
        let frame = NSRect(x: box.x, y: box.y, width: box.width, height: box.height)
        // TextKit 1, so the wrapped lines can be read from the layout manager.
        let storage = NSTextStorage()
        let layoutManager = NSLayoutManager()
        storage.addLayoutManager(layoutManager)
        let container = NSTextContainer(size: NSSize(width: frame.width, height: .greatestFiniteMagnitude))
        container.lineFragmentPadding = 0
        container.widthTracksTextView = true
        layoutManager.addTextContainer(container)
        super.init(frame: frame, textContainer: container)

        textContainerInset = .zero
        drawsBackground = false
        isRichText = false
        importsGraphics = false
        allowsUndo = false
        isAutomaticQuoteSubstitutionEnabled = false
        isAutomaticDashSubstitutionEnabled = false
        isAutomaticTextReplacementEnabled = false
        isAutomaticSpellingCorrectionEnabled = false
        isContinuousSpellCheckingEnabled = false
        isHorizontallyResizable = false
        isVerticallyResizable = true
        minSize = frame.size
        maxSize = NSSize(width: frame.width, height: .greatestFiniteMagnitude)
    }

    required init?(coder: NSCoder) {
        fatalError("TextBoxField is created in code only")
    }

    override init(frame frameRect: NSRect, textContainer container: NSTextContainer?) {
        super.init(frame: frameRect, textContainer: container)
    }

    /// Sets the font and line height of the whole text and the cursor color.
    /// The letters themselves stay clear (see the type comment).
    func apply(font: NSFont, lineHeight: Int, cursorColor: NSColor) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = CGFloat(lineHeight)
        paragraph.maximumLineHeight = CGFloat(lineHeight)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor.clear,
            .paragraphStyle: paragraph
        ]
        typingAttributes = attributes
        if let textStorage, textStorage.length > 0 {
            textStorage.setAttributes(attributes, range: NSRange(location: 0, length: textStorage.length))
        }
        insertionPointColor = cursorColor
        sizeToFit()
    }

    /// The text as it is wrapped in the field, one entry per line, without
    /// line breaks.
    var displayedLines: [String] {
        guard let layoutManager, let textContainer, let textStorage else { return [] }
        layoutManager.ensureLayout(for: textContainer)
        let text = textStorage.string as NSString
        var lines: [String] = []
        let glyphs = layoutManager.glyphRange(for: textContainer)
        layoutManager.enumerateLineFragments(forGlyphRange: glyphs) { _, _, _, lineGlyphs, _ in
            let characters = layoutManager.characterRange(forGlyphRange: lineGlyphs, actualGlyphRange: nil)
            lines.append(text.substring(with: characters).trimmingCharacters(in: .newlines))
        }
        return lines
    }

    override func didChangeText() {
        super.didChangeText()
        onChange?()
    }

    /// Esc normally offers word completion; here it ends the text box.
    override func cancelOperation(_ sender: Any?) {
        onEscape?()
    }
}
