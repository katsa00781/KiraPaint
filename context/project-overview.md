# KiraPaint

## Overview

KiraPaint is a native macOS drawing app that reproduces the layout and
interaction model of Windows 11 Paint (plus the core operations of Paint 3D),
so that Kira, a 3rd-grade pupil, can practise at home on a Mac the same
skills she is taught on the school's Windows PCs. It runs fully offline,
needs no account, and is distributed only to the family's own Macs.

## Goals

1. Every Windows 11 Paint tool used in school (pencil, brushes, eraser, fill,
   color picker, shapes, text, selection, resize/rotate, undo/redo, save) works
   with the same layout and the same mouse/keyboard behaviour.
2. Left click paints with color 1, right click (and Ctrl+click) with color 2;
   Ctrl+Z/Y/C/V/X/A/S/N/O/W behave as on Windows.
3. A 3D mode covers the Paint 3D basics: insert a primitive shape, move,
   rotate, scale, color it, and place it in front of the 2D drawing.
4. The app stays responsive on a MacBook Air M1 with 8 GB RAM.

## Core User Flow

1. Kira opens KiraPaint; a blank white canvas appears in 2D mode.
2. She picks a tool and colors from the ribbon (left click = color 1,
   right click = color 2).
3. She draws, fills, adds shapes and text on the canvas; undoes mistakes
   with Ctrl+Z.
4. Optionally she switches to 3D mode, inserts shapes, moves/rotates/colors
   them over her 2D drawing.
5. She saves the picture with Ctrl+S (PNG/JPEG/BMP) or reopens an earlier one
   with Ctrl+O.

## Features

### 2D Painting (MVP)

- Pencil, brush (3–4 brush types), eraser, size picker on the ribbon
- Brush behaviour: the first version has one brush type, the plain Brush
  (owner decision 2026-12-04): a solid, round stroke whose diameter is the
  Size setting (1/3/5/8 px), painted with color 1 (left) or color 2 (right
  click, Ctrl+click). The pencil stays square-edged. Other brush types
  (calligraphy, airbrush, crayon, ...) may follow later, one unit each.
- Eraser behaviour (as in Paint): left button paints color 2 over everything
  it touches; right button (and Ctrl+click) is the "color eraser" that
  replaces only pixels of exactly color 1 with color 2 and leaves all other
  pixels alone. The eraser is a square of the Size setting (1/3/5/8 px,
  provisional — see progress-tracker open questions); one stroke is one undo
  step.
- Fill bucket (no tolerance, like Paint): one click fills the connected area
  of exactly the clicked color. Connected means up, down, left and right —
  not diagonally, so a one-pixel diagonal line closes an area. Left click
  fills with color 1, right click and Ctrl+click with color 2. One click is
  one undo step. Clicking an area that already has the fill color, or
  outside the canvas, does nothing and adds no undo step.
- Color picker (eyedropper): a left click sets color 1 to the color of the
  clicked pixel, a right click (or Ctrl+click) sets color 2. It never changes
  the picture: no undo step and the picture is not marked as unsaved. The
  picker stays the selected tool afterwards (provisional, see
  progress-tracker open questions).
- Shapes: line, curve, rectangle, ellipse, triangle, arrow, star; Shift
  constrains proportions; outline and fill options
- Shape behaviour (owner decision 2026-12-07, simple version): dragging
  shows only a preview; releasing the mouse draws the shape into the picture
  as one undo step. A click without dragging draws nothing. The shape is
  fitted into the box between the press and release points. Outline
  thickness is the Size setting (1/3/5/8 px); a rectangle and an ellipse keep
  their outline inside that box, a line has round ends. Colors as in Paint:
  left drag outlines with color 1 and fills with color 2, right drag (and
  Ctrl+drag) the other way round; a line uses the color of the button. The
  ribbon has an Outline menu (No outline, Solid color) and a Fill menu (No
  fill, Solid color); defaults: solid outline, no fill; with no outline and
  no fill nothing is drawn. Holding Shift makes a square / circle (side =
  the shorter side of the box, provisional) and snaps a line to
  horizontal, vertical or 45°. Paint's "adjust the shape after drawing"
  handles are left for the selection units (13–14). The curve (Paint's
  drag-then-bend tool) is its own unit.
- Triangle, arrow and star (2026-12-07, provisional until compared with the
  school PC) also fill the dragged box and work like the rectangle (colors,
  Outline/Fill menus, Shift = square box, one undo step). Triangle: apex at
  the top middle, base along the bottom edge. Arrow: Paint's right arrow —
  the head is the right half of the box, the shaft is the middle half of
  the box height. Star: a five-pointed star, one point straight up,
  stretched to the box. Thick outlines are drawn with round ends, kept
  inside the box. Paint's other variants (right triangle, 4- and 6-pointed
  stars, polygon, hexagon, ...) can follow later.
