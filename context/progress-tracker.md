# Progress Tracker

Update this file after every meaningful implementation
change.

## Current Phase

- Phase 0 (prototype) — complete (2026-12-04)
- Phase 1 (2D MVP) — in progress: units 5–10 done and confirmed (ribbon, canvas resize, size picker, eraser, fill bucket, color picker, round brush); unit 11 (shapes) done and confirmed; unit 12 (text box) done and confirmed; unit 13 (selection) in progress; units 14–16 open

## Current Goal

- Unit 13: selection, split into 13a (engine: pixel blocks), 13b (rectangle selection, move, Delete, Ctrl+A, Image group), 13c (Mac clipboard Ctrl+C/X/V, canvas grows for big pastes), 13d (free-form selection). Behaviour (owner answers 2026-12-10) written into `project-overview.md`
- Unit 12 (done): text box (simple version), split into 12a (engine text drawing), 12b (state + text box editing on the canvas), 12c (Text button + Text bar). All done 2026-12-10; next: the owner's manual check, then unit 13 (selection)
- Unit 11 (done): shapes, split into 11a (engine: rectangle and ellipse rasterizing), 11b (line, rectangle, ellipse tools with overlay preview, Shift, Outline/Fill menus, Shapes ribbon group, minimum window ~1000 pt), 11c (triangle, arrow, star), 11d (curve). Behaviour written into `project-overview.md` (2026-12-07)
- Phase 0 result (for reference): white canvas, pencil, color 1/2 (left/right click, Ctrl+click), undo/redo, save as PNG — all confirmed working by the owner

## Completed

- Phase 0, unit 1: `Canvas2D/Engine/` — `PixelTypes.swift` (`PixelColor`, `PixelRect`), `Bitmap.swift` (RGBA8 buffer, fill, pixel read, `makeImage`, lazy dirty-rect change recording via `beginChange`/`endChange`, `restore`), `UndoStack.swift` (max 50 steps, undo/redo). 11 Swift Testing tests in `KiraPaintTests/UndoStackTests.swift` pass (`-only-testing:KiraPaintTests`).

- Phase 0, unit 2: `State/` — `DocumentState` (@Observable: tool, colors, brush size, mode, dirty flag), `ColorPair` (Paint defaults black/white), `ToolKind` (only `.pencil` for now), `EditorMode`. Template `Item.swift`, SwiftData and `NavigationSplitView` removed; `KiraPaintApp` injects `DocumentState` via `.environment`; `ContentView` is a placeholder. `DocumentStateTests` added. Xcode build and all 14 tests pass.
- Sandbox: `ENABLE_USER_SELECTED_FILES` changed from `readonly` to `readwrite` (owner approved) so PNG export can write.

- Phase 0, unit 3a (engine): `PixelPoint`, `Bitmap.drawLine` (Bresenham, square brush, clipped) + `BitmapLineTests`.
- Phase 0, unit 3b (canvas): `Canvas2D/Tools/Tool.swift` (`Tool` protocol + `ToolContext`), `PencilTool`, `Canvas2D/CanvasView` (flipped NSView; left click = color 1, right click and Ctrl+click = color 2; one stroke = one undo step; Ctrl+Z/Ctrl+Y in `performKeyEquivalent`), `CanvasRepresentable`, `UI/Theme.swift` (all 8 color tokens), `ContentView` shows the 800×600 canvas top-left on the `bgBase` workspace. `PencilToolTests` and `BitmapImageTests` (image follows bitmap changes) added. Xcode build, no diagnostics, 26/26 tests pass.

- Phase 0, unit 4a (IO): `IO/ImageFile` (`pngData(from:)`, `writePNG(_:to:)` atomic write, `ImageFileError` with user-facing messages) + `ImageFileTests` (signature, round trip, replace file, missing folder).
- Phase 0, unit 4b (save UI): `IO/SavePanel` (NSSavePanel sheet for PNG, error alert), `DocumentState.fileURL`, Ctrl+S (save to current file, or ask first time) and Ctrl+Shift+S (save as) in `CanvasView.performKeyEquivalent`; success clears the dirty flag, failure shows an alert and keeps it. Save behaviour added to `project-overview.md`. Xcode build, no diagnostics, 30/30 tests pass.

