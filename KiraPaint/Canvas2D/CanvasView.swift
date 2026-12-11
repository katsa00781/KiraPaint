//
//  CanvasView.swift
//  KiraPaint
//
//  The AppKit canvas: separates left/right mouse buttons, handles the Ctrl
//  shortcuts and draws the bitmap. It never writes pixels itself.
//

import AppKit
import SwiftUI

final class CanvasView: NSView {
    private let document: DocumentState
    private let model: CanvasModel
    private var bitmap: Bitmap { model.bitmap }

    /// The tool of the stroke in progress; `nil` between strokes.
    private var activeTool: (any Tool)?
    private var activeUsesColor2 = false
    /// An unfinished multi-stroke tool (the curve) waiting for its next
    /// press, and the tool kind it was made for; `nil` otherwise.
    private var pendingTool: (any Tool)?
    private var pendingKind: ToolKind?

    /// The tool whose preview is shown: the stroke in progress, or else the
    /// unfinished multi-stroke tool.
    private var previewTool: (any Tool)? { activeTool ?? pendingTool }

    /// Transparent layer for tool previews (architecture invariant 4); it is
    /// shown above the picture only while a preview stroke is in progress.
    private var overlay: Bitmap?
    /// The overlay area drawn by the last preview, cleared before the next one.
    private var previewRect: PixelRect?
    /// The typing field of an open text box; `nil` otherwise.
    private var textField: TextBoxField?
    /// Watches Ctrl+scroll and trackpad pinches in this window (zoom).
    private var zoomMonitor: Any?
    /// Ctrl+scroll of a trackpad arrives in small steps; they add up here.
    private var zoomScrollAmount: CGFloat = 0

    /// View ▸ Gridlines; the lines show only from `gridlinesMinimumZoom`.
    var showsGridlines = false {
        didSet { if showsGridlines != oldValue { needsDisplay = true } }
    }
    /// Gridlines are shown from 400 % (provisional).
    static let gridlinesMinimumZoom: CGFloat = 4

    init(document: DocumentState, model: CanvasModel) {
        self.document = document
        self.model = model
        super.init(frame: NSRect(x: 0, y: 0, width: model.width, height: model.height))
        model.commandHandler = { [weak self] command in self?.perform(command) }
    }

    required init?(coder: NSCoder) {
        fatalError("CanvasView is created in code only")
    }

