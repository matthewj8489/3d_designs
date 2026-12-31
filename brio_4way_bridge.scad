// Brio-compatible Elevated 4-Way Turning Intersection Bridge
// All dimensions in mm

$fn = 64;

// --- Standard Brio Track Dimensions ---
track_width       = 40.0;
track_thickness   = 12.0;
groove_width      = 6.0;
groove_depth      = 3.0;
groove_spacing    = 26.0; // center-to-center (20 mm inner-to-inner)

// --- Connector (Female Puzzle Socket) Dimensions ---
socket_hole_d     = 13.0; // fits 11.5 mm Brio peg with print clearance
socket_neck_w     = 7.0;  // fits ~6 mm neck
socket_center_d   = 11.5; // distance from track end to hole center

// --- 4-Way Intersection Geometry ---
arm_half_len      = 105.0; // total footprint 210 x 210 mm
turn_radius       = 75.0;  // centerline radius of 90-degree turns
deck_fillet_r     = turn_radius - track_width / 2; // 55 mm

// --- Elevated Bridge & Legs ---
clearance_h       = 64.0;  // standard Brio bridge clearance under deck
leg_center_offset = 29.0;  // legs at (+/-29, +/-29), clear span = 44 mm
leg_size          = 14.0;  // 14 x 14 mm leg cross-section
arch_r            = leg_center_offset - leg_size / 2; // 22 mm arch radius
arch_crown_thick  = 2.0;   // solid collar above arch crown
arch_drop         = arch_r + arch_crown_thick; // 24 mm total arch height

// Derived Z levels
deck_bottom_z     = clearance_h;
deck_top_z        = clearance_h + track_thickness;

// 2D profile of a single female connector cutout centered at (0, 0) extending in +X
module female_socket_2d() {
    translate([-socket_center_d, 0])
        circle(d = socket_hole_d);
    translate([-socket_center_d / 2, 0])
        square([socket_center_d + 1, socket_neck_w], center = true);
}

// 2D profile of the bridge deck (cross + 4 flared turning corners)
module deck_2d() {
    difference() {
        union() {
            // Straight arms
            square([arm_half_len * 2, track_width], center = true);
            square([track_width, arm_half_len * 2], center = true);

            // Central flared square carved by the 4 corner fillets
            difference() {
                square([turn_radius * 2, turn_radius * 2], center = true);
                for (sx = [-1, 1], sy = [-1, 1]) {
                    translate([sx * turn_radius, sy * turn_radius])
                        circle(r = deck_fillet_r);
                }
            }
        }

        // Female sockets on all 4 ends
        for (ang = [0, 90, 180, 270]) {
            rotate([0, 0, ang])
                translate([arm_half_len, 0])
                    female_socket_2d();
        }
    }
}

// 2D profile of all wheel grooves (straight + 4 curved turns)
module grooves_2d() {
    g_off = groove_spacing / 2;

    // Straight grooves along X and Y
    for (s = [-1, 1]) {
        translate([0, s * g_off])
            square([arm_half_len * 2 + 2, groove_width], center = true);
        translate([s * g_off, 0])
            square([groove_width, arm_half_len * 2 + 2], center = true);
    }

    // 4 curved turning grooves (inner and outer wheel tracks per quadrant)
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * turn_radius, sy * turn_radius]) {
            intersection() {
                union() {
                    for (r_g = [turn_radius - g_off, turn_radius + g_off]) {
                        difference() {
                            circle(r = r_g + groove_width / 2);
                            circle(r = r_g - groove_width / 2);
                        }
                    }
                }
                translate([sx > 0 ? -(turn_radius + 20) : 0, sy > 0 ? -(turn_radius + 20) : 0])
                    square([turn_radius + 20, turn_radius + 20]);
            }
        }
    }
}

// Single arched span between two adjacent legs along X, placed at Y = leg_center_offset
module arch_beam() {
    span_w = arch_r * 2 + 2.0; // overlaps 1 mm into each leg
    h_total = arch_drop + 1.0; // overlaps 1 mm into deck_bottom_z
    translate([0, leg_center_offset, deck_bottom_z + 1.0 - h_total / 2])
        rotate([90, 0, 0])
            linear_extrude(height = leg_size, center = true)
                difference() {
                    square([span_w, h_total], center = true);
                    translate([0, -h_total / 2])
                        circle(r = arch_r);
                }
}

// 4 legs + 4 arches
module legs_and_arches() {
    // 4 vertical legs (1 mm overlap into deck_bottom_z)
    leg_h = deck_bottom_z + 1.0;
    for (sx = [-1, 1], sy = [-1, 1]) {
        translate([sx * leg_center_offset, sy * leg_center_offset, leg_h / 2])
            cube([leg_size, leg_size, leg_h], center = true);
    }

    // 4 arches connecting adjacent legs under the track deck
    for (ang = [0, 90, 180, 270]) {
        rotate([0, 0, ang])
            arch_beam();
    }
}

// Full assembly
union() {
    // Elevated track deck with grooves
    translate([0, 0, deck_bottom_z]) {
        difference() {
            linear_extrude(height = track_thickness)
                deck_2d();
            translate([0, 0, track_thickness - groove_depth])
                linear_extrude(height = groove_depth + 0.5)
                    grooves_2d();
        }
    }

    // 4 arched legs
    legs_and_arches();
}
