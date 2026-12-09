# mtg-kallax-drawers

3D printed drawers for an MTG collection in an IKEA Kallax cube used as a room divider: 6 housings (2 columns × 3 rows) per cube, 2 drawers in each housing, half-deep drawers from both sides, so 24 drawers per cube. The housings are printed standing on their end face (the depth of the Kallax is the print axis z), with walls made of a single corrugated sheet. Nothing is glued or welded: keys and two bolts per housing hold everything, so the design works in any material (ABS and PETG so far; the front halves of a cube in one material, the back halves in another).

Done: the corrugated walls, the keys joining the housings, the housing half and the stop frame. Next: the drawer (with a separate, replaceable detent tongue), the separators and the follower.

## Files

| file                      | content                                                                       |
|---------------------------|-------------------------------------------------------------------------------|
| `kallax-defaults.scad`    | default values of all parameters, the only file to tune                       |
| `kallax-corrugation.scad` | `kd_corrugated_sheet`: the corrugated sheet with any tilt of its ridges       |
| `kallax-keys.scad`        | posts, key pockets, the outer keys (X / V / I) and the joint keys (X / V / P) |
| `kallax-housing.scad`     | sizes derived from the Kallax, `kd_tube`, `kd_housing_half`, `kd_stop_frame`  |
| `housing.scad`            | print file: housing half, stop frame, all keys of a cube, assembly preview    |
| `test-keys.scad`          | print file: pieces of real housings (both ends), test keys, a frame coupon    |
| `test-cells.scad`         | print file: one drawer slot at real size, per tilt (done, 45 deg chosen)      |
| `export-stl.sh`           | exports all parts to `stl/`                                                   |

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
- **One value for one export**: `openscad -D 'KD_KEY_CLEARANCE=0.2' -o ... test-keys.scad` (`-D` is applied after the file, so it overrides the include).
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

**Fixed geometry and fit are separate.** The posts and the nominal interface (blob, arm, offset) are fixed: they set the drawer clearance and must not move once housings are printed. The fit parameters change only the pockets and the keys:

- `KD_KEY_CLEARANCE` is the gap per side between key and pocket: half of it is added to the pocket, half taken from the key. A larger clearance makes the pocket walls a little thinner (2.08 mm at 0.15, 1.9 mm at 0.5), never the posts bigger.
- `KD_KEY_INTERFERENCE` puts the crush rib tips over the nominal blob before the clearance is taken off; the ribs press into the pocket by interference − clearance per side (0.1 with the defaults). So raising the clearance loosens every surface of the key by the same amount.
- `KD_KEY_GAP` is the gap between neighbouring housings the keys bridge: each blob moves gap/2 further from the junction, and the V key gets a bridge across the gap. It only changes the keys.

The gap the housings are designed with is a separate, fixed parameter, `KD_GRID_GAP` (0.2): the housings are smaller by it, so the grid still fills the 335 × 335 opening. Keep the two equal unless the printed housings turn out to meet differently; then change only `KD_KEY_GAP`.

| parameter             | default   | kind  | meaning                                                           |
|-----------------------|-----------|-------|-------------------------------------------------------------------|
| `KD_CORNER_POST`      | 7.7       | fixed | square post in each outer corner                                  |
| `KD_CORNER_CHAMFER`   | 2.25      | fixed | leg of the chamfer on its inner corner                            |
| `KD_DIVIDER_POST`     | 11.5      | fixed | divider post: the triangle abs(x) + y ≤ 11.5 on the outer face    |
| `KD_KEY_OFFSET`       | 3.85      | fixed | blob centres from the outer faces                                 |
| `KD_KEY_BLOB_D`       | 3.4       | fixed | nominal blob diameter                                             |
| `KD_KEY_ARM_W`        | 2         | fixed | nominal arm width                                                 |
| `KD_KEY_DEPTH`        | 8         | fixed | pocket depth                                                      |
| `KD_GRID_GAP`         | 0.2       | fixed | gap the housings are sized for                                    |
| `KD_KEY_CLEARANCE`    | 0.15      | fit   | gap per side, half to the pocket, half from the key               |
| `KD_KEY_INTERFERENCE` | 0.25      | fit   | rib tips over the nominal blob (press = interference − clearance) |
| `KD_KEY_CRUSH`        | [8, 0.25] | fit   | crush ribs on a blob [count, depth]                               |
| `KD_KEY_GAP`          | 0.2       | fit   | gap between housings the keys bridge                              |
| `KD_KEY_RECESS`       | 0.3       | fit   | outer key below the end face                                      |
| `KD_KEY_SAG`          | 1         | fit   | joint pockets deeper than the joint keys reach (z-clearance)      |

