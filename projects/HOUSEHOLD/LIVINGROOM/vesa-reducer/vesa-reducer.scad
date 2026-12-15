// vesa-reducer: an Intel NUC on the back of a TV with a large VESA pattern (300 x 300)
// '-> 4 identical arms (an X) from the TV holes to the center plate, the plate with two keyholes for the
//     hook bolts in the bottom of the NUC, and a stop block that keeps the NUC from sliding up
// '-> the default values of all arguments are in vesa-reducer-defaults.scad; the frame of the assembly
//     is described there
// '-> assembly: nuts into the arms, plate on the arms (8x M3x12 DIN7991), the X on the TV (4x M6 + washers),
//     the hook bolts + jam nuts into the NUC, the NUC on the keyholes and down, the stop (2x M3x12 DIN7991)

include<vesa-reducer-defaults.scad>
include<../../../../lib/deez-nuts/deez-nuts.scad>

// what to render when this file is opened in OpenSCAD
// '-> "arm", "plate", "stop": the parts in their printing orientation (print 4 arms)
// '-> "assembly": the whole thing with the NUC and the bolts on a piece of the TV (preview, defaults only)
// '-> the STLs are made by 'make' from the part files in parts/ (see openscad.mk in the repository root);
//     they 'use' this file, so this selector renders nothing there
VR_PART = "assembly"; // ["assembly", "arm", "plate", "stop"]


