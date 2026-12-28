// embroidery-frame: a frame for a cross-stitched embroidery, sized by the embroidery
// '-> parts: frame, spacer, back piece (with the keyholes and the hinge blocks), spring ring, leg, and a
//     template for cutting the plexiglass; the hinge pin is a piece of 1.75 mm filament
// '-> every part module takes 'layout': all the sizes computed from the parameters of the embroidery by
//     ef_layout() (the defaults are in embroidery-frame-defaults.scad, a variant overrides some of them)
// '-> assembly: plexiglass, spacer, fabric (stitches to the front), back piece into the frame; the spring
//     ring with its bumps towards the back piece, pressed in until its four fingers snap into the groove;
//     the leg between the hinge blocks, the filament pin through them
// '-> the STLs are made by 'make' from the part files in parts/ for every variant in variants/ (see
//     openscad.mk in the root of the repository)

include<embroidery-frame-defaults.scad>
use<../../lib/solidpp/solidpp.scad>

// what to render when this file is opened (with the defaults; the part files 'use' this file, so this
// renders nothing there)
EF_PART = "assembly"; // ["assembly", "assembly-open", "frame", "spacer", "back", "spring", "leg", "plexi-template"]


// one part in its printing orientation, or the "assembly" (the leg folded) / "assembly-open" (standing)
// '-> variant: [[key, value], ...] from embroidery-frame-variant.scad; the missing values are the defaults
module embroidery_frame_part(part, variant=[])
{
    $fa = EF_FA;
    $fs = EF_FS;

    layout = ef_layout_variant(variant);
    ef_check(layout);
    ef_echo(layout);

    if (part == "frame")
        ef_frame(layout);
    else if (part == "spacer")
        ef_spacer(layout);
    else if (part == "back")
        ef_back(layout);
    else if (part == "spring")
        ef_spring(layout);
    else if (part == "leg")
        ef_leg(layout);
    else if (part == "plexi-template")
        ef_plexi_template(layout);
    else if (part == "assembly")
        ef_assembly(layout, open=false);
    else if (part == "assembly-open")
        ef_assembly(layout, open=true);
    else
        assert(false, str("[EF] unknown part \"", part, "\""));
}


// ---------------------------------------------------------------------------------------------
// the layout: every size of the frame from the parameters of the embroidery
// ---------------------------------------------------------------------------------------------

// the layout from a variant ([[key, value], ...]; missing or undef values are the defaults)
function ef_layout_variant(variant=[]) = ef_layout(
    embroidery = ef_val(variant, "embroidery", EF_EMBROIDERY),
    offset = ef_val(variant, "offset", EF_OFFSET),
    fabric_margin = ef_val(variant, "fabric_margin", EF_FABRIC_MARGIN),
    fabric_t = ef_val(variant, "fabric_t", EF_FABRIC_T),
    spacer_t = ef_val(variant, "spacer_t", EF_SPACER_T),
    plexi_t = ef_val(variant, "plexi_t", EF_PLEXI_T),
    plexi_overlap = ef_val(variant, "plexi_overlap", EF_PLEXI_OVERLAP),
    border = ef_val(variant, "border", EF_BORDER),
    tilt = ef_val(variant, "tilt", EF_TILT),
    keyholes = ef_val(variant, "keyholes", EF_KEYHOLES));