`kd_key_report()` echoes the walls around the pockets and warns when one is thinner than 3 lines. The posts fill the slot corners up to a 45 deg bevel of 7.15 (`kd_slot_bevel()`), whatever the fit.

Where a channel leaves the corner, the two wedges between the channel and the outer faces are thin (0.6 mm at 2 mm from the corner, 1.3 mm at 3 mm); the slicer may drop their tips, which only widens the mouth of the pocket. The walls around the blobs are at least 2.08 mm with the default clearance.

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
- **Detents**: ridges on each slot floor near the drawer opening, `KD_DETENT_H` (0.8) above the crests, `KD_DETENT_W` (12) wide, centred `KD_DETENT_X` (23) from the centre of the slot on the sides in `KD_DETENT_SIDES` (both), `KD_DETENT_Z` (10) from the outer end, 45 deg ramps and a 1 mm flat. Off the middle third, where the separator grooves of the drawer are, and clear of the bevels in the corners (checked by an assert). The tongue with the bump comes with the drawer, as a separate part.

## Stop frame

`kd_stop_frame()`: a flat frame of `KD_FRAME_T` (2.5 mm) with the outline of the housing; its lip reaches `KD_FRAME_LIP` (4 mm) into each slot, and the drawers from both sides stop against it. The joint keys pass the cutouts in its corners. Two countersunk bolts (`KD_BOLT` M3x10, `KD_BOLT_STD` DIN7991) hold it to one half at the divider ends; their heads sit flush in the countersinks (on top as printed), the half goes against the other face.

Assembly of a housing: nuts into the divider posts of one half, the frame bolted to it, the joint keys into its corners, the other half pushed on. In the Kallax the frame sits between the drawers: a drawer pushed in presses the frame against the opposite half, which stands on the tape.

`KD_FRAMES = 2` makes room for a frame on each half (each half then stands on its own, e.g. for drawers from one side only); the halves get shorter, so the ends stay flush.

## Printing

| export                 | file             | PART           | count per cube | material           |
|------------------------|------------------|----------------|----------------|--------------------|
| `housing-half.stl`     | `housing.scad`   | `half`         | 12             | ~250 g each in ABS |
| `stop-frame.stl`       | `housing.scad`   | `frame`        | 6              | ~12 g each         |
| `keys-outer-cube.stl`  | `housing.scad`   | `keys`         | 1 plate (24)   | small              |
| `keys-joint-cube.stl`  | `housing.scad`   | `joint-keys`   | 1 plate (12)   | small              |
| `key-blocks.stl`       | `test-keys.scad` | `blocks`       | test           | small              |
| `keys-test.stl`        | `test-keys.scad` | `keys`         | test           | small              |
| `key-joint-blocks.stl` | `test-keys.scad` | `joint-blocks` | test           | small              |
| `keys-joint-test.stl`  | `test-keys.scad` | `joint-keys`   | test           | small              |

Hardware per cube: 12 bolts M3x10 DIN7991 (countersunk), 12 nuts M3 DIN934, double-sided tape under the bottom row of each block of halves (only there: the model uses the whole 1 mm of side clearance).

`./export-stl.sh` exports them all; `PART="assembly"` (`"all"` in `test-cells.scad`) is a preview. One cube takes about 3.1 kg of ABS (or about 3.7 kg of PETG, which is denser) for the housings, frames and keys.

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
