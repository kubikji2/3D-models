// mtg-kallax-drawers: sizes derived from the Kallax, the corrugated tube, the housing half and
// the stop frame
//
// A housing holds two drawers side by side; KD_GRID housings fill one Kallax cube. Each housing
// is two identical halves (front and back) with the stop frame between them, held together by
// keys only (no glue, any material): the joint keys run from one half through the frame into the
// other, and the frame is bolted to one half at the divider ends (M3 countersunk, captured nuts).
// A half is printed standing on its joint end (z = 0: joint key pockets with a z-clearance, the
// bolt holes and nut slots, the rim and the sacrificial fins), its outer end on top (z = depth:
// the outer key pockets, open upwards, and the detents near the drawer opening).
// Opposite outer walls are rotated copies of each other (the tube is symmetric by 180 deg about
// its axis), so the tilted ridges of two touching neighbours cross instead of nesting.

use<../../../../lib/solidpp/solidpp.scad>
use<../../../../lib/deez-nuts/deez-nuts.scad>

// ----- sizes ------------------------------------------------------------------------------------

// outer size of one housing [width, height, depth of the whole housing]
// '-> the grid of housings with 'gap' between them fills the cube
function kd_housing_size(cube=KD_KALLAX_CUBE, grid=KD_GRID, gap=KD_GRID_GAP) =
    [(cube[0] - (grid[0] - 1)*gap)/grid[0], (cube[1] - (grid[1] - 1)*gap)/grid[1], cube[2]];

// depth of one half: half of what the stop frames leave of the depth (both ends flush)
function kd_half_depth(cube=KD_KALLAX_CUBE, frame_t=KD_FRAME_T, frames=KD_FRAMES) =
    (cube[2] - frames*frame_t)/2;

// drawer slot inside a housing [width, height] (crest to crest, the posts reach into its corners)
function kd_slot_size(cube=KD_KALLAX_CUBE, grid=KD_GRID, envelope=KD_CORR_ENVELOPE,
                      divider=KD_DIVIDER_ENVELOPE, gap=KD_GRID_GAP) =
    let(h = kd_housing_size(cube, grid, gap))
    [(h[0] - 2*envelope - divider)/2, h[1] - 2*envelope];

// a tube around a single slot: the test cell [width, height]
function kd_cell_size(cube=KD_KALLAX_CUBE, grid=KD_GRID, envelope=KD_CORR_ENVELOPE,
                      divider=KD_DIVIDER_ENVELOPE, gap=KD_GRID_GAP) =
    let(s = kd_slot_size(cube, grid, envelope, divider, gap))
    [s[0] + 2*envelope, s[1] + 2*envelope];

// outer keys needed for one cube (both end faces): [X, V, I]
function kd_key_counts(grid=KD_GRID) =
    let(c = grid[0], r = grid[1])
    2*[(c - 1)*(r - 1), 2*(c - 1) + 2*(r - 1), c*(r - 1)];

// joint keys needed for one cube (between the halves): [X, V, P]
function kd_joint_key_counts(grid=KD_GRID) =
    let(c = grid[0], r = grid[1])
    [(c - 1)*(r - 1), 2*(c - 1) + 2*(r - 1), 4];

// ----- placements -------------------------------------------------------------------------------

function kd_rot2(v, a) = [v[0]*cos(a) - v[1]*sin(a), v[0]*sin(a) + v[1]*cos(a)];

// the outer corners of a box [w, h] with the rotation that turns the corner frame onto them
function kd_corners(w, h) = [[[0, 0], 0], [[w, 0], 90], [[w, h], 180], [[0, h], 270]];

// both ends of the divider with the rotation that turns the divider frame onto them
function kd_divider_ends(w, h) = [[[w/2, 0], 0], [[w/2, h], 180]];

// the axes of the bolts of the stop frame (one at each end of the divider)
function kd_bolt_places(w, h, offset=KD_NUT_OFFSET) =
    [for (k = kd_divider_ends(w, h)) k[0] + kd_rot2([0, offset], k[1])];

module kd_place(p)
    translate([p[0][0], p[0][1], 0]) rotate(p[1]) children();

module kd_rotate_about(point, angle)
    translate([point[0], point[1], 0]) rotate(angle) translate([-point[0], -point[1], 0]) children();

// ----- the tube ---------------------------------------------------------------------------------

