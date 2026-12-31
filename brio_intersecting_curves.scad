// Parametric Brio-Compatible Intersecting Double-Curve Track
// Two parallel tracks enter at the bottom; each splits and curves both left
// and right, forming two diverging double-track exits while the inner branches
// intersect in the middle.

/* [Connectors] */
// Connector type at the 2 bottom ends ("female" or "male")
bottom_connector = "female"; // ["female", "male"]

// Connector type at the 4 top ends ("male" or "female")
top_connector = "male"; // ["male", "female"]

/* [Track Geometry (mm)] */
track_width = 40.0;
track_height = 12.0;
groove_width = 6.2;
groove_depth = 3.0;
groove_spacing = 26.0; // Center-to-center distance between wheel grooves

pair_spacing = 48.0;   // Center-to-center distance between parallel tracks
inner_radius = 140.0;  // Inner curve radius (outer = inner_radius + pair_spacing)
curve_angle = 45.0;    // Curve sweep angle in degrees
lead_in = 20.0;        // Straight section length at bottom
lead_out = 20.0;       // Straight section length at top exits

/* [Connectors (Brio Standard)] */
male_head_d = 11.5;
male_neck_w = 6.0;
male_neck_center_dist = 11.2; // Distance from track end to center of male peg

female_hole_d = 13.0;
female_throat_w = 7.0;
female_hole_center_dist = 11.2; // Distance inward from track end to hole center

$fn = 48;
arc_steps = 48;

outer_radius = inner_radius + pair_spacing;
left_center_x = -(pair_spacing / 2 + inner_radius);

// ---------------------------------------------------------------------------
// 2D Primitives
// ---------------------------------------------------------------------------

module arc_2d(r, w, angle, ext = 0) {
    r_in = r - w / 2;
    r_out = r + w / 2;
    a0 = -ext;
    a1 = angle + ext;
    outer_pts = [
        for (i = [0 : arc_steps])
            let(a = a0 + (a1 - a0) * i / arc_steps)
            [r_out * cos(a), r_out * sin(a)]
    ];
    inner_pts = [
        for (i = [arc_steps : -1 : 0])
            let(a = a0 + (a1 - a0) * i / arc_steps)
            [r_in * cos(a), r_in * sin(a)]
    ];
    polygon(concat(outer_pts, inner_pts));
}

module male_connector_2d() {
    union() {
        translate([0, male_neck_center_dist])
            circle(d = male_head_d);
        translate([-male_neck_w / 2, -0.5])
            square([male_neck_w, male_neck_center_dist + 0.5]);
    }
}

module female_connector_2d() {
    union() {
        translate([0, female_hole_center_dist])
            circle(d = female_hole_d);
        translate([-female_throat_w / 2, -0.5])
            square([female_throat_w, female_hole_center_dist + 0.5]);
    }
}

module straight_base_2d(len) {
    translate([-track_width / 2, 0])
        square([track_width, len]);
}

module straight_grooves_2d(len) {
    for (s = [-1, 1]) {
        translate([s * groove_spacing / 2 - groove_width / 2, -0.2])
            square([groove_width, len + 0.4]);
    }
}

module curved_grooves_2d(radius, angle) {
    for (s = [-1, 1]) {
        arc_2d(radius + s * groove_spacing / 2, groove_width, angle, ext = 0.5);
    }
}

// ---------------------------------------------------------------------------
// Left-Curving Half in 2D (Mirrored for Right-Curving Half)
// ---------------------------------------------------------------------------

module left_pair_base_2d() {
    for (x_off = [-pair_spacing / 2, pair_spacing / 2]) {
        translate([x_off, -lead_in])
            straight_base_2d(lead_in + 0.2);
    }

    translate([left_center_x, 0]) {
        arc_2d(inner_radius, track_width, curve_angle);
        arc_2d(outer_radius, track_width, curve_angle);

        rotate(curve_angle) {
            for (r = [inner_radius, outer_radius]) {
                translate([r, -0.2])
                    straight_base_2d(lead_out + 0.2);
            }
        }
    }
}

module left_pair_grooves_2d() {
    for (x_off = [-pair_spacing / 2, pair_spacing / 2]) {
        translate([x_off, -lead_in])
            straight_grooves_2d(lead_in);
    }

    translate([left_center_x, 0]) {
        curved_grooves_2d(inner_radius, curve_angle);
        curved_grooves_2d(outer_radius, curve_angle);

        rotate(curve_angle) {
            for (r = [inner_radius, outer_radius]) {
                translate([r, 0])
                    straight_grooves_2d(lead_out);
            }
        }
    }
}

module all_connectors_add_2d() {
    if (bottom_connector == "male") {
        for (x_off = [-pair_spacing / 2, pair_spacing / 2]) {
            translate([x_off, -lead_in])
                rotate(180)
                    male_connector_2d();
        }
    }

    if (top_connector == "male") {
        translate([left_center_x, 0])
            rotate(curve_angle)
                for (r = [inner_radius, outer_radius]) {
                    translate([r, lead_out])
                        male_connector_2d();
                }

        mirror([1, 0])
            translate([left_center_x, 0])
                rotate(curve_angle)
                    for (r = [inner_radius, outer_radius]) {
                        translate([r, lead_out])
                            male_connector_2d();
                    }
    }
}

module all_connectors_cut_2d() {
    if (bottom_connector == "female") {
        for (x_off = [-pair_spacing / 2, pair_spacing / 2]) {
            translate([x_off, -lead_in])
                female_connector_2d();
        }
    }

    if (top_connector == "female") {
        translate([left_center_x, 0])
            rotate(curve_angle)
                for (r = [inner_radius, outer_radius]) {
                    translate([r, lead_out])
                        rotate(180)
                            female_connector_2d();
                }

        mirror([1, 0])
            translate([left_center_x, 0])
                rotate(curve_angle)
                    for (r = [inner_radius, outer_radius]) {
                        translate([r, lead_out])
                            rotate(180)
                                female_connector_2d();
                    }
    }
}

// ---------------------------------------------------------------------------
// 3D Assembly via Fast 2D Extrusion
// ---------------------------------------------------------------------------

module full_base_2d() {
    difference() {
        union() {
            left_pair_base_2d();
            mirror([1, 0]) left_pair_base_2d();
            all_connectors_add_2d();
        }
        all_connectors_cut_2d();
    }
}

module full_top_2d() {
    difference() {
        full_base_2d();
        left_pair_grooves_2d();
        mirror([1, 0]) left_pair_grooves_2d();
    }
}

module brio_intersecting_curves() {
    base_h = track_height - groove_depth;
    union() {
        linear_extrude(height = base_h, convexity = 10)
            full_base_2d();
        translate([0, 0, base_h - 0.01])
            linear_extrude(height = groove_depth + 0.01, convexity = 10)
                full_top_2d();
    }
}

brio_intersecting_curves();
