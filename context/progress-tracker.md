# Progress Tracker

Update this file after every meaningful implementation
change.

## Current Phase

- Phase 0 (prototype) — complete (2026-12-04)
- Phase 1 (2D MVP) — in progress: units 5–10 done (ribbon, canvas resize, size picker, eraser, fill bucket, color picker, round brush); units 11–16 open

## Current Goal

- Unit 11: shapes (line, curve, rectangle, ellipse, triangle, arrow, star; Shift constrains proportions; outline and fill options). First read the Paint behaviour, decide the ribbon layout (see the layout note under Next Up) and ask the owner about the open points before coding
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

## In Progress

- Nothing half-finished. Unit 10 (round brush) is complete in code (83/83 tests pass, build without warnings) but not yet tried by hand by the owner; the right-button color eraser (unit 7) and its undo were also not reported back.

## Next Up

- Phase 1 units, in this order (agreed 2026-12-04; one unit at a time, Paint behaviour written into the context files before each):
  - 5: ribbon shell — done and confirmed by the owner
  - 6: canvas resize by mouse — done and confirmed by the owner
  - 7: eraser — done; owner tried it, left button painting color 2 is intended (see Architecture Decisions); right-button color eraser and undo not yet reported back
  - 8: fill bucket — done and confirmed by the owner
  - 9: color picker — done and confirmed by the owner
  - 10: brush — plain round Brush done, awaiting the owner's manual check; further brush types (calligraphy, airbrush, crayon) optional, one unit each, only if the owner asks
  - 11–12: shapes, text box
  - Layout note: the ribbon is now ~690 pt wide in a 720 pt minimum window; the Shapes group will not fit — decide then between a wider minimum window, a second ribbon row, or a horizontally scrolling ribbon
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
- Doc says `Tests/` folder; the Xcode test target folder is `KiraPaintTests/` — tests live there.

## Architecture Decisions

- Canvas size is fixed (default 800×600) and changed only by dragging resize handles, as in Paint (owner decision 2026-12-04); the canvas never follows the window size.
- The eraser is Paint-faithful (owner decision 2026-12-04): left button paints color 2, the background color, so with a non-white color 2 it paints that color. Kira is meant to learn that color 2 is the background; "always white" was considered and rejected.
- Docs follow the project settings (decided 2026-12-04): Swift 5 language mode with approachable concurrency, default actor isolation `MainActor`, deployment target macOS 27, Xcode 27. Context files keep their on-disk names `code-standards_1.md` and `ai-workflow-rules_1.md`; `Claude.md` references them by those names.
- `CanvasModel` (`Canvas2D/CanvasModel.swift`, @Observable) owns the `Bitmap` and the `UndoStack`; `ContentView` holds it in `@State` and passes it to `CanvasArea`/`CanvasView`. Its observable `width`/`height` drive the SwiftUI layout, also after undo/redo of a resize. Tools never touch undo: the canvas wraps each stroke in `beginChange()`/`endChange()` and calls `model.commit`.
- `Bitmap` is resizable in place (`resize` records a `ResizeStep`; `setSize` is the raw operation used by undo/redo). A shrink saves only the cut-off right and bottom strips. `UndoStack` holds `UndoEntry` = `.pixels(UndoStep)` or `.resize(ResizeStep)`; both are one step each in the 50-step limit.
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
- Estimated effort: Phase 0 ~1 weekend, Phase 1 2–3, Phase 2 2–3, Phase 3 1–2 weekends