// four corrugated walls between four corner posts; size = [width, height] outer,
// height = print height (depth); pockets: key pockets at z = 0
module kd_tube(size, height,
               envelope=KD_CORR_ENVELOPE, sheet_t=KD_SHEET_T, pitch=KD_CORR_PITCH,
               flank=KD_CORR_FLANK, tilt=KD_CORR_TILT, phase=KD_CORR_PHASE,
               post=KD_CORNER_POST, post_chamfer=KD_CORNER_CHAMFER,
               pockets=true, key_offset=KD_KEY_OFFSET, blob_d=KD_KEY_BLOB_D, arm_w=KD_KEY_ARM_W,
               clearance=KD_KEY_CLEARANCE, key_depth=KD_KEY_DEPTH, overlap=KD_OVERLAP)
{
    W = size[0];
    H = size[1];
    assert(post >= envelope, str("[KD_TUBE] the post ", post, " must cover the wall envelope ", envelope));
    assert(W > 2*post && H > 2*post, str("[KD_TUBE] the tube ", size, " is too small for the posts ", post));

    difference()
    {
        union()
        {
            // corner posts
            for (k = kd_corners(W, H))
                kd_place(k)
                    linear_extrude(height=height)
                        kd_corner_post_2d(post, post_chamfer);
            // walls: bottom (u along +x, w = 0 outside) and right (u along +y), each with
            // its copy rotated by 180 deg about the tube axis (top and left)
            for (a = [0, 180])
                kd_rotate_about([W/2, H/2], a)
                {
                    translate([post - overlap, 0, 0])
                        kd_corrugated_sheet(W - 2*post + 2*overlap, height,
                                            envelope, sheet_t, pitch, flank, tilt, phase);
                    translate([W, post - overlap, 0])
                        rotate(90)
                            kd_corrugated_sheet(H - 2*post + 2*overlap, height,
                                                envelope, sheet_t, pitch, flank, tilt, phase);
                }
        }
        if (pockets)
            for (k = kd_corners(W, H))
                kd_place(k)
                    translate([0, 0, -1])
                        linear_extrude(height=key_depth + 1)
                            kd_corner_pocket_2d(key_offset, blob_d, arm_w, clearance);
    }
}

// ----- the housing half -------------------------------------------------------------------------