// the layout: a list of [key, value], read by ef_val(layout, key)
// '-> embroidery, offset: a number or [x, y]
function ef_layout(
    embroidery = EF_EMBROIDERY,
    offset = EF_OFFSET,
    fabric_margin = EF_FABRIC_MARGIN,
    fabric_t = EF_FABRIC_T,
    spacer_t = EF_SPACER_T,
    plexi_t = EF_PLEXI_T,
    plexi_overlap = EF_PLEXI_OVERLAP,
    border = EF_BORDER,
    tilt = EF_TILT,
    keyholes = EF_KEYHOLES) =
    let(
        emb = __ef_xy(embroidery),
        off = __ef_xy(offset),
        window = emb + 2*off,
        fabric = emb + 2*[fabric_margin, fabric_margin],
        // the pocket is given by the fabric (the plexiglass reaching at least plexi_overlap under the border may
        // make it larger), the plexiglass fills the pocket, so it does not depend on the offset
        pocket = [for (i = [0, 1]) max(fabric[i] + 2*EF_CLEARANCE,
                                       window[i] + 2*plexi_overlap + 2*EF_PLEXI_CLEARANCE)],
        plexi = pocket - 2*[EF_PLEXI_CLEARANCE, EF_PLEXI_CLEARANCE],
        outer = [for (i = [0, 1]) max(pocket[i] + 2*EF_WALL, window[i] + 2*border)],
        wall = (outer - pocket)/2,
        inner = pocket - 2*[EF_CLEARANCE, EF_CLEARANCE],      // the spacer, the back piece, the spring ring
        spacer_in = window + 2*[EF_SPACER_INSET, EF_SPACER_INSET],

        // the stack along z
        z_plexi0 = EF_FRONT_T,
        z_spacer0 = z_plexi0 + plexi_t,
        z_fabric0 = z_spacer0 + spacer_t,
        z_back0 = z_fabric0 + fabric_t,
        z_back1 = z_back0 + EF_BACK_T,
        z_ring0 = z_back1 - EF_SPRING_PRELOAD + EF_BUMP_H,
        z_ring1 = z_ring0 + EF_SPRING_T,
        z_notch = z_ring1 + EF_NOTCH_FLOOR,
        z_valley = z_ring1 + EF_VALLEY_FLOOR,
        z_leg0 = z_notch + EF_LEG_GAP,
        z_hinge = z_leg0 + EF_LEG_T/2,
        z_rim = z_leg0 + EF_LEG_T,

        // the keyhole bosses: [[x0, x1], [y0, y1]] (landscape at the top, portrait on the left)
        key_d = EF_KEYHOLE_HEAD_D + 2*EF_KEYHOLE_CLEARANCE,
        boss_w = key_d + 2*EF_KEYHOLE_WALL,
        boss_l = key_d + EF_KEYHOLE_SLIDE + 2*EF_KEYHOLE_WALL,
        boss_h = EF_KEYHOLE_FLOOR + EF_KEYHOLE_HEAD_H + EF_KEYHOLE_LIP_T - EF_BACK_T,
        key_top = [inner[0]/2 - EF_SPRING_W - 0.5, inner[1]/2 - EF_SPRING_W - 0.5],
        boss_land = [[-boss_w/2, boss_w/2], [key_top[1] - boss_l, key_top[1]]],
        boss_port = [[-key_top[0], -key_top[0] + boss_l], [-boss_w/2, boss_w/2]],
        bosses = concat(__ef_has(keyholes, "landscape") ? [boss_land] : [],
                        __ef_has(keyholes, "portrait") ? [boss_port] : []),

        // the opening of the spring ring (its tongues are in the band, the opening is free)
        opening = inner/2 - [EF_SPRING_W, EF_SPRING_W],
        tongues = [],

        // the tongues on the sides along x and along y: two (from both corners, the snap finger in the middle)
        // if they can be EF_TONGUE_L long, else one (from one corner, the finger next to the other corner)
        side_free = [for (i = [0, 1]) inner[i] - 2*EF_SPRING_W],      // between the corners of the band
        tongue_n = [for (i = [0, 1])
            (side_free[i] - EF_FINGER_L - EF_FINGER_SLOT - 4)/2 - EF_TONGUE_SLOT >= EF_TONGUE_L ? 2 : 1],
        tongue_l = [for (i = [0, 1])
            tongue_n[i] == 2 ? EF_TONGUE_L
                             : min(EF_TONGUE_L, side_free[i] - 1 - EF_FINGER_L - EF_FINGER_SLOT - 2 - EF_TONGUE_SLOT)],
        tongue_strain = 1.5*EF_TONGUE_T*(EF_SPRING_PRELOAD + 0.25)/pow(min(tongue_l), 2),

        // the hinge on the 45 deg line from the outer leg corner (bottom right, seen from the front), e from
        // both outer edges: the largest e with the hinge blocks clear of everything
        hinge_l = EF_LEG_W + 2*(EF_HINGE_GAP + EF_HINGE_BLOCK_T),
        hinge_h = z_hinge - z_back1,                                  // the pin above the back piece
        dz = z_hinge - z_rim,                     // the pin from the rear edge it stands on
        e_max = min(outer)/2 - EF_HINGE_SHIFT,
        e_fit = [for (ee = [e_max:-0.5:EF_LEG_W])
            if (__ef_hinge_fits([outer[0]/2 - ee, -outer[1]/2 + ee], opening, bosses, tongues)) ee],
        e = len(e_fit) > 0 ? e_fit[0] : undef,
        hinge = is_undef(e) ? undef : [outer[0]/2 - e, -outer[1]/2 + e],

        // the leg: its length from the pin to the tip of the foot, the opening angle for the tilt, the heel
        // behind the pin that stops it on the back piece
        leg_l = is_undef(e) ? 1 : (e - EF_FOOT_INSET)*sqrt(2),
        h_land = is_undef(e) ? 1 : hinge[1] + outer[1]/2,     // the pin above the edge it stands on (= e)
        h_port = is_undef(e) ? 1 : outer[0]/2 - hinge[0],
        phi = is_undef(e) ? undef : __ef_solve_phi(tilt, h_land, leg_l, dz),
        // the stop pad: its top where the end of the heel is at the opening angle (above the back piece)
        stop_h = is_undef(phi) ? undef : hinge_h - EF_HEEL*sin(phi) - EF_LEG_T/2*cos(phi)
    )
    [
        ["embroidery", emb], ["offset", off], ["window", window], ["fabric", fabric], ["plexi", plexi],
        ["pocket", pocket], ["outer", outer], ["wall", wall], ["inner", inner], ["spacer_in", spacer_in],
        ["fabric_margin", fabric_margin], ["fabric_t", fabric_t], ["spacer_t", spacer_t], ["plexi_t", plexi_t],
        ["tilt", tilt],
        ["z_plexi0", z_plexi0], ["z_spacer0", z_spacer0], ["z_fabric0", z_fabric0], ["z_back0", z_back0],
        ["z_back1", z_back1], ["z_ring0", z_ring0], ["z_ring1", z_ring1], ["z_notch", z_notch], ["z_valley", z_valley], ["z_leg0", z_leg0],
        ["z_hinge", z_hinge], ["z_rim", z_rim],
        ["e", e], ["hinge", hinge], ["hinge_l", hinge_l], ["hinge_h", hinge_h], ["opening", opening],
        ["leg_l", leg_l], ["h_land", h_land], ["h_port", h_port], ["dz", dz], ["phi", phi], ["heel", EF_HEEL], ["stop_h", stop_h],
        ["tilt_land", is_undef(phi) ? undef : __ef_tilt(phi, h_land, leg_l, dz)],
        ["tilt_port", is_undef(phi) ? undef : __ef_tilt(phi, h_port, leg_l, dz)],
        ["key_d", key_d], ["boss_w", boss_w], ["boss_l", boss_l], ["boss_h", boss_h], ["key_top", key_top],
        ["boss_land", boss_land], ["boss_port", boss_port], ["bosses", bosses], ["keyholes", keyholes],
        ["tongues", tongues], ["tongue_n", tongue_n], ["tongue_l", tongue_l], ["tongue_strain", tongue_strain]
    ];

