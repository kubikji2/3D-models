// mtg-kallax-drawers: the drawer and its small parts (tongue, handle, separator)
//
// The drawer body is fixed geometry derived from the housing slot; the small parts carry the fits
// (KD_TONGUE_CLEARANCE, KD_HANDLE_CLEARANCE, KD_SEP_CLEARANCE), so tuning never reprints a drawer.
//
// Drawer frame: x across (0 in the middle of the slot), y from the front face (0) to the back
// face, z up from the bottom (0 = the floor crests of the housing). The drawer is printed upright,
// its floor on the bed.
//
//   - cross-section: the slot minus the clearances, its four long edges bevelled to clear the
//     posts of the housing (bottom and top bevels differ: the drawer rests on the floor)
//   - side walls cut down to KD_DRAWER_WALL_H of the inside height (grab the cards from the side)
//   - separator grooves every KD_SEP_PITCH: in the middle third of the inside height of the side
//     walls (open at their top) and a third of the width in the floor
//   - two detent channels under the floor over the ridges of the housing, a dovetail slot above
//     each for a PETG tongue (slid in from the back face) whose bump clicks over the ridge
//   - front panel: a label pocket open at the top behind a U-shaped skin, a band at the bottom
//     with dovetail slots for the handle (slid in from below)
//   - the floor is high enough for square inside corners: cards against a side wall stand flat

use<../../../../lib/solidpp/solidpp.scad>

// ----- derived sizes ----------------------------------------------------------------------------

// outer size of the drawer [width, length, height]
function kd_drawer_size(cube=KD_KALLAX_CUBE, grid=KD_GRID, envelope=KD_CORR_ENVELOPE,
                        divider=KD_DIVIDER_ENVELOPE, gap=KD_GRID_GAP, frame_t=KD_FRAME_T,
                        frames=KD_FRAMES, clearance=KD_DRAWER_CLEARANCE, top_gap=KD_DRAWER_TOP_GAP,
                        recess=KD_DRAWER_RECESS) =
    let(s = kd_slot_size(cube, grid, envelope, divider, gap))
    [s[0] - 2*clearance, kd_half_depth(cube, frame_t, frames) - recess, s[1] - top_gap];

// legs of the outer bevels [bottom, top]: the posts fill the slot corners up to the line
// x + y = kd_slot_bevel() from the slot corner; the drawer corners sit 'clearance' from the side
// walls, on the floor at the bottom and 'top_gap' under the roof at the top
function kd_drawer_bevels(slot_bevel=kd_slot_bevel(), clearance=KD_DRAWER_CLEARANCE,
                          top_gap=KD_DRAWER_TOP_GAP, bevel_gap=KD_DRAWER_BEVEL_GAP) =
    [slot_bevel - clearance + sqrt(2)*bevel_gap,
     slot_bevel - clearance - top_gap + sqrt(2)*bevel_gap];

// leg of the inner bevel at the floor: the outer bevel moved in by the wall, from the inner corner
function kd_drawer_inner_bevel(bevels=kd_drawer_bevels(), wall=KD_DRAWER_WALL, floor_t=KD_DRAWER_FLOOR) =
    bevels[0] + sqrt(2)*wall - wall - floor_t;

// heights [top of the side walls, bottom of the wall grooves]
function kd_drawer_levels(size=kd_drawer_size(), floor_t=KD_DRAWER_FLOOR, wall_h=KD_DRAWER_WALL_H) =
    let(hi = size[2] - floor_t)
    [floor_t + wall_h*hi, floor_t + hi/3];

// front panel thickness: skin, label pocket and a wall behind
function kd_drawer_front_t(skin=KD_LABEL_SKIN, label_t=KD_LABEL_T, wall=KD_DRAWER_WALL) =
    skin + label_t + wall;

// y of the separator grooves
function kd_sep_places(size=kd_drawer_size(), front_t=kd_drawer_front_t(), wall=KD_DRAWER_WALL,
                       pitch=KD_SEP_PITCH, end_gap=KD_SEP_END_GAP) =
    [for (y = [front_t + end_gap:pitch:size[1] - wall - end_gap]) y];

