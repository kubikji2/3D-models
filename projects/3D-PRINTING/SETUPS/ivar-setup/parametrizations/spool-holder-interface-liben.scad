use<../spool-holder-interface.scad>


$fn = $preview?36:72;

interface = "none"; // ["none", "prusa", "ender"]

spool_holder_interface( ziptie_thickness = 1.5,
                        ziptie_width = 4,
                        ziptie_head = interface=="none" ? undef : 6.5,
                        wall_thickness = 4,
                        clearance = 0.2,
                        bolt_descriptor="M3x10",
                        bolt_standard="DIN84A",
                        nut_standard="DIN934",
                        spool_interface= interface=="none"?undef:interface,
                        interface_bolt_descriptor="M3x5",
                        interface_bolt_standard="DIN84A",
                        interface_nut_standard="DIN934");