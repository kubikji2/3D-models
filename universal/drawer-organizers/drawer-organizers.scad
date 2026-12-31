// drawer-organizers: boxes filling a drawer in a grid
// '-> parts/<name>.scad: include this file, call drawer_organizers_part("<name>")
// '-> variants/<variant>.scad: assignments overriding drawer-organizers-defaults.scad

include<drawer-organizers-defaults.scad>
use<../../lib/solidpp/solidpp.scad>

DO_PART = "box"; // ["box"]

drawer_organizers_part(DO_PART);

// one printable part, from the DO_ parameters (the defaults, overridden by the variant)
module drawer_organizers_part(part)
{
    $fa = DO_FA;
    $fs = DO_FS;

    box = do_box_size(DO_BOX, DO_DRAWER, DO_CLEARANCE, DO_COUNT);
    wt = __do_val(DO_WT, box);
    echo(str("[DO] box ", box, is_undef(DO_BOX) || len([for (v = DO_BOX) if (is_undef(v)) v]) > 0
             ? str(" (drawer ", DO_DRAWER, ", ", DO_COUNT[0], " x ", DO_COUNT[1], ")") : ""));
    assert(box.x > 2*wt && box.y > 2*wt && box.z > 0, str("[DO] the boxes are too small: ", box));

    if (part == "box")
        drawer_organizer(box.x, box.y, box.z, wt, __do_val(DO_BT, box), __do_val(DO_CORNER_ROUNDING, box),
                         __do_val(DO_HOLDER_H, box), __do_val(DO_HOLDER_ROUNDING, box),
                         __do_val(DO_HOLDER_TRANSITION, box),
                         __do_val(DO_LABEL_H, box), __do_val(DO_LABEL_L, box), __do_val(DO_LABEL_Z, box),
                         __do_val(DO_LABEL_T, box), __do_val(DO_LABEL_WT, box), __do_val(DO_LABEL_STOPPER, box));
    else
        assert(false, str("[DO] unknown part: ", part));
}

// the outer size of a box: the items of box that are set, the rest from partitioning the drawer
function do_box_size(box, drawer, clearance, count) =
    let(p = get_organizer_dimension(drawer, clearance, count[0], count[1]))
    [for (i = [0:2]) is_undef(box) || is_undef(box[i]) ? p[i] : box[i]];

// a parameter: a number, or a function of the outer size of the box
function __do_val(v, box) = is_function(v) ? v(box) : v;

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
