# mtg-kallax-drawers

3D printed drawers for an MTG collection in an IKEA Kallax cube used as a room divider: 6 housings (2 columns × 3 rows) per cube, 2 drawers in each housing, half-deep drawers from both sides, so 24 drawers per cube. The housings are printed standing on their end face (the depth of the Kallax is the print axis z), with walls made of a single corrugated sheet. Nothing is glued or welded: keys and two bolts per housing hold everything, so the design works in any material (ABS and PETG so far; the front halves of a cube in one material, the back halves in another).

Done: the corrugated walls, the keys joining the housings, the housing half, the stop frame, the drawer with its tongues, handle and separators. Next: the follower.

## Files

| file                      | content                                                                                       |
|---------------------------|-----------------------------------------------------------------------------------------------|
| `kallax-defaults.scad`    | default values of all parameters, the only file to tune                                       |
| `kallax-corrugation.scad` | `kd_corrugated_sheet`: the corrugated sheet with any tilt of its ridges                       |
| `kallax-keys.scad`        | posts, key pockets, the outer keys (X / V / I) and the joint keys (X / V / P)                 |
| `kallax-drawer.scad`      | the drawer, its tongues, handle and separators                                                |
| `kallax-housing.scad`     | sizes derived from the Kallax, `kd_tube`, `kd_housing_half`, `kd_stop_frame`                  |
| `test-segment.scad`       | print file: a drawer segment in a short ring of a housing, with the small parts               |
| `drawer.scad`             | print file: drawer, tongue, handle, separators, label flap, front label, adapter, assembly    |
| `housing.scad`            | print file: housing half, stop frame, all keys of a cube, assembly preview                    |
| `test-keys.scad`          | print file: pieces of real housings (both ends), test keys, a frame coupon                    |
| `test-cells.scad`         | print file: one drawer slot at real size, per tilt (done, 45 deg chosen)                      |
| `parts/<set>/<name>.scad` | one file per printed part: `use<>` of a print file and one call of its `<file>_part()` module |
| `Makefile`                | exports the parts to `stl/<set>/<name>.stl` with the `openscad.mk` of the repository          |

The libraries expect solidpp at `../../../../lib/solidpp/solidpp.scad` and deez-nuts at `../../../../lib/deez-nuts/deez-nuts.scad` (both with `use<>`; deez-nuts keeps its own solidpp in its own scope). Adjust the paths in `kallax-*.scad` if your deez-nuts lives elsewhere. deez-nuts makes the nut slots and the countersinks of the stop frame bolts.

## Parameters

Every module takes all of its parameters as arguments, and the defaults of the arguments are the `KD_*` variables of `kallax-defaults.scad`. The libraries do not include the defaults themselves; a print file includes one defaults file first, then the libraries:

```openscad
include<kallax-defaults.scad>
include<kallax-corrugation.scad>
include<kallax-keys.scad>
include<kallax-housing.scad>
```

- **Tune the working version** in `kallax-defaults.scad`.
- **A second instance** (polished separately, the working version untouched): copy the defaults to e.g. `kallax-defaults-v2.scad`, copy the print file and change its first include.
- **One value for one export**: `openscad -D 'KD_KEY_CLEARANCE=0.2' -D 'PART="keys"' -o ... test-keys.scad` on the print file (`-D` is applied after the file, so it overrides the include). This is outside of make: the `parts/` files reach the print files through `use<>`, where `-D` does not reach. For a variant to keep, copy the defaults and the print file (as above) and add a part file for it.
- **Derived values** are functions with the same defaults, e.g. `kd_slot_size()`, `kd_half_depth()`, `kd_slot_bevel()`, `kd_pocket_walls()`, `kd_key_counts()`. The print files echo the important ones (`[KD] ...` lines in the console).

All names of the project start with `kd_` / `KD_`.

## Corrugated sheet

The wall is a single sheet folded into a trapezoidal wave. Its in-layer width is `KD_SHEET_T` everywhere (1.3 mm: one loop of 2 lines of a 0.6 nozzle), so the slicer prints just that loop, no skins and no infill. The crest flats touch both faces of the wall: the drawers slide on them and the neighbouring housings rest on them.