// a value from a list of [key, value]; the default if the key is missing or its value is undef
function ef_val(kv, key, default=undef) =
    let(r = search([key], kv, 1, 0)[0])
    (r == [] || is_undef(kv[r][1])) ? default : kv[r][1];


// ---------------------------------------------------------------------------------------------
// the checks and the report
// ---------------------------------------------------------------------------------------------

module ef_check(layout)
{
    _c = "[EF]";
    // the folded foot reaches EF_LEG_W/sqrt(2) + EF_FOOT_INSET + the clearance from the outer corner along each
    // side; the full-height corner has to cover it
    _foot = EF_LEG_W/sqrt(2) + EF_FOOT_INSET + EF_NOTCH_CLEARANCE + EF_WALL;
    assert(EF_CORNER_L >= _foot,
           str(_c, " EF_CORNER_L=", EF_CORNER_L, " is shorter than the notch of the foot (", _foot, ")"));
    assert(EF_OUTER_ROUNDING <= min(ef_val(layout, "wall")),
           str(_c, " EF_OUTER_ROUNDING is larger than the wall ", min(ef_val(layout, "wall"))));
    window = ef_val(layout, "window");
    fabric = ef_val(layout, "fabric");
    inner = ef_val(layout, "inner");
    spacer_in = ef_val(layout, "spacer_in");
    wall = ef_val(layout, "wall");
    hinge = ef_val(layout, "hinge");
    phi = ef_val(layout, "phi");
    tilt = ef_val(layout, "tilt");
    opening = ef_val(layout, "opening");
    bosses = ef_val(layout, "bosses");
    tongues = ef_val(layout, "tongues");
    clamp = (fabric - window)/2 - [EF_SPACER_INSET, EF_SPACER_INSET];

    assert(min(window) >= 10, str(_c, " the window ", window, " is too small"));
    assert(min(clamp) >= EF_MIN_CLAMP,
        str(_c, " the spacer clamps only ", clamp, " of the bare fabric (min ", EF_MIN_CLAMP, "): make the offset ",
            ef_val(layout, "offset"), " smaller or the fabric margin ", ef_val(layout, "fabric_margin"), " bigger"));
    assert(min(inner - spacer_in)/2 >= 2, str(_c, " the band of the spacer is narrower than 2"));
    assert(min(wall) >= EF_GROOVE_D + 1.5, str(_c, " the wall ", wall, " is too thin for the groove"));
    assert(!is_undef(hinge), str(_c, " no place for the hinge: the frame is too small for the hinge and the keyholes ",
                                 ef_val(layout, "keyholes"), "; try fewer keyholes (EF_KEYHOLES = [\"landscape\"] or []);",
                                 " both keyholes need an embroidery of about 30 x 35 mm, none about 25 x 25 mm"));
    assert(!is_undef(phi), str(_c, " the leg cannot give the tilt ", tilt, " deg (the frame is too small)"));
    assert(ef_val(layout, "stop_h") >= 0.6 && ef_val(layout, "stop_h") < ef_val(layout, "hinge_h") - EF_LEG_T/2 - 0.3,
        str(_c, " the stop pad of the leg would be ", ef_val(layout, "stop_h"), " high; change EF_HEEL"));
    for (b = bosses)
    {
        for (t = tongues)
            assert(!__ef_polys_overlap(__ef_capsule_box(t[0], t[1], EF_TONGUE_W/2 + 0.5), __ef_rect_poly(b)),
                str(_c, " a tongue of the spring ring collides with a keyhole boss ", b));
        assert(b[0][0] >= -opening[0] + 0.4 && b[0][1] <= opening[0] - 0.4
               && b[1][0] >= -opening[1] + 0.4 && b[1][1] <= opening[1] - 0.4,
            str(_c, " a keyhole boss ", b, " does not fit into the opening of the spring ring"));
    }
    // the bosses may merge, but the holes of one must stay inside its own wall
    assert(len(bosses) < 2 || !__ef_rects_overlap(__ef_rect_shrink(bosses[0], EF_KEYHOLE_WALL - 1),
                                                  __ef_rect_shrink(bosses[1], EF_KEYHOLE_WALL - 1)),
        str(_c, " the keyholes collide with each other"));
    assert(min(ef_val(layout, "tongue_l")) >= EF_BUMP_D + 2,
        str(_c, " the sides of the spring ring are too short for its tongues ", ef_val(layout, "tongue_l")));
    assert(ef_val(layout, "tongue_strain") <= EF_TONGUE_MAX_STRAIN,
        str(_c, " the tongues of the spring ring (", ef_val(layout, "tongue_l"), " long) would be bent too much: strain ",
            ef_val(layout, "tongue_strain"), " > ", EF_TONGUE_MAX_STRAIN, "; reduce EF_SPRING_PRELOAD or EF_TONGUE_T"));
    assert(EF_TONGUE_W + EF_TONGUE_SLOT + 2 <= EF_SPRING_W - EF_FINGER_W - EF_FINGER_SLOT + 2.5,
        str(_c, " the band of the spring ring is too narrow for the tongues"));
}