// ridge across the slot floor (the floor is y in [0, envelope]), 'width' along x from x = 0
module kd_detent_ridge(width=KD_DETENT_W, envelope=KD_CORR_ENVELOPE, z=KD_DETENT_Z,
                       h=KD_DETENT_H, flat=KD_DETENT_FLAT)
{
    z0 = z - flat/2 - h;
    z1 = z - flat/2;
    z2 = z + flat/2;
    z3 = z + flat/2 + h;
    // extrusion axis -> x, 2D x -> y, 2D y -> z
    multmatrix([[0, 0, 1, 0], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
        linear_extrude(height=width)
            polygon([[0, z0], [envelope, z0], [envelope + h, z1], [envelope + h, z2],
                     [envelope, z3], [0, z3]]);
}

// outline of the rim: the walls of a housing [W, H] solid, cut every 'period' by 'cut' across
// the walls (the posts are solid anyway, the corrugation stays in the cuts)
module kd_rim_2d(W, H, envelope, sw, slots_x, period=KD_RIM_PERIOD, cut=KD_RIM_CUT)
{
    difference()
    {
        squarepp([W, H]);
        for (x = slots_x)
            translate([x, envelope])
                squarepp([sw, H - 2*envelope]);
        if (cut > 0 && period > cut)
        {
            for (x = [period/2:period:W - period/2])
                translate([x - cut/2, -1])
                    squarepp([cut, H + 2]);
            for (y = [period/2:period:H - period/2])
                translate([-1, y - cut/2])
                    squarepp([W + 2, cut]);
        }
    }
}

// sacrificial fin: a vertical triangle, its foot on the bed going out along -y, its long edge
// 'gap' from the part at the origin, joined to it by break-off teeth
module kd_fin(length=KD_FIN_LENGTH, height=KD_FIN_HEIGHT, t=KD_FIN_T, gap=KD_FIN_GAP,
              tooth_pitch=KD_FIN_TOOTH_PITCH, tooth_h=KD_FIN_TOOTH_H, tooth_w=KD_FIN_TOOTH_W,
              tooth_in=KD_FIN_TOOTH_IN)
{
    // extrusion axis -> x (centred), 2D x -> y, 2D y -> z
    multmatrix([[0, 0, 1, -t/2], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
        linear_extrude(height=t)
            polygon([[-gap - length, 0], [-gap, 0], [-gap, height]]);
    for (z = [0:tooth_pitch:height - tooth_pitch])
        translate([-tooth_w/2, -gap - t/2, z])
            cube([tooth_w, gap + t/2 + tooth_in, tooth_h]);
}

// one half of a housing as printed: the joint end (joint pockets, bolts, rim, fins) on the bed,
// the outer end (outer pockets, detents) on top; fins = false leaves the sacrificial fins out
module kd_housing_half(cube=KD_KALLAX_CUBE, grid=KD_GRID,
                       envelope=KD_CORR_ENVELOPE, divider=KD_DIVIDER_ENVELOPE, sheet_t=KD_SHEET_T,
                       pitch=KD_CORR_PITCH, flank=KD_CORR_FLANK, tilt=KD_CORR_TILT,
                       phase=KD_CORR_PHASE,
                       post=KD_CORNER_POST, post_chamfer=KD_CORNER_CHAMFER,
                       divider_post=KD_DIVIDER_POST,
                       key_offset=KD_KEY_OFFSET, blob_d=KD_KEY_BLOB_D, arm_w=KD_KEY_ARM_W,
                       clearance=KD_KEY_CLEARANCE, key_depth=KD_KEY_DEPTH, key_sag=KD_KEY_SAG,
                       rim_h=KD_RIM_H, rim_period=KD_RIM_PERIOD, rim_cut=KD_RIM_CUT,
                       fins=KD_FINS, fin_length=KD_FIN_LENGTH, fin_height=KD_FIN_HEIGHT,
                       fin_t=KD_FIN_T, fin_gap=KD_FIN_GAP, tooth_pitch=KD_FIN_TOOTH_PITCH,
                       tooth_h=KD_FIN_TOOTH_H, tooth_w=KD_FIN_TOOTH_W, tooth_in=KD_FIN_TOOTH_IN,
                       fin_dividers=KD_FIN_DIVIDERS,
                       detent_z=KD_DETENT_Z, detent_h=KD_DETENT_H, detent_w=KD_DETENT_W,
                       detent_flat=KD_DETENT_FLAT, detent_x=KD_DETENT_X, detent_sides=KD_DETENT_SIDES,
                       frame_t=KD_FRAME_T, frames=KD_FRAMES,
                       bolt_hole_d=KD_BOLT_HOLE_D, nut_std=KD_NUT_STD, nut_z=KD_NUT_Z,
                       nut_offset=KD_NUT_OFFSET, nut_clearance=KD_NUT_CLEARANCE,
                       gap=KD_GRID_GAP, overlap=KD_OVERLAP)
{
    hs = kd_housing_size(cube, grid, gap);
    W = hs[0];
    H = hs[1];
    D = kd_half_depth(cube, frame_t, frames);
    sw = kd_slot_size(cube, grid, envelope, divider, gap)[0];
    slots_x = [envelope, W - envelope - sw];
    nut_h = get_nut_height(3, nut_std) + 2*nut_clearance;
    bevel = kd_slot_bevel(envelope, divider, post, post_chamfer, divider_post);
    assert(abs(detent_x) + detent_w/2 < sw/2 - bevel,
           str("[KD_HOUSING_HALF] the detent reaches into the bevel of the slot corners: |x| + w/2 = ",
               abs(detent_x) + detent_w/2, ", free up to ", sw/2 - bevel));
    assert(key_depth + key_sag < D/2 && nut_z + nut_h < D/2, "[KD_HOUSING_HALF] the joint features are too deep");
    assert(!fins || fin_height < D, "[KD_HOUSING_HALF] the fins are taller than the half");

    difference()
    {
        union()
        {
            kd_tube([W, H], D, envelope, sheet_t, pitch, flank, tilt, phase,
                    post, post_chamfer, pockets=false, overlap=overlap);
            // divider: u along +y, w along -x
            translate([W/2 + divider/2, envelope - overlap, 0])
                rotate(90)
                    kd_corrugated_sheet(H - 2*envelope + 2*overlap, D,
                                        divider, sheet_t, pitch, flank, tilt, phase);
            // divider posts
            for (k = kd_divider_ends(W, H))
                kd_place(k)
                    linear_extrude(height=D)
                        kd_divider_post_2d(divider_post);
            // rim at the joint end, on the bed
            if (rim_h > 0)
                linear_extrude(height=rim_h)
                    kd_rim_2d(W, H, envelope, sw, slots_x, rim_period, rim_cut);
            // sacrificial fins on the outer corners (and the divider ends)
            if (fins)
            {
                for (k = kd_corners(W, H))
                    kd_place(k)
                        rotate(-45)
                            kd_fin(fin_length, fin_height, fin_t, fin_gap,
                                   tooth_pitch, tooth_h, tooth_w, tooth_in);
                if (fin_dividers)
                    for (k = kd_divider_ends(W, H))
                        kd_place(k)
                            kd_fin(fin_length, fin_height, fin_t, fin_gap,
                                   tooth_pitch, tooth_h, tooth_w, tooth_in);
            }
            // detent ridges on the slot floors, near the drawer opening (the outer end on top),
            // off the middle of the slot where the separator grooves of the drawer are
            for (x = slots_x, side = detent_sides)
                translate([x + sw/2 + side*detent_x - detent_w/2, 0, 0])
                    kd_detent_ridge(detent_w, envelope, D - detent_z, detent_h, detent_flat);
        }
        // outer key pockets in the outer end, open upwards
        for (k = kd_corners(W, H))
            kd_place(k)
                translate([0, 0, D - key_depth])
                    linear_extrude(height=key_depth + 1)
                        kd_corner_pocket_2d(key_offset, blob_d, arm_w, clearance);
        for (k = kd_divider_ends(W, H))
            kd_place(k)
                translate([0, 0, D - key_depth])
                    linear_extrude(height=key_depth + 1)
                        kd_divider_pocket_2d(key_offset, blob_d, arm_w, clearance);
        // joint key pockets in the corners of the joint end, on the bed, deeper by the z-clearance
        for (k = kd_corners(W, H))
            kd_place(k)
                translate([0, 0, -1])
                    linear_extrude(height=key_depth + key_sag + 1)
                        kd_corner_pocket_2d(key_offset, blob_d, arm_w, clearance);
        // bolts of the stop frame at the divider ends: the hole and the captured nut, its slot
        // open to the outer face (insert the nut from there; the neighbour or the Kallax covers it)
        for (k = kd_divider_ends(W, H))
            kd_place(k)
                translate([0, nut_offset, 0])
                {
                    translate([0, 0, -1])
                        cylinderpp(d=bolt_hole_d, h=nut_z + nut_h + 3);
                    // deez-nuts opens the slot towards +x: turned to -y, the outer face
                    translate([0, 0, nut_z])
                        rotate(-90)
                            nut_hole(3, nut_std, align="b", s_off=nut_offset + 1,
                                     clearance=nut_clearance);
                }
    }
}

// ----- the stop frame ---------------------------------------------------------------------------

// flat frame between the two halves: the drawers stop at its lip; the joint keys pass its corner
// cutouts, two countersunk bolts hold it to one half (the countersinks on top as printed, the
// half goes against the bottom face)
module kd_stop_frame(cube=KD_KALLAX_CUBE, grid=KD_GRID, envelope=KD_CORR_ENVELOPE,
                     divider=KD_DIVIDER_ENVELOPE, frame_t=KD_FRAME_T, lip=KD_FRAME_LIP,
                     key_offset=KD_KEY_OFFSET, blob_d=KD_KEY_BLOB_D, arm_w=KD_KEY_ARM_W,
                     clearance=KD_KEY_CLEARANCE, bolt=KD_BOLT, bolt_std=KD_BOLT_STD,
                     nut_offset=KD_NUT_OFFSET, gap=KD_GRID_GAP)
{
    hs = kd_housing_size(cube, grid, gap);
    W = hs[0];
    H = hs[1];
    sw = kd_slot_size(cube, grid, envelope, divider, gap)[0];
    slots_x = [envelope, W - envelope - sw];
    assert(sw > 2*lip && H - 2*envelope > 2*lip, "[KD_STOP_FRAME] the lip closes the slot");
    assert(get_bolt_head_height(bolt, bolt_std) <= frame_t,
           str("[KD_STOP_FRAME] the head of ", bolt, " is taller than the frame ", frame_t));

    difference()
    {
        linear_extrude(height=frame_t)
            difference()
            {
                squarepp([W, H]);
                for (x = slots_x)
                    translate([x + lip, envelope + lip])
                        squarepp([sw - 2*lip, H - 2*envelope - 2*lip]);
                // the joint keys pass the corners
                for (k = kd_corners(W, H))
                    translate(k[0])
                        rotate(k[1])
                            kd_corner_pocket_2d(key_offset, blob_d, arm_w, clearance);
            }
        for (p = kd_bolt_places(W, H, nut_offset))
            translate([p[0], p[1], frame_t])
                bolt_hole(bolt, bolt_std, align="t", sh_off=1);
    }
}

// both halves and the frame as assembled (default parameters, no fins); 'explode' pulls them apart
module kd_housing_assembly(explode=0)
{
    W = kd_housing_size()[0];
    D = kd_half_depth();
    // the front half: turned by 180 deg about the vertical axis, its outer end at z = 0
    translate([W, 0, D])
        rotate([0, 180, 0])
            kd_housing_half(fins=false);
    translate([0, 0, D + explode])
        color("orange") kd_stop_frame();
    // the back half as printed, its joint end on the frame
    translate([0, 0, D + KD_FRAMES*KD_FRAME_T + 2*explode])
        kd_housing_half(fins=false);
}
