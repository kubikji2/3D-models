// mtg-kallax-drawers: test of the drawer in a housing, on short pieces
//
// The housing ring is the outer end of a real housing half, KD_TEST_RING_D deep (a half printed
// short: the joint end on the bed, no fins): both slots, the detent ridges KD_DETENT_Z from the
// outer face, the outer key pockets. The drawer segment is the front panel and KD_TEST_DRAWER_L of
// a real drawer: the bevels, the separator grooves, the label pocket, the handle slots, the detent
// channels and the tongue slots (they sit from its back face as on a full drawer).
//
// What to check:
//   - the segment slides through a slot of the ring from the outer face, without play or binding
//   - with the tongues in, the bump clicks over the ridge: push the segment in until its front is
//     KD_DRAWER_RECESS inside the outer face, then pull it out by about 5 mm
//   - a separator (plain or hinged) sits in the grooves; the label flap turns on its filament pin
//   - the handle slides up into its slots and holds; a sleeved card, the printed front label and
//     the adapter with a bare card go into the pocket
// Tune KD_TONGUE_CLEARANCE, KD_SEP_CLEARANCE, KD_HANDLE_CLEARANCE, KD_FRONT_LABEL_CLEARANCE: only the
// small parts change. KD_DRAWER_CLEARANCE and KD_LABEL_T_CLEARANCE change the drawer (never the
// housing): the label is a whole number of layers thick, so its clearance is in the pocket.
//
// PART: "drawer-segment", "housing-ring", "tongues", "handle", "separator", "plain", "label",
//       "front-label", "adapter", "assembly" (preview: the segment in the left slot of the ring, with its parts)
// Preview a part here (Customizer: PART); export with make (parts/ holds one file per printed part).

include<kallax-defaults.scad>
include<kallax-corrugation.scad>
include<kallax-keys.scad>
include<kallax-housing.scad>
include<kallax-drawer.scad>

PART = "assembly"; // ["drawer-segment", "housing-ring", "tongues", "handle", "separator", "plain", "label", "front-label", "adapter", "assembly"]

// the cube a half of KD_TEST_RING_D comes from (only the depth differs)
RING_CUBE = [KD_KALLAX_CUBE[0], KD_KALLAX_CUBE[1], 2*KD_TEST_RING_D + KD_FRAMES*KD_FRAME_T];

module test_housing_ring()
    kd_housing_half(cube=RING_CUBE, fins=false);

module test_drawer_segment()
    kd_drawer(length=KD_TEST_DRAWER_L);

// drawer frame -> ring frame for the left slot: x across, the drawer's z up the slot, its y
// into the ring from the outer face (on top as printed)
module test_in_ring()
{
    hs = kd_housing_size(RING_CUBE);
    sw = kd_slot_size(RING_CUBE)[0];
    D = kd_half_depth(RING_CUBE);
    xc = KD_CORR_ENVELOPE + sw/2;
    multmatrix([[1, 0, 0, xc], [0, 0, 1, KD_CORR_ENVELOPE], [0, -1, 0, D - KD_DRAWER_RECESS],
                [0, 0, 0, 1]])
        children();
}

// one part of the drawer test; the parts/ files call it through use<> (see the Makefile)
module test_segment_part(part)
{
    $fa = 4;
    $fs = 0.25;

    kd_key_report();
    kd_drawer_report();
    echo(str("[KD] test: ring ", kd_housing_size(RING_CUBE)[0], " x ", kd_housing_size(RING_CUBE)[1],
             " x ", kd_half_depth(RING_CUBE), ", detent ridges ", KD_DETENT_Z, " from the outer face; drawer segment ",
             KD_TEST_DRAWER_L, " long, its bumps ", KD_TEST_DRAWER_L - KD_TONGUE_BUMP_Y + KD_DRAWER_RECESS,
             " from the outer face when pushed in (click about ",
             KD_TEST_DRAWER_L - KD_TONGUE_BUMP_Y + KD_DRAWER_RECESS - KD_DETENT_Z, " mm out)"));
    assert(KD_TEST_DRAWER_L > KD_TONGUE_ROOT + KD_TONGUE_FREE + kd_drawer_front_t(),
           "[TEST_SEGMENT] the segment is too short for the tongue slots");

    if (part == "drawer-segment")
        test_drawer_segment();
    else if (part == "housing-ring")
        test_housing_ring();
    else if (part == "tongues")
        for (i = [0:len(KD_DETENT_SIDES) - 1])
            translate([0, i*(KD_TONGUE_W[1] + KD_TEST_SPACING), 0])
                kd_tongue();
    else if (part == "handle")
        kd_handle();
    else if (part == "separator")
        kd_separator(hinged=true);
    else if (part == "plain")
        kd_separator(hinged=false);
    else if (part == "label")
        kd_label_flap();
    else if (part == "front-label")
        kd_front_label();
    else if (part == "adapter")
        kd_label_adapter();
    else if (part == "assembly")
    {
        L = KD_TEST_DRAWER_L;
        t = KD_SEP_SLOT - 2*KD_SEP_CLEARANCE;
        test_housing_ring();
        test_in_ring()
        {
            color("SteelBlue")
                test_drawer_segment();
            for (s = KD_DETENT_SIDES)
                color("orange")
                    translate([s*KD_DETENT_X, L, KD_DETENT_CHANNEL[1] + KD_TONGUE_T - KD_TONGUE_CLEARANCE])
                        rotate([0, 180, 90])
                            kd_tongue();
            color("orange")
                kd_handle();
            // a hinged separator in the third groove, its flap lying towards the back
            y0 = kd_drawer_front_t() + KD_SEP_END_GAP + 2*KD_SEP_PITCH + t/2;
            color("ivory")
                translate([0, y0, 0])
                    rotate([90, 0, 0])
                        kd_separator(hinged=true);
            color("gold")
                translate([0, y0 - KD_SEP_HINGE[1]/2, kd_sep_levels()[1] - KD_SEP_HINGE[1]/2])
                    kd_label_flap();
        }
    }
    else
        assert(false, str("unknown part \"", part, "\""));
}

test_segment_part(PART);
