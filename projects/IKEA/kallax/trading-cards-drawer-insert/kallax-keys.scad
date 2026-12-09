// mtg-kallax-drawers: posts with key pockets and the keys that join neighbouring housings
//
// A key is a flat part printed on its face: arms with a round blob at each end. Each blob sits
// in a pocket inside a post of one housing; the arm reaches it through a channel from the
// junction. Keys at both end faces lock the housings against sliding along the depth; the
// blobs, wider than the arms, also hold them together in x and y. All loads stay within the
// layers of the key.
//
//   X key: 4 blobs on the diagonals, where the corners of four housings meet
//   V key: 2 blobs, where the corners of two housings meet at the edge of the grid
//   I key: 2 blobs in a line, where the divider posts of two stacked housings meet
//   P key: 1 blob, a corner of a single housing (joint keys at the corners of the grid)
//
// Outer keys sit in the outer end faces. Joint keys are twice as long: they run from the joint
// pockets of one half through the stop frame into the other half and join the halves too.
//
// The posts and the nominal interface (blob, arm, offset) are fixed geometry. The fit is tuned
// only by 'clearance' (half added to the pockets, half taken from the keys), 'interference'
// (the crush ribs) and 'gap' (the keys bridge the gap between the housings): tuning them never
// moves a post, so the clearance of the drawers in the slots stays as designed.
//
// Corner frame: the outer corner of the housing at the origin, the housing in +x, +y.
// Divider frame: the end of the divider on the outer face at the origin, the housing in +y.
// Junction frame: the point where the housings meet at the origin.

use<../../../../lib/solidpp/solidpp.scad>

// ----- derived sizes ----------------------------------------------------------------------------

// radius of a pocket blob: nominal plus half the clearance
function kd_pocket_r(blob_d=KD_KEY_BLOB_D, clearance=KD_KEY_CLEARANCE) = blob_d/2 + clearance/2;

// the inner chamfer of the corner post is the line x + y = reach
function kd_corner_reach(post=KD_CORNER_POST, post_chamfer=KD_CORNER_CHAMFER) = 2*post - post_chamfer;

// the posts fill the slot corners up to the line x + y = bevel (from the slot corner)
// '-> the drawer needs a 45 deg bevel of this leg plus its clearance on its long edges
function kd_slot_bevel(envelope=KD_CORR_ENVELOPE, divider=KD_DIVIDER_ENVELOPE,
                       post=KD_CORNER_POST, post_chamfer=KD_CORNER_CHAMFER,
                       divider_post=KD_DIVIDER_POST) =
    max(kd_corner_reach(post, post_chamfer) - 2*envelope, divider_post - envelope - divider/2);

// walls around the pockets [corner face, corner side, corner diagonal, divider face, divider diagonal]
function kd_pocket_walls(post=KD_CORNER_POST, post_chamfer=KD_CORNER_CHAMFER,
                         divider_post=KD_DIVIDER_POST, key_offset=KD_KEY_OFFSET,
                         blob_d=KD_KEY_BLOB_D, clearance=KD_KEY_CLEARANCE) =
    let(r = kd_pocket_r(blob_d, clearance))
    [key_offset - r,
     post - key_offset - r,
     (kd_corner_reach(post, post_chamfer) - 2*key_offset)/sqrt(2) - r,
     key_offset - r,
     (divider_post - key_offset)/sqrt(2) - r];

// ----- helpers ----------------------------------------------------------------------------------

// a bar of the width w from a to b with round ends
module kd_bar_2d(a, b, w)
    hull()
    {
        translate(a) circlepp(d=w);
        translate(b) circlepp(d=w);
    }

// ----- posts and pockets ------------------------------------------------------------------------

module kd_corner_post_2d(post=KD_CORNER_POST, post_chamfer=KD_CORNER_CHAMFER)
{
    if (post_chamfer > 0)
        squarepp([post, post], mod_list=[chamfer(post_chamfer, "XY")]);
    else
        squarepp([post, post]);
}

module kd_divider_post_2d(divider_post=KD_DIVIDER_POST)
    polygon([[-divider_post, 0], [divider_post, 0], [0, divider_post]]);

