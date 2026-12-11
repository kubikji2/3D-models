include<../../lib/solidpp/solidpp.scad>


function radius_from_chord(c, h) =
    assert(is_num(c) && c > 0, str("[RADIUS-FROM-CHORD] the chord must be a positive number, got ", c))
    assert(is_num(h) && h > 0, str("[RADIUS-FROM-CHORD] the sagitta must be a positive number, got ", h))
    c*c/(8*h) + h/2;


// outer acr
outer_arc_length = 61;//60; [v4-]
outer_arc_height = 2;
outer_arc_diameter = radius_from_chord(c=outer_arc_length, h=outer_arc_height);
outer_arc_shift = 7.5;

height = 33;//32.5;
wt = 2.2;
_eps = 0.1;

hook_off = 3.5;
hook_t = 2.0;//2.4; [v4-]
hook_l = 3;
hook_h = 10;//12;

// short wall
short_wall_off = 3;//4;
short_wall_off_d_top = 8;//9;//13; 
short_wall_off_d_bottom = 12;//18; 
short_wall_h = 31.5;

// short wall interface
short_interface_off = 2;//4;
short_interface_off_d_top = 3.5;//4;//5;//4; 
short_interface_off_d_bottom = 4.5;//5;//6; 
short_interface_h = 31;

short_interface_skew = 2;

// not true wt, it is sort of diagonal
short_wall_wt = 1.5;
short_wall_taper = short_wall_wt;

// top ridge
top_ridge_t = 1;
top_ridge_off = 1;
top_ridge_dpt = 1.2;

