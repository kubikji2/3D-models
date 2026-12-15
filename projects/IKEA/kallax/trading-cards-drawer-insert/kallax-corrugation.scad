// mtg-kallax-drawers: corrugated sheets
//
// A corrugated wall is a single sheet folded into a trapezoidal wave; the slicer prints it as
// one loop of KD_SHEET_T width (2 lines), no skins and no infill. The ridges can run along the
// print axis z (tilt 0), across it (tilt 90) or anything in between.
//
// Local frame of a sheet: u (x) along the wall, w (y) through the wall, z the print axis.
// The sheet fills u in [0, length], w in [0, envelope], z in [0, height]; the crest flats touch
// w = 0 and w = envelope.

use<../../../../lib/solidpp/solidpp.scad>

// ----- the wave ---------------------------------------------------------------------------------

// horizontal run of one flank of the centreline
function kd_corr_run(envelope=KD_CORR_ENVELOPE, sheet_t=KD_SHEET_T, flank=KD_CORR_FLANK) =
    (envelope - sheet_t) / tan(flank);

// length of a crest flat (and of a trough flat) of the centreline
function kd_corr_flat(envelope=KD_CORR_ENVELOPE, sheet_t=KD_SHEET_T, pitch=KD_CORR_PITCH,
                      flank=KD_CORR_FLANK) =
    pitch/2 - kd_corr_run(envelope, sheet_t, flank);

// overhang of the flanks from vertical when printed (0: vertical walls)
function kd_corr_overhang(flank=KD_CORR_FLANK, tilt=KD_CORR_TILT) =
    let(k = tan(flank))
    atan(k*abs(sin(tilt)) / sqrt(k*k*cos(tilt)*cos(tilt) + 1));

// flank angle within a printed layer (0 for tilt 90: every layer is a straight line)
function kd_corr_layer_flank(flank=KD_CORR_FLANK, tilt=KD_CORR_TILT) =
    abs(tilt) > 89.9 ? 0 : atan(tan(flank)*cos(tilt));

// trapezoidal wave of the period 'pitch', 0 at the troughs, 1 at the crests, a crest centred at s = 0
function kd_trap01(s, pitch, flat, run) =
    let(a = abs(s - pitch*round(s/pitch)))
    a <= flat/2 ? 1 :
    a >= flat/2 + run ? 0 :
    1 - (a - flat/2)/run;

// points [x, h] (h in [0, 1]) of the wave between x0 and x1: its corners plus both ends
// - the crest of period 0 is centred at xc, the wave is stretched along x by k
function kd_wave_points(x0, x1, xc, pitch, flat, run, k=1, eps=0.01) =
    let(
        P = pitch*k, F = flat*k, R = run*k,
        j0 = floor((x0 - xc)/P) - 1,
        j1 = ceil((x1 - xc)/P) + 1,
        inner = [for (j = [j0:j1]) for (b = [-F/2 - R, -F/2, F/2, F/2 + R])
                    let(x = xc + j*P + b) if (x > x0 + eps && x < x1 - eps) x],
        xs = concat([x0], inner, [x1])
    )
    [for (x = xs) [x, kd_trap01((x - xc)/k, pitch, flat, run)]];

// ----- polyline offset --------------------------------------------------------------------------

function kd_unit(v) = v/norm(v);

// left normal of the segment a -> b
function kd_lnormal(a, b) = let(d = kd_unit(b - a)) [-d[1], d[0]];

// the polyline offset by d to the left (mitered corners)
function kd_offset_polyline(pts, d) =
    let(n = len(pts))
    [for (i = [0:n - 1])
        i == 0     ? pts[0] + d*kd_lnormal(pts[0], pts[1]) :
        i == n - 1 ? pts[n - 1] + d*kd_lnormal(pts[n - 2], pts[n - 1]) :
        let(n1 = kd_lnormal(pts[i - 1], pts[i]),
            n2 = kd_lnormal(pts[i], pts[i + 1]),
            m  = kd_unit(n1 + n2))
        pts[i] + m*(d/(m*n1))];

