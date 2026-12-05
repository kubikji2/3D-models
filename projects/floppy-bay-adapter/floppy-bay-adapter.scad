// floppy-bay-adapter: a 3.5" floppy drive (Sony MPF920) in a 5.25" bay
// '-> a U-shaped (optionally O-shaped) sled with the outline of a 5.25" drive (SFF-8551) and a bezel
//     flush with the optical drives; M3 heat inserts in the side walls at the standard side holes
// '-> the floppy sits on the ledges of two rails and is held by M3 bolts in bean-shaped slots, so its
//     front-back position can be adjusted
// '-> the default values of all arguments are in floppy-bay-adapter-defaults.scad
// '-> printing: bezel face down (floppy_bay_adapter_print()), PETG, no supports

include<floppy-bay-adapter-defaults.scad>
include<../../lib/deez-nuts/deez-nuts.scad>

// what to render when this file is opened (nothing is rendered when the file is used by another one)
// '-> "print"    the part in the printing orientation (the bezel on the bed)
// '-> "model"    the part in the frame of the model (see floppy-bay-adapter-defaults.scad)
// '-> "assembly" the part with the floppy, its bolts and the heat inserts (preview, defaults only)
// '-> "test"     a slice with the bezel, the front inserts and the first slots, to check the fit
FBA_PART = "print"; // ["print", "model", "assembly", "test"]

$fa = 4;
$fs = 0.25;


