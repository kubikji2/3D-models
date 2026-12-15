// mtg-kallax-drawers: the drawer
//
// PART: "drawer"       the drawer body as printed (24 per cube)
//       "tongues"      the detent tongue(s) of one drawer (PETG), as printed
//       "handle"       the handle, as printed
//       "separator"    one separator with the hinge knuckles, as printed (flat)
//       "plain"        one separator without the hinge (same body)
//       "label"        one label flap for the hinged separator (pin: 1.75 mm filament)
//       "front-label"  a printed label for the pocket in the front (KD_FRONT_LABEL_TEXT / _SVG)
//       "adapter"      a frame that holds a bare card in the pocket (a sleeved card needs none)
//       "assembly"     preview: the drawer with its tongues, handle, separators and label flaps
// Preview a part here (Customizer: PART); export with make (parts/ holds one file per printed part).
//
// Try the fits first with test-segment.scad (a drawer segment in a short ring of a housing).

include<kallax-defaults.scad>
include<kallax-corrugation.scad>
include<kallax-keys.scad>
include<kallax-housing.scad>
include<kallax-drawer.scad>

PART = "assembly"; // ["drawer", "tongues", "handle", "separator", "plain", "label", "front-label", "adapter", "assembly"]

// one part of the drawer; the parts/ files call it through use<> (see the Makefile)
module drawer_part(part)
{
    $fa = 4;
    $fs = 0.25;

    kd_drawer_report();

    if (part == "drawer")
        kd_drawer();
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
        size = kd_drawer_size();
        L = size[1];
        color("SteelBlue")
            kd_drawer();
        // the tongues in their slots: end flush with the back face, the bump down in the channel
        for (s = KD_DETENT_SIDES)
            color("orange")
                translate([s*KD_DETENT_X, L, KD_DETENT_CHANNEL[1] + KD_TONGUE_T - KD_TONGUE_CLEARANCE])
                    rotate([0, 180, 90])
                        kd_tongue();
        color("orange")
            kd_handle();
        // a printed label in the pocket, its relief facing out through the window
        color("white")
            translate([0, KD_LABEL_SKIN + KD_LABEL_T - KD_LABEL_T_CLEARANCE, KD_HANDLE_BAND])
                rotate([90, 0, 0])
                    kd_front_label(txt=KD_FRONT_LABEL_TEXT == "" ? "MTG" : KD_FRONT_LABEL_TEXT);
        // three separators in the grooves, two with label flaps lying on the cards behind them
        seps = kd_sep_places();
        sl = kd_sep_levels();
        t = KD_SEP_SLOT - 2*KD_SEP_CLEARANCE;
        places = [3, floor(len(seps)/2), len(seps) - 4];
        for (j = [0:2])
        {
            y0 = seps[places[j]] + t/2;     // the face that was up as printed
            color("ivory")
                translate([0, y0, 0])
                    rotate([90, 0, 0])
                        kd_separator(hinged=j < 2);
            // the hinge axis is KNUCKLE/2 in front of that face (y0 - R); the flap, as printed,
            // lies with its underside KNUCKLE/2 under the axis, towards the back
            if (j < 2)
                color("gold")
                    translate([0, y0 - KD_SEP_HINGE[1]/2, sl[1] - KD_SEP_HINGE[1]/2])
                        kd_label_flap();
        }
    }
    else
        assert(false, str("unknown part \"", part, "\""));
}

drawer_part(PART);