// hooks
hooks_off = 9.5;
hooks_h = 2.5;
hooks_spacing = 6;
hooks_t = 1.8;
hooks_l = 2.5;
hooks_rot = -2.5;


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

        // ridge
        translate([-outer_arc_shift,0,height-top_ridge_off-top_ridge_t])
            cylinderpp(d=oa_d+2*top_ridge_dpt,h=top_ridge_t);

    }
    


    // add hook
    _hook_h_in_total_h = hook_h/height;
    _ang = asin((outer_arc_length/2)/(oa_d/2));

    // hook
    pts = [ [cos(_ang)*oa_D/2+ _hook_h_in_total_h*outer_arc_shift/2,-hook_h/2],
            [cos(_ang)*oa_D/2+ -_hook_h_in_total_h*outer_arc_shift/2, hook_h/2],
            [cos(_ang)*oa_D/2+ -_hook_h_in_total_h*outer_arc_shift/2-hook_t, hook_h/2],
            [cos(_ang)*oa_D/2+ _hook_h_in_total_h*outer_arc_shift/2-hook_t, -hook_h/2]];

    // add hook interface
    translate([0,0,height/2])

    difference()
    {
        union()
        {
            // interface
            intersection()
            {
                hull()
                {
                    translate([-outer_arc_shift/2+(_hook_h_in_total_h/2)*outer_arc_shift,0,-hook_h/2])
                        cylinderpp(d=oa_D,h=_eps);
                    translate([-outer_arc_shift/2-(_hook_h_in_total_h/2)*outer_arc_shift,0,hook_h/2])
                        cylinderpp(d=oa_D,h=_eps,align="Z");
                }
                translate([0,-outer_arc_length/2,0])
                    cubepp([oa_d,wt,3*height], align="xy");
            }

            // hook
            translate([-outer_arc_shift/2-hook_off,-outer_arc_length/2+.1,0])
                rotate_extrudepp(sector=[-((hook_l)/(3.14*oa_d))*360, 0])
                    polygon(pts);
        
        
        }

        translate([0,0,-height/2])
        hull()
        {
            cylinderpp(d=oa_d-2*hook_off,h=_eps);
            translate([-outer_arc_shift,0,height])
                cylinderpp(d=oa_d-2*hook_off,h=_eps);
        }
    }


    
    // shorter wall
    hull()
    {
        // long-wall interface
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
                
                translate([0,outer_arc_length/2,0])
                    cubepp([oa_d,1,3*height], align="xY");
            }

            hull()
            {
                cylinderpp(d=oa_d,h=_eps);
                translate([-outer_arc_shift,0,height])
                    cylinderpp(d=oa_d,h=_eps);
            }
        }

        // short wall
        translate([0,short_wall_off,(height-short_wall_h)/2])
        difference()
        {
            intersection()
            {
                hull()
                {
                    translate([-short_wall_off_d_bottom,0,0])
                        cylinderpp(d=oa_D,h=_eps);
                    translate([-outer_arc_shift-short_wall_off_d_top,0,short_wall_h])
                        cylinderpp(d=oa_D,h=_eps);
                }
                
                translate([0,outer_arc_length/2,0])
                    rotate([short_interface_skew,0,0])
                        cubepp([oa_d,short_wall_wt,3*short_wall_h], align="xY");
            }
            // inner cut
            hull()
            {
                translate([-short_wall_off_d_bottom,0,0])
                    cylinderpp(d=oa_d,h=_eps);
                translate([-outer_arc_shift-short_wall_off_d_top,0,short_wall_h])
                    cylinderpp(d=oa_d,h=_eps);
            }
        }
    }

    // short wall interface
    hull()
    {
        // short wall
        translate([0,short_wall_off,(height-short_wall_h)/2])
        difference()
        {
            intersection()
            {
                hull()
                {
                    translate([-short_wall_off_d_bottom,0,0])
                        cylinderpp(d=oa_D,h=_eps);
                    translate([-outer_arc_shift-short_wall_off_d_top,0,short_wall_h])
                        cylinderpp(d=oa_D,h=_eps);
                }
                
                translate([0,outer_arc_length/2,0])
                    rotate([short_interface_skew,0,0])
                        cubepp([oa_d,short_wall_wt,3*short_wall_h], align="xY");
            }

            hull()
            {
                translate([-short_wall_off_d_bottom,0,0])
                    cylinderpp(d=oa_d,h=_eps);
                translate([-outer_arc_shift-short_wall_off_d_top,0,short_wall_h])
                    cylinderpp(d=oa_d,h=_eps);
            }
        }

        // interface
        translate([0,short_wall_off,(height-short_interface_h)/2])
        difference()
        {
            intersection()
            {
                hull()
                {
                    translate([-short_wall_off_d_bottom-short_interface_off_d_bottom,0,0])
                        cylinderpp(d=oa_D,h=_eps);
                    translate([-outer_arc_shift-short_wall_off_d_top-short_interface_off_d_top,0,short_interface_h])
                        cylinderpp(d=oa_D,h=_eps);
                }
                translate([0,short_wall_off+outer_arc_length/2,0])
                    rotate([short_interface_skew,0,0])
                        cubepp([oa_d,short_wall_wt,3*short_interface_h], align="xY");
            }

            hull()
            {
                translate([-short_wall_off_d_bottom-short_interface_off_d_bottom,0,0])
                    cylinderpp(d=oa_d,h=_eps);
                translate([-outer_arc_shift-short_wall_off_d_top-short_interface_off_d_top,0,short_interface_h])
                    cylinderpp(d=oa_d,h=_eps);
            }
        }
    }

    // hooks
    translate([-short_wall_off_d_bottom-short_interface_off_d_bottom-outer_arc_shift+oa_D/2,0,0])
        translate([0,short_wall_off,(height-short_interface_h)/2])
            translate([0,short_wall_off+outer_arc_length/2,0])            
                rotate([short_interface_skew,hooks_rot,0])
                    translate([0,0,hooks_off])
                    {
                        // bottom hook
                        cubepp([hooks_t, short_wall_wt+hooks_l, hooks_h], align="xYz");
                        
                        //coordinate_frame();

                        // top hook
                        translate([0,0,hooks_h+hooks_spacing])
                            cubepp([hooks_t, short_wall_wt+hooks_l, hooks_h], align="xYz");

                    }

    

}

$fa = 4;
$fs = 0.25;

battery_cover();