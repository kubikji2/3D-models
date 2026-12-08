use<../../lib/solidpp/solidpp.scad>
use<../../lib/deez-nuts/deez-nuts.scad>

module knurled_knob(
    d = 40,
    h = 10,
    //bt = 3,
    //wings_gauge = 18,
    //wings_d = 5,
    grip_d = 7,
    grip_cnt = 12,
    bolt_standard = "DIN933",
    bolt_descriptor = "M8x50",
    rounding_d = 1,
    neck_d = 12.5,
    neck_h = 10,
    add_head_height = false
)
{
    hh = add_head_height ? get_bolt_head_height(descriptor=bolt_descriptor, standard=bolt_standard) : 0;

    difference()
    {
        union()
        {

            linear_extrude(h+hh)
            {
                offset(-grip_d/2)
                offset(grip_d/2)
                {
                    circlepp(d);
                    
                    for(i=[0:grip_cnt])
                    {
                        rotate([0,0,i*(360/grip_cnt)])
                        translate([d/2,0])
                            circlepp(grip_d);
                    }

                }
                
            }
            cylinderpp(d=neck_d, h=neck_h, align="Z");
        }

        translate([0,0,h+hh])
            bolt_hole(standard=bolt_standard, descriptor=bolt_descriptor, align="t", hh_off=h);
    }
}

$fa = $preview ? 10 : 5;
$fs = $preview ? 1 : 0.5;
knurled_knob();