// mtg-kallax-drawers: the default values of all parameters
//
// The modules take every parameter as an argument; the defaults of the arguments are the
// variables below. A print file includes exactly one defaults file, then the libraries:
//
//     include<kallax-defaults.scad>
//     include<kallax-corrugation.scad>
//     ...
//
// For a second, independently tuned instance copy this file (e.g. kallax-defaults-v2.scad),
// copy the print file and change its first include. A single value can also be overridden
// from the command line: openscad -D 'KD_KEY_CLEARANCE=0.2' ...
//
// Lengths in mm, angles in degrees. Print frame: x = width, y = height, z = depth of the
// Kallax (the front-back axis is the print axis).

// ===== printer and slicer =========================================================================
KD_LINE_W           = 0.68;     // extrusion width (0.6 mm nozzle), used for the reports only
KD_SHEET_T          = 1.3;      // in-layer width of a corrugated sheet: 2 lines of KD_LINE_W
KD_OVERLAP          = 0.5;      // how far touching parts reach into each other (clean unions)

// ===== Kallax =====================================================================================
KD_KALLAX_CUBE      = [335, 335, 385];  // opening [width, height, depth], measured, incl. clearance
KD_GRID             = [2, 3];           // housings in one cube [columns, rows], 2 drawers each
KD_GRID_GAP         = 0.2;      // gap left between neighbouring housings: the housings are smaller
                                // by it, so the grid still fills the cube (fixed once printed)

// ===== corrugated walls ===========================================================================
KD_CORR_ENVELOPE    = 3;        // wall thickness: outer face to inner face (crest to crest)
KD_CORR_PITCH       = 10;       // pitch of the wave, measured perpendicular to the ridges
KD_CORR_FLANK       = 45;       // flank angle of the trapezoid, from the wall plane
KD_CORR_TILT        = 45;       // ridges from the print axis z: 0 along z, 90 across z
KD_CORR_PHASE       = 0;        // shift of the wave in pitches (0: a crest centred on the wall)
KD_DIVIDER_ENVELOPE = 3;        // thickness of the wall between the two drawers of a housing

// ===== posts (fixed geometry: never changed by the key fit) =======================================
KD_CORNER_POST      = 7.7;      // square post in each outer corner of a housing
KD_CORNER_CHAMFER   = 2.25;     // leg of the chamfer on its inner corner
KD_DIVIDER_POST     = 11.5;     // the divider post is the triangle |x| + y <= this on the outer face
                                // (room for the M3 nut; stays within the bevel set by the corners)

// ===== keys: the pockets (fixed geometry of the housing) ===========================================
KD_KEY_OFFSET       = 3.85;     // blob centres from the outer faces (corner: in x and y, divider: in y)
KD_KEY_BLOB_D       = 3.6;      // diameter of a pocket blob
KD_KEY_ARM_W        = 2.2;      // width of a pocket channel
KD_KEY_DEPTH        = 8;        // depth of the pocket in the end face of the housing (the key's reach)
KD_KEY_SAG          = 1;        // the joint pockets (bridged ceilings, on the bed) are deeper than
                                // the joint keys reach by this z-clearance

// ===== keys: the fit (tuned on the keys only; printed housings stay valid) ========================
KD_KEY_CLEARANCE    = 0.15;     // taken off every surface of a key, per side
KD_KEY_INTERFERENCE = 0.25;     // crush rib tips over the key blob, per side: the ribs press into
                                // the pocket by interference - clearance
KD_KEY_CRUSH        = [8, 0.25];// crush ribs on the blobs [count, depth], count 0 for none
KD_KEY_GAP          = 0.2;      // gap between neighbouring housings the keys bridge (as printed)
KD_KEY_RECESS       = 0.3;      // the key sits this much below the outer end face
KD_KEY_LEAD_IN      = 0.6;      // chamfer on the leading end(s) of the keys
KD_KEY_LEAD_STEPS   = 3;        // the chamfer is made of this many steps

// ===== housing half ===============================================================================
// A half is printed with the joint end on the bed (joint key pockets, bolts of the stop frame, rim,
// fins) and the outer end on top (key pockets, open upwards, no bridges; detents).
KD_RIM_H            = 2;        // solid rim at the joint (bed) end of the walls, 0 for none
KD_RIM_PERIOD       = 20;       // the rim is cut every this much ...
KD_RIM_CUT          = 7;        // ... by this much (about half the in-layer wave pitch, so each
                                // cut leaves a bend of the wave that can give), 0 for a closed rim