module ef_echo(layout)
{
    p = ef_val(layout, "plexi");
    echo(str("[EF] window ", ef_val(layout, "window"), ", plexiglass (cut) ", p, " x ", ef_val(layout, "plexi_t"),
             ", outer ", ef_val(layout, "outer"), " x ", ef_val(layout, "z_rim"),
             ", pin (1.75 filament) ", ef_val(layout, "hinge_l"), " long",
             ", leg ", ef_val(layout, "leg_l"), " opens ", ef_val(layout, "phi"), " deg",
             ", tilt ", ef_val(layout, "tilt_land"), " deg (as designed) / ", ef_val(layout, "tilt_port"), " deg (turned 90 deg)"));
    // standing: how far the center of mass (taken at half the depth) is behind the rear edge the frame
    // stands on; if it is not behind it, the frame stands upright on its bottom face instead of on the leg
    outer = ef_val(layout, "outer");
    tilt = ef_val(layout, "tilt");
    depth = ef_val(layout, "z_rim");
    behind = [for (i = [1, 0]) outer[i]/2*sin(tilt) - depth/2*cos(tilt)];
    echo(str("[EF] standing: the center of mass is ", behind, " mm (as designed, turned 90 deg) behind the edge it stands on",
             min(behind) < 2 ? " - too little, increase EF_TILT" : ""));
}


// ---------------------------------------------------------------------------------------------
// the parts (in their printing orientation)
// ---------------------------------------------------------------------------------------------

// the frame: the front face on the bed (z = 0); the walls are swept along the sides (tall corners, valleys
// in the middle), the corners are cut from a rounded block
module ef_frame(layout=ef_layout())
{
    _e = EF_EPS;
    outer = ef_val(layout, "outer");
    window = ef_val(layout, "window");
    pocket = ef_val(layout, "pocket");
    wall = ef_val(layout, "wall");
    z_rim = ef_val(layout, "z_rim");
    z_valley = ef_val(layout, "z_valley");
    z_ring0 = ef_val(layout, "z_ring0");
    r = EF_OUTER_ROUNDING;

    difference()
    {
        union()
        {
            // the front lip (reaching into the walls)
            cubepp([pocket[0] + 2, pocket[1] + 2, EF_FRONT_T], align="z");

            // the walls along x (top, bottom) and along y (right, left)
            for (sy = [1, -1])
                mirror([0, sy < 0 ? 1 : 0, 0])
                    __ef_wall_sweep(outer[0], pocket[1]/2, wall[1], z_rim, z_valley);
            for (sx = [1, -1])
                mirror([sx < 0 ? 1 : 0, 0, 0])
                    rotate([0, 0, -90])
                        __ef_wall_sweep(outer[1], pocket[0]/2, wall[0], z_rim, z_valley);

            // the corners: the rounded block of the full height, only its corners
            intersection()
            {
                cubepp([outer[0], outer[1], z_rim], align="z",
                       mod_list=[rounding(r, "z-edges"), rounding(EF_FRONT_ROUNDING, "b"), rounding(EF_REAR_ROUNDING, "t")]);
                for (sx = [-1, 1], sy = [-1, 1])
                    translate([sx*outer[0]/2, sy*outer[1]/2, -1])
                        cubepp([2*(r + _e), 2*(r + _e), z_rim + 2], align="z");
            }
        }

        // the window, its front edge rounded
        translate([0, 0, -_e])
            cubepp([window[0], window[1], EF_FRONT_T + 2*_e], align="z",
                   mod_list=[rounding(EF_WINDOW_ROUNDING, "z-edges"), flare(EF_WINDOW_FLARE, "b")]);

        // the notch for the folded leg (its foot reaches the outer corner)
        translate([ef_val(layout, "hinge")[0], ef_val(layout, "hinge")[1], ef_val(layout, "z_notch")])
            rotate([0, 0, -45])
                linear_extrude(z_rim - ef_val(layout, "z_notch") + 1)
                    offset(r=EF_NOTCH_CLEARANCE)
                        __ef_leg_2d(layout);

        // the groove for the tabs of the spring ring (the ring is pushed against its rear face)
        translate([0, 0, z_ring0 - EF_GROOVE_CLEARANCE])
            cubepp([pocket[0] + 2*EF_GROOVE_D, pocket[1] + 2*EF_GROOVE_D, EF_SPRING_T + EF_GROOVE_CLEARANCE],
                   align="z", mod_list=[rounding(EF_POCKET_ROUNDING + EF_GROOVE_D, "z-edges")]);
    }
}

// the spacer: flat
module ef_spacer(layout=ef_layout())
{
    _e = EF_EPS;
    inner = ef_val(layout, "inner");
    spacer_in = ef_val(layout, "spacer_in");
    t = ef_val(layout, "spacer_t");