| parameter          | default | meaning                                            |
|--------------------|---------|----------------------------------------------------|
| `KD_CORR_ENVELOPE` | 3       | wall thickness, crest to crest                     |
| `KD_SHEET_T`       | 1.3     | width of the sheet in a layer                      |
| `KD_CORR_PITCH`    | 10      | pitch, perpendicular to the ridges                 |
| `KD_CORR_FLANK`    | 45      | flank angle of the trapezoid                       |
| `KD_CORR_TILT`     | 45      | ridges from the print axis: 0 along z, 90 across z |
| `KD_CORR_PHASE`    | 0       | shift of the wave in pitches (0: a crest centred)  |

The tilt is implemented as a sheared extrusion: every layer is the same outline (the wave stretched by `1/cos(tilt)`), shifted by `z*tan(tilt)`, and cut to the wall by one intersection with a box. Tilt 0 is a plain extrusion and tilt 90 a profile extruded sideways.

Test cells (one drawer slot at real size, 120 mm tall), printed:

| tilt | in-layer section                   | flank overhang | result                                   |
|------|------------------------------------|----------------|------------------------------------------|
| 0    | wave, pitch 10, flanks 45 deg      | 0 deg          | wavy along z                             |
| 45   | wave, pitch 14.1, flanks 35 deg    | 30 deg         | best compromise, some bed adhesion issue |
| 90   | straight line, steps 0.3 per layer | 45 deg         | bad bed adhesion                         |

The housing therefore uses tilt 45 and a solid rim at the bed end.

The tube (`kd_tube`) is symmetric by 180 deg about its axis: the top wall is the bottom one rotated, the left wall the right one. The tilted ridges of the touching walls of two neighbours therefore cross at 90 deg and cannot nest.

## Keys and posts

A key is a flat part: arms with a round blob at each end. Each blob sits in a pocket inside a post of one housing; the arm reaches it through a channel from the junction.

**Outer keys** sit in the pockets of the outer end faces (on top as printed, no bridges) and join neighbouring housings:

| key | blobs | where                                                            | per cube (both faces) |
|-----|-------|------------------------------------------------------------------|-----------------------|
| X   | 4     | where the corners of four housings meet                          | 4                     |
| V   | 2     | where the corners of two housings meet at the edge of the grid   | 12                    |
| I   | 2     | where the divider posts of two stacked housings meet (mid-width) | 8                     |

**Joint keys** are twice as long (`2 × KD_KEY_DEPTH + KD_FRAMES × KD_FRAME_T`, 18.5 mm): they run from the corner pockets of the joint end of one half, through the cutouts in the corners of the stop frame, into the other half. They join the two halves of each housing and the neighbours at the same time. The joint pockets are on the bed when printed, so their ceilings are bridges; they are deeper than the key reaches by `KD_KEY_SAG` (1 mm), so a sagging ceiling never touches the key. The divider ends of the joint carry the bolts of the stop frame instead of a key.

| key | blobs | where                                                          | per cube |
|-----|-------|----------------------------------------------------------------|----------|
| X   | 4     | where the corners of four housings meet                        | 2        |
| V   | 2     | where the corners of two housings meet at the edge of the grid | 6        |
| P   | 1     | a corner of the grid: joins only the two halves of one housing | 4        |

The keys at the outer faces lock the housings against sliding along the depth (the load from pulling the drawers and from the detent): the front keys stop a housing moving in, the back keys stop it moving out. The joint keys hold the halves together by their press fit; the double-sided tape under the bottom row keeps each block of halves in place. The blobs, wider than the arms, also hold the housings together in x and y. The blobs carry crush ribs for a press fit; the outer keys have a stepped lead-in on their top end (push it in first), the joint keys on both ends.

**Fixed geometry and fit are separate, and the fit is tuned on the keys only.** The posts and the pockets (blob, channel, offset, depth) are fixed geometry of the housing: they set the drawer clearance, and printed housings must stay valid. When the keys don't fit, only the keys (the smallest parts) are reprinted:

- `KD_KEY_CLEARANCE` is taken off every surface of a key, per side: blob `KD_KEY_BLOB_D − 2 × clearance`, arm `KD_KEY_ARM_W − 2 × clearance`. The pockets are a little larger than before (3.6 / 2.2) to leave material to remove; the default keys come out at 3.3 / 1.9.
- `KD_KEY_INTERFERENCE` puts the crush rib tips over the key blob; the ribs press into the pocket by interference − clearance per side (0.1 with the defaults). Raising the clearance loosens every surface of the key by the same amount.
- `KD_KEY_GAP` is the gap between neighbouring housings the keys bridge: each blob moves gap/2 further from the junction, and the V key gets a bridge across the gap.