KD_FINS             = true;     // sacrificial fins on the outer corners (off for low-warp materials)
KD_FIN_LENGTH       = 12;       // sacrificial fin at each outer corner: its foot on the bed
KD_FIN_HEIGHT       = 48;       // its edge along the corner (1:4)
KD_FIN_T            = 1.3;      // its thickness
KD_FIN_GAP          = 0.3;      // gap between the fin and the corner ...
KD_FIN_TOOTH_PITCH  = 3;        // ... bridged by break-off teeth every this much ...
KD_FIN_TOOTH_H      = 0.9;      // ... this tall ...
KD_FIN_TOOTH_W      = 0.7;      // ... this wide (1 line) ...
KD_FIN_TOOTH_IN     = 0.6;      // ... reaching this far into the corner
KD_FIN_DIVIDERS     = false;    // fins also at both ends of the divider
KD_DETENT_Z         = 10;       // centre of the detent ridge, from the outer end
KD_DETENT_H         = 1.8;      // height of the ridge above the floor crests
KD_DETENT_W         = 10;       // width of the ridge (across the slot): narrower than the channel of
                                // the drawer by its side clearance and more, so a drawer pushed to
                                // one side does not ride up the ridge
KD_DETENT_X         = 0;        // centre of the ridge from the centre of the slot (one ridge in the
                                // middle: the drawer keeps wide flat strips on the bed either side)
KD_DETENT_SIDES     = [1];      // ridges at +X and/or -X: [1] one ridge, [-1, 1] one on each side
KD_DETENT_FLAT      = 1;        // flat top of the ridge (along the depth), ramps are 45 deg

// ===== stop frame and its bolts ===================================================================
KD_FRAME_T          = 2.5;      // stop frame between the two halves (a countersunk M3 head sits flush)
KD_FRAME_LIP        = 4;        // how far the frame reaches into each slot
KD_FRAMES           = 1;        // stop frames in one housing (1: between the halves; 2: one on each
                                // half); the halves are shorter by them, so both ends stay flush
KD_BOLT             = "M3x10";  // bolts of the frame into the divider posts of one half (deez-nuts)
KD_BOLT_STD         = "DIN7991";// countersunk
KD_BOLT_HOLE_D      = 3.4;      // hole for the bolt in the half
KD_NUT_STD          = "DIN934";
KD_NUT_Z            = 4;        // the nut sits this far from the joint face (the bolt pulls it there)
KD_NUT_OFFSET       = 4;        // bolt axis from the outer face, on the divider axis; the nut slot
                                // opens to the outer face
KD_NUT_CLEARANCE    = 0.15;     // nut slot over the nut (deez-nuts clearance)

// ===== drawer: body (fixed geometry; the small parts below carry the fits) ========================
// Drawer frame: x across (0 in the middle of the slot), y from the front face (0) to the back,
// z up from the bottom (0 = the floor crests of the housing). Printed upright, floor on the bed.
KD_DRAWER_CLEARANCE = 0.8;      // the drawer is narrower than the slot by this, per side
KD_DRAWER_TOP_GAP   = 1.5;      // and lower than the slot by this (it rests on the floor crests)
KD_DRAWER_BEVEL_GAP = 0.5;      // gap between its bevels and the posts in the slot corners
KD_DRAWER_RECESS    = 0.5;      // the front sits this much inside the outer face of the housing
KD_DRAWER_WALL      = 2;        // side walls and back panel
KD_DRAWER_FLOOR     = 8;        // floor: high enough for square inside corners (no inner bevel), so
                                // cards and sleeves against a side wall stand flat; holds the detent
                                // channel, the tongue and its flex room (prints with sparse infill)
KD_DRAWER_WALL_H    = 2/3;      // side walls up to this part of the inside height (the top is open)
KD_DRAWER_BACK_LOW  = true;     // the back panel only as high as the side walls (slides easier)
KD_DETENT_CHANNEL   = [13, 2.2];// channel under the floor over each detent ridge [width, depth]

// ===== drawer: separator grooves (fixed) ==========================================================
KD_SEP_PITCH        = 5;        // grooves every this much along the drawer
KD_SEP_SLOT         = 1.8;      // width of a groove
KD_SEP_WALL_GROOVE  = 0.8;      // depth into the side walls (in the middle third of the inside height)
KD_SEP_FLOOR_GROOVE = [1/3, 1]; // floor grooves [part of the inside width, centred; depth]
KD_SEP_END_GAP      = 5;        // first and last groove from the front and back panels
KD_SEP_LEAD_IN      = 1;        // 45 deg lead-in at the top of the grooves (half the floor groove depth
                                // at most), so a separator finds its groove

// ===== drawer: front panel, label, handle slots (fixed) ===========================================
KD_HANDLE_BAND      = 10;       // band at the bottom of the front panel for the handle
KD_LABEL_SIZE       = [67, 92.5];   // pocket for the label: a sleeved card, a printed label, or a bare
                                // card in a printed adapter (it may cut 0.3 into the top bevels)
                                // (pocket thickness KD_LABEL_T: below, with the front label)