- Left, up and down arrows (owner decision 2026-12-10): the same arrow as
  the right arrow, mirrored or turned, filling the dragged box the same way:
  the left arrow has its head in the left half; the up arrow has its head
  in the top half and its shaft in the middle half of the box width; the
  down arrow is the up arrow upside down. Colors, Outline/Fill, Shift and
  undo work as for the other shapes. To keep the ribbon within 1200 pt the
  four arrows share one button with a small menu (like the Select button)
  instead of four buttons; the button shows the last chosen arrow.
- Curve (Paint's three-step curve, 2026-12-07, details provisional):
  1. Drag a straight line from the start to the end point.
  2. Press and drag anywhere: the curve bends towards the mouse; releasing
     fixes the first bend.
  3. Press and drag again: this sets the second bend; releasing draws the
     curve into the picture as one undo step.
  Until then only a preview is shown. The color is that of the button used
  for the first drag (left = color 1, right/Ctrl = color 2), the thickness
  is the Size setting, the ends are round; Outline/Fill do not apply.
  Choosing another tool, or pressing Enter or Esc, draws the unfinished
  curve as it is (also one undo step). Ctrl+Z during an unfinished curve
  throws the curve away and undoes nothing else. A first click without
  dragging starts nothing.
- Edit colors and custom colors (owner decision 2026-12-11, as Paint's
  rainbow "Edit colors" button; details provisional):
  1. An "Edit colors" button at the right end of the Colors group. A left
     click edits color 1, a right click or Ctrl+click edits color 2
     (invariant 5). It opens a dialog that starts with that color.
  2. The dialog has a color field (hue from left to right, saturation
     from top to bottom) and a brightness slider, a preview showing the
     new color next to the old one, and Red / Green / Blue (0–255) and
     Hex (#RRGGBB) fields that follow each other. OK sets the color,
     Cancel changes nothing.
  3. OK also puts the color into the next empty slot of a third palette
     row of 10 custom colors (empty slots show as blank boxes); when all
     ten are used, the oldest custom color is dropped and the others move
     left. A color that is already a custom color is not added twice.
     Custom colors work like the other swatches (left click = color 1,
     right click / Ctrl+click = color 2); empty slots do nothing. They are
     kept while the app runs (provisional; Paint also forgets them).
- Text box with font and size on the ribbon
- Text behaviour (owner decision 2026-12-10, simple version; details
  provisional until compared with the school PC):
  1. With the Text tool, a click places a text box at that point (200 px
     wide, provisional); a drag places a box of the dragged size. The box
     never reaches past the right edge of the canvas.
  2. Kira types into the box: letters with accents (á, é, ő, ű ...), Enter
     for a new line, Backspace, arrow keys, clicking inside the box moves
     the cursor. Text wraps at the box width; the box grows downwards when
     the text needs more room. A dashed frame shows the box.
  3. The text color is color 1 for a left click and color 2 for a right
     click or Ctrl+click (invariant 5); picking another palette color
     while typing recolors the text. The background is transparent; the
     text is smoothed (anti-aliased) as in Paint.
  4. Font and size apply to the whole box and can be changed while typing.
     They are chosen in a Text group that appears on the ribbon only while
     the Text tool is selected (as in Paint). Fonts: the fonts installed on
     the Mac; sizes: Paint's list 8–72 pt, measured as in Paint (1 pt =
     4/3 px); default Arial 12 pt (provisional; Paint uses Calibri 11,
     which a Mac usually does not have).
  5. A click outside the box, choosing another tool, Esc, or saving draws
     the text into the picture as one undo step. The click that ends the
     box does not start a new one. An empty box draws nothing and adds no
     undo step. Ctrl+Z while the box is open throws the text away and
     undoes nothing else.
  Bold/italic/underline, opaque background and moving/resizing the box
  after placing it are left for later.
- Rectangle and free-form selection, move, cut/copy/paste, delete, select all
- Selection behaviour (owner decisions 2026-12-10; details provisional
  until compared with the school PC). Built in three steps: rectangle
  selection with move, Delete and Ctrl+A; then the clipboard; then the
  free-form selection.
  1. The Select tool sits in the Image group, the first group of the
     ribbon (as in Paint). Dragging shows a dashed rectangle; releasing
     selects that area (the part inside the canvas). A click without
     dragging only removes an existing selection.
  2. Dragging inside the selection moves its content (the cursor shows a
     hand over it). The place it came from is filled with color 2, the
     background color, as in Paint. Parts moved past the canvas edge are
     cut off when the selection is placed. Mouse buttons and Ctrl have no
     color meaning for this tool.
  3. A press outside the selection, choosing another tool, Esc, Enter or
     saving places the selection: the whole move is one undo step. That
     press does not start a new selection. A selection that was never
     moved adds no undo step.
  4. Delete (the ⌫ key, and the forward-delete key) fills the selection
     with color 2 and removes it; one undo step.
  5. Ctrl+A selects the whole canvas and switches to the Select tool.
  6. Ctrl+Z with a moved selection throws the move away (the picture is
     as before the selection) and undoes nothing else; with an unmoved
     selection it removes the selection and undoes the last step as usual.
  7. Clipboard (the Mac clipboard, so pictures can go to and come from
     other apps, e.g. a browser): Ctrl+C copies the selection as an image;
     Ctrl+X copies it and then fills it with color 2 (one undo step);
     without a selection both do nothing. Ctrl+V pastes the clipboard image
     as a new selection at the top-left corner of the canvas, switches to
     the Select tool and can then be moved; placing it is one undo step,
     Ctrl+Z before that throws it away. Transparent parts of a pasted image
     become white (provisional). If the image is bigger than the canvas,
     the canvas first grows to fit it (at most 4000 × 4000, larger images
     are cut off; new area white) — this growth is its own undo step.
  8. Free-form selection: the Select button gets a small menu
     (Rectangular selection, Free-form selection, as in Paint). Free-form:
     dragging draws a dashed line that follows the mouse; releasing closes
     it with a straight line back to the start and selects the pixels
     inside. Moving, Delete and Ctrl+X affect only the pixels inside the
     shape; the rest of its bounding box stays unchanged. When copied, the
     parts of the box outside the shape are white (provisional).
  Resizing the selection with handles, Ctrl+drag to copy and Paint's
  "Transparent selection" are left for later.
- Canvas size: a fixed default size (800 × 600 px) that does not follow the
  window. The user changes it with the mouse like in Paint: drag the handle at
  the bottom-right corner (and the right and bottom edge handles); the size
  stays within 1 × 1 to 4000 × 4000 px. While dragging, a dashed outline shows
  the new size; the canvas changes when the mouse button is released.
  Shrinking cuts off the drawing, enlarging adds a white area (provisional,
  see progress-tracker open questions). Resizing is one undo step: undo
  restores the old size and the cut-off pixels.
- Resize/skew dialog (Ctrl+W), rotate, flip, crop to selection
- Image group behaviour (owner decisions 2026-12-10; details provisional
  until compared with the school PC). Next to the Select button three small
  buttons, one below the other, as in Windows 11 Paint: Crop, Resize and
  skew, Rotate ▾.
  1. Crop (also Ctrl+Shift+X): the canvas becomes the size of the
     selection and shows only its content (a free-form selection keeps its
     bounding box; the parts outside the shape become white). Without a
     selection it does nothing. One undo step.
  2. Rotate menu: Rotate right 90°, Rotate left 90°, Rotate 180°, Flip
     vertical, Flip horizontal. With a selection only the selection turns
     (it stays a selection, its top-left corner stays in place, and its old
     place gets color 2 when it is placed, like a move); without a
     selection the whole picture turns and the canvas swaps width and
     height for a 90° turn. One undo step.
  3. Resize and skew (also Ctrl+W) opens a dialog: Resize by Percentage
     (default 100 %) or Pixels, Horizontal and Vertical fields, a "Maintain
     aspect ratio" checkbox (on by default); Skew (degrees) Horizontal and
     Vertical (−89…89, default 0). OK applies, Cancel does nothing. It works
     on the selection if there is one, otherwise on the whole picture (the
     canvas takes the new size, at most 4000 × 4000; sizes are at least
     1 px). Resizing is smoothed; skewing slants the picture and makes the
     box larger, the new corners get color 2 (provisional). One undo step.
  4. Undo of a whole-picture crop, rotate, resize or skew restores the
     old size and pixels.
- Undo/redo, zoom (Ctrl+scroll), rulers, gridlines, status bar
  (cursor position, selection size, canvas size, zoom)
- View behaviour (owner decisions 2026-12-10; details provisional until
  compared with the school PC). Built in three steps: zoom and status bar,
  then gridlines, then rulers.
  1. Zoom levels 12.5 %, 25 %, 50 %, 100 %, 200 %, 300 %, 400 %, 500 %,
     600 %, 700 %, 800 %; the picture starts at 100 %. Ctrl+scroll wheel up
     zooms in one level, down zooms out (as in Paint); Ctrl+PageUp and
     Ctrl+PageDown do the same. A pinch on the Mac trackpad zooms smoothly
     between 12.5 % and 800 %. Zoomed pixels stay sharp squares (no
     blurring). Every tool works in picture pixels at any zoom (a 1 px
     pencil line is one picture pixel); the resize handles, text box and
     selection frames follow the zoom. The scroll position is not moved to
     keep the point under the mouse (provisional, simple version).
  2. Status bar at the bottom of the window (as in Paint): the picture
     pixel under the mouse ("x, y px", empty when the mouse is outside the
     picture), the selection size ("w × h px", only with a selection), the
     canvas size ("w × h px"), and on the right the zoom: a − button, a
     slider over the levels, a + button and the percentage. Numbers use
     the monospaced font.
  3. Gridlines: thin grey lines between the pixels, shown only from 400 %
     zoom up (provisional), switched on and off in the View menu (off at
     start).
  4. Rulers: a pixel ruler along the top and left edge of the workspace
     that follows zoom and scrolling and marks the mouse position, switched
     on and off in the View menu (off at start).
  5. The View menu of the Mac menu bar has Zoom in, Zoom out, Actual size
     (100 %), Rulers, Gridlines and Status bar (on at start); in unit 16
     they also move into the Paint-like menu inside the window.
- New, Open, Save, Save As (PNG, JPEG, BMP)
- Save (Ctrl+S) writes to the current file, or asks for a name the first
  time; Save As (Ctrl+Shift+S) always asks. A failed save shows an alert and
  leaves the picture marked as unsaved. (Phase 0 saves PNG only.)
- File and menu behaviour (owner decisions 2026-12-10; details
  provisional until compared with the school PC):
  1. A thin menu row above the ribbon with File, Edit and View, as in
     Windows 11 Paint; the same items are also in the Mac menu bar.
     File: New (Ctrl+N), Open (Ctrl+O), Save (Ctrl+S), Save as
     (Ctrl+Shift+S). Edit: Undo (Ctrl+Z), Redo (Ctrl+Y), Cut (Ctrl+X),
     Copy (Ctrl+C), Paste (Ctrl+V), Select all (Ctrl+A), Delete. View: Zoom
     in, Zoom out, Actual size, Rulers, Gridlines, Status bar. The menu rows
     show the Ctrl shortcuts as text, since the Mac menu bar's own shortcuts
     use Cmd.
  2. New starts an empty white 800 × 600 picture; Open reads a PNG, JPEG
     or BMP file chosen in an open panel. Both clear the undo history and
     reset the zoom to 100 %. If the picture has unsaved changes, a dialog
     asks first: Save, Don't Save, Cancel (Save works like Ctrl+S; if that
     is cancelled or fails, nothing else happens).
  3. Opened pictures larger than 4000 × 4000 are shrunk, keeping their
     proportions, to fit 4000 × 4000, and a short message says so.
     Transparent parts become white. Files that are not readable images
     show an error message and change nothing.
  4. Save writes to the opened or last saved file in its own format
     (PNG, JPEG or BMP); Save as lets Kira choose the name and the format
     (PNG is the default). JPEG is saved at high quality.
  5. The window title shows the file name ("Untitled" before the first
     save) and marks unsaved changes.
  6. Closing the window or quitting the app with unsaved changes asks the
     same Save / Don't Save / Cancel question.

