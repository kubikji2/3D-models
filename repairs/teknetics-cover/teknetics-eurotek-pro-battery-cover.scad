include<../../lib/solidpp/solidpp.scad>


function radius_from_chord(c, h) =
    assert(is_num(c) && c > 0, str("[RADIUS-FROM-CHORD] the chord must be a positive number, got ", c))
    assert(is_num(h) && h > 0, str("[RADIUS-FROM-CHORD] the sagitta must be a positive number, got ", h))
    c*c/(8*h) + h/2;


// outer acr
outer_arc_length = 60;
outer_arc_height = 2;
outer_arc_diameter = radius_from_chord(c=outer_arc_length, h=outer_arc_height);
outer_arc_shift = 7.5;

height = 33;
wt = 2.2;
_eps = 0.1;

hook_off = 2.5;
hook_t = 2.4;
hook_l = 3;
hook_h = 12;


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
            cubepp([oa_d,outer_arc_length,3*height], align="x");
        }

        hull()
        {
            cylinderpp(d=oa_d,h=_eps);
            translate([-outer_arc_shift,0,height])
                cylinderpp(d=oa_d,h=_eps);
        }
    }
    


    // add hook
    _hook_h_in_total_h = hook_h/height;
    _ang = asin((outer_arc_length/2)/(oa_d/2));


    // add hook interface
    hull()
    {
        // outer shell

        // inner wall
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
                //rotate([0,0,_ang])
                translate([0,outer_arc_length/2,0])
                    cubepp([oa_d,wt,3*height], align="xY");
            }

            hull()
            {
                cylinderpp(d=oa_d-hook_off-hook_t,h=_eps);
                translate([-outer_arc_shift,0,height])
                    cylinderpp(d=oa_d-hook_off-hook_t,h=_eps);
            }
        }

    }

    //
    pts = [ [cos(_ang)*oa_d/2+ _hook_h_in_total_h*outer_arc_shift/2,-hook_h/2],
            [cos(_ang)*oa_d/2+ -_hook_h_in_total_h*outer_arc_shift/2, hook_h/2],
            [cos(_ang)*oa_d/2+ -_hook_h_in_total_h*outer_arc_shift/2-hook_t, hook_h/2],
            [cos(_ang)*oa_d/2+ _hook_h_in_total_h*outer_arc_shift/2-hook_t, -hook_h/2]];
    translate([-outer_arc_shift/2,outer_arc_length/2-0.1,height/2])
    rotate_extrudepp(sector=[0, ((hook_l)/(3.14*oa_d))*360])
        polygon(pts);
    
}

$fa = 4;
$fs = 0.25;

battery_cover();