// one arm, along +x: the positions along x are the distances 'r' from the center of the VESA pattern
// '-> the TV side at z = 0 (on the print bed)
module vesa_reducer_arm(
    tv_hole_pitch = VR_TV_HOLE_PITCH,
    tv_hole_d = VR_TV_HOLE_D,
    tv_bolt = VR_TV_BOLT,
    tv_bolt_depth = VR_TV_BOLT_DEPTH,
    tv_washer_t = VR_TV_WASHER_T,
    tv_washer_d = VR_TV_WASHER_D,
    tv_recess = VR_TV_RECESS,
    tv_pad_d = VR_TV_PAD_D,
    arm_w = VR_ARM_W,
    arm_t = VR_ARM_T,
    arm_r0 = VR_ARM_R0,
    arm_end = VR_ARM_END,
    joint_r = VR_JOINT_R,
    joint_bolt = VR_JOINT_BOLT,
    nut_std = VR_NUT_STD,
    nut_z = VR_NUT_Z,
    m3_hole_d = VR_M3_HOLE_D,
    clearance = VR_CLEARANCE,
    velcro_r = VR_VELCRO_R,
    velcro_size = VR_VELCRO_SIZE,
    acc_r = VR_ACC_R,
    label_size = VR_LABEL_SIZE,
    pitch_label_size = VR_PITCH_LABEL_SIZE,
    label_gap = VR_LABEL_GAP,
    label_h = VR_LABEL_H,
    label_font = VR_LABEL_FONT,
    plate_size = VR_PLATE_SIZE)
{
    _ctx = "VESA-REDUCER:ARM";
    _e = VR_EPS;

    _r_tv = tv_hole_pitch/2*sqrt(2);                                // the TV hole
    _r1 = _r_tv + arm_end;                                          // the end of the arm
    _tv_depth = deez_nuts_parse_descriptor_with_length(tv_bolt, _ctx)[1] - tv_washer_t - arm_t;
    _joint_tip = arm_t + plate_size[2] - deez_nuts_parse_descriptor_with_length(joint_bolt, _ctx)[1];
    _nut_h = get_nut_height(joint_bolt, nut_std);
    _r_cover = vr_plate_cover_r(plate_size, arm_w);                 // the plate covers the arm up to here
    // the labels: an estimate of their half-length (a bold character is ~0.75 of the size wide)
    _label_half = [for (r = acc_r) max(m3_hole_d/2, 0.75*label_size*len(str(r))/2)];
    _pitch = [for (i = [0:1:len(acc_r) - 2]) acc_r[i + 1] - acc_r[i]];
    _free = concat([for (r = velcro_r) r - velcro_size[0]/2], [for (i = [0:1:len(acc_r) - 1]) acc_r[i] - _label_half[i] - 1]);
    _outer = concat([for (r = velcro_r) r + velcro_size[0]/2], [for (i = [0:1:len(acc_r) - 1]) acc_r[i] + _label_half[i] + 1]);

    assert(_tv_depth >= tv_bolt_depth[0] && _tv_depth <= tv_bolt_depth[1],
        str("[", _ctx, "] the TV bolt ", tv_bolt, " goes ", _tv_depth, " mm into the TV (washer ", tv_washer_t,
            ", arm ", arm_t, "), it must be ", tv_bolt_depth[0], " to ", tv_bolt_depth[1]));
    assert(tv_washer_d <= arm_w, str("[", _ctx, "] the washer (", tv_washer_d, ") is wider than the arm (", arm_w, ")"));
    assert(tv_pad_d >= tv_recess*sqrt(2) + 2,
        str("[", _ctx, "] the pad (", tv_pad_d, ") must cover the recess of the TV hole (diagonal ", tv_recess*sqrt(2),
            ") with 1 mm to spare on every side"));
    assert(!is_undef(_nut_h), str("[", _ctx, "] unknown nut ", joint_bolt, " ", nut_std));
    assert(nut_z + _nut_h/2 + 1.2 <= arm_t && nut_z - _nut_h/2 >= 1.2,
        str("[", _ctx, "] the nut (height ", _nut_h, ") at z = ", nut_z, " does not fit into the arm (", arm_t, ")"));
    assert(_joint_tip >= 0.5 && _joint_tip <= nut_z - _nut_h/2 - 0.5,
        str("[", _ctx, "] the joint bolt ", joint_bolt, " ends at z = ", _joint_tip, " in the arm; it must go through the nut (bottom at ",
            nut_z - _nut_h/2, ") and stay out of the TV"));
    assert(min(joint_r) - 4 >= arm_r0 && max(joint_r) + 4 <= _r_cover,
        str("[", _ctx, "] the joints ", joint_r, " must be under the plate (r = ", arm_r0, " .. ", _r_cover, ")"));
    assert(len(_free) == 0 || min(_free) >= _r_cover + 1,
        str("[", _ctx, "] the velcro tunnels and the accessory points must be outside of the plate (r > ", _r_cover + 1, ")"));
    assert(len(_outer) == 0 || max(_outer) <= _r_tv - tv_washer_d/2 - 1,
        str("[", _ctx, "] the velcro tunnels and the accessory points (with labels) must end before the washer (r < ",
            _r_tv - tv_washer_d/2 - 1, ")"));
    assert(velcro_size[1] + 2.4 <= arm_t, str("[", _ctx, "] the velcro tunnel is too thick for the arm"));
    assert(m3_hole_d/2 + label_gap + label_size <= arm_w/2 - 1,
        str("[", _ctx, "] the labels above the holes (size ", label_size, ") do not fit onto the arm (width ", arm_w, ")"));
    assert(len(_pitch) == 0 || min(_pitch) - m3_hole_d - 2 >= 0.75*pitch_label_size*(len(str(max(_pitch))) + 2),
        str("[", _ctx, "] the spacing labels (size ", pitch_label_size, ") do not fit between the accessory holes ", acc_r));

    difference()
    {
        union()
        {
            // the arm: both ends fully rounded
            hull()
                for (r = [arm_r0 + arm_w/2, _r1 - arm_w/2])
                    translate([r, 0, 0])
                        cylinderpp(d=arm_w, h=arm_t, align="z");

            // the pad covering the recess around the TV hole
            translate([_r_tv, 0, 0])
                cylinderpp(d=tv_pad_d, h=arm_t, align="z");

            // the labels on the top face (read from the center outwards): the distance of each accessory
            // point from the center above its hole, the spacing between the neighbouring holes
            translate([0, 0, arm_t - _e])
                linear_extrude(label_h + _e)
                {
                    for (r = acc_r)
                        translate([r, m3_hole_d/2 + label_gap])
                            text(str(r), size=label_size, font=label_font, halign="center", valign="bottom");
                    for (i = [0:1:len(acc_r) - 2])
                        translate([(acc_r[i] + acc_r[i + 1])/2, 0])
                            text(str("<", _pitch[i], ">"), size=pitch_label_size, font=label_font,
                                 halign="center", valign="center");
                }
        }

        // the TV hole
        translate([_r_tv, 0, 0])
            cylinderpp(d=tv_hole_d, h=3*arm_t, center=true);

        // the joints and the accessory points: the hole and the nut in a side slot (open to -y)
        for (r = concat(joint_r, acc_r))
            translate([r, 0, 0])
            {
                cylinderpp(d=m3_hole_d, h=3*arm_t, center=true);
                translate([0, 0, nut_z])
                    rotate([0, 0, -90])
                        nut_hole(joint_bolt, nut_std, align=DN_ALIGN_MIDDLE, s_off=arm_w/2 + 1,
                                 clearance=clearance);
            }

        // the tunnels for the velcro straps, across the arm
        for (r = velcro_r)
            translate([r, 0, arm_t/2])
                cubepp([velcro_size[0], arm_w + 2, velcro_size[1]], center=true);
    }
}


