// embroidery-frame: the default parameters
// '-> a frame for a cross-stitched embroidery: frame, plexiglass (cut by hand), spacer, fabric, back piece,
//     spring ring, folding leg; all PETG, black except the back piece
// '-> all values in mm (angles in degrees)
// '-> the parameters of one embroidery (a variant) are set in variants/<name>.scad, see
//     embroidery-frame-variant.scad for the list of them; the rest stays here
//
// the frame of the assembly (looking at the front of the frame):
//   x: right, y: up, z: from the front face of the frame (z = 0) to the back (+z)
//   the origin is the center of the window
//
// the stack, from the front: frame lip -> plexiglass -> spacer -> fabric -> back piece -> spring ring;
// the leg is hinged on the back piece and folds flat over the spring ring; the rim of the frame is as high
// as the folded leg, so the frame lying on its back rests on the rim and the leg
//
// printing (PETG, no supports): the frame front face down, the back piece front face down, the spacer,
// the spring ring (bumps up), the leg and the plexi template flat


// ---------------------------------------------------------------------------------------------
// the embroidery (these can be overridden by a variant)
// ---------------------------------------------------------------------------------------------

// the stitched area [x, y]
EF_EMBROIDERY = [50, 50];

// the visible margin around the stitched area [x, y]: positive shows the bare fabric around the
// stitches, negative hides the edge of the stitches under the frame
EF_OFFSET = [1.5, 1.5];

// the bare fabric outside the stitches (on every side, the minimum); the fabric is the embroidery
// + 2x this, and it must reach under the border far enough to be clamped (EF_MIN_CLAMP)
EF_FABRIC_MARGIN = 3.5;

// the thickness of the fabric with the stitches (measured 2.0 - 2.5; the spring takes up the rest)
EF_FABRIC_T = 2.25;

// the gap between the plexiglass and the fabric: the thickness of the spacer, which presses only the
// bare fabric under the border, so the plexiglass does not flatten the stitches
EF_SPACER_T = 1.2;

// the plexiglass: its thickness, and how far it reaches at least under the border (hides the knife cut); it fills
// the pocket (given by the fabric), so it usually reaches further
EF_PLEXI_T = 1.0;
EF_PLEXI_OVERLAP = 3;

// the minimal visible border of the frame (from the window to the outer edge)
EF_BORDER = 8;

// the tilt of the standing frame (from the vertical); a small frame is deep for its height (its center of
// mass sits well in front of the rear edge it stands on), so it needs more than the 15 deg of a big frame
// to really rest on its leg (see the "standing" report)
EF_TILT = 20;


// ---------------------------------------------------------------------------------------------
// fit
// ---------------------------------------------------------------------------------------------

// between the printed parts and the pocket of the frame (per side)
EF_CLEARANCE = 0.3;

// between the plexiglass (cut by a knife) and the pocket (per side)
EF_PLEXI_CLEARANCE = 0.5;

// the spacer is hidden under the border by this much (per side), and it must clamp at least
// EF_MIN_CLAMP of the bare fabric
EF_SPACER_INSET = 0.5;
EF_MIN_CLAMP = 1.0;


// ---------------------------------------------------------------------------------------------
// the frame
// ---------------------------------------------------------------------------------------------

// the minimal wall around the pocket, the front lip
EF_WALL = 3;
EF_FRONT_T = 1.6;

// the rim: as tall as the folded leg only at the corners (the frame lying on its back rests on them and the
// leg), lower in the middle of the sides: EF_CORNER_L from the outer corner at full height, then a smooth
// (cosine) transition over EF_CORNER_SMOOTH down to the valley, EF_VALLEY_FLOOR above the groove of the spring
// ring; the walls are swept in steps of EF_SWEEP_STEP
EF_CORNER_L = 12;
EF_CORNER_SMOOTH = 10;
EF_VALLEY_FLOOR = 1.5;
EF_SWEEP_STEP = 0.5;

// the roundings: the outer corners, the front and the rear outer edges (the rear one also on the inner edge of
// the rim), the corners of the window, the front edge of the window, the corners of the pocket
EF_OUTER_ROUNDING = 3;
EF_FRONT_ROUNDING = 1.5;
EF_REAR_ROUNDING = 0.8;
EF_WINDOW_ROUNDING = 1;
EF_WINDOW_FLARE = 1;
EF_POCKET_ROUNDING = 1;


// ---------------------------------------------------------------------------------------------
// the back piece and the keyholes
// ---------------------------------------------------------------------------------------------

EF_BACK_T = 2.0;

// which keyholes: "landscape" (at the top), "portrait" (on the left: up when turned 90 deg clockwise); a small
// frame may have room only for one of them, or for none ([])
EF_KEYHOLES = ["landscape", "portrait"];