### 3D Mode

- Insert 3D primitives: cube, sphere, cylinder, cone, pyramid
- Move, rotate on 3 axes, scale the selected object
- Color and material (matte, glossy, metal) in a right-side properties panel
- The current 2D drawing is shown as the backdrop of the 3D scene

### Later

- Layers panel (Windows 11 Paint layers)
- Kid-size icon toggle, autosave, practice tasks
  (e.g. "Draw a red circle and fill it with blue")

## Scope

### In Scope

- Native macOS app, single main window, offline, local files only
- Windows 11 Paint layout and behaviour for the tools listed above
- Basic Paint 3D operations in a 2D/3D mode switch

### Out of Scope

- Copying Microsoft icons, logos or branding
- Windows 11 Paint AI features (Cocreator, background removal,
  generative fill)
- App Store distribution, accounts, cloud sync
- iPad/iOS version
- Dark theme

## Success Criteria

1. Kira can draw a picture with pencil, shapes, fill and text, undo a mistake
   with Ctrl+Z, and save it as PNG without help.
2. Right click (and Ctrl+click) paints with color 2 in every painting tool.
3. In 3D mode a cube can be inserted, rotated, colored and placed over the
   2D drawing.
4. `xcodebuild test` passes (flood fill, undo stack, image export tests).
