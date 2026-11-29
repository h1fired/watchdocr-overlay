# WatchdOcr

A screen overlay that recognizes text inside a user-selected part of the screen, optionally translates it, and draws the result back over the original text.

## Language

### Recognition

**Selection Area**:
The rectangle of the screen the user selected for recognition.
_Avoid_: Zone, region, boundings (in conversation)

**Recognition**:
One pass of grabbing the Selection Area and running OCR on it.
_Avoid_: Scan, detection

**Recognition Scale**:
The factor the grabbed image is shrunk by before OCR; either **Adaptive** (chosen from the smallest text height of the previous Recognition of the same Selection Area, never enlarging) or **Original** (no shrinking).
_Avoid_: Resolution, zoom, quality

**OCR Box**:
The quadrilateral around one recognized line of text, in Selection Area coordinates.
_Avoid_: Bounding box, region, rect

**Part**:
The text of a single OCR Box, original or translated.
_Avoid_: Line, chunk, segment

### Modes

**Onetime mode**:
A workflow where one Recognition runs each time the user releases a new Selection Area.

**Live mode**:
A workflow where Recognition repeats on a fixed interval over the same Selection Area; it starts only after the Selection Area is released.
_Avoid_: Realtime, continuous

**Pause**:
Stopping Live mode Recognition while keeping the Selection Area; releasing a new Selection Area or entering Live mode again ends it.
_Avoid_: Stop, freeze

**Mode Session**:
The current mode together with the Selection Area and Pause state; decides when Recognition runs and which features each mode allows.
_Avoid_: Mode controller, mode state

### Display

**Visual Hint**:
The drawing placed over one OCR Box: a background that hides the original text, plus the Part drawn on top; Onetime mode only.
_Avoid_: Overlay box, label

**Visual Hint Style**:
The way Visual Hints are drawn; either **Solid** (plain dark background, default text color) or **Simple Inpaint** (background reconstructed from the surrounding image, text in the detected original color).
_Avoid_: Theme, mode

**Text Console**:
The panel at the bottom of the overlay showing the recognized and translated text with its status; Onetime mode only.
_Avoid_: Output box, log

**Text Viewer**:
The movable window keeping the latest recognized texts readable while the overlay is hidden; Live mode only.
_Avoid_: Subtitle window, popup

**Text Color Detection**:
Estimating the original text color and background color of each OCR Box from the grabbed image; used only by the Simple Inpaint style.

### Settings

**Setting**:
A value the user changes in the Settings window that is kept between launches; takes effect immediately.
_Avoid_: Preference, option, config

**Settings Section**:
A named set of Settings contributed either by the app itself or by one plugin; one entry in the Settings window navigation.
_Avoid_: Tab, page, group

**Config**:
A value fixed when the app is built; the user never changes it.
_Avoid_: Setting, constant

**Capabilities**:
What a plugin's backend can or cannot do (e.g. the smallest image it accepts); declared by the plugin, never changed by the user.
_Avoid_: Options, settings
