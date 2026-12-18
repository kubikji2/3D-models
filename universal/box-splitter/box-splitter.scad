use<../../lib/solidpp/solidpp.scad>


function get_groove_positions(pos, groove_spacings, max_position) = 
    concat( [pos],
            [
                for (
                    el=[    for (dpos=groove_spacings)
                            if (pos + dpos < max_position)
                            get_groove_positions(pos+dpos, groove_spacings, max_position)
                        ]
                    )
                each el
            ]);

module groove(height, wall_thickness, clearance, is_on_side=false)
{

    difference()
    {
        cubepp([wall_thickness+2*clearance, wall_thickness, height], align="z");

        mirrorpp([1,0,0],true)
            translate([wall_thickness/6+clearance,0,0])
                cubepp( [wall_thickness, wall_thickness, 3*height],
                        align="x",
                        mod_list=[bevel(wall_thickness/3, where="z-edges")]);
    }


    translate([0,wall_thickness/6,0])
        cubepp( [wall_thickness, wall_thickness, 3*height],
                align="y",
                mod_list=[bevel(wall_thickness/3, where="z-edges")]);

    mirrorpp([0,1,0])
        translate([0,wall_thickness/6,0])
            cubepp( [wall_thickness, wall_thickness, 3*height],
                    align=str("y",(is_on_side ? "z" : "")),
                    mod_list=[bevel(wall_thickness/3, where="z-edges")]);


}


module groove_tester(length, height, wall_thickness, clearance)
{
    difference()
    {
        cubepp([length, wall_thickness, height], align="z");
        translate([0,0,height/2-clearance])
            groove(height=height, wall_thickness=wall_thickness, clearance=clearance);
        translate([length/2-wall_thickness,0,height/2-clearance])
            groove(height=height, wall_thickness=wall_thickness, clearance=clearance);
        translate([-length/2+wall_thickness/2,0,height/2-clearance])
            groove(height=height, wall_thickness=wall_thickness, clearance=clearance);
    
    }
}


module vertical_box_splitter(length, height, end_offsets, wall_thickness, tube_sizes, clearance)
{
    groove_spacings = [for (tube_size=tube_sizes) tube_size+wall_thickness];

    groove_poses = get_groove_positions(
                        pos = 0,
                        groove_spacings=groove_spacings,
                        max_position=length);
    
    max_groove_pos = max(groove_poses);

    groove_offset = (length-max_groove_pos)/2;

    difference()
    {
        cubepp([length, wall_thickness, height], align="xz");
        
        translate([0,0,height/2-clearance])
        for (x_off=groove_poses)
        {
            translate([groove_offset+x_off, 0,0])
                //coordinate_frame()
                groove(height=height, wall_thickness=wall_thickness, clearance=clearance);
            translate([groove_offset+max_groove_pos-x_off, 0,0])
                //coordinate_frame();
                groove(height=height, wall_thickness=wall_thickness, clearance=clearance);
            
        
        }
    }
}

module horizontal_box_splitter(
    length,
    height,
    minimal_end_offset,
    wall_thickness,
    groove_spacings,
    clearance,
    is_reinforced=true)
{
    
    usable_length = length - 2*minimal_end_offset; 
    end_offset = minimal_end_offset + (usable_length-floor(usable_length/groove_spacings)*groove_spacings)/2;
    echo(minimal_end_offset);
    echo(end_offset);

    difference()
    {
        cubepp([length, wall_thickness, height], align="xz");
        
        // inner holes
        translate([0,0,height/2-clearance])
        for (x_off=[groove_spacings:groove_spacings:usable_length-groove_spacings])
        {
            translate([end_offset+x_off,0,0])
                groove(height=height, wall_thickness=wall_thickness, clearance=clearance, is_on_side=is_reinforced);
        }

        // ending holes
        translate([0,0,height/2+clearance])
        rotate([180,0,0])
        {

            translate([length-end_offset,0,0])
                groove(height=height, wall_thickness=wall_thickness, clearance=clearance);
    
            translate([end_offset,0,0])
                groove(height=height, wall_thickness=wall_thickness, clearance=clearance);
        }
    }
}


module short_vertical_splitter(
    tube_size,
    height,
    wall_thickness,
    end_offset,
    clearance)
{
    length = tube_size + wall_thickness + 2*end_offset; 
    difference()
    {
        cubepp([length, wall_thickness, height], align="z");
        
        mirrorpp([1,0,0], true)
            translate([length/2-end_offset,0,height/2-clearance])
                groove(height=height, wall_thickness=wall_thickness, clearance=clearance);
        
    }
}