// ----- cross-sections (x, z) --------------------------------------------------------------------

// outer cross-section with the four bevels
module kd_drawer_outer_2d(size=kd_drawer_size(), bevels=kd_drawer_bevels())
{
    w = size[0]/2;
    h = size[2];
    b = bevels[0];
    t = bevels[1];
    polygon([[-w + b, 0], [w - b, 0], [w, b], [w, h - t], [w - t, h], [-w + t, h], [-w, h - t],
             [-w, b]]);
}

// inside of the drawer (open at the top, reaching over it), its floor corners bevelled
module kd_drawer_inner_2d(size=kd_drawer_size(), bevels=kd_drawer_bevels(), wall=KD_DRAWER_WALL,
                          floor_t=KD_DRAWER_FLOOR)
{
    w = size[0]/2 - wall;
    h = size[2] + 1;
    l = kd_drawer_inner_bevel(bevels, wall, floor_t);
    if (l > 0)
        polygon([[-w + l, floor_t], [w - l, floor_t], [w, floor_t + l], [w, h], [-w, h], [-w, floor_t + l]]);
    else
        translate([-w, floor_t]) squarepp([2*w, h - floor_t]);
}

// extrude a cross-section along y from y0 to y1
module kd_extrude_y(y0, y1)
    translate([0, y1, 0])
        rotate([90, 0, 0])
            linear_extrude(height=y1 - y0)
                children();

// how far the tongue drops in its dovetail slot: its clearance on the sloped flanks
function kd_tongue_drop(tongue_w=KD_TONGUE_W, tongue_t=KD_TONGUE_T, clearance=KD_TONGUE_CLEARANCE) =
    clearance*tongue_t/((tongue_w[1] - tongue_w[0])/2);

// height of the bump under the tongue: its tip bump_gap above the bottom of the drawer
function kd_tongue_bump_h(tongue_w=KD_TONGUE_W, tongue_t=KD_TONGUE_T, channel=KD_DETENT_CHANNEL,
                          bump_gap=KD_TONGUE_BUMP_GAP, clearance=KD_TONGUE_CLEARANCE) =
    channel[1] - kd_tongue_drop(tongue_w, tongue_t, clearance) - bump_gap;

// 45 deg lead-in at the top of a groove: the (y, z) outline of the cut, the groove 'slot' wide
// at y, its mouth at z = top
module kd_lead_in_2d(y, slot, top, lead)
    polygon([[y - slot/2, top - lead], [y + slot/2, top - lead], [y + slot/2 + lead, top],
             [y + slot/2 + lead, top + 1], [y - slot/2 - lead, top + 1], [y - slot/2 - lead, top]]);

// ----- the drawer -------------------------------------------------------------------------------