KD_LABEL_SKIN       = 1.2;      // front skin over the label
KD_LABEL_BORDER     = 3;        // skin over the label edges (sides and bottom; open at the top)
KD_HANDLE_SLOTS     = [-15, 15];// x of the dovetail slots in the band, open at the bottom
KD_HANDLE_DOVETAIL  = [6, 8, 2];// [mouth, inner width, depth]

// ===== drawer: tongue pockets (fixed) =============================================================
// A tongue is a PETG strip in a dovetail slot above each detent channel, slid in from the back face
// (the stop frame keeps it in when the drawer is in); its bump hangs into the channel.
KD_TONGUE_W         = [8, 10];  // dovetail slot [neck at the channel, width at the top]
KD_TONGUE_T         = 1.6;      // strip thickness (slot height)
KD_TONGUE_ROOT      = 30;       // held length from the back face
KD_TONGUE_FREE      = 30;       // free length in front of it (pocket with flex room above)
KD_TONGUE_FLEX      = 2.1;      // flex room above the free part (more than the bump overlaps the ridge)
KD_TONGUE_BUMP_Y    = 55;       // bump centre from the back face: the click at about 2/3 out
KD_TONGUE_BUMP_GAP  = 0.3;      // the tip of the bump above the bottom of the drawer (it must not drag on
                                // the floor of the housing); the bump fills the channel down to it
KD_TONGUE_BUMP_FLAT = 1;        // flat at the tip of the bump (along the tongue), ramps are 45 deg

// ===== drawer: fits of the small parts (tune these; reprint only the small part) ==================
KD_TONGUE_CLEARANCE = 0.1;      // per side
KD_HANDLE_CLEARANCE = 0.1;      // per side
KD_SEP_CLEARANCE    = 0.15;     // per side: separator thickness = KD_SEP_SLOT - 2 x this

// ===== drawer: handle, separators and their labels ================================================
KD_HANDLE_SIZE      = [50, 14, 3, 4];   // [width, reach out, plate thickness, lip height]
KD_CARD             = [66.5, 91.5]; // largest card the drawer takes [width, height] (sleeved)
KD_SEP_MARGIN       = 1;        // separator body wider than the card, per side
KD_SEP_LABEL_GAP    = 0.3;      // the label flap lies this much above the card tops
KD_SEP_HINGE        = [2, 4, 0.4];  // hinge [pin hole (1.75 filament), knuckle diameter, gap]
KD_SEP_HINGE_W      = 60;       // width of the hinge (the flap's knuckle takes the middle half)
KD_LABEL_FLAP       = [72, 20, 1.2];// label flap [width, length from the hinge, thickness]: wider than the
                                // card, so it can be lifted at its sides
KD_HANDLE_ROUND     = [3, 1.2]; // rounding of the handle [vertical edges, top edges]

// ===== drawer: front labels (small parts in the label pocket) =====================================
KD_FRONT_LABEL      = [0.6, 0.6];   // printed front label [base, relief] (3 + 3 layers of 0.2)
KD_LABEL_T_CLEARANCE = 0.2;     // pocket thickness: clearance in front of and behind the label
KD_LABEL_T          = KD_FRONT_LABEL[0] + KD_FRONT_LABEL[1] + 2*KD_LABEL_T_CLEARANCE;
                                // pocket thickness (1.6): the label (1.2) and both clearances
KD_FRONT_LABEL_CLEARANCE = 0.2; // label and adapter: per side across, and at the bottom of the pocket
KD_FRONT_LABEL_TEXT = "";       // text in relief, centred in the window ("" for none)
KD_FRONT_LABEL_TEXT_SIZE = 10;
KD_FRONT_LABEL_SVG  = "";       // an SVG of your own in relief, centred in the window ("" for none)
KD_FRONT_LABEL_SVG_W = 40;      // its width
KD_CARD_BARE        = [63.6, 88.6]; // the opening of the adapter that holds a bare card in the pocket
KD_ADAPTER_T        = KD_FRONT_LABEL[0] + KD_FRONT_LABEL[1]; // adapter thickness, as the label

// ===== test prints ================================================================================
KD_TEST_HEIGHT      = 120;      // print height (depth) of the test cells
KD_TEST_KEY_ARM     = 15;       // length of the wall stubs on the key test blocks
KD_TEST_KEY_CAP     = 2;        // material beyond the pocket of the key test blocks
KD_TEST_SPACING     = 10;       // gap between parts laid out for printing
KD_TEST_DRAWER_L    = 70;       // length of the drawer test segment (front panel and grooves; the
                                // tongue slots and bumps sit as on a full drawer, from its back face)
KD_TEST_RING_D      = 40;       // depth of the housing test ring: the outer end of a half, with the
                                // detent ridges (a half printed short: joint end on the bed, no fins)
KD_TEST_KEY_GAPS    = [0, 0.2, 0.4, 0.6];   // joint gaps of the test keys, one set per value
KD_TEST_LABEL_SIZE  = 4;        // text size on the label tags of the test keys
