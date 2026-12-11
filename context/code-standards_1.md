# Code Standards

## General

- Keep modules small and single-purpose; one tool per file in `Canvas2D/Tools/`
- Fix root causes, do not layer workarounds
- Do not mix SwiftUI view code with pixel or 3D logic
- Match Windows 11 Paint behaviour when in doubt; note any deviation in `progress-tracker.md`

## Swift

- Swift 5 language mode with approachable concurrency; default actor isolation is `MainActor`, so pure engine types (`Engine/`, `IO/`) are marked `nonisolated`; no warnings left in the build
- UI and canvas code runs on `@MainActor`; heavy pixel work (flood fill on large canvases) may move to a background task returning a new buffer
- Avoid force unwraps (`!`) and `try!` outside tests
- Prefer value types (`struct`, `enum`) for tools, colors and undo steps
- Validate files read from disk (size limits, supported formats) before decoding

## SwiftUI + AppKit

- SwiftUI for all chrome; AppKit only for `CanvasView` (via `NSViewRepresentable`), open/save panels, `TextBoxField` (an `NSTextView` used only for typing into a text box on the canvas), `NSFontManager` for the Text bar's font list, `NSPasteboard` in `IO/Clipboard`, `WindowCloseGuard` + `AppDelegate` (asking to save before closing the window or quitting, which SwiftUI cannot stop), the save/open panels and alerts in `IO/SavePanel`, and the small `ClickCatcher` view in `UI/Ribbon/` that reports left, right and Ctrl+click on ribbon swatches (SwiftUI cannot detect right clicks)
- State lives in `DocumentState` (`@Observable`), injected with `.environment`; views do not own document state
- Keyboard shortcuts are declared once in `App/AppCommands.swift`; Ctrl variants are handled in `CanvasView.performKeyEquivalent`
- RealityKit content is built in `SceneModel`; `Scene3DView` only displays it and forwards gestures

## Styling

- Use `Theme` tokens — no color literals in views
- Follow the corner radius scale defined in `ui-context.md`
- Ribbon group order and labels follow `ui-context.md` Layout Patterns

## API Routes

- There are no network APIs or server routes; the app makes no network calls
- Public functions of `Engine/` and `IO/` are the internal API: document their inputs and failure cases
- File operations return `Result`/throw typed errors and show a user-facing alert on failure

## Data and Storage

- Pictures are stored only as image files (PNG, JPEG, BMP) chosen by the user
- Undo steps store only the changed rectangle (before/after), never whole-canvas copies per stroke
- Maximum canvas size 4000 × 4000 px
- UserDefaults holds preferences only, never image data

## File Organization

- `App/` — entry point, window, menu commands, shortcuts
- `State/` — `DocumentState` and small value types
- `UI/` — SwiftUI views (`Ribbon/`, `StatusBar`, `ModeSwitch`, `Dialogs/`, `Theme.swift`)
- `Canvas2D/` — `CanvasView`, `Tools/`, `Engine/`
- `Scene3D/` — RealityKit view, scene model, gizmos, materials
- `IO/` — image file read/write, clipboard, autosave
- `Tests/` — Swift Testing tests for `Engine/` and `IO/`
