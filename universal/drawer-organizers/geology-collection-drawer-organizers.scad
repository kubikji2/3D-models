use<drawer-organizers.scad>


drawer_x = 255;
drawer_y = 388;
drawer_z = 45;
clearance = 0.2;

x_count = 3;
y_count = 6;

organizer_size = get_organizer_dimension(
    drawer_size=[drawer_x,drawer_y,drawer_z],
    clearance=clearance,
    x_organizer_count=x_count,
    y_organizer_count=y_count);


wt = 2.4;


$fa = 4;
$fs = 0.25;

drawer_organizer(
    x=organizer_size.x,
    y=organizer_size.y,
    z=organizer_size.z,
    wt=wt,
    corner_rounding=wt,
    holder_h=organizer_size.z/2,
    holder_rounding=organizer_size.z/4,
    holder_transition=organizer_size.z/4,
    label_h = organizer_size.z/4,
    label_l = 0.75*organizer_size.y,
    label_z = organizer_size.z/2 + organizer_size.z/8);