    difference()
    {
        cubepp([inner[0], inner[1], t], align="z", mod_list=[rounding(EF_POCKET_ROUNDING, "z-edges")]);
        translate([0, 0, -_e])
            cubepp([spacer_in[0], spacer_in[1], t + 2*_e], align="z",
                   mod_list=[rounding(EF_WINDOW_ROUNDING + EF_SPACER_INSET, "z-edges")]);
    }
}

// the back piece: the front face (towards the fabric) on the bed, the rear face at z = EF_BACK_T with the
// keyhole bosses and the hinge blocks; x and y as seen from the front
module ef_back(layout=ef_layout())
{
    inner = ef_val(layout, "inner");
    hinge = ef_val(layout, "hinge");
    hinge_l = ef_val(layout, "hinge_l");
    hinge_h = ef_val(layout, "hinge_h");
    key_top = ef_val(layout, "key_top");

    difference()
    {
        union()
        {
            cubepp([inner[0], inner[1], EF_BACK_T], align="z",
                   mod_list=[rounding(EF_POCKET_ROUNDING, "z-edges"), chamfer(0.4, "t")]);

            // the keyhole bosses: landscape at the top (the slot up), portrait on the left (the slot to -x,
            // which is up when the frame is turned 90 deg clockwise)
            if (__ef_has(ef_val(layout, "keyholes"), "landscape"))
                __ef_keyhole(layout, key_top[1], cut=false);
            if (__ef_has(ef_val(layout, "keyholes"), "portrait"))
                rotate([0, 0, 90])
                    __ef_keyhole(layout, key_top[0], cut=false);

            // the hinge blocks, along the hinge axis (45 deg), on both sides of the leg
            translate([hinge[0], hinge[1], EF_BACK_T - EF_EPS])
                rotate([0, 0, 45])
                    mirrorpp("x", copy=true)
                        translate([EF_LEG_W/2 + EF_HINGE_GAP, 0, 0])
                            hull()
                            {
                                cubepp([EF_HINGE_BLOCK_T, 2*EF_HINGE_BASE, EF_EPS], align="xz");
                                translate([0, 0, hinge_h + EF_EPS])
                                    cylinderpp(d=EF_LEG_T, h=EF_HINGE_BLOCK_T, zet="x", align="x");
                            }

            // the stop pad between the blocks, under the heel (local +y = away from the leg); the leg rests on its
            // top edge at the opening angle
            translate([hinge[0], hinge[1], EF_BACK_T - EF_EPS])
                rotate([0, 0, 45])
                    translate([0, -1, 0])
                        cubepp([EF_LEG_W + 2*EF_HINGE_GAP + 2*EF_EPS, EF_HEEL + 2, ef_val(layout, "stop_h") + EF_EPS],
                               align="yz");
        }

        if (__ef_has(ef_val(layout, "keyholes"), "landscape"))
            __ef_keyhole(layout, key_top[1], cut=true);
        if (__ef_has(ef_val(layout, "keyholes"), "portrait"))
            rotate([0, 0, 90])
                __ef_keyhole(layout, key_top[0], cut=true);

        // the hole for the pin (holds the pin)
        translate([hinge[0], hinge[1], EF_BACK_T + hinge_h])
            rotate([0, 0, 45])
                cylinderpp(d=EF_PIN_HOLE_BLOCK, h=hinge_l + 2, zet="x", center=true,
                           cross_section=teardrop(up="Z"));
    }
}

// the spring ring: flat, the bumps up (in the frame they face the back piece: the ring is flipped over z,
// x and y stay as seen from the front)
module ef_spring(layout=ef_layout())
{
    _e = EF_EPS;
    inner = ef_val(layout, "inner");
    t = EF_SPRING_T;
    w = EF_SPRING_W;
    halves = [inner[0]/2, inner[1]/2, inner[0]/2, inner[1]/2];     // the sides at 0, 90, 180, 270 deg
    lens = [inner[1], inner[0], inner[1], inner[0]];               // their lengths
    tl = ef_val(layout, "tongue_l");
    tls = [tl[1], tl[0], tl[1], tl[0]];                             // the tongues along each side
    tn = ef_val(layout, "tongue_n");
    tns = [tn[1], tn[0], tn[1], tn[0]];
    // the tongues of a side: +1 attached at the +y corner (always), -1 at the -y corner (if two)
    function ends(i) = tns[i] == 2 ? [1, -1] : [1];
    // the snap finger of a side: attached at y_f, free at y_f + EF_FINGER_L (the tab there)
    function y_f(i) = tns[i] == 2 ? -EF_FINGER_L/2 : -(lens[i]/2 - w) + 1;