    // Top-left origin, so view coordinates match the bitmap rows.
    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }
    override var intrinsicContentSize: NSSize {
        NSSize(width: model.width, height: model.height)
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    // MARK: - Zoom
    // The frame is the zoomed size (set by SwiftUI); the bounds always stay
    // the picture size in pixels. So drawing, mouse positions, the text box
    // and the frames all work in picture pixels at any zoom.

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        syncBoundsToPicture()
    }

    /// Keeps the bounds at the picture size, e.g. after undoing a resize.
    func syncBoundsToPicture() {
        let size = NSSize(width: bitmap.width, height: bitmap.height)
        if bounds.size != size { setBoundsSize(size) }
        needsDisplay = true
    }

    /// Screen points per picture pixel.
    private var zoomScale: CGFloat {
        bounds.width > 0 ? frame.width / bounds.width : 1
    }

    // MARK: - Mouse position (status bar)

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        for area in trackingAreas { removeTrackingArea(area) }
        addTrackingArea(NSTrackingArea(
            rect: .zero,
            options: [.mouseMoved, .mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect],
            owner: self
        ))
    }

    override func mouseMoved(with event: NSEvent) { showCursorPosition(of: event) }
    override func mouseExited(with event: NSEvent) { setCursorPoint(nil) }

    /// Tells the status bar which picture pixel is under the mouse.
    private func showCursorPosition(of event: NSEvent) {
        let point = pixelPoint(of: event)
        let inside = (0..<bitmap.width).contains(point.x) && (0..<bitmap.height).contains(point.y)
        setCursorPoint(inside ? point : nil)
    }

    private func setCursorPoint(_ point: PixelPoint?) {
        if model.cursorPoint != point { model.cursorPoint = point }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        installCloseGuard()
        if let zoomMonitor {
            NSEvent.removeMonitor(zoomMonitor)
            self.zoomMonitor = nil
        }
        guard window != nil else { return }
        // A monitor, so Ctrl+scroll and pinch also zoom over the grey
        // workspace around the picture, as in Paint.
        zoomMonitor = NSEvent.addLocalMonitorForEvents(matching: [.scrollWheel, .magnify]) { [weak self] event in
            guard let self, event.window === self.window else { return event }
            return self.handleZoomEvent(event) ? nil : event
        }
    }

    /// Ctrl+scroll steps through the zoom levels; a pinch zooms smoothly.
    /// Returns `true` if the event was used.
    private func handleZoomEvent(_ event: NSEvent) -> Bool {
        switch event.type {
        case .magnify:
            document.zoom = Zoom.clamped(document.zoom * (1 + event.magnification))
            return true
        case .scrollWheel where event.modifierFlags.contains(.control):
            if event.phase == .began { zoomScrollAmount = 0 }
            // A mouse wheel click is one step; a trackpad needs a longer swipe.
            zoomScrollAmount += event.hasPreciseScrollingDeltas ? event.scrollingDeltaY / 30 : event.scrollingDeltaY
            if zoomScrollAmount >= 1 {
                document.zoom = Zoom.zoomedIn(from: document.zoom)
                zoomScrollAmount = 0
            } else if zoomScrollAmount <= -1 {
                document.zoom = Zoom.zoomedOut(from: document.zoom)
                zoomScrollAmount = 0
            }
            return true
        default:
            return false
        }
    }

    // MARK: - Drawing

    override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext,
              let image = bitmap.makeImage()
        else { return }
        context.saveGState()
        context.interpolationQuality = .none
        // The view is flipped, but CGContext.draw expects a bottom-left origin.
        let picture = CGRect(x: 0, y: 0, width: bitmap.width, height: bitmap.height)
        context.translateBy(x: 0, y: picture.height)
        context.scaleBy(x: 1, y: -1)
        context.draw(image, in: picture)
        if previewRect != nil, let preview = overlay?.makeImage() {
            context.draw(preview, in: picture)
        }
        context.restoreGState()
        drawGridlines(in: dirtyRect)
        drawDashedFrame()
    }

    /// Thin lines between the pixels, one screen point wide, only in the
    /// part being redrawn.
    private func drawGridlines(in dirtyRect: NSRect) {
        let scale = zoomScale
        guard showsGridlines, scale >= Self.gridlinesMinimumZoom else { return }
        let area = dirtyRect.intersection(NSRect(x: 0, y: 0, width: bitmap.width, height: bitmap.height))
        guard !area.isEmpty else { return }
        let path = NSBezierPath()
        path.lineWidth = 1 / scale
        for x in stride(from: Int(area.minX.rounded(.up)), through: Int(area.maxX.rounded(.down)), by: 1) {
            path.move(to: NSPoint(x: CGFloat(x), y: area.minY))
            path.line(to: NSPoint(x: CGFloat(x), y: area.maxY))
        }
        for y in stride(from: Int(area.minY.rounded(.up)), through: Int(area.maxY.rounded(.down)), by: 1) {
            path.move(to: NSPoint(x: area.minX, y: CGFloat(y)))
            path.line(to: NSPoint(x: area.maxX, y: CGFloat(y)))
        }
        NSColor(Theme.textMuted).withAlphaComponent(0.35).setStroke()
        path.stroke()
    }

    /// The dashed frame of a text box or a selection, or the dashed path of
    /// a free-form selection being dragged.
    private func drawDashedFrame() {
        if let points = previewTool?.dashedPath, let first = points.first {
            let path = NSBezierPath()
            // Through the pixel centers.
            path.move(to: NSPoint(x: Double(first.x) + 0.5, y: Double(first.y) + 0.5))
            for point in points.dropFirst() {
                path.line(to: NSPoint(x: Double(point.x) + 0.5, y: Double(point.y) + 0.5))
            }
            strokeDashed(path)
            return
        }
        let frame: NSRect
        if let textField {
            frame = textField.frame
        } else if let box = previewTool?.dashedFrame(canvasWidth: bitmap.width) {
            frame = NSRect(x: box.x, y: box.y, width: box.width, height: box.height)
        } else {
            return
        }
        let gap = 1.5 / zoomScale
        strokeDashed(NSBezierPath(rect: frame.insetBy(dx: -gap, dy: -gap)))
    }

    /// A dashed line one screen point wide at any zoom.
    private func strokeDashed(_ path: NSBezierPath) {
        let scale = zoomScale
        path.lineWidth = 1 / scale
        path.setLineDash([4 / scale, 2 / scale], count: 2, phase: 0)
        NSColor(Theme.textMuted).setStroke()
        path.stroke()
    }

    /// Redraws the preview of the active (or pending) tool on the overlay.
    private func updatePreview() {
        guard let tool = previewTool, tool.usesPreview else { return }
        if overlay?.width != bitmap.width || overlay?.height != bitmap.height {
            overlay = Bitmap(width: bitmap.width, height: bitmap.height, fill: .transparent)
            previewRect = nil
        }
        guard let overlay else { return }
        if let previewRect {
            overlay.fill(rect: previewRect, color: .transparent)
        }
        // Recording on the overlay only measures the area the preview touched.
        overlay.beginChange()
        tool.drawPreview(on: overlay, context: toolContext)
        previewRect = overlay.endChange()?.rect
    }

    private func clearPreview() {
        if let previewRect {
            overlay?.fill(rect: previewRect, color: .transparent)
        }
        previewRect = nil
    }

    // MARK: - Mouse
    // Left click paints with color 1. Right click and Ctrl+click paint with
    // color 2 (architecture invariant 5). Ctrl+click may arrive either as a
    // left-button event with the Control flag or as a right-button event.

    override func mouseDown(with event: NSEvent) {
        beginStroke(with: event, usesColor2: event.modifierFlags.contains(.control))
    }

    override func mouseDragged(with event: NSEvent) { continueStroke(with: event) }
    override func mouseUp(with event: NSEvent) { endStroke(with: event) }

    override func rightMouseDown(with event: NSEvent) { beginStroke(with: event, usesColor2: true) }
    override func rightMouseDragged(with event: NSEvent) { continueStroke(with: event) }
    override func rightMouseUp(with event: NSEvent) { endStroke(with: event) }

    private func beginStroke(with event: NSEvent, usesColor2: Bool) {
        guard activeTool == nil else { return }
        window?.makeFirstResponder(self)
        toolSelectionChanged(to: document.tool)
        // A press outside an open text box or a selection only ends it.
        if pendingTool?.finishesOnPress(at: pixelPoint(of: event)) == true {
            finishPendingTool()
            return
        }

        // An unfinished curve continues with its first button's color.
        var tool: any Tool
        if let pending = pendingTool {
            tool = pending
            pendingTool = nil
        } else {
            activeUsesColor2 = usesColor2
            tool = makeTool(for: document.tool)
            pendingKind = document.tool
        }
        bitmap.beginChange()
        tool.mouseDown(at: pixelPoint(of: event), context: toolContext)
        activeTool = tool
        updatePreview()
        needsDisplay = true
    }

    private func continueStroke(with event: NSEvent) {
        showCursorPosition(of: event)
        activeTool?.mouseDragged(to: pixelPoint(of: event), context: toolContext)
        updatePreview()
        needsDisplay = true
    }

    /// Pressing or releasing Shift during a shape drag updates the preview.
    override func flagsChanged(with event: NSEvent) {
        super.flagsChanged(with: event)
        guard previewTool?.usesPreview == true else { return }
        updatePreview()
        needsDisplay = true
    }

    private func endStroke(with event: NSEvent) {
        guard var tool = activeTool else { return }
        tool.mouseUp(at: pixelPoint(of: event), context: toolContext)
        activeTool = nil
        // One stroke is exactly one undo step (architecture invariant 2);
        // the unfinished strokes of a curve draw nothing, so add no step.
        commitChange()
        if tool.isComplete {
            pendingKind = nil
            clearPreview()
        } else {
            pendingTool = tool
            updatePreview()
        }
        syncTextField()
        pendingToolChanged()
    }

    /// Redraws the canvas, updates the hand cursor over a selection and
    /// tells the ribbon whether there is a selection.
    private func pendingToolChanged() {
        let selection = (pendingTool as? SelectionTool)?.currentRect
        if model.selectionRect != selection { model.selectionRect = selection }
        window?.invalidateCursorRects(for: self)
        needsDisplay = true
    }

    override func resetCursorRects() {
        super.resetCursorRects()
        if activeTool == nil, let selection = (pendingTool as? SelectionTool)?.currentRect {
            addCursorRect(
                NSRect(x: selection.x, y: selection.y, width: selection.width, height: selection.height),
                cursor: .openHand
            )
        }
    }

    private func commitChange() {
        if let step = bitmap.endChange() {
            model.commit(step)
            document.isDirty = true
        }
    }

    // MARK: - Unfinished curve

    /// Called when the selected tool may have changed: choosing another tool
    /// draws an unfinished curve as it is.
    func toolSelectionChanged(to kind: ToolKind) {
        guard pendingTool != nil, kind != pendingKind else { return }
        finishPendingTool()
    }

    /// Draws the unfinished curve (or text box) as it is now, as one undo step.
    private func finishPendingTool() {
        updateTextLines()
        guard var tool = pendingTool else { return }
        pendingTool = nil
        pendingKind = nil
        bitmap.beginChange()
        tool.finish(context: toolContext)
        commitChange()
        clearPreview()
        syncTextField()
        pendingToolChanged()
    }

    /// Throws the unfinished curve away without touching the picture.
    private func cancelPendingTool() {
        pendingTool = nil
        pendingKind = nil
        clearPreview()
        syncTextField()
        pendingToolChanged()
    }

    // MARK: - Selection

    /// Ctrl+A: the whole canvas becomes the selection of the Select tool.
    private func selectAll() {
        guard activeTool == nil else { return }
        if let textField {
            textField.selectAll(nil)   // inside a text box, Ctrl+A selects its text
            return
        }
        finishPendingTool()
        document.tool = .select
        pendingKind = .select
        pendingTool = SelectionTool(selecting: bitmap.bounds)
        pendingToolChanged()
    }

    /// Ctrl+C: copies the selection to the Mac clipboard (inside a text box:
    /// its selected text). Returns `true` if a picture was copied.
    @discardableResult
    private func copySelection() -> Bool {
        if let textField {
            textField.copy(nil)
            return false
        }
        guard activeTool == nil,
              let block = (pendingTool as? SelectionTool)?.selectedPixels(in: bitmap)
        else { return false }
        return Clipboard.copy(block)
    }

    /// Ctrl+X: copies the selection, then fills it with color 2.
    private func cutSelection() {
        if let textField {
            textField.cut(nil)
        } else if copySelection() {
            deleteSelection()
        }
    }

    /// Ctrl+V: the clipboard picture becomes a selection at the top-left
    /// corner. A bigger picture first makes the canvas grow (its own undo
    /// step).
    private func paste() {
        guard activeTool == nil else { return }
        if let textField {
            textField.paste(nil)
            return
        }
        guard let block = Clipboard.pastedBlock() else {
            NSSound.beep()
            return
        }
        finishPendingTool()
        if model.resize(width: max(bitmap.width, block.width), height: max(bitmap.height, block.height)) {
            document.isDirty = true
        }
        document.tool = .select
        pendingKind = .select
        pendingTool = SelectionTool(pasting: block, at: PixelPoint(x: 0, y: 0))
        updatePreview()
        pendingToolChanged()
    }

    // MARK: - Image commands

    private func perform(_ command: CanvasCommand) {
        switch command {
        case .newPicture: newPicture()
        case .open: openPicture()
        case .save: save(askingForName: false)
        case .saveAs: save(askingForName: true)
        case .undo: undoAction()
        case .redo: redoAction()
        case .cut: cutSelection()
        case .copy: copySelection()
        case .paste: paste()
        case .selectAll: selectAll()
        case .delete: deleteSelection()
        case .crop: crop()
        case .transform(let transform): apply(transform)
        case .openResizeDialog: showResizeDialog()
        case .resizeAndSkew(let width, let height, let horizontal, let vertical):
            resizeAndSkew(width: width, height: height, horizontal: horizontal, vertical: vertical)
        }
    }

    /// The Resize and Skew dialog's OK: on the selection (placed later as one
    /// undo step), or on the whole picture as one undo step. New corners of
    /// a skew get color 2.
    private func resizeAndSkew(width: Int, height: Int, horizontal: Double, vertical: Double) {
        guard activeTool == nil else { return }
        var steps: [ImageTransform] = [.resize(width: width, height: height)]
        if horizontal != 0 || vertical != 0 {
            steps.append(.skew(horizontal: horizontal, vertical: vertical, background: document.colors.color2))
        }
        if var selection = pendingTool as? SelectionTool {
            for step in steps where !selection.transform(step, bitmap: bitmap) {
                NSSound.beep()
                return
            }
            pendingTool = selection
            updatePreview()
            pendingToolChanged()
            return
        }
        finishPendingTool()
        var result = bitmap.copyBlock(bitmap.bounds)
        for step in steps { result = result?.transformed(step) }
        if let result, model.apply(.replace(result)) {
            document.isDirty = true
        } else {
            NSSound.beep()
        }
        needsDisplay = true
    }

    /// Ctrl+W: opens the Resize and Skew dialog (an unfinished curve or text
    /// box is drawn first).
    private func showResizeDialog() {
        guard activeTool == nil else { return }
        if !(pendingTool is SelectionTool) { finishPendingTool() }
        model.showsResizeDialog = true
    }

    /// Rotates, flips, resizes or skews the selection (it stays a selection
    /// and is placed later as one undo step), or else the whole picture as
    /// one undo step. A beep when it is not possible (e.g. too large).
    private func apply(_ transform: ImageTransform) {
        guard activeTool == nil else { return }
        if var selection = pendingTool as? SelectionTool {
            guard selection.transform(transform, bitmap: bitmap) else {
                NSSound.beep()
                return
            }
            pendingTool = selection
            updatePreview()
            pendingToolChanged()
            return
        }
        finishPendingTool()
        if model.apply(transform) {
            document.isDirty = true
        } else {
            NSSound.beep()
        }
        needsDisplay = true
    }

    /// Paint's Crop: the canvas becomes the selection as it is shown now
    /// (also a moved, pasted or free-form one), as one undo step.
    private func crop() {
        guard activeTool == nil,
              let block = (pendingTool as? SelectionTool)?.selectedPixels(in: bitmap)
        else { return }
        cancelPendingTool()
        if model.apply(.replace(block)) {
            document.isDirty = true
        }
        needsDisplay = true
    }

    /// Delete: the selection becomes color 2, as one undo step.
    private func deleteSelection() {
        guard activeTool == nil, var selection = pendingTool as? SelectionTool else { return }
        pendingTool = nil
        pendingKind = nil
        bitmap.beginChange()
        selection.deleteContents(context: toolContext)
        commitChange()
        clearPreview()
        pendingToolChanged()
    }

    // MARK: - Text box

    /// Shows the typing field while a placed text box is open and removes it
    /// afterwards.
    private func syncTextField() {
        guard let tool = pendingTool as? TextTool, let box = tool.box else {
            if let textField {
                window?.makeFirstResponder(self)
                textField.removeFromSuperview()
                self.textField = nil
            }
            return
        }
        guard textField == nil else { return }
        let field = TextBoxField(box: box)
        field.onChange = { [weak self] in self?.textChanged() }
        field.onEscape = { [weak self] in self?.finishPendingTool() }
        addSubview(field)
        textField = field
        documentChanged()
        window?.makeFirstResponder(field)
    }

    /// Called when colors or the text style may have changed: an open text
    /// box takes the new font, size and color.
    func documentChanged() {
        let style = document.textStyle
        _ = document.colors   // observed, so a palette click recolors the text
        guard var tool = pendingTool as? TextTool, let textField else { return }
        tool.style = style
        pendingTool = tool
        textField.apply(font: tool.font as NSFont, lineHeight: tool.lineHeight, cursorColor: nsColor(of: toolContext.color))
        textChanged()
    }

    /// Redraws the text preview after typing.
    private func textChanged() {
        updateTextLines()
        updatePreview()
        needsDisplay = true
    }

    /// Copies the wrapped lines of the typing field into the text tool.
    private func updateTextLines() {
        guard var tool = pendingTool as? TextTool, let textField else { return }
        tool.lines = textField.displayedLines
        pendingTool = tool
    }

    private func nsColor(of color: PixelColor) -> NSColor {
        NSColor(
            srgbRed: CGFloat(color.r) / 255,
            green: CGFloat(color.g) / 255,
            blue: CGFloat(color.b) / 255,
            alpha: 1
        )
    }

    /// Enter and Esc finish an unfinished curve or place a selection; the
    /// delete keys clear a selection.
    override func keyDown(with event: NSEvent) {
        let returnKey: UInt16 = 36, keypadEnter: UInt16 = 76, escape: UInt16 = 53
        let delete: UInt16 = 51, forwardDelete: UInt16 = 117
        if pendingTool is SelectionTool, [delete, forwardDelete].contains(event.keyCode) {
            deleteSelection()
        } else if pendingTool != nil, [returnKey, keypadEnter, escape].contains(event.keyCode) {
            finishPendingTool()
        } else {
            super.keyDown(with: event)
        }
    }

    private var toolContext: ToolContext {
        let document = document
        let usesColor2 = activeUsesColor2
        return ToolContext(
            bitmap: bitmap,
            colors: document.colors,
            usesColor2: usesColor2,
            brushSize: document.brushSize,
            constrainsProportions: NSEvent.modifierFlags.contains(.shift),
            setColor: { color in
                if usesColor2 {
                    document.colors.color2 = color
                } else {
                    document.colors.color1 = color
                }
            }
        )
    }

    private func makeTool(for kind: ToolKind) -> any Tool {
        switch kind {
        case .pencil: PencilTool()
        case .brush: BrushTool()
        case .eraser: EraserTool()
        case .fill: FillTool()
        case .colorPicker: ColorPickerTool()
        case .shape(let shape): ShapeTool(kind: shape, outline: document.shapeOutline, fill: document.shapeFill)
        case .curve: CurveTool()
        case .text: TextTool(style: document.textStyle)
        case .select: SelectionTool(shape: document.selectionShape)
        }
    }

    private func pixelPoint(of event: NSEvent) -> PixelPoint {
        let point = convert(event.locationInWindow, from: nil)
        return PixelPoint(x: Int(point.x.rounded(.down)), y: Int(point.y.rounded(.down)))
    }

    // MARK: - Keyboard

    /// Windows Paint shortcuts: Ctrl+PageUp/PageDown zoom, Ctrl+Z undo, Ctrl+Y redo, Ctrl+A select all,
    /// Ctrl+C/X/V copy, cut and paste, Ctrl+Shift+X crop, Ctrl+W resize and
    /// skew, Ctrl+N new, Ctrl+O open, Ctrl+S save, Ctrl+Shift+S save as.
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        guard flags.contains(.control),
              flags.isSubset(of: [.control, .shift]),
              let key = event.charactersIgnoringModifiers?.lowercased()
        else { return super.performKeyEquivalent(with: event) }
        let hasShift = flags.contains(.shift)
        // Ctrl+PageUp / Ctrl+PageDown zoom in and out, as in Paint.
        let pageUp: UInt16 = 116, pageDown: UInt16 = 121
        if event.keyCode == pageUp || event.keyCode == pageDown {
            document.zoom = event.keyCode == pageUp
                ? Zoom.zoomedIn(from: document.zoom)
                : Zoom.zoomedOut(from: document.zoom)
            return true
        }

        switch key {
        case "z" where !hasShift:
            undoAction()
            return true
        case "a" where !hasShift:
            selectAll()
            return true
        case "c" where !hasShift:
            copySelection()
            return true
        case "x" where hasShift:
            crop()
            return true
        case "w" where !hasShift:
            showResizeDialog()
            return true
        case "x" where !hasShift:
            cutSelection()
            return true
        case "v" where !hasShift:
            paste()
            return true
        case "y" where !hasShift:
            redoAction()
            return true
        case "s":
            save(askingForName: hasShift)
            return true
        case "n" where !hasShift:
            newPicture()
            return true
        case "o" where !hasShift:
            openPicture()
            return true
        default: return super.performKeyEquivalent(with: event)
        }
    }

    // MARK: - Saving

    /// Save writes to the current file in its own format when there is one,
    /// otherwise (and for Save As) it asks for a name and format first.
    /// `completion` gets `true` only if the picture was written.
    private func save(askingForName: Bool, completion: @escaping (Bool) -> Void = { _ in }) {
        guard activeTool == nil else { return completion(false) }
        finishPendingTool()   // an unfinished curve or text is part of the saved picture
        let format = document.fileURL.flatMap { ImageFormat(url: $0) } ?? .png
        if !askingForName, let url = document.fileURL {
            completion(write(to: url, format: format))
            return
        }
        let suggestedName = document.fileURL?.lastPathComponent ?? "Untitled.png"
        SavePanel.askForSaveLocation(in: window, suggestedName: suggestedName, format: format) { [weak self] url, format in
            completion(self?.write(to: url, format: format) ?? false)
        }
    }

    /// On failure the alert is shown and the picture stays marked as unsaved.
    private func write(to url: URL, format: ImageFormat) -> Bool {
        do {
            try ImageFile.write(bitmap, to: url, format: format)
            document.fileURL = url
            document.isDirty = false
            return true
        } catch {
            SavePanel.show(error, in: window)
            return false
        }
    }

    // MARK: - Closing

    /// Asks Save / Don't Save / Cancel before the window closes or the app
    /// quits with unsaved changes.
    private var closeGuard: WindowCloseGuard?

    private func installCloseGuard() {
        guard let window, closeGuard?.window !== window else { return }
        let closeGuard = WindowCloseGuard(window: window)
        closeGuard.hasUnsavedChanges = { [weak self] in
            guard let self else { return false }
            return self.document.isDirty || self.pendingTool != nil
        }
        closeGuard.confirm = { [weak self] proceed, cancelled in
            guard let self else { return proceed() }
            self.confirmUnsavedChanges(then: proceed, cancelled: cancelled)
        }
        self.closeGuard = closeGuard
    }

    // MARK: - New and Open

    /// The picture's name for messages and the window title.
    private var pictureName: String {
        document.fileURL?.lastPathComponent ?? "Untitled"
    }

    /// Runs `action` once unsaved changes are saved or may be thrown away
    /// (Paint's Save / Don't Save / Cancel question); runs `cancelled`
    /// instead on Cancel, when saving fails or while a stroke is drawn.
    func confirmUnsavedChanges(then action: @escaping () -> Void, cancelled: @escaping () -> Void = {}) {
        guard activeTool == nil else { return cancelled() }
        finishPendingTool()
        guard document.isDirty else { return action() }
        SavePanel.askToSaveChanges(in: window, pictureName: pictureName) { [weak self] choice in
            switch choice {
            case .save:
                guard let self else { return cancelled() }
                self.save(askingForName: false) { saved in saved ? action() : cancelled() }
            case .dontSave: action()
            case .cancel: cancelled()
            }
        }
    }

    /// Ctrl+N: an empty white picture of the default size.
    private func newPicture() {
        confirmUnsavedChanges { [weak self] in
            guard let self,
                  let blank = Bitmap(width: CanvasModel.defaultWidth, height: CanvasModel.defaultHeight)?
                      .copyBlock(PixelRect(x: 0, y: 0, width: CanvasModel.defaultWidth, height: CanvasModel.defaultHeight))
            else { return }
            self.show(blank, from: nil)
        }
    }

    /// Ctrl+O: asks for a PNG, JPEG or BMP picture and shows it. A picture
    /// that had to be shrunk gets no file, so Save cannot overwrite the
    /// larger original.
    private func openPicture() {
        confirmUnsavedChanges { [weak self] in
            guard let self else { return }
            SavePanel.askForPictureToOpen(in: self.window) { [weak self] url in
                guard let self else { return }
                do {
                    let loaded = try ImageFile.read(from: url)
                    self.show(loaded.block, from: loaded.wasShrunk ? nil : url)
                    if loaded.wasShrunk {
                        SavePanel.inform(
                            "The picture was larger than 4000 × 4000 pixels, so it was made smaller to fit.",
                            in: self.window
                        )
                    }
                } catch {
                    SavePanel.show(error, in: self.window)
                }
            }
        }
    }

    /// Replaces the picture after New or Open: no undo history, 100 % zoom,
    /// nothing unsaved.
    private func show(_ block: PixelBlock, from url: URL?) {
        cancelPendingTool()
        model.load(block)
        document.fileURL = url
        document.isDirty = false
        document.zoom = 1
        syncBoundsToPicture()
    }

    /// Ctrl+Z / Edit ▸ Undo. An unfinished curve, text box or moved
    /// selection is thrown away and nothing else is undone; an unmoved
    /// selection is removed and the undo works as usual.
    private func undoAction() {
        guard activeTool == nil else { return }
        if let selection = pendingTool as? SelectionTool, !selection.hasMoved {
            cancelPendingTool()
        } else if pendingTool != nil {
            cancelPendingTool()
            return
        }
        _ = applyHistory { model.undo() }
    }

    /// Ctrl+Y / Edit ▸ Redo.
    private func redoAction() {
        _ = applyHistory { model.redo() }
    }

    // MARK: - Mac Edit menu
    // The standard Cut, Copy, Paste, Select All and Delete items of the Mac
    // menu bar (Cmd shortcuts) reach the canvas through the responder chain.

    @objc func cut(_ sender: Any?) { cutSelection() }
    @objc func copy(_ sender: Any?) { copySelection() }
    @objc func paste(_ sender: Any?) { paste() }
    override func selectAll(_ sender: Any?) { selectAll() }
    @objc func delete(_ sender: Any?) { deleteSelection() }

    /// Runs an undo/redo unless a stroke or an unfinished curve is in
    /// progress. The shortcut counts as handled even when there is nothing
    /// to undo or redo.
    private func applyHistory(_ action: () -> Bool) -> Bool {
        guard activeTool == nil, pendingTool == nil else { return true }
        if action() {
            document.isDirty = true
            needsDisplay = true
        }
        return true
    }
}