The gap the housings are designed with is a separate, fixed parameter, `KD_GRID_GAP` (0.2): the housings are smaller by it, so the grid still fills the 335 × 335 opening. Keep the two equal unless the printed housings turn out to meet differently; then change only `KD_KEY_GAP`.

| parameter             | default   | kind  | meaning                                                        |
|-----------------------|-----------|-------|----------------------------------------------------------------|
| `KD_CORNER_POST`      | 7.7       | fixed | square post in each outer corner                               |
| `KD_CORNER_CHAMFER`   | 2.25      | fixed | leg of the chamfer on its inner corner                         |
| `KD_DIVIDER_POST`     | 11.5      | fixed | divider post: the triangle abs(x) + y ≤ 11.5 on the outer face |
| `KD_KEY_OFFSET`       | 3.85      | fixed | blob centres from the outer faces                              |
| `KD_KEY_BLOB_D`       | 3.6       | fixed | pocket blob diameter                                           |
| `KD_KEY_ARM_W`        | 2.2       | fixed | pocket channel width                                           |
| `KD_KEY_DEPTH`        | 8         | fixed | pocket depth (the keys reach)                                  |
| `KD_KEY_SAG`          | 1         | fixed | joint pockets deeper than the joint keys reach (z-clearance)   |
| `KD_GRID_GAP`         | 0.2       | fixed | gap the housings are sized for                                 |
| `KD_KEY_CLEARANCE`    | 0.15      | fit   | taken off every key surface, per side                          |
| `KD_KEY_INTERFERENCE` | 0.25      | fit   | rib tips over the key blob (press = interference − clearance)  |
| `KD_KEY_CRUSH`        | [8, 0.25] | fit   | crush ribs on a blob [count, depth]                            |
| `KD_KEY_GAP`          | 0.2       | fit   | gap between housings the keys bridge                           |
| `KD_KEY_RECESS`       | 0.3       | fit   | outer key below the end face                                   |

`kd_key_report()` echoes the key sizes and the walls around the pockets, and warns when a key arm gets thinner than 2 lines or a pocket wall thinner than 3. The posts fill the slot corners up to a 45 deg bevel of 7.15 (`kd_slot_bevel()`), whatever the fit.

Where a channel leaves the corner, the two wedges between the channel and the outer faces are thin (0.6 mm at 2 mm from the corner, 1.3 mm at 3 mm); the slicer may drop their tips, which only widens the mouth of the pocket. The walls around the blobs are at least 2.05 mm.

**The drawer** needs a 45 deg bevel on its four long edges: about 6.9 mm leg on the outside with 0.5 mm clearance. With 2 mm drawer walls the inside bevel is 5.7 mm; the rounded corners of a 63 or 66 mm card clear it, a double-sleeved 67 mm card rests on it about 0.3 mm above the floor.

## Housing half

`kd_housing_half()` is one half of a housing as printed: the joint end on the bed, the outer end on top. Both halves of a housing are the same part; in the housing one of them is turned by 180 deg about the vertical axis.

