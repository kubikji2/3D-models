// mtg-kallax-drawers: test of the keys and their pockets
//
// Each block is a small piece of the outer end of a real housing: the post with its pocket and
// short corrugated wall stubs, the pocket open upwards as in the housing (printed last, no
// bridges). The blocks touch each other the way housings do (on the crests), so the gap between
// them is the real one.
//   - four corner blocks around one junction: the X key, or a V key into two of them
//   - two divider blocks facing each other: the I key
// The keys are printed in one set per joint gap of KD_TEST_KEY_GAPS, each set with a label
// tag. The set that presses in with the blocks touching gives KD_KEY_GAP; then tune
// KD_KEY_CLEARANCE and KD_KEY_INTERFERENCE for the press fit. None of these change the posts.
//
// The joint blocks are pieces of the joint end (on the bed): four corners with the joint pockets
// (deeper by KD_KEY_SAG), one divider end with the bolt hole and the nut slot, and a coupon of the
// stop frame with the countersink. Two sets of corners with the joint X key between them test the
// joint keys; the divider block with the coupon tests the bolt, the nut and the countersink.
//
// PART: "blocks"        outer corner and divider blocks
//       "corners"       outer corner blocks only
//       "keys"          outer keys, one set per gap of KD_TEST_KEY_GAPS, with labels
//       "joint-blocks"  joint corner blocks, the joint divider block and the frame coupon
//       "joint-keys"    joint keys X, V, P
//       "assembly"      preview: the outer blocks KD_KEY_GAP apart with the keys in
// Preview a part here (Customizer: PART); export with make (parts/ holds one file per printed part).

include<kallax-defaults.scad>
include<kallax-corrugation.scad>
include<kallax-keys.scad>
include<kallax-housing.scad>

PART = "assembly"; // ["blocks", "corners", "keys", "joint-blocks", "joint-keys", "assembly"]

// corner block in the corner frame (outer faces x = 0 and y = 0), the pocket open at the top
module test_corner_block(arm=KD_TEST_KEY_ARM, cap=KD_TEST_KEY_CAP,
                         envelope=KD_CORR_ENVELOPE, key_depth=KD_KEY_DEPTH, overlap=KD_OVERLAP)
{
    post = KD_CORNER_POST;
    h = key_depth + cap;
    l = arm + overlap;
    difference()
    {
        union()
        {
            linear_extrude(height=h)
                kd_corner_post_2d();
            // wall stubs oriented as in the tube: bottom along +x, left along +y
            translate([post - overlap, 0, 0])
                kd_corrugated_sheet(l, h, envelope);
            translate([0, post + arm, 0])
                rotate(-90)
                    kd_corrugated_sheet(l, h, envelope);
        }
        translate([0, 0, cap])
            linear_extrude(height=key_depth + 1)
                kd_corner_pocket_2d();
    }
}

// divider block in the divider frame (outer face y = 0), the pocket open at the top
module test_divider_block(arm=KD_TEST_KEY_ARM, cap=KD_TEST_KEY_CAP,
                          envelope=KD_CORR_ENVELOPE, divider=KD_DIVIDER_ENVELOPE,
                          key_depth=KD_KEY_DEPTH, overlap=KD_OVERLAP)
{
    m = KD_DIVIDER_POST;
    h = key_depth + cap;
    half = m + arm;
    difference()
    {
        union()
        {
            linear_extrude(height=h)
                kd_divider_post_2d();
            // floor stub along x, divider stub along +y
            translate([-half, 0, 0])
                kd_corrugated_sheet(2*half, h, envelope);
            translate([divider/2, envelope - overlap, 0])
                rotate(90)
                    kd_corrugated_sheet(half - envelope + overlap, h, divider);
        }
        translate([0, 0, cap])
            linear_extrude(height=key_depth + 1)
                kd_divider_pocket_2d();
    }
}

// the four corner blocks around the junction, each moved by gap/2 in x and y
module test_corner_blocks(gap)
    for (q = [[1, 1, 0], [-1, 1, 90], [-1, -1, 180], [1, -1, 270]])
        translate([q[0]*gap/2, q[1]*gap/2, 0])
            rotate(q[2])
                test_corner_block();

// the two divider blocks facing each other across the joint, gap apart
module test_divider_blocks(gap)
    for (a = [0, 180])
        rotate(a)
            translate([0, gap/2, 0])
                test_divider_block();

// a flat tag with raised text
module test_label(txt, size=KD_TEST_LABEL_SIZE)
{
    w = size*(0.7*len(txt) + 1);
    translate([-w/2, -0.9*size, 0])
        cube([w, 1.8*size, 1]);
    translate([0, 0, 1])
        linear_extrude(height=0.6)
            text(txt, size=size, halign="center", valign="center");
}

// joint corner block in the corner frame: the joint pocket open at the bed, the rim
module test_joint_corner_block(arm=KD_TEST_KEY_ARM, cap=KD_TEST_KEY_CAP, envelope=KD_CORR_ENVELOPE,
                               key_depth=KD_KEY_DEPTH, key_sag=KD_KEY_SAG, rim_h=KD_RIM_H,
                               overlap=KD_OVERLAP)
{
    post = KD_CORNER_POST;
    h = key_depth + key_sag + cap;
    l = arm + overlap;
    difference()
    {
        union()
        {
            linear_extrude(height=h)
                kd_corner_post_2d();
            translate([post - overlap, 0, 0])
                kd_corrugated_sheet(l, h, envelope);
            translate([0, post + arm, 0])
                rotate(-90)
                    kd_corrugated_sheet(l, h, envelope);
            if (rim_h > 0)
                linear_extrude(height=rim_h)
                {
                    squarepp([post + arm, envelope]);
                    squarepp([envelope, post + arm]);
                }
        }
        translate([0, 0, -1])
            linear_extrude(height=key_depth + key_sag + 1)
                kd_corner_pocket_2d();
    }
}