function kd_reverse(v) = [for (i = [len(v) - 1:-1:0]) v[i]];

// closed outline of a band of the width t around the polyline
function kd_band(center, t) =
    concat(kd_offset_polyline(center, t/2), kd_reverse(kd_offset_polyline(center, -t/2)));

// ----- the sheet --------------------------------------------------------------------------------

module kd_corrugated_sheet(length, height,
                           envelope=KD_CORR_ENVELOPE, sheet_t=KD_SHEET_T, pitch=KD_CORR_PITCH,
                           flank=KD_CORR_FLANK, tilt=KD_CORR_TILT, phase=KD_CORR_PHASE)
{
    run  = kd_corr_run(envelope, sheet_t, flank);
    flat = pitch/2 - run;
    amp  = envelope - sheet_t;
    assert(amp > 0, str("[KD_CORRUGATED_SHEET] the envelope ", envelope,
                        " must be larger than the sheet ", sheet_t));
    assert(flat > 0.1, str("[KD_CORRUGATED_SHEET] the pitch ", pitch, " is too short for the flank ",
                           flank, " deg: the flats would be ", flat, ", raise the pitch or the flank angle"));
    assert(abs(tilt) <= 90, str("[KD_CORRUGATED_SHEET] the tilt must be in [-90, 90], got ", tilt));

    render(20)
    if (abs(tilt) > 89.9)
    {
        // ridges across z: the wave lies in the w-z plane, every layer is a straight line
        // '-> the band is offset along w, so the width in each layer is exactly sheet_t
        c = kd_wave_points(0, height, height/2 + phase*pitch, pitch, flat, run);
        prof = [for (p = c) [sheet_t/2 + amp*p[1], p[0]]];                 // [w, z]
        outline = concat([for (p = prof) p + [sheet_t/2, 0]],
                         kd_reverse([for (p = prof) p - [sheet_t/2, 0]]));
        // extrusion axis -> u, 2D x -> w, 2D y -> z
        multmatrix([[0, 0, 1, 0], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
            linear_extrude(height=length)
                polygon(outline);
    }
    else if (tilt == 0)
    {
        // ridges along z: one outline extruded
        c = kd_wave_points(0, length, length/2 + phase*pitch, pitch, flat, run);
        linear_extrude(height=height)
            polygon(kd_band([for (p = c) [p[0], sheet_t/2 + amp*p[1]]], sheet_t));
    }
    else
    {
        // tilted ridges: the layer outline (the wave stretched by 1/cos(tilt)) is extruded
        // and sheared, so every layer is the same outline shifted by z*tan(tilt);
        // the ends are cut off by the box of the sheet
        k  = 1/cos(tilt);
        sh = tan(tilt);
        x0 = min(0, -height*sh) - pitch*k;
        x1 = max(length, length - height*sh) + pitch*k;
        xc = length/2 - height/2*sh + phase*pitch*k;   // a crest centred at mid-height
        c  = kd_wave_points(x0, x1, xc, pitch, flat, run, k);
        intersection()
        {
            multmatrix([[1, 0, sh, 0], [0, 1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]])
                linear_extrude(height=height)
                    polygon(kd_band([for (p = c) [p[0], sheet_t/2 + amp*p[1]]], sheet_t));
            translate([0, -1, -1])
                cube([length, envelope + 2, height + 2]);
        }
    }
}

// echo the numbers that matter for printing
module kd_corr_report(envelope=KD_CORR_ENVELOPE, sheet_t=KD_SHEET_T, pitch=KD_CORR_PITCH,
                      flank=KD_CORR_FLANK, tilt=KD_CORR_TILT, line_w=KD_LINE_W)
{
    echo(str("[KD] corrugation tilt ", tilt, ": envelope ", envelope, ", sheet ", sheet_t,
             " (", sheet_t/line_w, " lines), pitch ", pitch,
             ", flats ", kd_corr_flat(envelope, sheet_t, pitch, flank),
             ", flank ", flank, " deg (", kd_corr_layer_flank(flank, tilt), " deg in a layer)",
             ", overhang ", kd_corr_overhang(flank, tilt), " deg"));
}