// the drawer body as printed; 'length' shortens it (test segments keep the front panel)
module kd_drawer(size=kd_drawer_size(), bevels=kd_drawer_bevels(), length=undef,
                 wall=KD_DRAWER_WALL, floor_t=KD_DRAWER_FLOOR, wall_h=KD_DRAWER_WALL_H,
                 channel=KD_DETENT_CHANNEL, detent_x=KD_DETENT_X, detent_sides=KD_DETENT_SIDES,
                 sep_pitch=KD_SEP_PITCH, sep_slot=KD_SEP_SLOT, wall_groove=KD_SEP_WALL_GROOVE,
                 floor_groove=KD_SEP_FLOOR_GROOVE, end_gap=KD_SEP_END_GAP, lead_in=KD_SEP_LEAD_IN,
                 back_low=KD_DRAWER_BACK_LOW, band=KD_HANDLE_BAND, label=KD_LABEL_SIZE, label_t=KD_LABEL_T, skin=KD_LABEL_SKIN,
                 border=KD_LABEL_BORDER, handle_slots=KD_HANDLE_SLOTS, dovetail=KD_HANDLE_DOVETAIL,
                 tongue_w=KD_TONGUE_W, tongue_t=KD_TONGUE_T, tongue_root=KD_TONGUE_ROOT,
                 tongue_free=KD_TONGUE_FREE, tongue_flex=KD_TONGUE_FLEX, bump_gap=KD_TONGUE_BUMP_GAP,
                 tongue_clearance=KD_TONGUE_CLEARANCE, detent_h=KD_DETENT_H, detent_w=KD_DETENT_W,
                 clearance=KD_DRAWER_CLEARANCE)
{
    L = is_undef(length) ? size[1] : length;
    W = size[0];
    H = size[2];
    sz = [W, L, H];
    lv = kd_drawer_levels(size, floor_t, wall_h);
    wall_top = lv[0];
    groove_z = lv[1];
    front_t = kd_drawer_front_t(skin, label_t, wall);
    wi = W/2 - wall;
    fw = floor_groove[0]*2*wi;
    seps = kd_sep_places(sz, front_t, wall, sep_pitch, end_gap);
    skin_floor = floor_t - channel[1] - tongue_t - tongue_flex;
    assert(skin_floor >= 0.6, str("[KD_DRAWER] the floor ", floor_t, " is too thin for the channel, the tongue and its flex room (",
                                  skin_floor, " left above)"));
    assert(floor_t - floor_groove[1] >= 1.2, "[KD_DRAWER] the floor grooves are too deep");
    assert(wall - wall_groove >= 1.2, "[KD_DRAWER] the wall grooves are too deep");
    assert(band + label[1] <= H, "[KD_DRAWER] the label does not fit above the handle band");
    assert(label[0]/2 < W/2 - bevels[1] + 0.5,
           str("[KD_DRAWER] the label pocket cuts ", label[0]/2 - (W/2 - bevels[1]), " into the top bevels"));
    assert(floor_t - floor_groove[1] >= channel[1] + tongue_t + tongue_flex + 0.6,
           str("[KD_DRAWER] the floor grooves come too close to the flex room of the tongue under them (",
               floor_t - floor_groove[1] - channel[1] - tongue_t - tongue_flex, " left)"));
    // the detent: the ridge passes under the channel, the bump overlaps it, the tongue can lift that far
    overlap = detent_h - bump_gap;
    lift = tongue_flex + kd_tongue_drop(tongue_w, tongue_t, tongue_clearance) + tongue_clearance;
    assert(channel[1] >= detent_h + 0.3, "[KD_DRAWER] the detent ridge does not pass under the channel");
    assert(channel[0]/2 >= detent_w/2 + clearance + 0.2,
           "[KD_DRAWER] the channel is too narrow: a drawer pushed to one side rides up the detent ridge");
    assert((tongue_w[0] - 1)/2 + clearance <= detent_w/2,
           "[KD_DRAWER] the ridge is too narrow: a drawer pushed to one side lets the bump miss it");
    assert(overlap > 0, "[KD_DRAWER] the bump does not reach the detent ridge");
    assert(lift >= overlap + 0.4, str("[KD_DRAWER] the tongue can lift ", lift, ", the bump overlaps the ridge by ",
                                      overlap, ": more flex room"));
    fl_lead = min(lead_in, floor_groove[1]/2);

    render(20)
    difference()
    {
        union()
        {
            // floor and side walls, cut down
            kd_extrude_y(0, L)
                difference()
                {
                    intersection()
                    {
                        kd_drawer_outer_2d(size, bevels);
                        translate([-W, -1]) squarepp([2*W, wall_top + 1]);
                    }
                    kd_drawer_inner_2d(size, bevels, wall, floor_t);
                }
            // front panel, full height; back panel full height or as high as the side walls
            kd_extrude_y(0, front_t)
                kd_drawer_outer_2d(size, bevels);
            kd_extrude_y(L - wall, L)
                intersection()
                {
                    kd_drawer_outer_2d(size, bevels);
                    translate([-W, -1]) squarepp([2*W, (back_low ? wall_top : H) + 1]);
                }
        }

        // separator grooves: side walls (middle third, open at the top) and floor, each with a
        // 45 deg lead-in at its top
        for (y = seps)
        {
            for (sx = [-1, 1])
            {
                translate([sx > 0 ? wi - 0.01 : -wi - wall_groove, y - sep_slot/2, groove_z])
                    cube([wall_groove + 0.01, sep_slot, wall_top - groove_z + 1]);
                if (lead_in > 0)
                    kd_extrude_x(sx > 0 ? wi - 0.01 : -wi - wall_groove, sx > 0 ? wi + wall_groove : -wi + 0.01)
                        kd_lead_in_2d(y, sep_slot, wall_top, lead_in);
            }
            translate([-fw/2, y - sep_slot/2, floor_t - floor_groove[1]])
                cube([fw, sep_slot, floor_groove[1] + 1]);
            if (fl_lead > 0)
                kd_extrude_x(-fw/2, fw/2)
                    kd_lead_in_2d(y, sep_slot, floor_t, fl_lead);
        }

        // detent channels under the floor and the tongue slots above them
        for (s = detent_sides)
            translate([s*detent_x, 0, 0])
            {
                translate([-channel[0]/2, -1, -1])
                    cube([channel[0], L + 2, channel[1] + 1]);
                // dovetail slot from the back face: the neck at the channel, wider at the top
                kd_extrude_y(L - tongue_root - tongue_free, L + 1)
                    polygon([[-tongue_w[0]/2, channel[1] - 0.01], [tongue_w[0]/2, channel[1] - 0.01],
                             [tongue_w[1]/2, channel[1] + tongue_t], [-tongue_w[1]/2, channel[1] + tongue_t]]);
                // flex room above the free part
                translate([-tongue_w[1]/2 - 1, L - tongue_root - tongue_free, channel[1] - 0.01])
                    cube([tongue_w[1] + 2, tongue_free, tongue_t + tongue_flex + 0.01]);
            }

        // label pocket (open at the top) and the window in the skin (U-shaped)
        translate([-label[0]/2, skin, band])
            cube([label[0], label_t, H]);
        translate([-label[0]/2 + border, -1, band + border])
            cube([label[0] - 2*border, skin + 1.01, H]);

        // handle dovetail slots in the band, open at the bottom
        for (x = handle_slots)
            translate([x, 0, -1])
                linear_extrude(height=band)
                    polygon([[-dovetail[0]/2, -1], [dovetail[0]/2, -1], [dovetail[0]/2, 0],
                             [dovetail[1]/2, dovetail[2]], [-dovetail[1]/2, dovetail[2]],
                             [-dovetail[0]/2, 0]]);
    }
}