// the adapter
// '-> the arguments are described in floppy-bay-adapter-defaults.scad (FBA_<ARGUMENT>)
module floppy_bay_adapter(
    bay_w = FBA_BAY_W,
    bay_h = FBA_BAY_H,
    bay_clearance = FBA_BAY_CLEARANCE,
    length = FBA_LENGTH,
    bezel_size = FBA_BEZEL_SIZE,
    bezel_chamfer = FBA_BEZEL_CHAMFER,
    bay_hole_y = FBA_BAY_HOLE_Y,
    bay_hole_z = FBA_BAY_HOLE_Z,
    wall_t = FBA_WALL_T,
    floor_t = FBA_FLOOR_T,
    top = FBA_TOP,
    floor_window = FBA_FLOOR_WINDOW,
    insert_hole_d = FBA_INSERT_HOLE_D,
    insert_l = FBA_INSERT_L,
    insert_boss_d = FBA_INSERT_BOSS_D,
    insert_boss_extra = FBA_INSERT_BOSS_EXTRA,
    floppy_size = FBA_FLOPPY_SIZE,
    floppy_bezel_size = FBA_FLOPPY_BEZEL_SIZE,
    floppy_recess = FBA_FLOPPY_RECESS,
    floppy_hole_y = FBA_FLOPPY_HOLE_Y,
    floppy_hole_z = FBA_FLOPPY_HOLE_Z,
    floppy_hole_depth = FBA_FLOPPY_HOLE_DEPTH,
    floppy_clearance = FBA_FLOPPY_CLEARANCE,
    rail_t = FBA_RAIL_T,
    rail_above = FBA_RAIL_ABOVE,
    ledge_w = FBA_LEDGE_W,
    rail_tail = FBA_RAIL_TAIL,
    slot_travel = FBA_SLOT_TRAVEL,
    floppy_bolt = FBA_FLOPPY_BOLT,
    floppy_bolt_std = FBA_FLOPPY_BOLT_STD,
    bolt_clearance = FBA_BOLT_CLEARANCE,
    access_slots = FBA_ACCESS_SLOTS,
    access_clearance = FBA_ACCESS_CLEARANCE)
{
    _ctx = "FLOPPY-BAY-ADAPTER";
    _e = FBA_EPS;

    // the body
    _w = bay_w - bay_clearance;                             // the width of the body
    _zc = bay_h/2;                                          // the middle of the body (and of the floppy)
    _x_wall = _w/2 - wall_t;                                // the inner faces of the walls
    _boss_l = insert_l + insert_boss_extra;                 // the boss from the outer face of the wall

    // the floppy, centered in the body
    _zf = (bay_h - floppy_size[2])/2;                       // the bottom of the floppy (top of the ledges)
    _zh = _zf + floppy_hole_z;                              // the axis of the floppy holes
    _x_in = floppy_size[0]/2 + floppy_clearance;            // the inner faces of the rails
    _x_out = _x_in + rail_t;                                // the outer faces of the rails

    // the bolts of the floppy
    _bolt = deez_nuts_parse_descriptor_with_length(floppy_bolt, _ctx);
    _slot_d = _bolt[0] + 2*bolt_clearance;
    _head_d = get_bolt_head_diameter(floppy_bolt, floppy_bolt_std);
    _access_d = is_undef(_head_d) ? undef : _head_d + 2*access_clearance;
    _engagement = _bolt[1] - rail_t;                        // the length of the bolt in the floppy

    // the rails: from behind the bezels to behind the last slot
    _rail_y0 = max(bezel_size[2], floppy_recess + floppy_bezel_size[2]);
    _rail_y1 = floppy_recess + max(floppy_hole_y) + slot_travel/2 + _slot_d/2 + rail_tail;
    _rail_h = _zh + rail_above;

    // the access slots must not cut into the bosses of the inserts
    _hits = !access_slots || is_undef(_access_d) ? [] :
        [for (yb = bay_hole_y, yf = floppy_hole_y)
            if (__fba_slot_distance(yb, bay_hole_z, floppy_recess + yf, _zh, slot_travel)
                < 1.42*(_access_d + insert_boss_d)/2)
                [yb, yf]];

    assert(!is_undef(_head_d),
        str("[", _ctx, "] unknown bolt \"", floppy_bolt, "\" of the standard \"", floppy_bolt_std, "\""));
    assert(_engagement > 0 && _engagement <= floppy_hole_depth - 0.5,
        str("[", _ctx, "] the bolt ", floppy_bolt, " goes ", _engagement, " mm into the floppy (rail ", rail_t,
            " mm); it must be more than 0 and at most ", floppy_hole_depth - 0.5, " (the holes are ",
            floppy_hole_depth, " deep)"));
    assert(_zf >= floor_t,
        str("[", _ctx, "] the floppy (height ", floppy_size[2], ") does not fit above the floor"));
    assert(_x_out + 1 <= _w/2 - _boss_l,
        str("[", _ctx, "] the rails (outer face at x = ", _x_out, ") collide with the bosses of the inserts (x = ",
            _w/2 - _boss_l, ")"));
    assert(_rail_y1 <= length,
        str("[", _ctx, "] the rails end at y = ", _rail_y1, ", behind the end of the sled (length ", length, ")"));
    assert(_rail_h <= bay_h - (top ? floor_t : 0),
        str("[", _ctx, "] the rails (height ", _rail_h, ") are taller than the body"));
    assert(floppy_bezel_size[0] + 2*floppy_clearance < bezel_size[0]
           && floppy_bezel_size[1] + 2*floppy_clearance < bezel_size[1],
        str("[", _ctx, "] the bezel of the floppy does not fit into the bezel of the adapter"));
    assert(max(bay_hole_y) + insert_boss_d/2 <= length,
        str("[", _ctx, "] the rear insert (y = ", max(bay_hole_y), ") is behind the end of the sled (length ", length, ")"));
    assert(len(_hits) == 0,
        str("[", _ctx, "] the access slots cut into the bosses of the inserts at [insert y, floppy hole y] = ", _hits,
            "; remove these floppy holes from 'floppy_hole_y', or set access_slots=false"));

    echo(str("[", _ctx, "] floppy bottom z = ", _zf, ", floppy holes z = ", _zh, ", rails y = ", _rail_y0, " .. ",
             _rail_y1, ", bolt ", floppy_bolt, " goes ", _engagement, " mm into the floppy"));

    difference()
    {
        union()
        {
            // the bezel (the front edges chamfered: they lie on the print bed)
            translate([0, 0, _zc])
                cubepp([bezel_size[0], bezel_size[2], bezel_size[1]], align="y",
                       mod_list=[chamfer(bezel_chamfer, "y")]);

            // the floor and the side walls (U), the top (O)
            cubepp([_w, length, floor_t], align="yz");
            mirrorpp("x", copy=true)
                translate([_w/2, 0, 0])
                    cubepp([wall_t, length, bay_h], align="Xyz");
            if (top)
                translate([0, 0, bay_h])
                    cubepp([_w, length, floor_t], align="yZ");

            // the bosses of the heat inserts: a teardrop pointing to the bezel (down when printing)
            mirrorpp("x", copy=true)
                for (y = bay_hole_y)
                    translate([_w/2, y, bay_hole_z])
                        cylinderpp(d=insert_boss_d, h=_boss_l, zet="x", align="X",
                                   cross_section=teardrop(up="y"));

            // the rails and the ledges the floppy sits on
            mirrorpp("x", copy=true)
                translate([_x_in, _rail_y0, 0])
                {
                    cubepp([rail_t, _rail_y1 - _rail_y0, _rail_h], align="xyz");
                    cubepp([ledge_w, _rail_y1 - _rail_y0, _zf], align="Xyz");
                }
        }

        // the window for the bezel of the floppy
        translate([0, -_e, _zc])
            cubepp([floppy_bezel_size[0] + 2*floppy_clearance, bezel_size[2] + 2*_e,
                    floppy_bezel_size[1] + 2*floppy_clearance], align="y");

        // the holes of the heat inserts, through the bosses (the bolt can go through the insert)
        mirrorpp("x", copy=true)
            for (y = bay_hole_y)
                translate([_w/2 + _e, y, bay_hole_z])
                    cylinderpp(d=insert_hole_d, h=_boss_l + 2*_e, zet="x", align="X",
                               cross_section=teardrop(up="Y", cap="bridge"));

        // the bean-shaped slots in the rails
        mirrorpp("x", copy=true)
            for (y = floppy_hole_y)
                translate([_x_in - _e, floppy_recess + y, _zh])
                    __fba_slot(_slot_d, slot_travel, rail_t + 2*_e);

        // the access slots in the walls (for the bolt head and the hex key)
        if (access_slots)
            mirrorpp("x", copy=true)
                for (y = floppy_hole_y)
                    translate([_x_wall - _e, floppy_recess + y, _zh])
                        __fba_slot(_access_d, slot_travel, wall_t + 2*_e);

        // the window in the floor, with a 45 deg roof at the rear end (no bridge when printed bezel down)
        if (floor_window)
        {
            _a = _x_in - ledge_w - 1;
            _y0 = _rail_y0 + 8;
            _y1 = _rail_y1 - 8 - _a;
            if (_y1 > _y0)
                translate([0, 0, -_e])
                    prismpp([[-_a, _y0], [_a, _y0], [_a, _y1], [0, _y1 + _a], [-_a, _y1]], h=floor_t + 2*_e);
        }
    }
}