// blob on the diagonal, the channel to it from the corner
module kd_corner_pocket_2d(key_offset=KD_KEY_OFFSET, blob_d=KD_KEY_BLOB_D, arm_w=KD_KEY_ARM_W,
                           clearance=KD_KEY_CLEARANCE)
{
    translate([key_offset, key_offset])
        circlepp(d=2*kd_pocket_r(blob_d, clearance));
    kd_bar_2d([-1, -1], [key_offset, key_offset], arm_w + clearance);
}

// blob on the divider axis, the channel to it from the outer face
module kd_divider_pocket_2d(key_offset=KD_KEY_OFFSET, blob_d=KD_KEY_BLOB_D, arm_w=KD_KEY_ARM_W,
                            clearance=KD_KEY_CLEARANCE)
{
    translate([0, key_offset])
        circlepp(d=2*kd_pocket_r(blob_d, clearance));
    kd_bar_2d([0, -1], [0, key_offset], arm_w + clearance);
}

// ----- keys (junction frame) --------------------------------------------------------------------

// one blob: nominal less half the clearance; with crush ribs their tips are 'interference' over
// that, so the ribs press into the pocket by interference - clearance per side
module kd_key_blob_2d(blob_d=KD_KEY_BLOB_D, clearance=KD_KEY_CLEARANCE,
                      interference=KD_KEY_INTERFERENCE, crush=KD_KEY_CRUSH)
{
    if (crush[0] >= 2)
        circlepp(d=blob_d - clearance + 2*interference,
                 cross_section=serration(crush[0], crush[1]));
    else
        circlepp(d=blob_d - clearance);
}

// outline of a key, kind "X", "V" (housings in -y, apex on y = 0), "I" (along y) or "P" (one
// housing in +x, +y); the housings are 'gap' apart, each corner (or divider end) gap/2 from the
// junction
module kd_key_2d(kind="X", key_offset=KD_KEY_OFFSET, blob_d=KD_KEY_BLOB_D, arm_w=KD_KEY_ARM_W,
                 clearance=KD_KEY_CLEARANCE, interference=KD_KEY_INTERFERENCE, crush=KD_KEY_CRUSH,
                 gap=KD_KEY_GAP)
{
    assert(kind == "X" || kind == "V" || kind == "I" || kind == "P",
           str("[KD_KEY] 'kind' must be \"X\", \"V\", \"I\" or \"P\", got ", kind));
    assert(gap >= 0, str("[KD_KEY] the gap must not be negative, got ", gap));
    c = key_offset;
    g = gap/2;
    w = arm_w - clearance;
    blobs = kind == "X" ? [for (sx = [-1, 1]) for (sy = [-1, 1]) [sx*(c + g), sy*(c + g)]] :
            kind == "V" ? [[-c - g, -c], [c + g, -c]] :
            kind == "I" ? [[0, -c - g], [0, c + g]] :
                          [[c, c]];
    for (b = blobs)
        translate(b)
            kd_key_blob_2d(blob_d, clearance, interference, crush);
    if (kind == "X")
    {
        // the diagonals run through every corner, the gap only lengthens them
        kd_bar_2d([-c - g, -c - g], [c + g, c + g], w);
        kd_bar_2d([-c - g, c + g], [c + g, -c - g], w);
    }
    else if (kind == "V")
        intersection()
        {
            union()
            {
                // each arm runs along the diagonal of its corner, a bridge spans the gap
                kd_bar_2d([-g, 0], [-c - g, -c], w);
                kd_bar_2d([g, 0], [c + g, -c], w);
                kd_bar_2d([-g, 0], [g, 0], w);
            }
            // nothing may stick out of the grid towards the Kallax
            translate([-2*c - g, -2*c]) squarepp([4*c + 2*g, 2*c]);
        }
    else if (kind == "I")
        kd_bar_2d([0, -c - g], [0, c + g], w);
    else
        // the arm from the corner, nothing outside the housing
        intersection()
        {
            kd_bar_2d([0, 0], [c, c], w);
            squarepp([2*c, 2*c]);
        }
}

