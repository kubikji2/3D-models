include<../../lib/solidpp/solidpp.scad>

function get_organizer_dimension(drawer_size, clearance, x_organizer_count, y_organizer_count) =
    [   (drawer_size.x - 2*(x_organizer_count+1)*clearance)/x_organizer_count,
        (drawer_size.y - 2*(y_organizer_count+1)*clearance)/y_organizer_count,
        drawer_size.z - 2*clearance
    ];


module drawer_organizer(x, y, z, wt, bt=undef, corner_rounding = 1,
    holder_h=0, holder_rounding=0, holder_transition=undef,
    label_h = 0, label_l = 0, label_z = 0, label_t = 1, label_wt = 1.2, label_stopper = 1.22)
{
    _bt = is_undef(bt) ? wt : bt;

    _xi = x - 2*wt;
    _yi = y - 2*wt;
    _zi = z - _bt;

    _rounding_i = (corner_rounding - wt > 0) ? corner_rounding - wt : 0;

    _has_holder = holder_h > 0;
    _holder_transition = is_undef(holder_transition) ? min(y, holder_h) : holder_transition; 

    _has_label = label_h > 0;


    difference()
    {
        cubepp([x,y,z], align="z", mod_list = [rounding(corner_rounding, where="z-edges")]);
        translate([0,0,z])
            cubepp([_xi,_yi,2*_zi], align="", mod_list = [rounding(_rounding_i, where="z-edges")]);

        if (_has_holder)
        {
            // transition
            translate([-_xi/2,0,z-holder_h])
                cubepp([2*x,2*y,z], align="xz", mod_list=[rounding(_holder_transition, where="y-edges")]);
            
            // rounding 
            translate([-_xi/2,0,z])
            difference()
            {
                cubepp([2*x,2*y,2*holder_h], align="");
                translate([-_xi/2,0,-holder_h])
                    cubepp([2*x,y,2*holder_h], align="", mod_list=[rounding(holder_rounding, where="x-edges")]);
            
            }
        }

    }

    // label
    if (_has_label)
        translate([-_xi/2+label_t/2,0,label_z])
            difference()
            {
                cubepp([label_t+2*label_wt, label_l + 2*label_wt, label_h+2*label_wt],align="", mod_list=[bevel(label_wt, where="all")]);
                translate([0,0,label_h/2])
                    cubepp([label_t, label_l, 2*label_h], align="");
                translate([0,0,label_h/2+label_stopper])
                    cubepp([label_t+label_wt, label_l-2*label_stopper, 2*label_h], align="x");
                translate([0,0,label_h/2])
                    cubepp([label_t+2*label_wt, label_l + 2*label_wt, 2*label_wt],align="z");
            }
            //coordinate_frame();



}
