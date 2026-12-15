// mtg-kallax-drawers: the housing
//
// PART: "half"       one half of a housing as printed (2 per housing, 12 per cube)
//       "frame"      the stop frame (KD_FRAMES per housing), countersinks on top
//       "keys"       the outer keys of one cube (both end faces): X, V, I
//       "joint-keys" the joint keys of one cube (between the halves): X, V, P
//       "assembly"   preview: both halves (no fins) and the frame, pulled apart by 20 mm
// Preview a part here (Customizer: PART); export with make (parts/ holds one file per printed part).

include<kallax-defaults.scad>
include<kallax-corrugation.scad>
include<kallax-keys.scad>
include<kallax-housing.scad>

PART = "assembly"; // ["half", "frame", "keys", "joint-keys", "assembly"]

// keys in rows, one row per kind; joint = true for the double-length joint keys
module key_set(kinds, counts, joint=false, spacing=KD_TEST_SPACING)
{
    step = 2*KD_KEY_OFFSET + KD_KEY_GAP + KD_KEY_BLOB_D + spacing;
    for (r = [0:len(kinds) - 1])
        if (counts[r] > 0)
            for (i = [0:counts[r] - 1])
                translate([i*step, -r*step, 0])
                {
                    if (joint)
                        kd_joint_key(kinds[r]);
                    else
                        kd_key(kinds[r]);
                }
}

// one part of the housing; the parts/ files call it through use<> (see the Makefile)
module housing_part(part)
{
    $fa = 4;
    $fs = 0.25;

    kd_corr_report();
    kd_key_report();
    echo(str("[KD] housing ", kd_housing_size(), ", half depth ", kd_half_depth(),
             ", slot ", kd_slot_size(), "; per cube: outer keys [X, V, I] ", kd_key_counts(),
             ", joint keys [X, V, P] ", kd_joint_key_counts(),
             ", bolts ", KD_BOLT, " ", KD_BOLT_STD, " with ", KD_NUT_STD, " nuts: 2 per housing"));

    if (part == "half")
        kd_housing_half();
    else if (part == "frame")
        kd_stop_frame();
    else if (part == "keys")
        key_set(["X", "V", "I"], kd_key_counts());
    else if (part == "joint-keys")
        key_set(["X", "V", "P"], kd_joint_key_counts(), joint=true);
    else if (part == "assembly")
        kd_housing_assembly(explode=20);
    else
        assert(false, str("unknown part \"", part, "\""));
}

housing_part(PART);
