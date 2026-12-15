// vesa-reducer: the default parameters
// '-> an Intel NUC11PAH (front panel up) on the back of a Sony KD-55X85L (VESA 300 x 300, M6)
// '-> parts: 4 identical arms (an X), the center plate with the keyholes for the NUC, the stop block
//     that keeps the NUC from sliding up out of the keyholes
// '-> all values in mm; they are the default values of the arguments of the modules
//
// the frame of the assembly (looking at the back of the TV):
//   x: right, y: up, z: away from the TV (z = 0 is the back surface of the TV)
//   the origin is the center of the VESA pattern
//
// the stack: the arms lie on the TV (z = 0 .. arm thickness), the plate lies on the arms, the NUC hangs
// on the plate with its bottom side towards the TV, its front panel up and its rear connectors down
//
// printing: PETG, 0.2 mm layers, no supports; every part is printed in the orientation of its module:
//   the arm with its TV side on the bed, the plate with its TV side on the bed, the stop with its plate
//   side on the bed


// ---------------------------------------------------------------------------------------------
// fit
// ---------------------------------------------------------------------------------------------

// the clearance (per side) of all bolt holes, nut slots (across the flats and along the axis) and
// keyholes; the bolt and nut holes are based on the maxima of the standards (deez-nuts)
VR_CLEARANCE = 0.2;


// ---------------------------------------------------------------------------------------------
// the TV: Sony KD-55X85L
// ---------------------------------------------------------------------------------------------

// the VESA pattern (a square), M6 holes; the reference guide: the bolt goes 8-10 mm into the TV
VR_TV_HOLE_PITCH = 300;
VR_TV_HOLE_D = 6 + 2*VR_CLEARANCE;
VR_TV_BOLT_DEPTH = [8, 10];

// the TV bolts (only for the length check and the assembly preview) and their washers (DIN125 M6)
// '-> M6x20 through the 10 mm arm and the 1.6 mm washer: 8.4 mm into the TV
VR_TV_BOLT = "M6x20";
VR_TV_BOLT_STD = "DIN912";
VR_TV_WASHER_T = 1.6;
VR_TV_WASHER_D = 12;

// the square recesses around the threaded holes of the TV (the side, ~11 measured) and the round pads
// of the arms that cover them (the diameter must exceed the diagonal of the recess, 15.6, by 2)
VR_TV_RECESS = 11;
VR_TV_PAD_D = 20;


// ---------------------------------------------------------------------------------------------
// the arms (4 identical, along the diagonals)
// ---------------------------------------------------------------------------------------------

// the positions along an arm are its distances from the center of the VESA pattern ('r')
// '-> the arm runs from VR_ARM_R0 to the TV hole (r = 212.13) + VR_ARM_END: 174 mm, fits the MINI
// '-> both ends are fully rounded (radius VR_ARM_W/2)
VR_ARM_W = 20;
VR_ARM_T = 10;
VR_ARM_R0 = 50;
VR_ARM_END = 12;

// the joints with the plate: M3 countersunk bolts from the top of the plate into nuts in side slots
// '-> the nut is in the arm at the height VR_NUT_Z (its middle) above the TV side
VR_JOINT_R = [60, 78];
VR_JOINT_BOLT = "M3x12";
VR_JOINT_BOLT_STD = "DIN7991";
VR_NUT_STD = "DIN934";
VR_NUT_Z = 6.5;

// the clearance hole of all M3 bolts
VR_M3_HOLE_D = 3 + 2*VR_CLEARANCE;

// the tunnels for the velcro cable straps (12.5 x 1.5): across the arm, [along the arm, thickness]
VR_VELCRO_R = [105, 192];
VR_VELCRO_SIZE = [14, 2.5];

// the accessory points: an M3 hole from the top and a nut in a side slot; labelled with their 'r' above
// the hole, and with the spacing ("<25>") between the neighbouring holes
VR_ACC_R = [120, 145, 170];

