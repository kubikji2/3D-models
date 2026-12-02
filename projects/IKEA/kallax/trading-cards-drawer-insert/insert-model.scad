use<../../../../lib/solidpp/solidpp.scad>

include<insert-parameters.scad>


module wrinkle(
    wall_thickness,
    width,
    height,
    wrinkles_thickness = 0.8,
)
{
    r     = wall_thickness / 2;
    pitch = wall_thickness + wrinkles_thickness;
    dx    = pitch;
    dz    = pitch * sqrt(3) / 2;

    max_i = ceil((width / 2 + r) / dx);
    max_j = ceil((height / 2 + r) / dz);

    render(20)
    intersection() {
        // Slightly oversized in Y to avoid zero-thickness tangent artifacts at y = ±r
        cube([width, wall_thickness + 0.2, height], center = true);

        union() {
            for (j = [-max_j : max_j]) {
                z = j * dz;
                x_shift = (abs(j) % 2) * (dx / 2);

                for (i = [-max_i - 1 : max_i]) {
                    x = i * dx + x_shift;

                    if (abs(x) <= width / 2 + r && abs(z) <= height / 2 + r) {
                        translate([x, 0, z])
                            sphere(d = wall_thickness);
                    }
                }
            }
        }
    }
}


module tcdi_drawer_pair_housing(
    kallax_shelf_depth=KALLAX_SHELF_DEPTH,
    kallax_shelf_width=KALLAX_SHELF_WIDTH,
    kallax_shelf_height=KALLAX_SHELF_HEIGHT,
    housing_type = "back", // ["front", "front"]
    wall_thickness = 3,
    middle_height=undef
)
{

    // housing dimensions computations
    _WIDTH = kallax_shelf_width/2 - 2*tcdi_clearance; 
    // '-> half of the available space, minus clearance on both side
    _DEPTH = kallax_shelf_depth/2 - tcdi_clearance;
    // '-> half of the available space, minus clearance at the end 
    _HEIGHT = kallax_shelf_height/tcdi_row_count - 2*tcdi_clearance;
    // '-> third of the available space, minus clearance on both top and down 
    
    // inner dimensions
    _width = _WIDTH - 2*wall_thickness;
    _depth = _DEPTH - (housing_type == "front" ? 0 : wall_thickness);
    _height = _HEIGHT - 2*wall_thickness;

    _middle_hight = is_undef(middle_height) ? _height/2 : middle_height;

    echo(str("inner height: ",_height));
    echo(str("inner width ", (_width/2-wall_thickness-2*tcdi_clearance)));

    
    difference()
    {
        cubepp([_WIDTH, _DEPTH, _HEIGHT], align="");

        // inner holes
        difference()
        {
            translate([0,_DEPTH/2,0])
                cubepp([_width, 2*_depth, _height], align="");
            mirrorpp([0,0,1], true)
                translate([0,0,_height/2])
                    cubepp([wall_thickness,2*_depth,_middle_hight], align="Z");
        }

        // wrinkles
        translate([_width/2,0,0])
            coordinate_frame()
                wrinkle(wall_thickness=wall_thickness, height=_height, width=_depth);

    }

}

tcdi_drawer_pair_housing();