- Phase 1, unit 5 (ribbon shell): `UI/Ribbon/` — `RibbonGroup`, `ToolButton` (selected = accent border + 25 % fill), `SizePicker` (1/3/5/8 px, bound to `DocumentState.brushSize`), `ColorWell` (color 1 with accent border, color 2), `Palette` (20 colors as data) + `PaletteView` (left click = color 1, right click and Ctrl+click = color 2), `ClickCatcher` (AppKit right-click helper, approved by the owner), `Ribbon` (groups Tools, Size, Colors). `ContentView` = ribbon above the canvas, forced to the light color scheme. `code-standards_1.md` and `ui-context.md` updated (AppKit exception, palette). `PaletteTests` added; preview checked visually; build and 32/32 tests pass. Not yet clicked by hand: palette left/right/Ctrl+click and the size menu in the running app.

- Phase 1, unit 6a (engine): `Bitmap.resize`/`setSize` (size now mutable, new area white, keeps the overlap), `ResizeStep`/`SavedArea`, `UndoEntry`, `UndoStack` handles pixel and resize steps; `BitmapResizeTests` (8 tests).
- Phase 1, unit 6b (UI): `Canvas2D/CanvasModel` (+ `CanvasModelTests`), `CanvasView`/`CanvasRepresentable` now take the model, `UI/CanvasArea` with right, bottom and corner resize handles and a dashed live outline; resize happens on mouse release, is one undo step and marks the picture dirty. `ContentView` no longer owns the bitmap. Build without warnings, 45/45 tests pass. Not yet tried by hand: dragging the handles, Ctrl+Z/Y after a resize.

- Phase 1, unit 6 confirmed working by the owner (resize handles, undo/redo of resize).
- Phase 1, unit 5b (size picker, owner request 2026-12-04): `SizePicker` now shows sample lines instead of "1 px" text — the button shows a line of the current thickness, a popover lists lines of 1/3/5/8 px, the selected one has the accent border and 25 % fill; pixel value only in tooltip and VoiceOver label. Behaviour written into `ui-context.md` first. Preview checked, build without warnings, 46/46 tests pass. Not yet tried by hand: opening the popover and picking a size in the running app.

- Phase 1, unit 5b confirmed by the owner (line-sample size picker).
- Phase 1, unit 7a (engine): `Bitmap.replace(in:matching:with:)` and `drawLine(..., replacing:)` (only pixels of exactly one color change), 3 new `BitmapLineTests`.
- Phase 1, unit 7b (eraser): `Canvas2D/Tools/EraserTool` (left = color 2 over everything, right/Ctrl+click = color eraser: only color 1 → color 2; size square from the Size picker; one stroke = one undo step), `ToolKind.eraser`, `ToolContext` now carries both colors + `usesColor2`, eraser button in the Tools group (tools side by side), eraser behaviour written into `project-overview.md` first. `EraserToolTests` (4). Build without warnings, 53/53 tests pass. Not yet tried by hand in the running app.

- Phase 1, unit 8a (engine): `Bitmap.floodFill(from:color:)` — scanline fill, 4-connected (no diagonal leaks), exact color match, the area is collected first so undo saves it once; returns the filled rectangle, `nil` (and no change) for the same color or a point outside. `FloodFillTests` (9, including a 1500×1500 fill).
- Phase 1, unit 8b (fill bucket): `Canvas2D/Tools/FillTool` (click only; left = color 1, right/Ctrl+click = color 2; one click = one undo step, none when nothing changes), `ToolKind.fill`, button in the Tools group, behaviour written into `project-overview.md` first. `FillToolTests` (4). Build without warnings, 66/66 tests pass. Not yet tried by hand in the running app.

- Phase 1, unit 9 (color picker): `Canvas2D/Tools/ColorPickerTool` (click sets color 1 / color 2 to the pixel color; no undo step, no dirty flag; stays selected), `ToolContext.setColor` closure (default no-op, set by `CanvasView` to write into `DocumentState.colors`), `ToolKind.colorPicker`, eyedropper button (SF Symbol checked). No engine change, so one step. Behaviour written into `project-overview.md` first. `ColorPickerToolTests` (5). Build without warnings, 71/71 tests pass. Not yet tried by hand in the running app. Fill (unit 8) confirmed working by the owner.