// the adapter in the printing orientation: the bezel on the bed, +y of the model up
module floppy_bay_adapter_print()
    rotate([90, 0, 0])
        floppy_bay_adapter();


// a test slice: the bezel, the front inserts and the first slots (to check the flush with the DVD drives,
// the window for the floppy, the height of the ledges and the slots); printed as the adapter
module floppy_bay_adapter_test(test_length=FBA_TEST_LENGTH)
    rotate([90, 0, 0])
        intersection()
        {
            floppy_bay_adapter();
            translate([0, -1, -10])
                cubepp([200, test_length + 1, 70], align="yz");
        }


// the adapter with the floppy, its bolts and the heat inserts (preview; uses the defaults)
module floppy_bay_adapter_assembly()
{
    _w = FBA_BAY_W - FBA_BAY_CLEARANCE;
    _zf = (FBA_BAY_H - FBA_FLOPPY_SIZE[2])/2;
    _zh = _zf + FBA_FLOPPY_HOLE_Z;
    _x_out = FBA_FLOPPY_SIZE[0]/2 + FBA_FLOPPY_CLEARANCE + FBA_RAIL_T;

    color("DimGray")
        floppy_bay_adapter();

    // the floppy
    color("Black", 0.6)
        translate([0, FBA_FLOPPY_RECESS, _zf])
            cubepp(FBA_FLOPPY_SIZE, align="yz");

    // the bolts of the floppy, the heads on the rails
    color("Silver")
        mirrorpp("x", copy=true)
            for (y = FBA_FLOPPY_HOLE_Y)
                translate([_x_out, FBA_FLOPPY_RECESS + y, _zh])
                    bolt(FBA_FLOPPY_BOLT, FBA_FLOPPY_BOLT_STD, align=DN_ALIGN_MIDDLE, zet="x");

    // the heat inserts
    color("Goldenrod")
        mirrorpp("x", copy=true)
            for (y = FBA_BAY_HOLE_Y)
                translate([_w/2, y, FBA_BAY_HOLE_Z])
                    tubepp(d=3, D=4.5, h=FBA_INSERT_L, zet="x", align="X");
}


// __private__ a bean-shaped slot along y (circle - rectangle - circle) for a horizontal bolt along +x,
// centered on the origin; a teardrop pointing to +y (up when printing)
module __fba_slot(d, travel, h)
    hull()
        for (dy = [-travel/2, travel/2])
            translate([0, dy, 0])
                cylinderpp(d=d, h=h, zet="x", align="x", cross_section=teardrop(up="Y"));


// __private__ the distance of a point (y, z) from the axis of a slot centered at (ys, zs) with the travel
function __fba_slot_distance(y, z, ys, zs, travel) =
    let(dy = max(0, abs(y - ys) - travel/2), dz = z - zs)
    sqrt(dy*dy + dz*dz);


// render
if (FBA_PART == "print")
    floppy_bay_adapter_print();
else if (FBA_PART == "model")
    floppy_bay_adapter();
else if (FBA_PART == "assembly")
    floppy_bay_adapter_assembly();
else if (FBA_PART == "test")
    floppy_bay_adapter_test();
else
    assert(false, str("[FLOPPY-BAY-ADAPTER] unknown FBA_PART \"", FBA_PART, "\", expected \"print\", \"model\", \"assembly\" or \"test\""));