    union()
    {
        difference()
        {
            union()
            {
                // the band
                difference()
                {
                    cubepp([inner[0], inner[1], t], align="z", mod_list=[rounding(EF_POCKET_ROUNDING, "z-edges")]);
                    translate([0, 0, -_e])
                        cubepp([inner[0] - 2*w, inner[1] - 2*w, t + 2*_e], align="z", mod_list=[rounding(1, "z-edges")]);
                }

                // the tabs at the free ends of the snap fingers, with a lead-in chamfer on top (the side that
                // goes into the frame first)
                for (i = [0:3])
                    rotate([0, 0, 90*i])
                        translate([halves[i], y_f(i) + EF_FINGER_L, 0])
                            cubepp([EF_GROOVE_D, EF_TAB_W, t], align="xYz", mod_list=[chamfer(min(0.5, t/2 - 0.05), "XZ")]);
            }

            // the tongues: the slot along each one and across its free end (rounded ends: the root of the tongue
            // is where it bends most), and the thinning from the top with a ramp at the root
            for (i = [0:3])
                rotate([0, 0, 90*i])
                    for (sy = ends(i))
                        scale([1, sy, 1])
                        {
                            y0 = lens[i]/2 - w;             // the corner of the band (the root of the tongue)
                            y1 = y0 - tls[i];               // the free end
                            x0 = halves[i] - w;             // the inner edge of the band
                            xs = x0 + EF_TONGUE_W + EF_TONGUE_SLOT/2;
                            ys = y1 - EF_TONGUE_SLOT/2;
                            __ef_slot([xs, ys], [xs, y0 - EF_TONGUE_SLOT/2], EF_TONGUE_SLOT, t);
                            __ef_slot([x0 - 1, ys], [xs, ys], EF_TONGUE_SLOT, t);
                            ramp = 2*(t - EF_TONGUE_T);
                            hull()
                            {
                                translate([x0 - 1, y1, EF_TONGUE_T])
                                    cubepp([1 + EF_TONGUE_W, y0 - y1, t], align="xyz");
                                translate([x0 - 1, y1, t])
                                    cubepp([1 + EF_TONGUE_W, y0 - y1 + ramp, t], align="xyz");
                            }
                        }

            // the slots that free the snap fingers (attached at y_f, free at y_f + EF_FINGER_L), rounded ends
            for (i = [0:3])
                rotate([0, 0, 90*i])
                {
                    xs = halves[i] - EF_FINGER_W - EF_FINGER_SLOT/2;
                    ys = y_f(i) + EF_FINGER_L + EF_FINGER_SLOT/2;
                    __ef_slot([xs, y_f(i) + EF_FINGER_SLOT/2], [xs, ys], EF_FINGER_SLOT, t);
                    __ef_slot([xs, ys], [halves[i] + 1, ys], EF_FINGER_SLOT, t);
                }
        }

        // the bumps at the free ends of the tongues (added after the cuts, so nothing cuts into them)
        for (i = [0:3])
            rotate([0, 0, 90*i])
                for (sy = ends(i))
                    translate([halves[i] - w + EF_TONGUE_W/2, sy*(lens[i]/2 - w - tls[i] + EF_BUMP_D/2 + 0.3), 0])
                        cylinderpp(d=EF_BUMP_D, h=t + EF_BUMP_H, align="z", mod_list=[rounding(EF_BUMP_D/2 - 0.2, "t")]);
    }
}

// the leg: flat, along +x from the pin (at the origin, z = EF_LEG_T/2) to the tip of the foot; the heel
// behind the pin stops the leg on the back piece at the opening angle
module ef_leg(layout=ef_layout())
{
    difference()
    {
        linear_extrude(EF_LEG_T)
            __ef_leg_2d(layout);
        translate([0, 0, EF_LEG_T/2])
            cylinderpp(d=EF_PIN_HOLE_LEG, h=EF_LEG_W + 2, zet="y", center=true, cross_section=teardrop(up="Z"));
    }
}

// the template for cutting the plexiglass: lay it on the plexiglass and cut along its edges
module ef_plexi_template(layout=ef_layout())
{
    _e = EF_EPS;
    p = ef_val(layout, "plexi");

    difference()
    {
        cubepp([p[0], p[1], EF_TEMPLATE_T], align="z");
        translate([0, 0, EF_TEMPLATE_T - EF_TEXT_H])
            linear_extrude(EF_TEXT_H + _e)
                text(str(p[0], " x ", p[1]), size=min(EF_TEXT_SIZE, p[0]/8), font=EF_TEXT_FONT,
                     halign="center", valign="center");
    }
}

// the assembly: the leg folded, or open (the frame as it stands)
module ef_assembly(layout=ef_layout(), open=false)
{
    window = ef_val(layout, "window");
    plexi = ef_val(layout, "plexi");
    fabric = ef_val(layout, "fabric");
    emb = ef_val(layout, "embroidery");
    hinge = ef_val(layout, "hinge");
    phi = ef_val(layout, "phi");

    color("DimGray")
        ef_frame(layout);
    color("LightBlue", 0.4)
        translate([0, 0, ef_val(layout, "z_plexi0")])
            cubepp([plexi[0], plexi[1], ef_val(layout, "plexi_t")], align="z");
    color("DimGray")
        translate([0, 0, ef_val(layout, "z_spacer0")])
            ef_spacer(layout);
    color("Ivory")
        translate([0, 0, ef_val(layout, "z_fabric0")])
            cubepp([fabric[0], fabric[1], ef_val(layout, "fabric_t")], align="z");
    color("IndianRed")
        translate([0, 0, ef_val(layout, "z_fabric0") - 0.01])
            cubepp([emb[0], emb[1], 0.5], align="z");
    color("Goldenrod")
        translate([0, 0, ef_val(layout, "z_back0")])
            ef_back(layout);
    color("DimGray")
        translate([0, 0, ef_val(layout, "z_ring1")])
            mirror([0, 0, 1])
                ef_spring(layout);
    color("DimGray")
        translate([hinge[0], hinge[1], ef_val(layout, "z_leg0")])
            rotate([0, 0, -45])
                translate([0, 0, EF_LEG_T/2])
                    rotate([0, open ? -phi : 0, 0])
                        translate([0, 0, -EF_LEG_T/2])
                            ef_leg(layout);
}


