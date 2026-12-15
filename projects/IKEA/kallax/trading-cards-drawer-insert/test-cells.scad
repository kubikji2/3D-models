// mtg-kallax-drawers: test cells for the orientation of the corrugation
//
// One cell is a tube around a single drawer slot at the real size: the walls have the real
// spans (the side wall of a housing, half of its top), the posts and the key pockets are the
// real ones. Print one cell per tilt, then compare how flat the walls stay. Two cells side by
// side also take a 2-way key (test-keys.scad) in their pockets.
//
// PART: "straight" (tilt 0), "tilted" (KD_CORR_TILT), "crosswise" (tilt 90), "all" (preview)
// Preview a part here (Customizer: PART); export with make (parts/ holds one file per printed part).

include<kallax-defaults.scad>
include<kallax-corrugation.scad>
include<kallax-keys.scad>
include<kallax-housing.scad>

PART = "all"; // ["straight", "tilted", "crosswise", "all"]

module test_cell(tilt)
{
    kd_corr_report(tilt=tilt);
    kd_tube(kd_cell_size(), KD_TEST_HEIGHT, tilt=tilt);
}

// one part of the corrugation test; the parts/ files call it through use<> (see the Makefile)
module test_cells_part(part)
{
    $fa = 4;
    $fs = 0.25;

    kd_key_report();
    echo(str("[KD] housing ", kd_housing_size(), ", slot ", kd_slot_size(), ", test cell ", kd_cell_size()));

    if (part == "straight")
        test_cell(0);
    else if (part == "tilted")
        test_cell(KD_CORR_TILT);
    else if (part == "crosswise")
        test_cell(90);
    else if (part == "all")
    {
        step = kd_cell_size()[0] + KD_TEST_SPACING;
        for (i = [0:2])
            translate([i*step, 0, 0])
                test_cell([0, KD_CORR_TILT, 90][i]);
    }
    else
        assert(false, str("unknown part \"", part, "\""));
}

test_cells_part(PART);
