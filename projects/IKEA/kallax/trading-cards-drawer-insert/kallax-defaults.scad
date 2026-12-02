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
KD_DIVIDER_POST     = 9.3;      // the divider post is the triangle |x| + y <= this on the outer face

// ===== keys: the nominal interface (fixed geometry of the pockets) ================================
KD_KEY_OFFSET       = 3.85;     // blob centres from the outer faces (corner: in x and y, divider: in y)
KD_KEY_BLOB_D       = 3.4;      // nominal diameter of the round end of a key arm
KD_KEY_ARM_W        = 2;        // nominal width of a key arm
KD_KEY_DEPTH        = 8;        // depth of the pocket in the end face of the housing

// ===== keys: the fit (tune freely, only the pockets and keys change, never the posts) =============
KD_KEY_CLEARANCE    = 0.20;     // gap per side between key and pocket: half of it is added to the
                                // pocket, half taken from the key
KD_KEY_INTERFERENCE = 0.2;     // crush rib tips over the nominal blob, per side, before the
                                // clearance is taken off: the press fit is interference - clearance
KD_KEY_CRUSH        = [8, 0.2];// crush ribs on the blobs [count, depth], count 0 for none
KD_KEY_GAP          = 0.2;      // gap between neighbouring housings the keys bridge (as printed)
KD_KEY_RECESS       = 0.3;      // the key sits this much below the end face
KD_KEY_LEAD_IN      = 0.6;      // chamfer on the leading (top) end of the key
KD_KEY_LEAD_STEPS   = 3;        // the chamfer is made of this many steps

// ===== housing half ===============================================================================
// A half is printed with the joint end on the bed (pin holes, rim, fins) and the outer end on top
// (key pockets, open upwards, no bridges).
KD_RIM_H            = 2;        // solid rim at the joint (bed) end of the walls, 0 for none
KD_RIM_PERIOD       = 20;       // the rim is cut every this much ...
KD_RIM_CUT          = 7;        // ... by this much (about half the in-layer wave pitch, so each
                                // cut leaves a bend of the wave that can give), 0 for a closed rim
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
KD_DETENT_H         = 0.8;      // height of the ridge above the floor crests
KD_DETENT_W         = 20;       // width of the ridge (across the slot, centred)
KD_DETENT_FLAT      = 1;        // flat top of the ridge (along the depth), ramps are 45 deg

// ===== stop frame and alignment pins ==============================================================
KD_FRAME_T          = 2;        // stop frame between the two halves of a housing
KD_FRAME_LIP        = 4;        // how far the frame reaches into each slot
KD_PIN_HOLE_D       = 2;        // hole for a piece of 1.75 mm filament used as an alignment pin
KD_PIN_DEPTH        = 8;        // depth of the pin holes in the joint end of a half (on the bed)

// ===== test prints ================================================================================
KD_TEST_HEIGHT      = 120;      // print height (depth) of the test cells
KD_TEST_KEY_ARM     = 15;       // length of the wall stubs on the key test blocks
KD_TEST_KEY_CAP     = 2;        // material above the pocket of the key test blocks
KD_TEST_SPACING     = 10;       // gap between parts laid out for printing
KD_TEST_KEY_GAPS    = [0, 0.2, 0.4, 0.6];   // joint gaps of the test keys, one set per value
KD_TEST_LABEL_SIZE  = 4;        // text size on the label tags of the test keys