// the center plate: the TV side at z = 0 (on the print bed), the NUC side up
module vesa_reducer_plate(
    plate_size = VR_PLATE_SIZE,
    plate_rounding = VR_PLATE_ROUNDING,
    plate_window = VR_PLATE_WINDOW,
    joint_r = VR_JOINT_R,
    joint_bolt = VR_JOINT_BOLT,
    joint_bolt_std = VR_JOINT_BOLT_STD,
    nut_std = VR_NUT_STD,
    m3_hole_d = VR_M3_HOLE_D,
    clearance = VR_CLEARANCE,
    nuc_size = VR_NUC_SIZE,
    nuc_hole_pitch = VR_NUC_HOLE_PITCH,
    nuc_hook_bolt = VR_NUC_HOOK_BOLT,
    nuc_hook_bolt_std = VR_NUC_HOOK_BOLT_STD,
    nuc_hook_engagement = VR_NUC_HOOK_ENGAGEMENT,
    nuc_standoff = VR_NUC_STANDOFF,
    hook_clearance = VR_HOOK_CLEARANCE,
    keyhole_slide = VR_KEYHOLE_SLIDE,
    keyhole_clearance = VR_KEYHOLE_CLEARANCE,
    rib_y = VR_RIB_Y,
    rib_size = VR_RIB_SIZE,
    stop_gap = VR_STOP_GAP,
    stop_bolt = VR_STOP_BOLT,
    stop_bolt_recess = VR_STOP_BOLT_RECESS,
    stop_size = VR_STOP_SIZE,
    stop_bolt_pitch = VR_STOP_BOLT_PITCH)
{
    _ctx = "VESA-REDUCER:PLATE";
    _e = VR_EPS;
    _pt = plate_size[2];

    // the keyholes
    _hook = deez_nuts_parse_descriptor_with_length(nuc_hook_bolt, _ctx);
    _head_d = get_bolt_head_diameter(nuc_hook_bolt, nuc_hook_bolt_std);
    _jam_h = get_nut_height(nuc_hook_bolt, nut_std);
    _lip_t = _hook[1] - nuc_hook_engagement - nuc_standoff - hook_clearance;

    // the stop
    _stop_y = vr_stop_y(nuc_size, plate_size, stop_gap);
    _stop_yc = (_stop_y[0] + _stop_y[1])/2;
    _stop_tip = _pt + stop_size[1] - stop_bolt_recess - deez_nuts_parse_descriptor_with_length(stop_bolt, _ctx)[1];
    _nut_h = get_nut_height(stop_bolt, nut_std);

    assert(!is_undef(_head_d), str("[", _ctx, "] unknown bolt ", nuc_hook_bolt, " ", nuc_hook_bolt_std));
    assert(!is_undef(_jam_h) && !is_undef(_nut_h), str("[", _ctx, "] unknown nut standard ", nut_std));
    assert(_lip_t >= 1.5 && _lip_t <= _pt - 1,
        str("[", _ctx, "] the lip of the keyholes is ", _lip_t, " thick (bolt ", nuc_hook_bolt, " - engagement ",
            nuc_hook_engagement, " - standoff ", nuc_standoff, " - clearance ", hook_clearance, "); it must be 1.5 to ", _pt - 1));
    assert(nuc_standoff >= _jam_h + 0.2,
        str("[", _ctx, "] the standoff (", nuc_standoff, ") must be taller than the jam nut (", _jam_h, ") + 0.2"));
    assert(nuc_size[0] <= plate_size[0] && nuc_size[1]/2 + keyhole_slide <= plate_size[1]/2,
        str("[", _ctx, "] the NUC does not fit onto the plate"));
    assert(_stop_y[1] - _stop_y[0] >= 8,
        str("[", _ctx, "] the space for the stop (y = ", _stop_y[0], " .. ", _stop_y[1], ") is too short"));
    assert(_stop_tip <= _pt/2 - _nut_h/2 - 0.5,
        str("[", _ctx, "] the stop bolt ", stop_bolt, " ends at z = ", _stop_tip, ", it must go through the nut in the plate"));
    assert(_pt/2 + _nut_h/2 + 1.2 <= _pt, str("[", _ctx, "] the plate is too thin for the nuts of the stop"));

    difference()
    {
        union()
        {
            cubepp(plate_size, align="z", mod_list=[rounding(plate_rounding, "z-edges")]);

            // the ribs the NUC rests on
            for (y = rib_y)
                translate([0, y, _pt])
                    cubepp([rib_size[0], rib_size[1], nuc_standoff], align="z");
        }

        // the window
        if (plate_window[0] > 0 && plate_window[1] > 0)
            cubepp([plate_window[0], plate_window[1], 3*_pt], center=true);

        // the keyholes: the hooks are at y = 0 when the NUC is in place
        for (sx = [-1, 1])
            translate([sx*nuc_hole_pitch/2, 0, 0])
                __vr_keyhole(_pt, _lip_t, keyhole_slide, _hook[0] + 2*keyhole_clearance,
                             _head_d + 2*keyhole_clearance);

        // the joints with the arms: countersunk from the top
        for (k = [0:3])
            rotate([0, 0, 45 + 90*k])
                for (r = joint_r)
                    translate([r, 0, _pt])
                        bolt_hole(joint_bolt, joint_bolt_std, align=DN_ALIGN_TOP, hh_off=1, sh_off=_pt,
                                  clearance=clearance);

        // the stop: the holes and the nuts in side slots open to the top edge
        for (sx = [-1, 1])
            translate([sx*stop_bolt_pitch/2, _stop_yc, 0])
            {
                cylinderpp(d=m3_hole_d, h=3*_pt, center=true);
                translate([0, 0, _pt/2])
                    rotate([0, 0, 90])
                        nut_hole(stop_bolt, nut_std, align=DN_ALIGN_MIDDLE, s_off=_stop_y[1] - _stop_yc + 1,
                                 clearance=clearance);
            }
    }
}