// ---------------------------------------------------------------------------------------------
// __private__
// ---------------------------------------------------------------------------------------------

// the outline of the leg (from the heel to the tip of the foot, the pin at the origin); the foot corner is
// rounded as the outer corner of the frame
module __ef_leg_2d(layout)
{
    l = ef_val(layout, "leg_l");
    heel = ef_val(layout, "heel");
    w = EF_LEG_W;

    polygonpp([[-heel, -w/2], [l - w/2, -w/2], [l, 0], [l - w/2, w/2], [-heel, w/2]],
              mod_list=[fillet(max(EF_OUTER_ROUNDING - EF_FOOT_INSET, 0.8), "s1s2"),
                        fillet(0.8, ["s0s1", "s2s3", "s3s4", "s4s0"])]);
}

// the height of the rim at the distance u from the outer corner along a side
function __ef_rim_h(u, z_rim, z_valley) =
    u <= EF_CORNER_L ? z_rim :
    u >= EF_CORNER_L + EF_CORNER_SMOOTH ? z_valley :
    z_valley + (z_rim - z_valley)*(1 + cos(180*(u - EF_CORNER_L)/EF_CORNER_SMOOTH))/2;

// the cross-section of a wall [n, z] (n from the pocket outwards): the outer front edge rounded by rf, both
// top edges by rt; counter-clockwise
function __ef_wall_section(wall, h, rf, rt, k=6) = concat(
    [[0, 0]],
    [for (i = [0:k]) let(a = -90 + 90*i/k) [wall - rf + rf*cos(a), rf + rf*sin(a)]],
    [for (i = [0:k]) let(a = 90*i/k) [wall - rt + rt*cos(a), h - rt + rt*sin(a)]],
    [for (i = [0:k]) let(a = 90 + 90*i/k) [rt + rt*cos(a), h - rt + rt*sin(a)]]);

// the wall along x at +y (from the pocket edge at y = k_half outwards), along the straight part of the side of
// the outer length o_len, its height following __ef_rim_h: a polyhedron swept through the cross-sections
module __ef_wall_sweep(o_len, k_half, wall, z_rim, z_valley)
{
    l = o_len/2 - EF_OUTER_ROUNDING;
    n = ceil(2*l/EF_SWEEP_STEP);
    ts = [for (i = [0:n]) -l + 2*l*i/n];
    secs = [for (t = ts) __ef_wall_section(wall, __ef_rim_h(o_len/2 - abs(t), z_rim, z_valley),
                                           EF_FRONT_ROUNDING, EF_REAR_ROUNDING)];
    m = len(secs[0]);
    points = [for (i = [0:n], p = secs[i]) [ts[i], k_half + p[0], p[1]]];
    faces = concat(
        [for (i = [0:n - 1], j = [0:m - 1]) [i*m + j, (i + 1)*m + j, (i + 1)*m + (j + 1)%m, i*m + (j + 1)%m]],
        [[for (j = [0:m - 1]) j]],
        [[for (j = [m - 1:-1:0]) n*m + j]]);
    polyhedron(points, faces, convexity=4);
}

// a slot through a plate of the thickness h: a stadium from a to b ([x, y]) of the width d (rounded ends)
module __ef_slot(a, b, d, h)
{
    hull()
        for (p = [a, b])
            translate([p[0], p[1], -EF_EPS])
                cylinderpp(d=d, h=h + 2*EF_EPS, align="z");
}

// a number or [x, y] -> [x, y]
function __ef_xy(v) = is_num(v) ? [v, v] : v;

// the tilt of the standing frame (from the vertical) for the leg opened by phi: the tip of the leg and the
// rear edge the frame stands on both touch the table
function __ef_tilt(phi, h, leg_l, dz) = atan2(h - leg_l*cos(phi)/sqrt(2), dz + leg_l*sin(phi));

// the opening angle of the leg for the tilt; undef if out of reach
// '-> the tilt is 90 deg with the leg folded, falls to a minimum as the leg opens, and rises again; the
//     solution on the rising branch is the one with the leg properly open: scan down from 87 deg to the first
//     angle with the tilt at most the target, then bisect between it and the step above (rising there)
function __ef_solve_phi(tilt, h, leg_l, dz) =
    let(below = [for (p = [87:-0.5:3]) if (__ef_tilt(p, h, leg_l, dz) <= tilt) p])
    len(below) == 0 || below[0] == 87 ? undef : __ef_bisect_phi(tilt, h, leg_l, dz, below[0], below[0] + 0.5, 30);

function __ef_bisect_phi(tilt, h, leg_l, dz, lo, hi, n) =
    n == 0 ? (lo + hi)/2 :
    let(m = (lo + hi)/2)
    __ef_tilt(m, h, leg_l, dz) < tilt ? __ef_bisect_phi(tilt, h, leg_l, dz, m, hi, n - 1)
                                       : __ef_bisect_phi(tilt, h, leg_l, dz, lo, m, n - 1);