- **Walls**: the corrugated tube, 167.4 × 111.53 (335 minus the grid gaps, divided by 2 and 3), depth 191.25: what the stop frame leaves of the 385, halved (`kd_half_depth()`, with `KD_FRAMES` frames), so both ends of the housing are flush with the Kallax.
- **Divider**: a corrugated sheet of `KD_DIVIDER_ENVELOPE` between the two slots, with a triangular post at both ends (`KD_DIVIDER_POST` = 11.5: room for the M3 nut, and it still stays inside the bevel the corner posts set for the drawer).
- **Slots**: 79.2 × 105.53 crest to crest.
- **Outer key pockets** in the outer end, on top: 4 corners + 2 divider posts, open upwards.
- **Joint key pockets** in the joint end, on the bed: the 4 corners, `KD_KEY_DEPTH + KD_KEY_SAG` deep.
- **Bolts of the stop frame** at both divider ends of the joint end: an M3 hole along the depth and a captured nut `KD_NUT_Z` (4 mm) from the joint face. The nut slot opens to the outer face of the divider post: slide the nut in from there before stacking; the neighbour (or the Kallax floor) covers the opening, and the bolt keeps the nut in place.
- **Rim** at the joint end, on the bed: the walls solid for the first `KD_RIM_H` (2 mm), cut every `KD_RIM_PERIOD` (20) by `KD_RIM_CUT` (7, about half the in-layer wave pitch, so each cut leaves a bend of the wave that can give). `KD_RIM_CUT = 0` makes it closed, `KD_RIM_H = 0` removes it.
- **Sacrificial fins** (`KD_FINS`, on by default; off for low-warp materials such as PETG) on the four outer corners: vertical triangles along the corner diagonal, `KD_FIN_LENGTH` (12) on the bed and `KD_FIN_HEIGHT` (48) up the corner (1:4), `KD_FIN_T` (1.3) thick, `KD_FIN_GAP` (0.3) from the corner and joined to it by break-off teeth (1 line wide, 0.9 tall, every 3 mm). They hold the corners down while the lowest layers cool and then snap off; sand off the nubs, so the neighbours still meet flat. `KD_FIN_DIVIDERS = true` adds fins at both ends of the divider. The footprint with fins is about 185 × 129.
- **Detents**: ridges on each slot floor near the drawer opening, `KD_DETENT_H` (1.8) above the crests, `KD_DETENT_W` (10) wide (narrower than the 13 mm channel of the drawer by more than its side clearance, so a drawer pushed to one side never rides up the ridge), centred `KD_DETENT_X` (0) from the centre of the slot on the sides in `KD_DETENT_SIDES` ([1]: one ridge in the middle), `KD_DETENT_Z` (10) from the outer end, 45 deg ramps and a 1 mm flat. Clear of the bevels in the corners (checked by an assert). The ridge sits under the channel in the floor of the drawer; a second ridge per slot is `KD_DETENT_X` 23 and `KD_DETENT_SIDES` [-1, 1]. The tongue with the bump comes with the drawer, as a separate part.

## Stop frame

`kd_stop_frame()`: a flat frame of `KD_FRAME_T` (2.5 mm) with the outline of the housing; its lip reaches `KD_FRAME_LIP` (4 mm) into each slot, and the drawers from both sides stop against it. The joint keys pass the cutouts in its corners. Two countersunk bolts (`KD_BOLT` M3x10, `KD_BOLT_STD` DIN7991) hold it to one half at the divider ends; their heads sit flush in the countersinks (on top as printed), the half goes against the other face.

Assembly of a housing: nuts into the divider posts of one half, the frame bolted to it, the joint keys into its corners, the other half pushed on. In the Kallax the frame sits between the drawers: a drawer pushed in presses the frame against the opposite half, which stands on the tape.

`KD_FRAMES = 2` makes room for a frame on each half (each half then stands on its own, e.g. for drawers from one side only); the halves get shorter, so the ends stay flush.

## Drawer

`kd_drawer()` is fixed geometry derived from the slot; the small parts carry the fits (`KD_TONGUE_CLEARANCE`, `KD_HANDLE_CLEARANCE`, `KD_SEP_CLEARANCE`, `KD_FRONT_LABEL_CLEARANCE`), so tuning them never reprints a drawer. Its own fit in the slot (`KD_DRAWER_CLEARANCE`, `KD_DRAWER_TOP_GAP`, `KD_DRAWER_BEVEL_GAP`) changes only the drawer, never the housing. One fit is in the drawer: the thickness of the label pocket, `KD_LABEL_T` = label (`KD_FRONT_LABEL`, 0.6 + 0.6) + 2 × `KD_LABEL_T_CLEARANCE` (0.2) = 1.6, because the label is a whole number of layers thick. Drawer frame: x across (0 in the middle of the slot), y from the front face to the back, z up from the floor crests of the housing. Printed upright, floor on the bed.