// joint divider block in the divider frame: the bolt hole and the nut slot as in the housing
module test_joint_divider_block(arm=KD_TEST_KEY_ARM, cap=KD_TEST_KEY_CAP,
                                envelope=KD_CORR_ENVELOPE, divider=KD_DIVIDER_ENVELOPE,
                                rim_h=KD_RIM_H, overlap=KD_OVERLAP)
{
    m = KD_DIVIDER_POST;
    half = m + arm;
    nut_h = get_nut_height(3, KD_NUT_STD) + 2*KD_NUT_CLEARANCE;
    h = KD_NUT_Z + nut_h + 3 + cap;
    difference()
    {
        union()
        {
            linear_extrude(height=h)
                kd_divider_post_2d();
            translate([-half, 0, 0])
                kd_corrugated_sheet(2*half, h, envelope);
            translate([divider/2, envelope - overlap, 0])
                rotate(90)
                    kd_corrugated_sheet(half - envelope + overlap, h, divider);
            if (rim_h > 0)
                linear_extrude(height=rim_h)
                {
                    translate([-half, 0])
                        squarepp([2*half, envelope]);
                    translate([-divider/2, 0])
                        squarepp([divider, half]);
                }
        }
        translate([0, KD_NUT_OFFSET, 0])
        {
            translate([0, 0, -1])
                cylinderpp(d=KD_BOLT_HOLE_D, h=KD_NUT_Z + nut_h + 3);
            translate([0, 0, KD_NUT_Z])
                rotate(-90)
                    nut_hole(3, KD_NUT_STD, align="b", s_off=KD_NUT_OFFSET + 1,
                             clearance=KD_NUT_CLEARANCE);
        }
    }
}

// a piece of the stop frame over the divider block: the countersink on top as printed
module test_frame_coupon(arm=KD_TEST_KEY_ARM)
{
    half = KD_DIVIDER_POST + arm;
    difference()
    {
        translate([-half, 0, 0])
            cubepp([2*half, half, KD_FRAME_T], align="xyz");
        translate([0, KD_NUT_OFFSET, KD_FRAME_T])
            bolt_hole(KD_BOLT, KD_BOLT_STD, align="t", sh_off=1);
    }
}

// one part of the key test; the parts/ files call it through use<> (see the Makefile)
module test_keys_part(part)
{
    $fa = 4;
    $fs = 0.25;

    kd_key_report();

    dx = 2*(KD_CORNER_POST + KD_TEST_KEY_ARM) + 2*KD_TEST_SPACING;

    if (part == "blocks")
    {
        test_corner_blocks(KD_TEST_SPACING);
        translate([dx, 0, 0])
            test_divider_blocks(KD_TEST_SPACING);
    }
    else if (part == "corners")
        test_corner_blocks(KD_TEST_SPACING);
    else if (part == "joint-blocks")
    {
        for (q = [[1, 1, 0], [-1, 1, 90], [-1, -1, 180], [1, -1, 270]])
            translate([q[0]*KD_TEST_SPACING/2, q[1]*KD_TEST_SPACING/2, 0])
                rotate(q[2])
                    test_joint_corner_block();
        translate([dx, 0, 0])
        {
            test_joint_divider_block();
            translate([0, -KD_TEST_SPACING, 0])
                rotate(180)
                    test_frame_coupon();
        }
    }
    else if (part == "joint-keys")
    {
        step = 2*KD_KEY_OFFSET + KD_KEY_GAP + KD_KEY_BLOB_D + KD_TEST_SPACING;
        kd_joint_key("X");
        translate([step, 0, 0]) kd_joint_key("V");
        translate([2*step, 0, 0]) kd_joint_key("P");
    }
    else if (part == "keys")
    {
        // one row per joint gap: label, X, V, I
        step = 2*KD_KEY_OFFSET + max(KD_TEST_KEY_GAPS) + KD_KEY_BLOB_D + KD_TEST_SPACING;
        for (r = [0:len(KD_TEST_KEY_GAPS) - 1])
        {
            g = KD_TEST_KEY_GAPS[r];
            translate([0, -r*step, 0])
            {
                test_label(str(g));
                translate([step, 0, 0]) kd_key("X", gap=g);
                translate([2*step, 0, 0]) kd_key("V", gap=g);
                translate([3*step, 0, 0]) kd_key("I", gap=g);
            }
        }
    }
    else if (part == "assembly")
    {
        // the keys turned over: the lead-in goes in first
        kh = KD_TEST_KEY_CAP + KD_KEY_DEPTH - KD_KEY_RECESS;
        test_corner_blocks(KD_KEY_GAP);
        color("orange")
            translate([0, 0, kh])
                mirror([0, 0, 1])
                    kd_key("X");
        translate([dx, 0, 0])
        {
            test_divider_blocks(KD_KEY_GAP);
            color("orange")
                translate([0, 0, kh])
                    mirror([0, 0, 1])
                        kd_key("I");
        }
    }
    else
        assert(false, str("unknown part \"", part, "\""));
}

test_keys_part(PART);