- Phase 1, unit 9 (color picker) confirmed working by the owner.
- Phase 1, unit 10a (engine): `BrushShape` (`.square`, `.round`; `rows(size:)` gives the pixel runs of a dab — size 1 = 1 pixel, size 3 = plus sign, 5 and 8 rounded) and `Bitmap.drawLine(..., shape:)`; the pencil and eraser keep the square default. `BrushShapeTests` (8, dabs checked as text pictures).
- Phase 1, unit 10b (brush): `Canvas2D/Tools/BrushTool` (round stroke of the Size diameter, left = color 1, right/Ctrl+click = color 2, one stroke = one undo step), `ToolKind.brush`, brush button (`paintbrush.fill`) next to the pencil. Only the plain Brush for now (owner choice 2026-12-04); behaviour written into `project-overview.md` first. `BrushToolTests` (4). Build without warnings, 83/83 tests pass. Not yet tried by hand in the running app.

- 2026-12-07: unit 10 (brush) and the eraser's right-button color eraser with undo (unit 7) confirmed working by the owner. GitHub remote `origin` = https://github.com/katsa00781/KiraPaint.git (public repo); `.gitignore` added (xcuserdata, DerivedData, build, .DS_Store), first push of Phase 0 + units 5–10.

- Phase 1, unit 11a (engine): `Canvas2D/Engine/Bitmap+Shapes.swift` — `drawRectangle(in:outline:fill:thickness:)` and `drawEllipse(in:outline:fill:thickness:)` (outline inside the box, fill inside the outline, `nil` = left out; a 1 px ellipse outline is closed for the 4-connected fill bucket), `ellipseRuns(in:)`, `PixelRect.inset(by:)`. `ShapeDrawingTests` (15, shapes checked as text pictures). 98/98 tests pass.
- Phase 1, unit 11b (shape tools): `State/ShapeStyle.swift` (`ShapeKind` line/rectangle/ellipse, `ShapeOutline`, `ShapeFill`), `ToolKind.shape(ShapeKind)`, `DocumentState.shapeOutline` (default solid) / `shapeFill` (default none); `Tool` protocol got `usesPreview` + `drawPreview(on:context:)` (default: none); `ToolContext.constrainsProportions` (Shift) and `otherColor`; `Canvas2D/Tools/ShapeTool` (drag = preview only, mouse up draws, click without drag draws nothing, Shift = square/circle/45° line, left drag outline color 1 + fill color 2, right drag swapped, line in the button color with round ends); `CanvasView` keeps a transparent overlay bitmap for the preview and updates it on drag and on Shift press/release (`flagsChanged`); `UI/Ribbon/ShapeOptions` (Outline and Fill menus) and the Shapes group (Line, Rectangle, Oval) between Tools and Size; minimum window width 1000 pt. `ShapeToolTests` (9). App code builds without warnings, 107/107 tests pass, ribbon checked in the preview. Not yet tried by hand in the running app.

- Phase 1, unit 11c-1 (engine): `Canvas2D/Engine/Bitmap+Polygon.swift` — `drawPolygon(_:outline:fill:thickness:)` (even-odd scanline fill, round-ended edges of the Size thickness, fill-only also covers the edges, 1 px outline closed for the fill bucket) and `PolygonShape` (`.triangle`, `.rightArrow`, `.star`) with `vertices(in:)` touching all four box edges. Behaviour written into `project-overview.md` first. `PolygonDrawingTests` (10). Build without warnings in the app target.

- Phase 1, unit 11c-2 (tools): `ShapeKind` `.triangle`, `.arrow`, `.star`; `ShapeTool` draws them with `PolygonShape` (vertices moved in by half the thickness so the outline stays inside the box; Shift = square box); Shapes group buttons Triangle (`triangle`), Right arrow (`arrowshape.right`), Five-point star (`star`). 3 new `ShapeToolTests` (+ 1 parameterized over the three shapes). App code builds without warnings, 122/122 tests pass. Ribbon is ~870 pt wide (fits the 1000 pt minimum window; the Xcode preview window is narrower and clips it). Not yet tried by hand in the running app.