// ----- tongue -----------------------------------------------------------------------------------

// the tongue as printed (its top face on the bed, the bump up); in use it lies in the slot with
// its end flush with the back face of the drawer and the bump hanging into the channel
module kd_tongue(tongue_w=KD_TONGUE_W, tongue_t=KD_TONGUE_T, tongue_root=KD_TONGUE_ROOT,
                 tongue_free=KD_TONGUE_FREE, bump_y=KD_TONGUE_BUMP_Y, channel=KD_DETENT_CHANNEL,
                 bump_gap=KD_TONGUE_BUMP_GAP, bump_flat=KD_TONGUE_BUMP_FLAT,
                 clearance=KD_TONGUE_CLEARANCE)
{
    l = tongue_root + tongue_free - 1;
    t = tongue_t - clearance;
    top = tongue_w[1] - 2*clearance;
    neck = tongue_w[0] - 2*clearance;
    bw = neck - 1;
    bh = kd_tongue_bump_h(tongue_w, tongue_t, channel, bump_gap, clearance);
    assert(bump_y > tongue_root && bump_y < l, "[KD_TONGUE] the bump must sit on the free part");
    assert(bh > 0.6, "[KD_TONGUE] the bump is too low: a deeper channel or a smaller bump gap");
    // as printed: the wide (top) face on the bed, the neck face up, the bump on it
    rotate([90, 0, 90])
        linear_extrude(height=l)
            polygon([[-top/2, 0], [top/2, 0], [neck/2, t], [-neck/2, t]]);
    // the bump: 45 deg ramps along the tongue, a flat on top
    translate([bump_y, 0, t - 0.01])
        rotate([90, 0, 0])
            translate([0, 0, -bw/2])
                linear_extrude(height=bw)
                    polygon([[-bump_flat/2 - bh, 0], [bump_flat/2 + bh, 0],
                             [bump_flat/2, bh + 0.01], [-bump_flat/2, bh + 0.01]]);
}

