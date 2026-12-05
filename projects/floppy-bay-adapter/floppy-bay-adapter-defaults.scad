// floppy-bay-adapter: the default parameters
// '-> a 3.5" floppy drive (Sony MPF920) in a 5.25" bay (SFF-8551), held by M3 bolts with knurled
//     heads screwed through the holes of the case into heat inserts in the side walls
// '-> all values in mm; they are the default values of the arguments of floppy_bay_adapter()
//
// the frame of the model:
//   x: left-right, centered on the bay
//   y: front-back, y = 0 is the front face of the bezel, +y goes into the case
//   z: up, z = 0 is the bottom of the bay body
//
// printing: bezel face down (floppy_bay_adapter_print()), so +y of the model is up when printing;
// all horizontal holes are teardrops pointing to +y


// ---------------------------------------------------------------------------------------------
// 5.25" bay (SFF-8551)
// ---------------------------------------------------------------------------------------------

// the body of a 5.25" drive: SFF-8551 width 146.05, height 41.53 max (41.3 is the usual value)
FBA_BAY_W = 146.05;
FBA_BAY_H = 41.3;

// subtracted from the width (total, both sides together)
FBA_BAY_CLEARANCE = 0.2;

// the depth of the sled, from the front face of the bezel (the short sled: just behind the rear holes)
FBA_LENGTH = 140;

// the bezel [w, h, t]: SFF-8551 148 x 42.3, the thickness as on an optical drive (~5)
FBA_BEZEL_SIZE = [148, 42.3, 5];

// the chamfer of the front edges of the bezel (the face on the print bed: against the elephant foot)
FBA_BEZEL_CHAMFER = 0.4;

// the side mounting holes (M3) of the bay, from the front face of the bezel
// '-> SFF-8551: 47.40 and 47.40 + 79.25 = 126.65 from the front of the drive body, + 5 the bezel
// '-> verified on the DVD drive in Racoon 2: the front face of its bezel -> the front side hole = 52.4,
//     so the adapter is flush with the DVD drives
FBA_BAY_HOLE_Y = [52.4, 131.65];

// the height of the side holes above the bottom of the body (SFF-8551: 10.00)
FBA_BAY_HOLE_Z = 10;

// the side walls, the floor, the optional top (U-shape: false, O-shape: true)
FBA_WALL_T = 3;
FBA_FLOOR_T = 2.4;
FBA_TOP = false;

// a window in the floor under the floppy (saves material and print time); its rear end is a
// 45 deg roof, so it prints without a bridge when printed bezel down
FBA_FLOOR_WINDOW = true;


// ---------------------------------------------------------------------------------------------
// heat inserts (M3, outer diameter 4.5, length 5)
// ---------------------------------------------------------------------------------------------

// the hole for the insert (CNC Kitchen: 4.0 for the 4.6 inserts); it goes through the boss, so the
// bolt can go through the insert into empty space
FBA_INSERT_HOLE_D = 4.0;
FBA_INSERT_L = 5;

// the boss inside the wall around the insert: the diameter and the length beyond the insert
// '-> the boss reaches FBA_INSERT_L + FBA_INSERT_BOSS_EXTRA from the outer face of the wall
FBA_INSERT_BOSS_D = 9;
FBA_INSERT_BOSS_EXTRA = 1;


// ---------------------------------------------------------------------------------------------
// floppy drive (Sony MPF920; the white backup drive has the same mounting points)
// ---------------------------------------------------------------------------------------------

// the body [w, l, h] (datasheet: 101.6 x 144 x 25.4)
FBA_FLOPPY_SIZE = [101.6, 144, 25.4];

// the bezel of the floppy [w, h, t]: the opening of the window in the bezel of the adapter
// '-> the thickness measured on the MPF920 (4); the rails start behind it
FBA_FLOPPY_BEZEL_SIZE = [101.6, 25.4, 4];

// how deep the front face of the floppy sits behind the front face of the adapter (0: flush)
FBA_FLOPPY_RECESS = 0;

// the side holes (M3) of the floppy, from the front face of its bezel
// '-> measured: 24.5, then +60, then +30 (the datasheet: 21, 60, 90, the reference of the 21 is unclear;
//     the slots in the rails absorb the difference)
FBA_FLOPPY_HOLE_Y = [24.5, 84.5, 114.5];

// the height of the side holes above the bottom of the floppy
FBA_FLOPPY_HOLE_Z = 4.5;

// the depth of the threaded holes (datasheet: M3, depth 6)
FBA_FLOPPY_HOLE_DEPTH = 6;

// the clearance around the floppy (per side): between the rails, and in the window of the bezel
FBA_FLOPPY_CLEARANCE = 0.25;


// ---------------------------------------------------------------------------------------------
// the rails that hold the floppy
// ---------------------------------------------------------------------------------------------

// the thickness of the rails, their height above the floppy holes, the width of the ledge the floppy
// sits on, and the length of the rails behind the last slot
FBA_RAIL_T = 3;
FBA_RAIL_ABOVE = 5;
FBA_LEDGE_W = 2.5;
FBA_RAIL_TAIL = 6;

// the travel of the bolts in the bean-shaped slots (front-back), the slot is centered on the hole
FBA_SLOT_TRAVEL = 4;

// the bolts of the floppy: a head that sits on the rail (DIN912, DIN7380-1, DIN84A ...; not countersunk)
// '-> the length goes through the rail (FBA_RAIL_T) into the floppy; M3x6: 3 mm into the floppy
FBA_FLOPPY_BOLT = "M3x6";
FBA_FLOPPY_BOLT_STD = "DIN912";

// the clearance of the bolt in the slot (per side)
FBA_BOLT_CLEARANCE = 0.2;

// slots in the side walls in front of the slots in the rails, for the bolt head and a hex key
FBA_ACCESS_SLOTS = true;
FBA_ACCESS_CLEARANCE = 0.75;


// ---------------------------------------------------------------------------------------------
// misc
// ---------------------------------------------------------------------------------------------

// the length of the test slice (floppy_bay_adapter_test()): the bezel, the front insert, the first slots
FBA_TEST_LENGTH = 62;

FBA_EPS = 0.01;