// the footprint of the hinge (the blocks and the stop pad between them) as a polygon, with a margin
function __ef_hinge_poly(hinge, margin=0.5) =
    let(a = [1, 1]/sqrt(2), n = [-1, 1]/sqrt(2),                       // along the axis, towards the heel
        u = EF_LEG_W/2 + EF_HINGE_GAP + EF_HINGE_BLOCK_T + margin,
        v0 = -EF_HINGE_BASE - margin, v1 = max(EF_HINGE_BASE, EF_HEEL + 1) + margin)
    [hinge + a*u + n*v0, hinge + a*u + n*v1, hinge - a*u + n*v1, hinge - a*u + n*v0];

// is the hinge inside the opening of the spring ring, clear of the keyhole bosses and the tongues
function __ef_hinge_fits(hinge, opening, bosses, tongues) =
    let(p = __ef_hinge_poly(hinge))
    len([for (c = p) if (abs(c[0]) > opening[0] || abs(c[1]) > opening[1]) 1]) == 0
    && len([for (b = bosses) if (__ef_polys_overlap(p, __ef_rect_poly(b))) 1]) == 0
    && len([for (t = tongues) if (__ef_polys_overlap(p, __ef_capsule_box(t[0], t[1], EF_TONGUE_W/2))) 1]) == 0;

// a rectangle [[x0, x1], [y0, y1]] as a polygon
function __ef_rect_poly(r) = [[r[0][0], r[1][0]], [r[0][1], r[1][0]], [r[0][1], r[1][1]], [r[0][0], r[1][1]]];

// the box around a segment of the half-width r (a capsule, its round ends taken as square)
function __ef_capsule_box(a, b, r) =
    let(d = (b - a)/norm(b - a), n = [-d[1], d[0]])
    [a - d*r + n*r, b + d*r + n*r, b + d*r - n*r, a - d*r - n*r];

// do two convex polygons overlap (separating axes)
function __ef_polys_overlap(p, q) =
    let(axes = [for (poly = [p, q], i = [0:len(poly) - 1])
                    let(e = poly[(i + 1)%len(poly)] - poly[i]) [-e[1], e[0]]],
        separated = [for (ax = axes)
                        let(pp = [for (v = p) v*ax], qq = [for (v = q) v*ax])
                        if (max(pp) < min(qq) || max(qq) < min(pp)) 1])
    len(separated) == 0;

// is the item in the list
function __ef_has(list, item) = len([for (i = list) if (i == item) 1]) > 0;

// the distance of a point from a segment
function __ef_segment_distance(p, a, b) =
    let(ab = b - a, t = max(0, min(1, ((p - a)*ab)/(ab*ab))))
    norm(p - (a + ab*t));

// do two rectangles [[x0, x1], [y0, y1]] overlap
function __ef_rects_overlap(a, b) = a[0][0] < b[0][1] && b[0][0] < a[0][1] && a[1][0] < b[1][1] && b[1][0] < a[1][1];

// a rectangle [[x0, x1], [y0, y1]] shrunk by d on every side
function __ef_rect_shrink(r, d) = [[r[0][0] + d, r[0][1] - d], [r[1][0] + d, r[1][1] - d]];

// the distance of a point from a rectangle [[x0, x1], [y0, y1]] (0 inside)
function __ef_rect_distance(p, r) =
    let(dx = max(r[0][0] - p[0], 0, p[0] - r[0][1]), dy = max(r[1][0] - p[1], 0, p[1] - r[1][1]))
    sqrt(dx*dx + dy*dy);

// a keyhole at the top of the back piece (the slot up, +y), its boss reaching to y = y_top; the boss
// (cut=false) or the holes (cut=true): the entry for the head, the channel for the head under the lip, the
// slot for the shank through the lip
module __ef_keyhole(layout, y_top, cut)
{
    _e = EF_EPS;
    d = ef_val(layout, "key_d");
    w = ef_val(layout, "boss_w");
    l = ef_val(layout, "boss_l");
    z_top = EF_BACK_T + ef_val(layout, "boss_h");
    y_entry = y_top - l + EF_KEYHOLE_WALL + d/2;
    y_end = y_entry + EF_KEYHOLE_SLIDE;
    z_channel = z_top - EF_KEYHOLE_LIP_T - EF_KEYHOLE_HEAD_H;

    if (!cut)
        translate([0, y_top - l/2, 0])
            cubepp([w, l, z_top], align="z", mod_list=[rounding(1.5, "z-edges"), chamfer(0.4, "t")]);
    else
    {
        // the slot through the lip
        hull()
            for (y = [y_entry, y_end])
                translate([0, y, z_top - EF_KEYHOLE_LIP_T - _e])
                    cylinderpp(d=EF_KEYHOLE_SHANK_D + 2*EF_KEYHOLE_CLEARANCE, h=EF_KEYHOLE_LIP_T + 2*_e, align="z");
        // the channel for the head
        hull()
            for (y = [y_entry, y_end])
                translate([0, y, z_channel])
                    cylinderpp(d=d, h=EF_KEYHOLE_HEAD_H, align="z");
        // the entry
        translate([0, y_entry, z_channel])
            cylinderpp(d=d, h=EF_KEYHOLE_HEAD_H + EF_KEYHOLE_LIP_T + _e, align="z");
    }
}


// render
embroidery_frame_part(EF_PART);