// ----- handle -----------------------------------------------------------------------------------

// the handle as printed (as in use): a plate in front of the band with a lip to hook the fingers,
// a back plate against the front panel and the dovetails going up into the slots
module kd_handle(handle=KD_HANDLE_SIZE, band=KD_HANDLE_BAND, handle_slots=KD_HANDLE_SLOTS,
                 dovetail=KD_HANDLE_DOVETAIL, clearance=KD_HANDLE_CLEARANCE, rounding=KD_HANDLE_ROUND)
{
    w = handle[0];
    reach = handle[1];
    pt = handle[2];
    lip = handle[3];
    h = band - 1 - clearance;
    lip_t = 3;
    // the plate and the lip with rounded top edges, their front corners rounded together; the
    // bottom stays flat (on the bed), the back edges of the plate stay square under the back plate
    intersection()
    {
        union()
        {
            translate([-w/2, -reach, 0])
                cubepp([w, reach, pt], mod_list=[fillet(min(rounding[1], pt/2 - 0.01), "t")]);
            translate([-w/2, -reach, 0])
                cubepp([w, lip_t, pt + lip], mod_list=[fillet(min(rounding[1], lip_t/2 - 0.01), "t")]);
        }
        translate([-w/2, -reach, -1])
            cubepp([w, reach + 1, pt + lip + 2], mod_list=[fillet(rounding[0], ["xy", "Xy"])]);
    }
    translate([-w/2, -2, 0])
        cubepp([w, 2, h], mod_list=[fillet(0.9, "z-edges"), fillet(0.9, "t")]);
    for (x = handle_slots)
        translate([x, 0, 0])
            linear_extrude(height=h)
                polygon([[-dovetail[0]/2 + clearance, -0.5], [dovetail[0]/2 - clearance, -0.5],
                         [dovetail[0]/2 - clearance, 0],
                         [dovetail[1]/2 - clearance, dovetail[2] - clearance],
                         [-dovetail[1]/2 + clearance, dovetail[2] - clearance],
                         [-dovetail[0]/2 + clearance, 0]]);
}

// ----- front label and adapter (small parts in the label pocket) --------------------------------

// a printed label for the pocket in the front panel, as printed: the base plate with a text and/or
// an SVG of your own in relief, centred in the window (the relief faces out)
module kd_front_label(label=KD_LABEL_SIZE, label_t=KD_LABEL_T, border=KD_LABEL_BORDER,
                      front_label=KD_FRONT_LABEL, clearance=KD_FRONT_LABEL_CLEARANCE,
                      t_clearance=KD_LABEL_T_CLEARANCE,
                      txt=KD_FRONT_LABEL_TEXT, txt_size=KD_FRONT_LABEL_TEXT_SIZE,
                      svg=KD_FRONT_LABEL_SVG, svg_w=KD_FRONT_LABEL_SVG_W)
{
    w = label[0] - 2*clearance;
    h = label[1] - clearance;
    cv = border + (h - border)/2;   // centre of the part seen through the window
    assert(front_label[0] + front_label[1] + 2*t_clearance <= label_t + 1e-6,
           str("[KD_FRONT_LABEL] base + relief ", front_label[0] + front_label[1], " and 2 x ", t_clearance,
               " do not fit the pocket ", label_t));
    translate([-w/2, 0, 0])
        cube([w, h, front_label[0]]);
    translate([0, cv, front_label[0] - 0.01])
        linear_extrude(height=front_label[1] + 0.01)
        {
            if (txt != "")
                text(txt, size=txt_size, halign="center", valign="center");
            if (svg != "")
                resize([svg_w, 0], auto=true)
                    import(svg, center=true);
        }
}

// an adapter for a bare card in the pocket: a U-frame around the card (open at the top), in the
// plane of the card
module kd_label_adapter(label=KD_LABEL_SIZE, card=KD_CARD_BARE, adapter_t=KD_ADAPTER_T,
                        clearance=KD_FRONT_LABEL_CLEARANCE)
{
    w = label[0] - 2*clearance;
    h = label[1] - clearance;
    assert(card[0] < w - 2 && card[1] < h - 1, "[KD_LABEL_ADAPTER] the card does not fit the pocket");
    difference()
    {
        translate([-w/2, 0, 0])
            cube([w, h, adapter_t]);
        translate([-card[0]/2, h - card[1], -1])
            cube([card[0], card[1] + 1, adapter_t + 2]);
    }
}