- Phase 1, unit 11d-1 (engine): `Canvas2D/Engine/Bitmap+Curve.swift` — `drawCurve(from:control1:control2:to:color:size:)` (cubic Bézier as a chain of round-brush lines about 2 px apart) and `curvePoints(...)`. Curve behaviour (three steps, finishing early, Ctrl+Z) written into `project-overview.md` first. `CurveDrawingTests` (5). Commits pushed to GitHub before this step.

- Phase 1, unit 11d-2 (curve tool): `Canvas2D/Tools/CurveTool` (drag the line, drag the first bend — pulls both controls — drag the second bend; only the last mouse up draws; a first click without drag starts nothing), `ToolKind.curve`, `Tool` protocol got `isComplete` + `finish(context:)` (defaults: complete, no-op). `CanvasView` keeps an unfinished multi-stroke tool as `pendingTool` with its preview; the next press continues it with the first button's color; choosing another tool (`CanvasRepresentable.updateNSView` → `toolSelectionChanged`), Enter or Esc finishes it as one undo step; Ctrl+Z throws it away; Ctrl+Y is ignored while it is pending; saving finishes it first. Curve button (`point.topleft.down.curvedto.point.bottomright.up`) after Line. `CurveToolTests` (6). App code builds without warnings, 133/133 tests pass, ribbon ~900 pt checked in the preview. Not yet tried by hand in the running app.

- Phase 1, unit 12a (engine): `Bitmap.drawWithContext(in:_:)` (Core Graphics drawing limited to a recorded area) and `Canvas2D/Engine/Bitmap+Text.swift` — `drawText(_:at:font:color:)` (lines of smoothed Core Text, transparent background, returns the changed rectangle, `nil` for empty/space-only text) and `textLineHeight(for:)`. Text behaviour (simple version, owner answers 2026-12-10) written into `project-overview.md` first. `TextDrawingTests` (6). 130/130 tests pass.

