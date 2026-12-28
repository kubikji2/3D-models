use<box-splitter.scad>

box_width = 275;
box_height = 207;
box_depth = 31;

strip_h = 30;
strip_clearance = 0.15;
strip_wt = 2.4;

groove_spacings = 10;
groove_minimal_offset = 4;

tube_sizes = [52, 62];

grooves_offset = 3;

/*
groove_tester(
    length=30,
    height=strip_h,
    wall_thickness=strip_wt,
    clearance=strip_clearance);
*/

/*
vertical_box_splitter(
    length=box_height,
    height=strip_h,
    end_offsets=grooves_offset,
    wall_thickness=strip_wt,
    tube_sizes=tube_sizes,
    clearance=strip_clearance);
*/

///*
horizontal_box_splitter(
    length=box_width,
    height=strip_h,
    minimal_end_offset=groove_minimal_offset,
    wall_thickness=strip_wt,
    groove_spacings=groove_spacings,
    clearance=strip_clearance,
    is_reinforced=false);
//*/

// short test tube
/*
short_vertical_splitter(
    tube_size=min(tube_sizes),
    height=strip_h,
    wall_thickness=strip_wt,
    end_offset = strip_wt/2,
    clearance=strip_clearance);
*/

/*
short_vertical_splitter(
    tube_size=max(tube_sizes),
    height=strip_h,
    wall_thickness=strip_wt,
    end_offset = strip_wt/2,
    clearance=strip_clearance);
*/