// ----- separator and label flap -----------------------------------------------------------------
// A separator is only slightly larger than the largest card (KD_CARD + KD_SEP_MARGIN per side), so it
// does not follow the inside of the drawer. Tabs in the middle third reach into the wall grooves, a
// foot into the floor groove. The hinged variant carries two knuckles on its top edge; the label
// flap hangs between them on a pin of 1.75 mm filament and lies flat on the cards behind; flip it
// up to browse. The plain variant is the same body without the knuckles.
//
// Both print flat; the knuckles sit on the bed (flat-bottomed, teardrop pin hole), so the hinge
// axis is KNUCKLE/2 above the bed for both parts and they lie in one plane when assembled.
// Separator print frame: x across, v (= y) up along the separator (= z of the drawer), z = thickness.

// heights in the drawer frame [card tops, hinge axis, top of the body]
function kd_sep_levels(floor_t=KD_DRAWER_FLOOR, card=KD_CARD, label_gap=KD_SEP_LABEL_GAP,
                       hinge=KD_SEP_HINGE) =
    let(top = floor_t + card[1], axis = top + label_gap + hinge[1]/2)
    [top, axis, axis - hinge[1]/2 - hinge[2]];

// knuckle cross-section in the (v, z) plane: a circle on the bed, flat-bottomed, joined by a web to
// the strip 'web' = [v0, v1, z1] (the plate it hangs on); minus the teardrop pin hole
module kd_knuckle_2d(axis_v, hinge=KD_SEP_HINGE, web=undef)
{
    R = hinge[1]/2;
    r = hinge[0]/2;
    difference()
    {
        hull()
        {
            translate([axis_v, R]) circlepp(r=R);
            translate([axis_v - 0.7*R, 0]) squarepp([1.4*R, 0.01]);
            if (!is_undef(web))
                translate([web[0], 0]) squarepp([web[1] - web[0], web[2]]);
        }
        translate([axis_v, R])
        {
            circlepp(r=r);
            polygon([[-r*sqrt(0.5), r*sqrt(0.5)], [r*sqrt(0.5), r*sqrt(0.5)], [0, r*sqrt(2)]]);
        }
    }
}

