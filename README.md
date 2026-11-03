# Snip

Snip is a free, open-source macOS menu-bar app for snipping the screen, annotating the snip, and pinning it on screen.

![Annotating a snip](docs/images/snip-annotate.png)

| Selecting an area | Preferences |
|---|---|
| ![Selecting an area](docs/images/snip-select.png) | ![Preferences](docs/images/preferences.png) |

## Features

- **Snip** a window with one click or any area by dragging. Output is at the display's native pixel resolution, and the mouse cursor is never captured.
- **Annotate** with rectangle, line, arrow, pencil, marker, and text tools. Text supports Japanese input and can be scaled and rotated.
- **Redact** with mosaic and blur. The original pixels cannot be recovered from the saved image.
- **Copy, save, or pin** the result. Save as PNG or JPEG; existing files are never overwritten.
- **Pin** a snip above all other windows, on every Space, including full-screen apps.
- **Auto Save** each new selection to a folder as soon as it is made (optional).
- **Configurable** snip hotkey, image format, save folders, filename pattern, and interface font. Appearance follows the system light/dark setting and accent color.
- **Automatic updates** through Sparkle: Snip checks for new versions and installs them when you agree.

## Installation

Requirements: macOS 14 or later on Apple Silicon.

1. Download `Snip-<version>.dmg` from the [latest release](https://github.com/lvcas0x1/snip/releases/latest).
2. Open the DMG and drag **Snip** to **Applications**.
3. Open Snip once. The app is not notarized, so macOS blocks it the first time: go to **System Settings > Privacy & Security** and click **Open Anyway**.
4. Grant **Screen Recording** in **System Settings > Privacy & Security > Screen Recording** when Snip asks. Snip shows an onboarding window until the permission is granted.

### Updates

Snip checks for updates automatically and asks before installing one. To check now, right-click the menu-bar icon and choose **Update**. Updates keep the Screen Recording permission.

If you installed a version without **Update** in its menu, install the latest release once by hand as above; later versions update themselves.

Snip has no Dock icon. Look for the camera icon in the menu bar. No Accessibility permission is needed.

## Usage

Start a snip with the hotkey (default **⌥/**, Option+/) or a left click on the menu-bar icon. A right click on the icon opens the menu (Snip, Preferences, Quit).

### Snipping

| Action | How |
|---|---|
| Select a window | Move over it and click |
| Select an area | Drag; resize with the handles, move by dragging inside |
| Abort | Esc, right-click (when no tool is active), the Close button, or a click outside the selection |
| Copy | Return, ⌘C, or the Copy button |
| Save | ⌘S or the Save button |
| Pin | The Pin button |

The selection size is shown in pixels. The Save panel opens in the save folder (default `~/Pictures/Snip`). Auto Save writes to `~/Pictures/Snip/Auto` by default, without annotations.

### Annotating

After selecting an area, pick a tool in the toolbar.

| Action | How |
|---|---|
| Line or polyline | Drag for a single line, or click points and right-click to finish |
| Switch line / arrow | Tab |
| Text | Click to place, type, Esc to finish |
| Scale / rotate text | Drag a corner / drag the top handle (while editing) |
| Snap rotation to 0/90/180/270° | Hold Shift while rotating |
| Level rotated text | Hold Shift when grabbing a corner |
| Pen width (1–24 pt) | Scroll, or the 1 / 2 keys |
| Color | Palette, custom color, and alpha (0–255) |
| Undo / redo / clear all | ⌘Z / ⌘Y / ⇧⌘Z |
| Hide or show annotation controls | Space |

### Pins

Drag a pin to move it. Click it and press **Esc**, or right-click it, to close it.

### Preferences

Open **Preferences** from the menu-bar menu to change the snip hotkey, image format, save folder, Auto Save and its folder, filename pattern, and interface font.
The filename pattern uses `{...}` groups in `DateFormatter` syntax, for example `Snip {yyyy-MM-dd HH.mm.ss}`.

## Known limitations

- macOS 15.0 and 15.1 refuse to register Option-only hotkeys such as the default ⌥/. On those versions pick another combination in Preferences.
- Text can be scaled and rotated only while it is being edited; finished text cannot be re-edited.
- A mosaic or blur placed over earlier annotations also hides those annotations inside its area.
- Pins cannot be scaled, rotated, or flipped, and are not restored after the app quits.
- Window detection selects whole windows only, not UI elements inside a window.
- Dual-display behavior has not been tested on two physical displays.

## Contributing

Build instructions, project layout, and dependencies: [README-dev.md](README-dev.md).

## License

[MIT](LICENSE)
