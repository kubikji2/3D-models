// mtg-kallax-drawers: the housing
//
// PART: "half"     one half of a housing as printed, with the sacrificial fins (2 per housing)
//       "frame"    the stop frame (1 per housing)
//       "keys"     all keys for one cube, both faces
//       "assembly" preview: both halves (no fins) and the frame, pulled apart by 20 mm
//     openscad -D 'PART="half"' -o housing-half.stl housing.scad

include<kallax-defaults.scad>
include<kallax-corrugation.scad>
include<kallax-keys.scad>
include<kallax-housing.scad>

PART = "assembly";

$fa = 4;
$fs = 0.25;

// all keys of one cube in rows: X, V, I
module key_set(counts=kd_key_counts(), spacing=KD_TEST_SPACING)
{
    kinds = ["X", "V", "I"];
    step = 2*KD_KEY_OFFSET + KD_KEY_GAP + KD_KEY_BLOB_D + spacing;
    for (r = [0:2])
        if (counts[r] > 0)
            for (i = [0:counts[r] - 1])
                translate([i*step, -r*step, 0])
                    kd_key(kinds[r]);
}

kd_corr_report();
kd_key_report();
echo(str("[KD] housing ", kd_housing_size(), ", half depth ", kd_half_depth(),
         ", slot ", kd_slot_size(), ", keys per cube [X, V, I] ", kd_key_counts(),
         ", alignment pins per housing ", len(kd_pin_places(1, 1, 0)),
         " (1.75 mm filament, ", 2*KD_PIN_DEPTH + KD_FRAME_T - 1, " mm long)"));

if (PART == "half")
    kd_housing_half();
else if (PART == "frame")
    kd_stop_frame();
else if (PART == "keys")
    key_set();
else if (PART == "assembly")
    kd_housing_assembly(explode=20);
else
    assert(false, str("unknown PART \"", PART, "\""));
