// Brio-Compatible Train Track with Merging Curve & Ramped Road Crossing
// Road shifted to cross both separated tracks; combined top section shortened.
// All dimensions in millimeters (mm)

$fn = 64;
eps = 0.05;

// --- Standard Brio Track Dimensions ---
track_w = 40.0;
track_h = 12.0;
groove_w = 6.2;       // 6mm nominal + 0.2mm print clearance
groove_depth = 3.2;   // 3mm nominal + 0.2mm clearance
groove_c2c = 26.0;    // 20mm inner gap + 6mm groove = 26mm center-to-center

// --- Connector Dimensions ---
male_peg_d = 11.4;    // 11.5mm nominal, 11.4mm for clean fit
male_neck_w = 6.4;
male_offset = 12.0;   // Center of peg past track end

female_hole_d = 15.8; // 15.5-16mm socket
female_neck_w = 8.2;  // Captures 11.4mm peg, clears 6.4mm neck
female_offset = 12.0; // Center of socket inward from track end

// --- Layout Geometry ---
straight_len = 175.0; // Shortened straight track: Y = 0 to Y = 175
curve_R = 202.0;      // Standard Brio large curve centerline radius
curve_angle = 45.0;   // Standard Brio 45-degree curve
y_tangent = 158.0;    // Curve merges tangentially at Y = 158 (17mm combined section at top)

// --- Road & Ramp Dimensions ---
road_y_center = 80.0; // Shifted down so road crosses both separated tracks (Y = 37 to 93)
road_w = 90.0;        // Width of road along Y
ramp_len = 60.0;      // Horizontal length of each ramp
ramp_tip_h = 0.8;     // Minimum thickness at ground tip for clean 3D printing
shoulder_left = 8.0;  // Flat shoulder left of straight track
shoulder_right = 8.0; // Flat shoulder right of curved track exit

// Derived X positions for road
road_x_left_flat = -track_w/2 - shoulder_left;  // -28
road_x_left_end  = road_x_left_flat - ramp_len; // -88

// Curve outer edge at bottom of road (Y = road_y_center - road_w/2 = 37)
y_road_bot = road_y_center - road_w/2;
theta_road_bot = asin((y_tangent - y_road_bot) / curve_R);
x_curve_road_bot = curve_R * (1 - cos(theta_road_bot)) + (track_w/2) * cos(theta_road_bot);

road_x_right_flat = x_curve_road_bot + shoulder_right; // ~64.3
road_x_right_end  = road_x_right_flat + ramp_len;      // ~124.3

// --- Modules ---

// Male connector extending in +Y from origin (0,0,0)
module male_connector() {
    linear_extrude(height = track_h) {
        union() {
            translate([-male_neck_w/2, -eps])
                square([male_neck_w, male_offset + eps]);
            translate([0, male_offset])
                circle(d = male_peg_d);
        }
    }
}

// Female connector cutout extending into +Y from origin (0,0,0)
module female_connector_cut() {
    translate([0, 0, -eps])
    linear_extrude(height = track_h + 2*eps) {
        union() {
            translate([-female_neck_w/2, -eps])
                square([female_neck_w, female_offset + eps]);
            translate([0, female_offset])
                circle(d = female_hole_d);
        }
    }
}

// Straight track solid body
module straight_track_body() {
    translate([-track_w/2, 0, 0])
        cube([track_w, straight_len, track_h]);
}

// Curved track solid body (sweeping from (0, y_tangent) down-right)
module curved_track_body() {
    translate([curve_R, y_tangent, 0])
    rotate([0, 0, 180])
    rotate_extrude(angle = curve_angle, $fn = 128) {
        translate([curve_R - track_w/2, 0])
            square([track_w, track_h]);
    }
}

// Road + Ramps solid body
module road_body() {
    translate([0, road_y_center - road_w/2, 0])
    rotate([90, 0, 0])
    translate([0, 0, -road_w])
    linear_extrude(height = road_w) {
        polygon(points = [
            [road_x_left_end, 0],
            [road_x_right_end, 0],
            [road_x_right_end, ramp_tip_h],
            [road_x_right_flat, track_h],
            [road_x_left_flat, track_h],
            [road_x_left_end, ramp_tip_h]
        ]);
    }
}

// Straight track rail grooves cutout
module straight_grooves_cut() {
    for (sx = [-1, 1]) {
        translate([sx * (groove_c2c/2) - groove_w/2, -eps, track_h - groove_depth])
            cube([groove_w, straight_len + 2*eps, groove_depth + eps]);
    }
}

// Curved track rail grooves cutout
module curved_grooves_cut() {
    translate([curve_R, y_tangent, 0])
    rotate([0, 0, 180])
    rotate([0, 0, -0.2]) // slight overlap past tangent for clean cut
    rotate_extrude(angle = curve_angle + 0.4, $fn = 128) {
        for (sx = [-1, 1]) {
            translate([curve_R + sx * (groove_c2c/2) - groove_w/2, track_h - groove_depth])
                square([groove_w, groove_depth + eps]);
        }
    }
}

// Subtle dashed road center lines on the ramps (avoiding tracks)
module road_markings_cut() {
    dash_len = 8.0;
    dash_gap = 6.0;
    dash_w = 2.5;
    dash_depth = 0.5;
    
    // Left side markings
    for (x = [road_x_left_end + 6 : dash_len + dash_gap : road_x_left_flat - 2]) {
        t1 = (x - road_x_left_end) / ramp_len;
        t2 = (x + dash_len - road_x_left_end) / ramp_len;
        z1 = ramp_tip_h + t1 * (track_h - ramp_tip_h);
        z2 = ramp_tip_h + t2 * (track_h - ramp_tip_h);
        
        hull() {
            translate([x, road_y_center - dash_w/2, z1 - dash_depth])
                cube([0.1, dash_w, dash_depth + 1]);
            translate([x + dash_len, road_y_center - dash_w/2, z2 - dash_depth])
                cube([0.1, dash_w, dash_depth + 1]);
        }
    }
    
    // Right side markings
    for (x = [road_x_right_flat + 2 : dash_len + dash_gap : road_x_right_end - 6 - dash_len]) {
        t1 = (road_x_right_end - x) / ramp_len;
        t2 = (road_x_right_end - (x + dash_len)) / ramp_len;
        z1 = ramp_tip_h + t1 * (track_h - ramp_tip_h);
        z2 = ramp_tip_h + t2 * (track_h - ramp_tip_h);
        
        hull() {
            translate([x, road_y_center - dash_w/2, z1 - dash_depth])
                cube([0.1, dash_w, dash_depth + 1]);
            translate([x + dash_len, road_y_center - dash_w/2, z2 - dash_depth])
                cube([0.1, dash_w, dash_depth + 1]);
        }
    }
}

// --- Final Assembly ---
difference() {
    union() {
        straight_track_body();
        curved_track_body();
        road_body();
        
        // Male connector at top of straight track
        translate([0, straight_len, 0])
            male_connector();
    }
    
    // Cut rail grooves across tracks and road
    straight_grooves_cut();
    curved_grooves_cut();
    
    // Female connector at bottom of straight track
    female_connector_cut();
    
    // Female connector at bottom-right end of curved track
    translate([
        curve_R * (1 - cos(curve_angle)),
        y_tangent - curve_R * sin(curve_angle),
        0
    ])
    rotate([0, 0, curve_angle])
        female_connector_cut();
        
    // Subtle road center-line dashes
    road_markings_cut();
}
