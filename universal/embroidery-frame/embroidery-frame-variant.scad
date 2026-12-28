// embroidery-frame: collects the parameters of a variant for the part files
// '-> make writes stl/<variant>/<part>.variant.scad, which includes variants/<variant>.scad and then the part
//     file; the variant file sets some of the EF_ variables below, the part file includes this file and passes
//     EF_VARIANT to embroidery_frame_part()
// '-> a part file opened on its own (no variant): all values are undef, so the defaults apply
// '-> the keys are the arguments of ef_layout(); a variant can set any of these variables

use<embroidery-frame.scad>

EF_VARIANT = [
    ["embroidery", is_undef(EF_EMBROIDERY) ? undef : EF_EMBROIDERY],
    ["offset", is_undef(EF_OFFSET) ? undef : EF_OFFSET],
    ["fabric_margin", is_undef(EF_FABRIC_MARGIN) ? undef : EF_FABRIC_MARGIN],
    ["fabric_t", is_undef(EF_FABRIC_T) ? undef : EF_FABRIC_T],
    ["spacer_t", is_undef(EF_SPACER_T) ? undef : EF_SPACER_T],
    ["plexi_t", is_undef(EF_PLEXI_T) ? undef : EF_PLEXI_T],
    ["plexi_overlap", is_undef(EF_PLEXI_OVERLAP) ? undef : EF_PLEXI_OVERLAP],
    ["border", is_undef(EF_BORDER) ? undef : EF_BORDER],
    ["tilt", is_undef(EF_TILT) ? undef : EF_TILT],
    ["keyholes", is_undef(EF_KEYHOLES) ? undef : EF_KEYHOLES]
];