// the keyholes, for a nail or a small screw (head up to 6 mm): the head, the shank, the
// slide (from the entry to the end of the slot), the height of the head channel, the lip above it,
// the floor below it, the clearance (per side), the wall of the boss around it
EF_KEYHOLE_HEAD_D = 6;
EF_KEYHOLE_SHANK_D = 3;
EF_KEYHOLE_SLIDE = 5;
EF_KEYHOLE_HEAD_H = 2.4;
EF_KEYHOLE_LIP_T = 1.2;
EF_KEYHOLE_FLOOR = 1.0;
EF_KEYHOLE_CLEARANCE = 0.3;
EF_KEYHOLE_WALL = 1.6;


// ---------------------------------------------------------------------------------------------
// the spring ring
// ---------------------------------------------------------------------------------------------

// the ring: its thickness and the width of its band
EF_SPRING_T = 1.2;
EF_SPRING_W = 6;

// the tongues: two on every side, cut from the inner edge of the band (attached at the corner, free towards
// the middle of the side, a slot between them and the rest of the band), thinner than the ring; their length
// is EF_TONGUE_L, or less on a short side (it must leave room for the snap finger in the middle); the bumps at
// their tips press the back piece; the preload is the deflection of the tongues with the nominal fabric
EF_TONGUE_L = 10;
EF_TONGUE_W = 2.5;
EF_TONGUE_T = 0.8;
EF_TONGUE_SLOT = 0.9;
EF_BUMP_D = 2.2;
EF_BUMP_H = 1.5;
EF_SPRING_PRELOAD = 0.6;

// the most strain allowed in a tongue (bent by the preload + 0.25 mm of a thicker fabric); PETG creeps above
// a few percent
EF_TONGUE_MAX_STRAIN = 0.035;

// the snap fingers in the middle of every side: length, width, the slot behind them, the width of the
// tab at the free end; the tab snaps into the groove in the wall of the pocket
EF_FINGER_L = 10;
EF_FINGER_W = 1.6;
EF_FINGER_SLOT = 1.4;
EF_TAB_W = 4;

// the groove in the wall of the pocket: depth, and the clearance in front of the ring
EF_GROOVE_D = 1.2;
EF_GROOVE_CLEARANCE = 0.3;


// ---------------------------------------------------------------------------------------------
// the leg and the hinge
// ---------------------------------------------------------------------------------------------

// the leg: thickness, width; it runs at 45 deg from the hinge to the bottom right corner (seen from the
// front), its foot is a right angle with the edges parallel to the frame, EF_FOOT_INSET inside the outer edges:
// it stands landscape, or turned 90 deg clockwise; the foot lies in a notch in the rim of the frame (its
// floor EF_NOTCH_FLOOR above the groove, the leg EF_LEG_GAP above the floor, EF_NOTCH_CLEARANCE around it),
// so the folded leg is flush with the rim
EF_LEG_T = 4;
EF_LEG_W = 10;
EF_FOOT_INSET = 0.6;
EF_NOTCH_FLOOR = 1.0;
EF_LEG_GAP = 0.5;
EF_NOTCH_CLEARANCE = 0.5;

// the hinge: on the 45 deg line from the outer leg corner (so it stands the same landscape and portrait), as
// far from the corner (the longest leg) as the keyholes, the tongues and the spring ring allow; at least
// EF_HINGE_SHIFT closer to the corner than the center of the largest square in that corner
EF_HINGE_SHIFT = 0;

// the hinge blocks on the back piece: their thickness, the gap to the leg, the half-length of their base
// along the leg
EF_HINGE_BLOCK_T = 3;
EF_HINGE_GAP = 0.3;
EF_HINGE_BASE = 3;

// the stop: the heel of the leg (behind the pin) lands on a pad between the hinge blocks, as high as needed
// for the opening angle of the tilt
EF_HEEL = 2.5;

// the pin: a piece of 1.75 mm filament; the hole in the leg (turns freely), in the blocks (holds the pin)
EF_PIN_D = 1.75;
EF_PIN_HOLE_LEG = 2.0;
EF_PIN_HOLE_BLOCK = 1.8;


// ---------------------------------------------------------------------------------------------
// misc
// ---------------------------------------------------------------------------------------------

// the template for cutting the plexiglass: its thickness, the depth of the engraved size
EF_TEMPLATE_T = 0.8;
EF_TEXT_H = 0.4;
EF_TEXT_SIZE = 5;
EF_TEXT_FONT = "Liberation Sans:style=Bold";

// the resolution of the curves
EF_FA = 4;
EF_FS = 0.25;

EF_EPS = 0.01;