// the embossed labels: the height must be a multiple of the layer height (0.2); the size of the 'r'
// labels, the size of the spacing labels, the gap between a hole and its label
VR_LABEL_SIZE = 4;
VR_PITCH_LABEL_SIZE = 3;
VR_LABEL_GAP = 1;
VR_LABEL_H = 0.4;
VR_LABEL_FONT = "Liberation Sans:style=Bold";


// ---------------------------------------------------------------------------------------------
// the NUC: NUC11PAH (tall), 117 x 112 x 51
// ---------------------------------------------------------------------------------------------

// [width (left-right), height (front-back, vertical when mounted), thickness]
VR_NUC_SIZE = [112, 117, 51];

// the two M3 holes in the bottom cover: 85 apart, centered on the NUC, side by side (along x)
VR_NUC_HOLE_PITCH = 85;

// the hook bolts screwed into the NUC: DIN912 M3x10, VR_NUC_HOOK_ENGAGEMENT into the NUC, locked by
// a DIN934 nut (jam nut) against the NUC; the heads hook behind the lips of the keyholes
// '-> screw the bolt in so that the head (its underside) is 10 - 3.5 = 6.5 mm from the NUC
VR_NUC_HOOK_BOLT = "M3x10";
VR_NUC_HOOK_BOLT_STD = "DIN912";
VR_NUC_HOOK_ENGAGEMENT = 3.5;

// the gap between the plate and the bottom of the NUC (the NUC rests on the ribs of this height);
// it must be taller than the jam nut
VR_NUC_STANDOFF = 3;

// the axial play between the head of the hook bolt and the lip of the keyhole (not a hole clearance:
// it absorbs how precisely the hook bolts are screwed in)
VR_HOOK_CLEARANCE = 0.3;


// ---------------------------------------------------------------------------------------------
// the center plate
// ---------------------------------------------------------------------------------------------

// [w, h, t], centered on the VESA pattern (and on the NUC); fits the MINI
VR_PLATE_SIZE = [125, 140, 6];
VR_PLATE_ROUNDING = 4;

// the window in the middle of the plate [w, h] (saves material); [0, 0] for none
VR_PLATE_WINDOW = [50, 56];

// the keyholes: the NUC is put on 'slide' higher and slides down into place; the clearance per side
VR_KEYHOLE_SLIDE = 8;
VR_KEYHOLE_CLEARANCE = VR_CLEARANCE;

// the ribs the NUC rests on: their y positions and [length (x), width (y)], the height is the standoff
// '-> they stay inside the rubber feet of the NUC (at its corners)
VR_RIB_Y = [-40, 40];
VR_RIB_SIZE = [70, 6];


// ---------------------------------------------------------------------------------------------
// the stop block (above the NUC, bolted to the plate after the NUC slid into place)
// ---------------------------------------------------------------------------------------------

// [width (x), height (z) above the plate]; its depth (y) fills the plate from the NUC to its edge
// '-> it covers the bottom (VR_STOP_SIZE[1] - VR_NUC_STANDOFF) mm of the front panel of the NUC
VR_STOP_SIZE = [24, 9];

// the gap between the stop and the NUC
VR_STOP_GAP = 0.5;

// M3 countersunk bolts from the top of the stop into nuts in side slots of the plate (open to its top edge)
// '-> the same M3x12 as the joints of the arms: the heads sit VR_STOP_BOLT_RECESS deep in the stop
//     (a counterbore above the countersink), so the bolt ends flush with the TV side of the plate
VR_STOP_BOLT = "M3x12";
VR_STOP_BOLT_STD = "DIN7991";
VR_STOP_BOLT_RECESS = 3;
VR_STOP_BOLT_PITCH = 12;


// ---------------------------------------------------------------------------------------------
// misc
// ---------------------------------------------------------------------------------------------

// the resolution of the curves ($fa, $fs)
VR_FA = 4;
VR_FS = 0.25;

VR_EPS = 0.01;