- Phase 1, unit 12b (state + canvas): `State/TextStyle.swift` (font family + point size, Paint's size list 8–72, 1 pt = 4/3 px, default Arial 12), `DocumentState.textStyle`, `ToolKind.text`; `Canvas2D/Tools/TextTool` (click = 200 px box moved inside the canvas, drag = dragged box, at least one line high; `finish` draws the lines in the button color); `Tool.finishesOnNextPress` (default `false`); `Canvas2D/TextBoxField` (TextKit 1 `NSTextView` with clear letters: input, accents, cursor, wrapping, Esc; the visible text is the engine preview on the overlay); `CanvasView` shows the field for an open box, draws its dashed frame, a press outside / tool change / Esc / save draws the text as one undo step, Ctrl+Z throws it away, palette and text style changes apply live (`documentChanged`, called from `updateNSView`). `TextToolTests` (6) + 1 `DocumentStateTests`. No ribbon button yet (12c). App builds without warnings, 137/137 tests pass.

- Phase 1, unit 12c (ribbon): Text button (`textformat`) in the Tools group after the color picker; `UI/Ribbon/TextBar` (font family menu from `NSFontManager`, size menu 8–72) shown as an extra row under the ribbon only while the Text tool is selected (as in Windows 11 Paint, keeps the 1000 pt ribbon width). Written into `ui-context.md` first. Text bar checked in the preview; 137/137 tests pass. Not yet tried by hand in the running app (device interaction tools do not support macOS apps).
- 2026-12-10: unit 11 (triangle, arrow, star, curve) confirmed working by the owner.

- 2026-12-10: unit 12 (text box) confirmed working by the owner.
- Phase 1, unit 13a (engine): `PixelBlock` (a copied rectangle of RGBA pixels) in `PixelTypes.swift`, `Bitmap.copyBlock(_:)` and `Bitmap.draw(_:at:)` (writes a block without blending, cut off at the canvas edge, recorded for undo). Selection behaviour written into `project-overview.md` first. `PixelBlockTests` (5). 142/142 tests pass.
- Phase 1, unit 13b (rectangle selection): `ToolKind.select`, `Canvas2D/Tools/SelectionTool` (drag selects the part inside the canvas, click selects nothing; a press inside lifts the content and moves it, shown on the overlay with the old place in color 2; `finish` places it as one undo step, nothing when unmoved or moved back; `deleteContents` fills the area with color 2). `Tool` protocol: `finishesOnNextPress` replaced by `finishesOnPress(at:)`, new `dashedFrame(canvasWidth:)` (text box and selection share the dashed frame). `CanvasView`: press outside places, hand cursor over the selection, Delete/forward delete clears, Esc/Enter/tool change/save place, Ctrl+A selects the whole canvas (inside a text box: selects its text), Ctrl+Z throws a moved selection away or removes an unmoved one and undoes as usual. Ribbon: Image group first with the Select button (`rectangle.dashed`); `ui-context.md` updated first. `SelectionToolTests` (9). App builds without warnings, 151/151 tests pass. Not yet tried by hand.

## In Progress

- Unit 13 (selection): 13a, 13b done; 13c (clipboard) next.
- Ribbon fix (owner decision 2026-12-10): Outline/Fill menus 160 → 110 pt, button spacing 4 → 2 pt, group spacing 8 → 6 pt; ribbon now measures 1186 pt, minimum window width 1000 → 1200 pt. `ui-context.md` updated. The menus at 110 pt cut off their value ("Sol…"), so they became Paint-style "Outline ▾" / "Fill ▾" menu buttons with a checkmark on the chosen option. Checked in the preview, 151/151 tests pass.

## Next Up

- Phase 1 units, in this order (agreed 2026-12-04; one unit at a time, Paint behaviour written into the context files before each):
  - 5: ribbon shell — done and confirmed by the owner
  - 6: canvas resize by mouse — done and confirmed by the owner
  - 7: eraser — done and confirmed by the owner (left button painting color 2 is intended, see Architecture Decisions)
  - 8: fill bucket — done and confirmed by the owner
  - 9: color picker — done and confirmed by the owner
  - 10: brush — plain round Brush done and confirmed by the owner; further brush types (calligraphy, airbrush, crayon) optional, one unit each, only if the owner asks
  - 11–12: shapes, text box
  - Layout: decided 2026-12-07 — wider minimum window (~1000 pt), one ribbon row as in Paint; 2026-12-10: measured the ribbon at 1270 pt (earlier ~900 pt estimates were wrong, so the palette was cut off at 1000 pt) — owner chose a more compact ribbon and a 1200 pt minimum window
  - 13: selection (rectangle, move, Delete, Ctrl+A, clipboard, free-form) — in progress
  - 13+: left, up and down arrow shapes (owner decision 2026-12-10, small unit after 13)
  - 13–14: selection (rectangle, free-form, move, cut/copy/paste/delete, select all), then resize/skew dialog, rotate, flip, crop
  - 15: zoom (Ctrl+scroll), rulers, gridlines, status bar
  - 16: File/Edit/View menus, New, Open, JPEG/BMP save
- Then Phase 2 (3D mode), Phase 3 (kid-size icons, autosave, layers, practice tasks)

## Open Questions

- Final app name (working title: KiraPaint)
- Which Windows Paint version and which Paint 3D features are used at school — confirm on the school PC
- 3D gizmo: RealityKit has no ready-made move/rotate handles on macOS — start with drag = move, Option+drag = rotate plus sliders?
- Exporting the 3D scene as an image: test `ARView.snapshot` vs offscreen rendering at the start of Phase 2
- Which Mac Kira will use day to day (MacBook Air M1 after the switch to the M5?)
- Fill color of the new area when the canvas is enlarged: provisionally white (chosen 2026-12-04); Paint may use color 2 (background) — confirm on the school PC. One constant (`fill:` argument), easy to change
- Eraser size: provisionally the same square size as the pencil (1/3/5/8 px), which is tiny for a child. Does Paint's eraser use bigger squares or the same Size menu? Check on the school PC
- After picking a color with the color picker, does Paint switch back to the previous tool? Provisionally the picker stays selected; check on the school PC (a child may expect to continue drawing right away)
- Tool icons: SF Symbols has no paint-bucket (checked on this system), so the fill tool uses `drop.fill` for now. Paint's tools have their own look — draw own vector icons for the tools (needs permission to add to `Assets.xcassets`, which is protected) or as SwiftUI shapes
- The palette colors (`ui-context.md`, classic Paint default) and the four sizes 1/3/5/8 px are provisional — compare with the school PC's Paint
- Shapes (provisional, check on the school PC): with Shift, is the square/circle side the shorter or the longer side of the dragged box (now the shorter)? Does Paint draw a thick outline inside the box or centered on its edge (now inside)?
- Selection (provisional, check on the school PC): Ctrl+V places the paste at the top-left of the canvas (Paint: top-left of the visible area); transparent parts of a pasted image become white; copied free-form selections are white outside the shape; growing the canvas for a big paste is a separate undo step from placing the paste
- Text box (provisional, check on the school PC): click box width 200 px; Esc draws the text (does Paint's Esc throw it away?); default font Arial 12 instead of Calibri 11; is the text color always color 1 in Paint (here right click = color 2, invariant 5)?
- The test target has one old warning (`BitmapResizeTests.swift:62`, unused result of `resize`); fix it with `_ =` when that file is next touched, or now if the owner wants
- Doc says `Tests/` folder; the Xcode test target folder is `KiraPaintTests/` — tests live there.

## Architecture Decisions

- Canvas size is fixed (default 800×600) and changed only by dragging resize handles, as in Paint (owner decision 2026-12-04); the canvas never follows the window size.
- The eraser is Paint-faithful (owner decision 2026-12-04): left button paints color 2, the background color, so with a non-white color 2 it paints that color. Kira is meant to learn that color 2 is the background; "always white" was considered and rejected.
- Docs follow the project settings (decided 2026-12-04): Swift 5 language mode with approachable concurrency, default actor isolation `MainActor`, deployment target macOS 27, Xcode 27. Context files keep their on-disk names `code-standards_1.md` and `ai-workflow-rules_1.md`; `Claude.md` references them by those names.
- `CanvasModel` (`Canvas2D/CanvasModel.swift`, @Observable) owns the `Bitmap` and the `UndoStack`; `ContentView` holds it in `@State` and passes it to `CanvasArea`/`CanvasView`. Its observable `width`/`height` drive the SwiftUI layout, also after undo/redo of a resize. Tools never touch undo: the canvas wraps each stroke in `beginChange()`/`endChange()` and calls `model.commit`.
- `Bitmap` is resizable in place (`resize` records a `ResizeStep`; `setSize` is the raw operation used by undo/redo). A shrink saves only the cut-off right and bottom strips. `UndoStack` holds `UndoEntry` = `.pixels(UndoStep)` or `.resize(ResizeStep)`; both are one step each in the 50-step limit.
- Tool previews (invariant 4) use a second, transparent `Bitmap` of the canvas size owned by `CanvasView`, drawn with the same engine routines, so the preview is pixel-exact with the result. Only the area of the last preview is cleared before the next one (measured with `beginChange`/`endChange` on the overlay). The overlay image is drawn over the picture only while a preview stroke runs (2026-12-07).
- Multi-stroke tools (2026-12-07): a tool reports `isComplete == false` after a mouse up to stay alive; `CanvasView` keeps it as `pendingTool`. Every press still runs inside `beginChange`/`endChange`, but unfinished strokes draw only on the overlay, so they add no undo step and the finished curve is exactly one (invariant 2). Ready for later tools like the text box or a polygon shape.
- The canvas redraws the whole view on every change (`needsDisplay = true`); fine at 800×600, revisit with dirty rects if drawing lags on large canvases.
- Engine types (`Bitmap`, `UndoStack`, `UndoStep`, `PixelColor`, `PixelRect`) are marked `nonisolated` so they work despite the MainActor default isolation and can later be used from background tasks.
- Undo recording is lazy: `Bitmap.beginChange()` / `endChange()` save "before" pixels only for the touched rectangle, growing it as drawing spreads, so a stroke needs no whole-canvas copy.

- Native macOS (SwiftUI + AppKit) instead of a web app: offline, exact left/right click and Ctrl handling, Swift practice
- Bitmap canvas (Core Graphics on an RGBA buffer) instead of SwiftUI `Canvas`/PencilKit: fill, eraser and picker need pixel access, like Paint
- RealityKit for 3D instead of SceneKit: SceneKit is soft-deprecated since WWDC25
- Undo stores dirty-rect snapshots only: keeps memory low on the 8 GB M1
- No external dependencies; local builds signed with the developer team, no App Store

## Session Notes

- Design and plan doc: https://claude.ai/artifact/Ssj1yRXASHc83WKEaVAYJT
- 2026-12-04: Read all six context files. Split Phase 0 into 4 units; finished unit 1 (engine + tests). Half-finished: nothing. Resume with unit 2 (`DocumentState` and template cleanup), after the owner decides the sandbox write-access question. Signing is fixed (13/13 tests pass in Xcode); docs now match the project settings and file names.
- 2026-12-04 (later): Sandbox write access approved and set; finished unit 2 (`DocumentState`, template cleanup). Half-finished: nothing. Resume with unit 3: `Canvas2D/CanvasView` (NSView) + pencil tool + Ctrl+Z/Y. Note: `KiraPaintApp.swift`/`ContentView.swift` still sit in the target root; moving them into `App/`/`UI/` is left for when those folders get more content.
- 2026-12-04 (later still): Unit 3 done in two steps (3a engine line drawing, 3b canvas + pencil). The owner first reported seeing only a white canvas; with temporary console logging the events and drawing were traced, a re-run then showed the black stroke, and the logging was removed (the first report was not reproduced, cause unknown). Not yet verified by hand: Ctrl+Z/Y reaching the canvas. Resume with that check, then unit 4 (`IO/ImageFile` PNG export + Save panel, Ctrl+S).
- 2026-12-04 (end): Unit 4 done in two steps (4a PNG writing, 4b save panel + Ctrl+S/Ctrl+Shift+S). Nothing half-finished. The owner then confirmed Ctrl+Z/Y and the save flow work in the running app, so Phase 0 is closed. Resume by planning Phase 1 (ribbon and tools, one feature unit at a time); first decide the default canvas size question.
- 2026-12-04 (session end): Phase 1 units 5–10 done in one session: ribbon shell with palette (5), canvas resize by mouse with undo (6), line-sample size picker (5b), eraser (7), fill bucket (8), color picker (9), plain round brush (10). Each engine change was done and tested before its tool. State at the end: build without warnings, 83/83 tests pass. Owner confirmed units 5, 5b, 6, 8, 9 by hand; the eraser's left button painting color 2 is intended (owner decision). Not yet confirmed by hand: unit 10 (brush) and the eraser's right-button color eraser. Nothing half-finished. Resume with: the owner's feedback on the brush, then unit 11 (shapes) — first the layout decision for the full ribbon (wider minimum window, second ribbon row, or scrolling ribbon), then the Paint behaviour of shapes written into `project-overview.md`, then code.
- 2026-12-07: Read all context files and summarized the state. GitHub remote set up and first push done (Phase 0 + units 5–10, `.gitignore`). Owner answers: units 7 and 10 confirmed, wider minimum window for the ribbon, simple shapes (commit on mouse up, adjusting later with selection). Shape behaviour written into `project-overview.md`; units 11a (engine) and 11b (line, rectangle, ellipse tools, preview overlay, Shapes ribbon group) done, 107/107 tests pass. Owner then confirmed 11a/11b and asked for a commit after every sub-unit (done: 11a/11b, 11c-1, 11c-2; pushing only when asked). 11c done in two steps (polygon engine, then the three tools), 122/122 tests pass. Pushed to GitHub at owner request, then 11d done in two steps (curve engine, curve tool with multi-stroke support in the canvas), 133/133 tests pass. Half-finished: nothing. Resume with: the owner's manual check of triangle, arrow, star and curve (3 drags, Enter/Esc, tool switch, Ctrl+Z during a curve); then unit 12 (text box) — first write Paint's text box behaviour into `project-overview.md` and ask the owner the open points.
- 2026-12-10: Read all context files. Owner confirmed 11c/11d (remark: arrow cannot be rotated — open question). Owner chose the simple text box with the Text bar shown only for the Text tool; behaviour written into `project-overview.md` and `ui-context.md` first. Unit 12 done in three commits (12a engine `drawText`, 12b `TextTool` + `TextBoxField` + canvas, 12c Text button + Text bar), 137/137 tests pass, no app warnings. Not pushed. Half-finished: nothing. Resume with: the owner's manual check of the text box (click and drag placement, typing with accents, wrapping and growing, font/size/color change while typing, click outside / Esc / tool change / Ctrl+S commit, Ctrl+Z throws away, undo afterwards); then unit 13 (selection) — first write Paint's selection behaviour into `project-overview.md`.
- Estimated effort: Phase 0 ~1 weekend, Phase 1 2–3, Phase 2 2–3, Phase 3 1–2 weekends
