# UI Context

## Theme

Light only, modelled on the Windows 11 Paint layout: a neutral light-grey
title/menu bar and ribbon, a grey workspace around a white canvas, and a blue
accent marking the selected tool and color 1. Familiarity with the school's
Windows Paint matters more than macOS conventions inside the ribbon and canvas;
standard macOS window chrome stays. Own icons only — no Microsoft artwork.

## Colors

All views use these tokens from `UI/Theme.swift` (`Color` / `NSColor`
extensions) — no hardcoded color literals in views. The palette swatches
(the 20 drawing colors) are data, not theme tokens.

| Role            | CSS Variable       | Value     |
| --------------- | ------------------ | --------- |
| Page background | `--bg-base`        | `#E9ECEF` (workspace around the canvas) |
| Surface         | `--bg-surface`     | `#F7F7F7` (menu bar, ribbon, status bar) |
| Primary text    | `--text-primary`   | `#1B1B1B` |
| Muted text      | `--text-muted`     | `#5F5F5F` |
| Primary accent  | `--accent-primary` | `#005FB8` |
| Border          | `--border-default` | `#D1D1D1` |
| Error           | `--state-error`    | `#C42B1C` |
| Success         | `--state-success`  | `#0F7B0F` |

Canvas default fill: `#FFFFFF`. In Swift the tokens are named
`Theme.bgBase`, `Theme.bgSurface`, `Theme.textPrimary`, `Theme.textMuted`,
`Theme.accent`, `Theme.border`, `Theme.error`, `Theme.success`.

## Typography

| Role      | Font                                  | Variable      |
| --------- | ------------------------------------- | ------------- |
| UI text   | SF Pro (system font, `.font(.system)`) | `--font-sans` |
| Code/mono | SF Mono (status bar numbers only)      | `--font-mono` |

The Text tool offers the fonts installed on the Mac via `NSFontManager`.

## Palette (provisional)

Twenty colors in two rows of ten, the classic Paint default palette. Left
click on a swatch sets color 1, right click (or Ctrl+click) sets color 2.
Values are provisional until compared with the school PC's Paint (open
question in `progress-tracker.md`). Each swatch shows its name as a tooltip.

| Row | Colors (hex) |
| --- | --- |
| 1 | Black `#000000`, Gray `#7F7F7F`, Dark red `#880015`, Red `#ED1C24`, Orange `#FF7F27`, Yellow `#FFF200`, Green `#22B14C`, Turquoise `#00A2E8`, Indigo `#3F48CC`, Purple `#A349A4` |
| 2 | White `#FFFFFF`, Light gray `#C3C3C3`, Brown `#B97A57`, Rose `#FFAEC9`, Gold `#FFC90E`, Light yellow `#EFE4B0`, Lime `#B5E61D`, Light turquoise `#99D9EA`, Blue-gray `#7092BE`, Lavender `#C8BFE7` |

Below the two palette rows a third row of 10 custom-color slots (empty
slots: a blank box with the border colour and a dashed outline), and at the
right end of the Colors group an "Edit colors" button (SF Symbol
`paintpalette`, title under it like the color wells) that opens the Edit
colors dialog (a centered sheet, `cornerRadius(10)` scale).

