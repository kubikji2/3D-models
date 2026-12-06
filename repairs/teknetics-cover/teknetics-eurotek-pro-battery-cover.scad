include<../../lib/solidpp/solidpp.scad>


function radius_from_chord(c, h) =
    assert(is_num(c) && c > 0, str("[RADIUS-FROM-CHORD] the chord must be a positive number, got ", c))
    assert(is_num(h) && h > 0, str("[RADIUS-FROM-CHORD] the sagitta must be a positive number, got ", h))
    c*c/(8*h) + h/2;


// outer acr
outer_arc_length = 60;
outer_arc_height = 3;
outer_arc_diameter = radius_from_chord(c=outer_arc_length, h=outer_arc_height);
outer_arc_shift = 7.5;

height = 33;
wt = 2.5;
_eps = 0.1;

module battery_cover()
{

    // outer arc
    oa_D = outer_arc_diameter + 2*wt;
    oa_d = outer_arc_diameter;
    difference()
    {
        intersection()
        {
            hull()
            {
                cylinderpp(d=oa_D,h=_eps);
                translate([-outer_arc_shift,0,height])
                    cylinderpp(d=oa_D,h=_eps);
            }
            cubepp([outer_arc_diameter,outer_arc_length,3*height], align="x");
        }

        hull()
        {
            cylinderpp(d=oa_d,h=_eps);
            translate([-outer_arc_shift,0,height])
                cylinderpp(d=oa_d,h=_eps);
        }
    }
    
}

$fa = 4;
$fs = 0.25;

battery_cover();