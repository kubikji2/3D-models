// drawer-organizers: the default parameters; a variant file (variants/<name>.scad) overrides any of them
// '-> make includes the part file first and the variant file last; in OpenSCAD the last assignment of a
//     variable wins everywhere (it replaces the value at the place of the first one), so the values derived
//     below follow the overrides of the variant too

// the size of a box, either exact or partitioning the drawer:
// - DO_BOX = [x, y, z]: the exact outer size; an undef item is computed from the drawer (DO_BOX = [undef, 60,
//   undef]: the boxes 60 mm long, as wide and as tall as the partitioning of the drawer gives)
// - DO_DRAWER (inner size of the drawer) and DO_COUNT (boxes along x, y): the boxes fill the drawer, with
//   DO_CLEARANCE between them and around them (per side)
DO_BOX = undef;
DO_DRAWER = [255, 388, 45];
DO_COUNT = [3, 6];
DO_CLEARANCE = 0.2;

// the parameters below are numbers, or functions of the outer size of the box, e.g.
// DO_HOLDER_H = function(box) box.z/2;
// (in a variant file refer only to the variables that the same file sets above, the defaults are not set yet)

// the walls, the bottom (undef: as the walls), the rounding of the vertical corners
DO_WT = 2.4;
DO_BT = undef;
DO_CORNER_ROUNDING = DO_WT;

// the holder: the front wall (-x) lowered by DO_HOLDER_H for the fingers (0: none, the default; e.g.
// function(box) box.z/2), the rounding of its edges and of the transition
DO_HOLDER_H = 0;
DO_HOLDER_ROUNDING = function(box) box.z/4;
DO_HOLDER_TRANSITION = function(box) box.z/4;   // undef: min(box y, holder height)

// the label slot on the front wall: its height (0: none, the default; e.g. function(box) box.z/4), length,
// position, thickness of the label, wall, stopper
DO_LABEL_H = 0;
DO_LABEL_L = function(box) 0.75*box.y;
DO_LABEL_Z = function(box) box.z/2 + box.z/8;
DO_LABEL_T = 1;
DO_LABEL_WT = 1.2;
DO_LABEL_STOPPER = 1.22;

// the resolution
DO_FA = 4;
DO_FS = 0.25;