Size picker (line thickness) works like Paint's Size button: the button shows
a sample line of the current thickness, and clicking it opens a small menu of
four sample lines of 1, 3, 5 and 8 px (provisional). The child sees the line,
not a number; the selected sample has the accent border and 25 % accent fill.
The pixel value appears only in the tooltip and for VoiceOver. No slider
(a slider is Paint 3D behaviour, not Paint's).

Shapes group: one tool button per shape (SF Symbols `line.diagonal`,
`point.topleft.down.curvedto.point.bottomright.up` (curve), `rectangle`, `oval`, `triangle`, `arrowshape.right` / `.left` / `.up` / `.down` (one arrow button with a chevron menu: Right, Left, Up, Down arrow; the icon shows the last chosen one), `star` so far), then two small menu buttons labelled "Outline" and
"Fill" (as in Paint; the menu marks the chosen option): Outline (No outline,
Solid color) and Fill (No fill, Solid color). The minimum window width is
1240 pt so the whole ribbon (measured 1224 pt with the Image group's small
buttons, 2026-12-10) stays in one row: the Outline/Fill menu buttons take their natural width (~92 pt),
tool buttons are 2 pt apart,
groups 6 pt apart. Measure the ribbon (`NSHostingView.fittingSize`) when
adding ribbon controls and raise the minimum if needed.

Image group (first group of the ribbon): the Select button
(`rectangle.dashed` for a rectangular, `lasso` for a free-form selection)
with a small chevron menu next to it: Rectangular selection, Free-form
selection (checkmark on the current one; choosing one also selects the
tool). A selection is shown with the same dashed frame as a text box (a
free-form selection shows its dashed path while dragging, then its
bounding box); the cursor is an open hand over it. Right of the Select
button a column of small 20 pt command buttons (icon only, title in the
tooltip), as in Windows 11 Paint: Crop (`crop`, greyed out without a
selection), then Resize and skew and Rotate ▾ (added with their units).

Text: the Text tool button (`textformat`, title "Text") sits in the Tools
group after the color picker. While the Text tool is selected, a Text bar
appears as an extra row under the ribbon (as in Windows 11 Paint), on the
`--bg-surface` background with a bottom border: a font menu (installed font
families) and a size menu (8–72). It disappears when another tool is chosen.

## Border Radius

| Context           | Class                       |
| ----------------- | --------------------------- |
| Inline / small UI | `cornerRadius(4)` (tool and swatch buttons) |
| Cards / panels    | `cornerRadius(8)` (ribbon groups, 3D properties panel) |
| Modals / overlays | `cornerRadius(10)` (resize dialog, confirmations) |

## Component Library

No third-party component library. Plain SwiftUI controls plus small reusable
views in `UI/Ribbon/` (`RibbonGroup`, `ToolButton`, `ColorWell`,
`SizePicker`). Reuse these before adding new ribbon controls.

## Layout Patterns

- Main window: a thin 28 pt menu row (`--bg-surface`, 12 pt text) with File / Edit / View menus whose items show Paint's Ctrl shortcuts as text (the same items are in the Mac menu bar with Cmd shortcuts); a 2D/3D segmented switch on its right comes in Phase 2. The window title is "*name - KiraPaint" (* = unsaved changes)
- Ribbon below it with groups in Windows order: Image, Tools, Brushes, Shapes, Size, Colors; each group has its label under the buttons
- Center: scrollable/zoomable workspace (`--bg-base`) with the white canvas top-left and resize handles on its right edge, bottom edge and bottom-right corner; with View ▸ Rulers a 20 pt pixel ruler (`--bg-surface`, muted ticks, numbers at least 50 pt apart, accent mark at the mouse position) along its top and left edge; with View ▸ Gridlines thin lines between the pixels from 400 % zoom
- Right side: Layers panel (later phase) in 2D, properties panel (color, material, size) in 3D
- Bottom status bar (26 pt, `--bg-surface`, top border, 11 pt text, monospaced digits): icon + mouse position, icon + selection size, icon + canvas size on the left; on the right the zoom percentage, a − button, a 120 pt slider over the zoom levels and a + button. Shown/hidden with View ▸ Status Bar
- Dialogs (resize/skew, unsaved changes) are centered sheets

## Icons

SF Symbols where a clear match exists (e.g. `pencil`, `eraser`,
`paintbrush`, `eyedropper`, `textformat`, `magnifyingglass`,
`rectangle.dashed`), custom vector assets otherwise. Tool icons 20 pt in normal
mode, 28 pt in kid-size mode; selected tool shows an accent border and a 25 %
accent fill.