// the stop block: the plate side at z = 0 (on the print bed); centered on the bolts
module vesa_reducer_stop(
    plate_size = VR_PLATE_SIZE,
    nuc_size = VR_NUC_SIZE,
    stop_size = VR_STOP_SIZE,
    stop_gap = VR_STOP_GAP,
    stop_bolt = VR_STOP_BOLT,
    stop_bolt_std = VR_STOP_BOLT_STD,
    stop_bolt_recess = VR_STOP_BOLT_RECESS,
    stop_bolt_pitch = VR_STOP_BOLT_PITCH,
    clearance = VR_CLEARANCE)
{
    _ctx = "VESA-REDUCER:STOP";
    _stop_y = vr_stop_y(nuc_size, plate_size, stop_gap);

    assert(stop_bolt_recess >= 0 && stop_size[1] - stop_bolt_recess >= 4,
        str("[", _ctx, "] the recess of the bolt heads (", stop_bolt_recess, ") leaves less than 4 mm of the stop (height ",
            stop_size[1], ")"));

    difference()
    {
        cubepp([stop_size[0], _stop_y[1] - _stop_y[0], stop_size[1]], align="z",
               mod_list=[rounding(1, "z-edges")]);

        // the countersunk heads sit 'stop_bolt_recess' deep, in a counterbore above them
        for (sx = [-1, 1])
            translate([sx*stop_bolt_pitch/2, 0, stop_size[1] - stop_bolt_recess])
                bolt_hole(stop_bolt, stop_bolt_std, align=DN_ALIGN_TOP, hh_off=stop_bolt_recess + 1, sh_off=1,
                          clearance=clearance);
    }
}


// the assembly on a piece of the TV, with the NUC and the bolts (preview; uses the defaults)
module vesa_reducer_assembly()
{
    _r_tv = VR_TV_HOLE_PITCH/2*sqrt(2);
    _zp = VR_ARM_T;                                         // the bottom of the plate
    _zn = _zp + VR_PLATE_SIZE[2] + VR_NUC_STANDOFF;         // the bottom of the NUC
    _stop_y = vr_stop_y();

    // the TV
    color("Black", 0.3)
        cubepp([VR_TV_HOLE_PITCH + 100, VR_TV_HOLE_PITCH + 100, 2], align="Z");

