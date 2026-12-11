# Architecture Context

## Stack

| Layer      | Technology                                              | Role                                                                 |
| ---------- | ------------------------------------------------------- | -------------------------------------------------------------------- |
| Language   | Swift 5 language mode, Xcode 27                         | Approachable concurrency, default actor isolation `MainActor`; deployment target macOS 27 |
| UI         | SwiftUI                                                 | Window, ribbon, status bar, panels, dialogs; `@Observable` state     |
| Canvas     | AppKit `NSView` subclass via `NSViewRepresentable`      | Separate left/right mouse events, cursor, keyboard (Ctrl shortcuts)  |
| Rendering  | Core Graphics `CGContext` on an RGBA8 bitmap buffer     | Pixel-exact brushes, shapes, fill, eraser, picker                    |
| 3D         | RealityKit (`RealityView`, `ModelEntity`, `MeshResource`) | 3D mode: primitives, materials, transforms (SceneKit is soft-deprecated) |
| File I/O   | ImageIO (`CGImageSource`/`CGImageDestination`), `NSOpenPanel`/`NSSavePanel` | Open/save PNG, JPEG, BMP                     |
| Settings   | `@AppStorage` (UserDefaults)                            | Last colors, brush size, kid-size toggle                             |
| Tests      | Swift Testing                                           | Flood fill, undo stack, image export                                 |
| Auth       | None                                                    | Local single-user app                                                |
| Database   | None                                                    | Images are plain files on disk                                       |

## System Boundaries

- `App/` — app entry point, window setup, menu commands (`AppCommands.swift`: File/Edit/View in the Mac menu bar via `FocusedValues.canvas`) and Ctrl/Cmd keyboard shortcuts; the in-window File/Edit/View row is `UI/MenuRow`
- `State/` — `DocumentState` (@Observable): active tool, color 1/2, brush size, 2D/3D mode, dirty flag; small value types (`ToolKind`, `ColorPair`)
- `UI/` — SwiftUI views only: `MainWindow`, `Ribbon/`, `StatusBar`, `ModeSwitch`, `Dialogs/`, 3D properties panel; no pixel logic
- `Canvas2D/` — `CanvasView` (NSView) event handling and drawing of the bitmap + tool preview
- `Canvas2D/Tools/` — one struct per tool conforming to the `Tool` protocol (`mouseDown`, `mouseDragged`, `mouseUp`, `drawPreview`)
- `Canvas2D/Engine/` — `Bitmap` (pixel buffer + CGContext), `FloodFill`, `UndoStack`; no AppKit/SwiftUI imports
- `Scene3D/` — `Scene3DView` (RealityView), `SceneModel`, gizmo/transform handling, materials
- `IO/` — `ImageFile` (ImageIO read/write), `Clipboard` (pictures to and from the Mac clipboard via `NSPasteboard`), autosave
- `Tests/` — unit tests for `Engine/` and `IO/`

## Storage Model

- **Image files on disk**: the user's pictures as PNG, JPEG or BMP, chosen via open/save panels
- **In memory**: the canvas bitmap, the undo stack (dirty-rect snapshots), the 3D scene
- **UserDefaults**: UI preferences only (colors, brush size, kid-size toggle)
- **Autosave folder** (later phase): `~/Library/Application Support/KiraPaint/Autosave/`

## Auth and Access Model

- No sign-in; the app is used by one child on a family Mac
- Files are accessed only through user-chosen open/save panels and the app's own Application Support folder
- No network access is required or used

## Invariants

1. All pixel changes go through `Canvas2D/Engine/Bitmap`; views never write pixels directly.
2. Every committed drawing operation pushes exactly one undo step containing only its changed rectangle (max 50 steps).
3. `DocumentState` is the single source of truth for tool, colors and mode; switching 2D/3D never discards the 2D bitmap.
4. Tool previews (e.g. a rectangle being dragged) are drawn on an overlay and written to the bitmap only on commit.
5. Right click and Ctrl+click always mean color 2 in painting tools.
6. No external dependencies (no Swift packages) and no network calls.