// extrude a (v, z) cross-section along x from x0 to x1
module kd_extrude_x(x0, x1)
    translate([x0, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(height=x1 - x0)
                children();

// outline of the separator body in the drawer cross-section (x, z)
module kd_separator_2d(size=kd_drawer_size(), wall=KD_DRAWER_WALL, floor_t=KD_DRAWER_FLOOR,
                       wall_h=KD_DRAWER_WALL_H, wall_groove=KD_SEP_WALL_GROOVE,
                       floor_groove=KD_SEP_FLOOR_GROOVE, card=KD_CARD, margin=KD_SEP_MARGIN,
                       label_gap=KD_SEP_LABEL_GAP, hinge=KD_SEP_HINGE, clearance=KD_SEP_CLEARANCE)
{
    lv = kd_drawer_levels(size, floor_t, wall_h);
    wall_top = lv[0];
    groove_z = lv[1];
    top = kd_sep_levels(floor_t, card, label_gap, hinge)[2];
    wi = size[0]/2 - wall;
    fw = floor_groove[0]*2*wi;
    bw = card[0] + 2*margin;
    c = clearance;
    assert(bw/2 < wi - c, str("[KD_SEPARATOR] the body ", bw, " is wider than the inside of the drawer"));
    union()
    {
        // body
        translate([-bw/2, floor_t + c])
            squarepp([bw, top - floor_t - c]);
        // tabs into the wall grooves
        translate([-(wi + wall_groove - c), groove_z + c])
            squarepp([2*(wi + wall_groove - c), wall_top - groove_z - c]);
        // foot into the floor groove, reaching up into the body
        translate([-(fw/2 - c), floor_t - floor_groove[1] + c])
            squarepp([fw - 2*c, floor_groove[1] + 1]);
    }
}

// the separator as printed (flat); hinged = true adds the two outer knuckles of the label hinge
module kd_separator(hinged=true, clearance=KD_SEP_CLEARANCE, slot=KD_SEP_SLOT, hinge=KD_SEP_HINGE,
                    hinge_w=KD_SEP_HINGE_W, floor_t=KD_DRAWER_FLOOR, card=KD_CARD,
                    label_gap=KD_SEP_LABEL_GAP)
{
    t = slot - 2*clearance;
    sl = kd_sep_levels(floor_t, card, label_gap, hinge);
    k = (hinge_w - 2*hinge[2])/4;   // outer knuckles take a quarter each, the flap the middle half
    linear_extrude(height=t)
        kd_separator_2d(clearance=clearance);
    if (hinged)
        for (x0 = [-hinge_w/2, hinge_w/2 - k])
            kd_extrude_x(x0, x0 + k)
                kd_knuckle_2d(sl[1], hinge, [sl[2] - 2, sl[2], t]);
}

// the label flap as printed (flat): its knuckle in the middle, the label plate beyond the knuckle
// circle of the separator, wider than the card so it can be lifted; the label goes on the top face
module kd_label_flap(flap=KD_LABEL_FLAP, hinge=KD_SEP_HINGE, hinge_w=KD_SEP_HINGE_W)
{
    R = hinge[1]/2;
    k = (hinge_w - 2*hinge[2])/4;
    v0 = R + 0.5;
    translate([-flap[0]/2, v0, 0])
        cube([flap[0], flap[1], flap[2]]);
    kd_extrude_x(-k, k)
        kd_knuckle_2d(0, hinge, [v0, v0 + 1.5, flap[2]]);
}

// echo the derived drawer sizes
module kd_drawer_report(size=kd_drawer_size(), bevels=kd_drawer_bevels(), wall=KD_DRAWER_WALL,
                        floor_t=KD_DRAWER_FLOOR, sep_slot=KD_SEP_SLOT, sep_clearance=KD_SEP_CLEARANCE,
                        bump_y=KD_TONGUE_BUMP_Y, detent_z=KD_DETENT_Z, recess=KD_DRAWER_RECESS,
                        card=KD_CARD, margin=KD_SEP_MARGIN, hinge=KD_SEP_HINGE,
                        top_gap=KD_DRAWER_TOP_GAP)
{
    out = size[1] + recess - bump_y - detent_z;
    sl = kd_sep_levels(floor_t, card, KD_SEP_LABEL_GAP, hinge);
    knuckle_top = sl[1] + hinge[1]/2;
    echo(str("[KD] drawer ", size, ", bevels [bottom, top] ", bevels, ", inner bevel ",
             max(0, kd_drawer_inner_bevel(bevels, wall, floor_t)), ", inside width ", size[0] - 2*wall,
             ", inside height ", size[2] - floor_t, ", walls up to ", kd_drawer_levels(size)[0],
             "; the detent clicks ", out, " out (", round(100*out/size[1]), " %)"));
    echo(str("[KD] separators: ", sep_slot - 2*sep_clearance, " thick, body ", card[0] + 2*margin,
             " wide, up to ", sl[2], " (card tops ", sl[0], "), hinge axis ", sl[1],
             ", knuckle tops ", knuckle_top, " (drawer top ", size[2], "), at ",
             len(kd_sep_places(size)), " places"));
    bh = kd_tongue_bump_h();
    echo(str("[KD] detent: the bump ", bh, " high, its tip ", KD_TONGUE_BUMP_GAP, " above the drawer bottom, overlaps the ridge by ",
             KD_DETENT_H - KD_TONGUE_BUMP_GAP, "; the tongue can lift ",
             KD_TONGUE_FLEX + kd_tongue_drop() + KD_TONGUE_CLEARANCE));
    if (knuckle_top > size[2])
        echo(str("[KD] WARNING: the knuckles stand ", knuckle_top - size[2], " over the drawer, ",
                 size[2] + top_gap - knuckle_top, " under the roof of the slot"));
}