| item              | size with the defaults                                                                                                                                                                                                                   |
|-------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| outside           | 77.6 × 190.75 × 104.03 (slot minus `KD_DRAWER_CLEARANCE` 0.8 per side and `KD_DRAWER_TOP_GAP` 1.5; front 0.5 inside the outer face)                                                                                                      |
| bevels            | 7.06 at the bottom, 5.56 at the top: 0.5 (`KD_DRAWER_BEVEL_GAP`) from the posts                                                                                                                                                          |
| inside            | 73.6 wide, 96.0 high above the floor; square inside corners                                                                                                                                                                              |
| cards             | the floor (8 mm) is high enough that the inside corners are square: cards and sleeves stand flat even against a side wall; sized for `KD_CARD` = 66.5 × 91.5 (sleeved)                                                                   |
| side walls        | up to 72.0 (2/3 of the inside height): the top third open to grab the cards                                                                                                                                                              |
| back panel        | as high as the side walls (`KD_DRAWER_BACK_LOW`), so the drawer slides out easier and the cards can be taken at the back too                                                                                                             |
| floor             | 8: square inside corners, the detent channel (2.2), the tongue (1.6) and its flex room (2.1), 1.1 under the floor grooves; it prints with sparse infill                                                                                  |
| separator grooves | every 5 mm (35 places), 1.8 wide: 0.8 deep in the side walls from 40.0 up (middle third, open at the top), 1 deep in the floor over a third of the width; 45 deg lead-ins at the top (`KD_SEP_LEAD_IN` 1 in the walls, 0.5 in the floor) |
| front panel       | 4.8: a 1.2 skin with a U-shaped window, a 1.6 mm label pocket open at the top, a 2 mm wall                                                                                                                                               |
| label             | pocket 67 × 92.5 × 1.6: a sleeved card, a printed front label (`PART="front-label"`) or a bare card in the adapter (`PART="adapter"`); its top corners cut 0.26 into the top bevels, a small notch                                       |
| handle band       | 10 mm at the bottom of the front panel, two dovetail slots open at the bottom                                                                                                                                                            |
| weight            | about 150–160 g of ABS with the floor in sparse infill, about 3.8 kg for the 24 drawers of a cube                                                                                                                                        |

**Detent.** One channel under the middle of the floor (13 × 2.2, over the ridge of the housing, `KD_DETENT_X` 0 and `KD_DETENT_SIDES` [1]) runs the full length, so the drawer keeps two flat strips of about 32 mm either side on the bed. Above it, a dovetail slot opens to the back face: a PETG **tongue** (a 1.6 mm strip, 59 mm long) slides in from there, held over its back 30 mm, free over the front 30 mm. It rests on the sloped flanks of the dovetail (0.16 lower than the slot, from its clearance), and its bump (45 deg ramps, a 1 mm flat) fills the channel down to `KD_TONGUE_BUMP_GAP` (0.3) above the bottom of the drawer, so it never drags on the floor of the housing: 1.74 high with the defaults. It sits 55 mm from the back face and overlaps the 1.8 ridge by 1.5; over the free part the tongue has 2.36 of room to lift (`KD_TONGUE_FLEX` 2.1 above the slot, plus the drop and the clearance), so it can always clear the ridge. It clicks over the ridge when the drawer is 126 mm (66 %) out, and a firmer pull takes the drawer out. In the housing, the lip of the stop frame covers the slot, so the tongue cannot slide out; out of the housing it holds by its fit. It prints flat and is quick to replace. Asserts check that the ridge passes under the channel, that the bump stays over the ridge and the channel clear of it with the drawer pushed to either side, that the tongue can lift more than the overlap, and that 0.6 of floor stays between the flex room and the floor grooves of the separators (1.1 with the defaults). The report echoes the bump height, the overlap and the lift.

**Handle.** A plate in front of the band with a lip to hook the fingers, a back plate against the front panel and two dovetails that slide up into the slots from below; printed as used. The front corners are rounded (`KD_HANDLE_ROUND` [3, 1.2]: 3 mm around the corners, 1.2 on the top edges), the bottom stays flat on the bed.

**Front labels.** The pocket takes a sleeved card as it is. `PART="front-label"` is a printed label, 0.6 base + 0.6 relief (3 + 3 layers of 0.2; change the filament at the 4th layer for the colour), with `KD_FRONT_LABEL_TEXT` or an SVG of your own (`KD_FRONT_LABEL_SVG`, `KD_FRONT_LABEL_SVG_W` wide) centred in the window; it prints face up, so the relief faces out. `PART="adapter"` is a U-frame as thick as the label (1.2) that holds a bare card (opening `KD_CARD_BARE` 63.6 × 88.6) in the pocket, open at the top. Both are `KD_FRONT_LABEL_CLEARANCE` (0.2) narrower than the pocket per side and at the bottom; in thickness, `KD_LABEL_T_CLEARANCE` (0.2) stays free in front and behind.