// the key, lying on its face as printed; the top end goes into the pockets first
module kd_key(kind="X", depth=KD_KEY_DEPTH, recess=KD_KEY_RECESS, key_offset=KD_KEY_OFFSET,
              blob_d=KD_KEY_BLOB_D, arm_w=KD_KEY_ARM_W, clearance=KD_KEY_CLEARANCE,
              interference=KD_KEY_INTERFERENCE, crush=KD_KEY_CRUSH, gap=KD_KEY_GAP,
              lead_in=KD_KEY_LEAD_IN, lead_steps=KD_KEY_LEAD_STEPS)
{
    h = depth - recess;
    assert(h > lead_in, str("[KD_KEY] the key (", h, ") must be thicker than its lead-in ", lead_in));
    linear_extrude(height=h - lead_in)
        kd_key_2d(kind, key_offset, blob_d, arm_w, clearance, interference, crush, gap);
    // stepped lead-in
    if (lead_in > 0)
        for (i = [1:lead_steps])
            translate([0, 0, h - lead_in + (i - 1)*lead_in/lead_steps])
                linear_extrude(height=lead_in/lead_steps)
                    offset(delta=-i*lead_in/lead_steps)
                        kd_key_2d(kind, key_offset, blob_d, arm_w, clearance, interference, crush, gap);
}

// the joint key as printed (standing, its outline in the layers): it reaches 'depth' into the joint pockets of both
// halves and passes the stop frame(s) between them; lead-ins on both ends
module kd_joint_key(kind="X", depth=KD_KEY_DEPTH, frame_t=KD_FRAME_T, frames=KD_FRAMES,
                    key_offset=KD_KEY_OFFSET, blob_d=KD_KEY_BLOB_D, arm_w=KD_KEY_ARM_W,
                    clearance=KD_KEY_CLEARANCE, interference=KD_KEY_INTERFERENCE,
                    crush=KD_KEY_CRUSH, gap=KD_KEY_GAP,
                    lead_in=KD_KEY_LEAD_IN, lead_steps=KD_KEY_LEAD_STEPS)
{
    assert(kind != "I", "[KD_JOINT_KEY] the divider ends hold the bolts of the stop frame, no I key there");
    h = 2*depth + frames*frame_t;
    assert(h > 2*lead_in, "[KD_JOINT_KEY] the key is too short for its lead-ins");
    translate([0, 0, lead_in])
        linear_extrude(height=h - 2*lead_in)
            kd_key_2d(kind, key_offset, blob_d, arm_w, clearance, interference, crush, gap);
    if (lead_in > 0)
        for (i = [1:lead_steps])
        {
            dz = lead_in/lead_steps;
            // bottom: the narrowest step on the bed
            translate([0, 0, (i - 1)*dz])
                linear_extrude(height=dz)
                    offset(delta=-(lead_steps - i + 1)*dz)
                        kd_key_2d(kind, key_offset, blob_d, arm_w, clearance, interference, crush, gap);
            // top
            translate([0, 0, h - lead_in + (i - 1)*dz])
                linear_extrude(height=dz)
                    offset(delta=-i*dz)
                        kd_key_2d(kind, key_offset, blob_d, arm_w, clearance, interference, crush, gap);
        }
}

// echo the posts, the walls around the pockets and the fit; warn about thin walls
module kd_key_report(envelope=KD_CORR_ENVELOPE, divider=KD_DIVIDER_ENVELOPE,
                     post=KD_CORNER_POST, post_chamfer=KD_CORNER_CHAMFER, divider_post=KD_DIVIDER_POST,
                     key_offset=KD_KEY_OFFSET, blob_d=KD_KEY_BLOB_D, arm_w=KD_KEY_ARM_W,
                     clearance=KD_KEY_CLEARANCE, interference=KD_KEY_INTERFERENCE,
                     crush=KD_KEY_CRUSH, line_w=KD_LINE_W)
{
    walls = kd_pocket_walls(post, post_chamfer, divider_post, key_offset, blob_d, clearance);
    echo(str("[KD] posts: corner ", post, " (chamfer ", post_chamfer, "), divider ", divider_post,
             "; they fill the slot corners up to a bevel of ",
             kd_slot_bevel(envelope, divider, post, post_chamfer, divider_post)));
    echo(str("[KD] keys: clearance ", clearance, ", rib press ",
             crush[0] >= 2 ? interference - clearance : "none",
             "; pocket walls [corner face, side, diagonal, divider face, diagonal] ", walls));
    assert(arm_w < blob_d, "[KD_KEY] the arm must be narrower than the blob");
    assert(post >= envelope, "[KD_KEY] the corner post must cover the wall envelope");
    if (min(walls) < 2.8*line_w)
        echo(str("[KD] WARNING: a pocket wall is thinner than 3 lines (", 2.8*line_w,
                 "): check KD_KEY_OFFSET, KD_KEY_BLOB_D and the posts"));
}