    // the arms, the plate, the stop
    color("DimGray")
        for (k = [0:3])
            rotate([0, 0, 45 + 90*k])
                vesa_reducer_arm();
    color("Gray")
        translate([0, 0, _zp])
            vesa_reducer_plate();
    color("SlateGray")
        translate([0, (_stop_y[0] + _stop_y[1])/2, _zp + VR_PLATE_SIZE[2]])
            vesa_reducer_stop();

    // the TV bolts with the washers
    color("Silver")
        for (k = [0:3])
            rotate([0, 0, 45 + 90*k])
                translate([_r_tv, 0, VR_ARM_T])
                {
                    tubepp(d=6.4, D=VR_TV_WASHER_D, h=VR_TV_WASHER_T);
                    translate([0, 0, VR_TV_WASHER_T])
                        bolt(VR_TV_BOLT, VR_TV_BOLT_STD, align=DN_ALIGN_MIDDLE);
                }

    // the NUC with the hook bolts and the jam nuts
    color("Black", 0.6)
        translate([0, 0, _zn])
            cubepp(VR_NUC_SIZE, align="z");
    color("Silver")
        for (sx = [-1, 1])
            translate([sx*VR_NUC_HOLE_PITCH/2, 0, _zn])
            {
                // the bolt: its end VR_NUC_HOOK_ENGAGEMENT deep in the NUC, the head towards the TV
                translate([0, 0, VR_NUC_HOOK_ENGAGEMENT])
                    mirror([0, 0, 1])
                        bolt(VR_NUC_HOOK_BOLT, VR_NUC_HOOK_BOLT_STD, align=DN_ALIGN_BOTTOM);
                // the jam nut against the bottom of the NUC
                nut(VR_NUC_HOOK_BOLT, VR_NUT_STD, align=DN_ALIGN_TOP);
            }
}


// the distance 'r' along an arm up to which the plate covers it (the plate centered, the arm on a diagonal)
function vr_plate_cover_r(plate_size=VR_PLATE_SIZE, arm_w=VR_ARM_W) =
    let(px = plate_size[0]/2, py = plate_size[1]/2,
        u = max(-arm_w/2, min(arm_w/2, (py - px)/sqrt(2))))   // the lateral offset where both edges meet
    sqrt(2)*px + u;


// [from, to] in y of the stop block: from above the NUC to the top edge of the plate
function vr_stop_y(nuc_size=VR_NUC_SIZE, plate_size=VR_PLATE_SIZE, stop_gap=VR_STOP_GAP) =
    [nuc_size[1]/2 + stop_gap, plate_size[1]/2];


// __private__ a keyhole for a hook bolt at the origin (its place when the NUC is in place), in a plate
// from z = 0 (the TV side) to z = 'pt': the entry for the head 'slide' higher, the slot for the shaft
// through the lip at the top, the channel for the head under the lip (open to the TV side)
module __vr_keyhole(pt, lip_t, slide, shaft_d, head_d)
{
    _e = VR_EPS;

    // the channel for the head
    hull()
        for (y = [0, slide])
            translate([0, y, -_e])
                cylinderpp(d=head_d, h=pt - lip_t + _e, align="z");

    // the slot for the shaft
    hull()
        for (y = [0, slide])
            translate([0, y, -_e])
                cylinderpp(d=shaft_d, h=pt + 2*_e, align="z");

    // the entry for the head
    translate([0, slide, -_e])
        cylinderpp(d=head_d, h=pt + 2*_e, align="z");
}


// one part in its printing orientation ("arm", "plate", "stop"), or the "assembly"
// '-> the resolution is set here, not at the top level: the part files 'use' this file, and the special
//     variables of a used file do not reach the modules called from outside
module vesa_reducer_part(part)
{
    $fa = VR_FA;
    $fs = VR_FS;

    if (part == "arm")
        translate([-VR_ARM_R0, 0, 0])
            vesa_reducer_arm();
    else if (part == "plate")
        vesa_reducer_plate();
    else if (part == "stop")
        vesa_reducer_stop();
    else if (part == "assembly")
        vesa_reducer_assembly();
    else
        assert(false, str("[VESA-REDUCER] unknown part \"", part, "\", expected \"arm\", \"plate\", \"stop\" or \"assembly\""));
}


// render
vesa_reducer_part(VR_PART);