**Separators.** Only slightly larger than the largest card (`KD_CARD` + `KD_SEP_MARGIN` per side: 68.5 wide), so they do not follow the inside of the drawer; 1.5 thick (the 1.8 groove minus `KD_SEP_CLEARANCE` per side), printed flat. Tabs in the middle third reach into the wall grooves, a foot into the floor groove (it reaches 1 mm up into the body, so it is one piece with it); the body ends just under the card tops (99.4).

- **Hinged** (`PART="separator"`): two knuckles on the top edge, the hinge `KD_SEP_HINGE_W` (60) wide. The **label flap** (`PART="label"`, 72 × 20 × 1.2: wider than the sleeved cards, so its sides stick out to lift it) hangs between them on a pin of 1.75 mm filament (60 mm long, 2 mm teardrop holes) and lies flat on the cards behind the separator, 0.3 above them; flip it up to browse the cards. The hinge axis is at 101.8, the knuckles end at 103.8, under the top of the drawer (104.0). The knuckles sit on the bed when printed, so both parts print flat without supports and lie in one plane when assembled.
- **Plain** (`PART="plain"`): the same body without the knuckles.

Before the drawers, print `test-segment.scad`: the `housing-ring` (the outer 40 mm of a housing half, about 55 g) and the `drawer-segment` (the front panel and 70 mm of a drawer, about 60 g), plus the tongue, the handle, a separator, the front label and the adapter. The segment slides through a slot of the ring; push it in until its front is 0.5 inside the outer face, then pull: the bump clicks over the ridge about 5.5 mm out. The file lists what else to check.

## Printing

The parts are exported with `make` in this directory (the `Makefile` includes `openscad.mk` from the root of the repository): each file in `parts/<set>/` becomes `stl/<set>/<name>.stl`, and next to it the OpenSCAD log, whose `[KD]` lines record the sizes and parameters the part was made with, so every experiment stays documented. Warnings and errors are repeated on the console. Only the parts whose geometry changed are rendered again, the slowest first.

- `make` (or `make -j 2 -O`): all parts; `make test-segment drawer`: the parts of those sets; `make stl/drawer/tongues.stl`: one part.
- `make order`: the parts in render order with their last render time; `make clean`: removes `stl/`.
- `OPENSCAD=/path/to/openscad make ...` picks another binary.
- Each print file (`drawer.scad`, ...) holds a module `<file>_part(part)` with its parts, and calls it with `PART` for the preview in the Customizer. A part file is two lines, e.g. `use<../../drawer.scad>` and `drawer_part("tongues");`; a new part is a new file in `parts/`, nothing else to register.

| set            | file                | parts (`parts/<set>/<name>.scad` → `stl/<set>/<name>.stl`)                                                                                |
|----------------|---------------------|-------------------------------------------------------------------------------------------------------------------------------------------|
| `test-cells`   | `test-cells.scad`   | `cell-tilt-0`, `cell-tilted`, `cell-tilt-90` (done, 45 deg chosen)                                                                        |
| `test-keys`    | `test-keys.scad`    | `outer-blocks`, `outer-corners`, `outer-keys-per-gap`, `joint-blocks`, `joint-keys`                                                       |
| `test-segment` | `test-segment.scad` | `housing-ring`, `drawer-segment`, `tongues`, `handle`, `separator-hinged`, `separator-plain`, `label-flap`, `front-label`, `card-adapter` |
| `housing`      | `housing.scad`      | `housing-half`, `stop-frame`, `keys-outer-cube`, `keys-joint-cube`                                                                        |
| `drawer`       | `drawer.scad`       | `drawer`, `tongues`, `handle`, `separator-hinged`, `separator-plain`, `label-flap`, `front-label`, `card-adapter`                         |

Per cube:

| part                           | count                                                 | material                            |
|--------------------------------|-------------------------------------------------------|-------------------------------------|
| `housing-half`                 | 12                                                    | ~250 g each in ABS                  |
| `stop-frame`                   | 6                                                     | ~12 g each                          |
| `keys-outer-cube`              | 1 plate (24 keys)                                     | small                               |
| `keys-joint-cube`              | 1 plate (12 keys)                                     | small                               |
| `drawer`                       | 24                                                    | ~150–160 g each in ABS              |
| `tongues`                      | 24 (one per drawer)                                   | PETG (PLA is too stiff and brittle) |
| `handle`                       | 24                                                    | small                               |
| `separator-hinged/plain`       | as needed                                             | ~10 g each, PETG                    |
| `label-flap`                   | one per hinged separator, pin: 60 mm of 1.75 filament | small                               |
| `front-label` / `card-adapter` | one per drawer, unless a sleeved card is used         | small                               |

Hardware per cube: 12 bolts M3x10 DIN7991 (countersunk), 12 nuts M3 DIN934, double-sided tape under the bottom row of each block of halves (only there: the model uses the whole 1 mm of side clearance).

`PART="assembly"` (`"all"` in `test-cells.scad`) is a preview in each print file. One cube takes about 3.1 kg of ABS (or about 3.7 kg of PETG, which is denser) for the housings, frames and keys.

**Where the fits are.** Every fit sits on the smaller, cheaper part; the bigger one stays fixed. Keys: `KD_KEY_CLEARANCE`, `KD_KEY_INTERFERENCE`, `KD_KEY_GAP` (pockets fixed). Separators: `KD_SEP_CLEARANCE` (grooves fixed). Tongues: `KD_TONGUE_CLEARANCE` (slots fixed). Handle: `KD_HANDLE_CLEARANCE` (slots fixed). Front label and card adapter: `KD_FRONT_LABEL_CLEARANCE` across, `KD_LABEL_T_CLEARANCE` in thickness (this one is in the pocket, so it changes the drawer). Drawer in the slot: `KD_DRAWER_CLEARANCE`, `KD_DRAWER_TOP_GAP`, `KD_DRAWER_BEVEL_GAP` (the housing fixed). Fits found in a test material (e.g. PLA) are a first approximation: ABS shrinks more, so recheck in the final material.

Print the key test first, before the housings:

1. The blocks are small pieces of the outer end of real housings (post, pocket open upwards, corrugated wall stubs), so they touch each other the way housings do. Four corner blocks go around one junction, two divider blocks face each other.
2. The keys come in one set (X, V, I) per value of `KD_TEST_KEY_GAPS` (0, 0.2, 0.4, 0.6), each row with a label tag; keep each set with its tag when taking them off the bed.
3. Put the blocks together on a flat surface, touching, and find the set that presses in without pushing the blocks apart or pulling them together. Set `KD_KEY_GAP` to its value (and `KD_GRID_GAP` too, if no housing is printed yet).
4. Then tune the press fit with `KD_KEY_CLEARANCE` / `KD_KEY_INTERFERENCE` and reprint only that set: `openscad -D 'KD_TEST_KEY_GAPS=[0.4]' -D 'PART="keys"' -o ... test-keys.scad`.
5. The joint: print `joint-blocks` twice (two sets of corners: one stands for the front halves, one for the back) and `joint-keys`. Join the two sets with the joint X key; the pockets on the bed have bridged ceilings, the key must still go in fully. The divider block with the frame coupon tests the nut slot, the bolt and the flush countersink.

Slicer (PrusaSlicer, 0.6 nozzle, 0.3 mm layers):

| setting                                | value                                              |
|----------------------------------------|----------------------------------------------------|
| perimeter generator                    | Arachne                                            |
| perimeter and external perimeter width | 0.68 (matches `KD_LINE_W`, 2 lines = `KD_SHEET_T`) |
| perimeters                             | 3 (the sheets take 2, the pocket walls 3)          |
| infill                                 | 15 %, only the posts have room for it              |
| seam                                   | aligned or painted, on a post corner               |
| brim                                   | outer and inner, with a 0.1 mm separation gap      |
| elephant foot compensation             | on (the joint end on the bed meets the stop frame) |
| stop frame                             | countersinks on top, as exported                   |
| keys                                   | 100 % infill, printed together with larger parts   |

Check the preview by feature type: the corrugated walls must show only perimeters, no gap fill and no infill.
