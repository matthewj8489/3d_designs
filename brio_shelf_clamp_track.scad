// 10-inch (254 mm) Straight Brio-Compatible Train Track with Offset Bookshelf C-Clamp
//
// Dependencies:
//   - BOSL2 (https://github.com/BelfrySCAD/BOSL2)
//   - Track profile/connector dimensions match dotscad/trains tracklib.scad exactly
//     (inlined below using BOSL2 primitives to avoid tracklib.scad's missing dotscad/pie.scad warning)
//
// Printer target: QIDI Plus 5 (320 x 320 x 300 mm, 0.4 mm nozzle, PLA/PETG)
//
// Orientation (part = "assembly" / "track_clamp"):
//   - Track runs straight along X (0 .. track_length), centered on Y = 0, bottom at Z = 0, top at Z = 12.
//   - A sturdy horizontal cantilever arm extends from the bottom of the track toward -Y
//     (perpendicular to the track) so the track floats 50 mm horizontally away from the shelf edge.
//   - The C-clamp sits at the end of the arm (shelf edge at Y = -70 mm); its opening faces
//     horizontally toward -Y to slide onto a 1" thick horizontal bookshelf.
//   - Top of shelf sits at Z = 0, flush with the bottom of the track.
//   - For printing, use part = "print_layout" (body upside-down with both the track top and upper
//     clamp jaw flat on Z = 0 for vertical crisp threads and minimal support; thumbscrew beside it).

include <BOSL2/std.scad>
include <BOSL2/threading.scad>

/* [Render Selection] */
// "assembly" | "track_clamp" | "screw" | "print_layout"
part = "assembly";

/* [Track Parameters — matching dotscad/trains tracklib.scad] */
track_length     = 254;      // 10 inches exact (standard xlarge wooden track length)
end_a            = "female"; // Connector at X = 0: "female", "male", or "none"
end_b            = "male";   // Connector at X = track_length: "female", "male", or "none"
track_w          = 40;       // wood_width()
track_h          = 12;       // wood_height()
well_h           = 9;        // wood_well_height() (3 mm groove depth)
well_w           = 5.7;      // wood_well_width()
well_spacing     = 19.25;    // wood_well_spacing() (inner distance between grooves)
plug_r           = 6;        // wood_plug_radius()
plug_neck_len    = 12;       // wood_plug_neck_length()
plug_neck_w      = 6;        // male plug neck width
cutout_clearance = 0.3;      // female socket radial clearance (matches tracklib.scad)
cutout_neck_w    = 7.5;      // female neck slot width
track_bevel      = 1.0;      // tracklib bevel_width

/* [Shelf, Offset Arm & Clamp Parameters] */
clamp_offset        = 50;    // Clear horizontal distance from track edge (-Y) to shelf edge
shelf_thickness     = 25.4;  // Target shelf thickness (1 inch = 25.4 mm)
jaw_clearance       = 3.6;   // Extra opening above nominal shelf thickness (total gap = 29 mm)
clamp_width         = 40;    // Width of arm & clamp body along track (X)
arm_thickness       = 12;    // Thickness of horizontal offset arm (Z, below track bottom)
arm_gusset_y        = 18;    // Gusset length back toward track from spine outer face
arm_gusset_z        = 14;    // Gusset drop height along spine below arm
spine_thickness     = 12;    // Thickness of vertical clamp spine (Y)
jaw_depth           = 36;    // Shelf engagement depth from inner spine face (-Y)
upper_jaw_thickness = 12;    // Upper jaw thickness (12 mm => flush with track top for flat upside-down print)
lower_jaw_thickness = 12;    // Lower jaw thickness holding the threads (Z)
corner_radius       = 4;     // Outer rounding radius on C-clamp corners
stress_relief_r     = 1.0;   // Inner corner undercut radius (reduces stress + fits square shelf)
side_gusset_length  = 18;    // Under-track bracing rib length along ±X

/* [Thumbscrew Parameters] */
screw_d           = 16;      // Nominal major diameter of trapezoidal screw
screw_pitch       = 3.5;     // Coarse printable pitch
screw_flank_angle = 45;      // 45° flanks => support-free overhangs
screw_depth       = 1.3;     // Thread depth (gives ~0.45 mm flat crest at 3.5 mm pitch)
screw_shaft_len   = 28;      // Threaded shaft length (grips ~0.5" to ~1.06" shelves)
screw_tip_h       = 2.0;     // Smooth flat pressure pad height at top of shaft
screw_tip_d       = 12.5;    // Slightly smaller than internal minor dia so screw feeds from below
knob_d            = 32;      // Thumbscrew knob outer diameter
knob_h            = 11;      // Thumbscrew knob height
knob_flutes       = 16;      // Number of grip flutes around the knob
knob_flute_d      = 5.2;     // Diameter of flute cutout cylinders

/* [Clearances & Quality] */
$slop = 0.15;                // BOSL2 internal thread clearance (4*$slop = 0.60 mm dia / 0.30 per side)
$fn   = 48;

/* [Derived Dimensions] */
well_center_y = (well_spacing + well_w) / 2;              // ±12.475 mm
track_inner_y = -track_w / 2;                             // -20 mm
track_outer_y =  track_w / 2;                             // +20 mm
shelf_edge_y  = track_inner_y - clamp_offset;             // -70 mm (exact 50 mm clear gap)
spine_inner_y = shelf_edge_y;                             // -70 mm
spine_outer_y = spine_inner_y + spine_thickness;          // -58 mm
jaw_tip_y     = spine_inner_y - jaw_depth;                // -106 mm
jaw_gap       = shelf_thickness + jaw_clearance;          // 29.0 mm
upper_jaw_top = upper_jaw_thickness;                      // +12 mm (flush with track top)
lower_jaw_top = -jaw_gap;                                 // -29 mm
lower_jaw_bot = lower_jaw_top - lower_jaw_thickness;      // -41 mm
arm_bot       = -arm_thickness;                           // -12 mm
arm_end_y     = track_outer_y - track_bevel;              // +19 mm (stays inside track bottom bevel)
clamp_cx      = track_length / 2;                         // 127 mm
screw_y       = (spine_inner_y + jaw_tip_y) / 2;          // -88 mm (centered in throat)

// Thumbscrew tip position in assembly view (clamping a nominal 1" shelf)
assembly_tip_z = -shelf_thickness;

/* ******************************************************************************
 * Main Output Switch
 * ****************************************************************************** */
if (part == "assembly") {
    track_with_clamp();
    color([0.92, 0.45, 0.20])
        translate([clamp_cx, screw_y, assembly_tip_z - screw_tip_h - screw_shaft_len - knob_h])
            thumbscrew();
} else if (part == "track_clamp") {
    track_with_clamp();
} else if (part == "screw") {
    thumbscrew();
} else if (part == "print_layout") {
    // Flip upside-down so track top AND upper clamp jaw lie flat on Z = 0
    // (vertical threaded bore, minimal build-plate support under lower jaw & arm)
    translate([0, 0, max(track_h, upper_jaw_top)])
        rotate([180, 0, 0])
            track_with_clamp();
    // Place thumbscrew flat on its knob base beside the track
    translate([clamp_cx, -track_w / 2 - knob_d / 2 - 12, 0])
        thumbscrew();
} else {
    echo(str("Unknown part selection: ", part));
}

/* ******************************************************************************
 * Brio Wooden Track Modules (exact tracklib.scad dimensions)
 * ****************************************************************************** */

// Male connector plug extending along +X from X = 0
module brio_male_plug() {
    union() {
        translate([-1.0, 0, track_h / 2])
            cuboid([plug_neck_len + 1.0, plug_neck_w, track_h],
                   chamfer = track_bevel, edges = [TOP+FRONT, TOP+BACK, BOT+FRONT, BOT+BACK],
                   anchor = LEFT);
        translate([plug_neck_len, 0, 0])
            cyl(r = plug_r, h = track_h, chamfer = track_bevel, anchor = BOT);
    }
}

// Female connector cutout extending along +X into track from X = 0
module brio_female_cutout() {
    ov = 0.2;
    cr = plug_r + cutout_clearance;
    union() {
        translate([-ov, 0, track_h / 2])
            cuboid([plug_neck_len + ov, cutout_neck_w, track_h + 2 * ov], anchor = LEFT);
        for (sy = [-1, 1], sz = [0, 1]) {
            translate([plug_neck_len / 2, sy * cutout_neck_w / 2, sz * track_h])
                rotate([45, 0, 0])
                    cuboid([plug_neck_len + 2 * ov, track_bevel * sqrt(2), track_bevel * sqrt(2)],
                           anchor = CENTER);
        }
        translate([plug_neck_len, 0, -ov])
            cyl(r = cr, h = track_h + 2 * ov, anchor = BOT);
        translate([plug_neck_len, 0, track_h - track_bevel])
            cyl(r1 = cr, r2 = cr + track_bevel + ov, h = track_bevel + ov, anchor = BOT);
        translate([plug_neck_len, 0, -ov])
            cyl(r1 = cr + track_bevel + ov, r2 = cr, h = track_bevel + ov, anchor = BOT);
    }
}

// Wheel grooves subtracted from the top face of the track
module brio_wheel_grooves() {
    ov = 0.2;
    groove_d = track_h - well_h;
    for (sy = [-1, 1]) {
        yc = sy * well_center_y;
        translate([-ov, yc, well_h])
            cuboid([track_length + 2 * ov, well_w, groove_d + ov], anchor = BOT+LEFT);
        for (ey = [-1, 1]) {
            translate([track_length / 2, yc + ey * well_w / 2, track_h])
                rotate([45, 0, 0])
                    cuboid([track_length + 2 * ov, track_bevel * sqrt(2), track_bevel * sqrt(2)],
                           anchor = CENTER);
        }
        for (ex = [0, track_length], ey = [-1, 1]) {
            translate([ex, yc + ey * well_w / 2, well_h + groove_d / 2])
                rotate([0, 0, 45])
                    cuboid([track_bevel * sqrt(2), track_bevel * sqrt(2), groove_d + 2 * ov],
                           anchor = CENTER);
        }
    }
}

// Standard straight wooden track centered on Y = 0, running along X = [0, track_length]
module brio_straight_track() {
    difference() {
        union() {
            translate([0, 0, track_h / 2])
                cuboid([track_length, track_w, track_h], chamfer = track_bevel, anchor = LEFT);
            if (end_a == "male") {
                rotate([0, 0, 180]) brio_male_plug();
            }
            if (end_b == "male") {
                translate([track_length, 0, 0]) brio_male_plug();
            }
        }
        if (end_a == "female") {
            brio_female_cutout();
        }
        if (end_b == "female") {
            translate([track_length, 0, 0]) rotate([0, 0, 180]) brio_female_cutout();
        }
        brio_wheel_grooves();
    }
}

/* ******************************************************************************
 * Offset Cantilever Arm, Bookshelf C-Clamp & Thumbscrew Modules
 * ****************************************************************************** */

// 2D side profile of the offset arm + C-clamp (in local XY: X maps to world Y, Y maps to world Z)
// BOSL2 rect rounding corner order: [X+Y+, X-Y+, X-Y-, X+Y-]
module clamp_profile_2d() {
    upper_overlap = 0.5;
    union() {
        // Horizontal cantilever arm under track extending to clamp spine
        translate([spine_inner_y + 0.5, arm_bot])
            rect([arm_end_y - (spine_inner_y + 0.5), arm_thickness + upper_overlap],
                 anchor = BOT+LEFT);

        // Triangular gusset stiffening arm-to-spine junction (stays completely clear of shelf)
        polygon([
            [spine_outer_y - 0.5, arm_bot + 0.5],
            [spine_outer_y + arm_gusset_y, arm_bot + 0.5],
            [spine_outer_y - 0.5, arm_bot - arm_gusset_z]
        ]);

        // Vertical spine at shelf edge
        translate([spine_inner_y, lower_jaw_bot])
            rect([spine_thickness, upper_jaw_top - lower_jaw_bot],
                 rounding = [corner_radius, 0, 0, corner_radius],
                 anchor = BOT+LEFT);

        // Upper jaw extending over the top of the shelf (top flush with track top at Z = +12)
        translate([jaw_tip_y, 0])
            rect([spine_outer_y - jaw_tip_y, upper_jaw_thickness],
                 rounding = [corner_radius, corner_radius, corner_radius, 0],
                 anchor = BOT+LEFT);

        // Lower jaw extending under the bottom of the shelf
        translate([jaw_tip_y, lower_jaw_bot])
            rect([spine_outer_y - jaw_tip_y, lower_jaw_thickness],
                 rounding = [0, corner_radius, corner_radius, corner_radius],
                 anchor = BOT+LEFT);
    }
}

// Triangular bracing ribs along ±X beneath the track (spreads cantilever twist load along track)
module under_track_side_gusset(side = 1) {
    span_y = arm_end_y - (track_inner_y + track_bevel);
    pts = [
        [0, 0.5],
        [side * side_gusset_length, 0.5],
        [0, arm_bot]
    ];
    translate([clamp_cx + side * (clamp_width / 2 - 0.1), arm_end_y, 0])
        rotate([90, 0, 0])
            linear_extrude(height = span_y)
                polygon(pts);
}

// C-clamp + 50 mm offset arm with internal trapezoidal threads and inner-corner stress reliefs
module shelf_clamp() {
    difference() {
        union() {
            // Extrude offset arm + C-clamp profile along X centered on track midpoint
            translate([clamp_cx - clamp_width / 2, 0, 0])
                rotate([90, 0, 90])
                    linear_extrude(height = clamp_width, convexity = 10)
                        clamp_profile_2d();

            // Side stiffening ribs under the track
            under_track_side_gusset(1);
            under_track_side_gusset(-1);
        }

        // Stress-relief undercuts at inner 90° corners so a square shelf seats flush against the spine
        for (rz = [0, lower_jaw_top]) {
            translate([clamp_cx, spine_inner_y, rz])
                rotate([0, 90, 0])
                    cylinder(h = clamp_width + 1, r = stress_relief_r, center = true);
        }

        // Internal trapezoidal threaded hole through lower jaw
        translate([clamp_cx, screw_y, lower_jaw_bot - 0.5])
            trapezoidal_threaded_rod(
                d = screw_d,
                l = lower_jaw_thickness + 1.0,
                pitch = screw_pitch,
                flank_angle = screw_flank_angle,
                thread_depth = screw_depth,
                internal = true,
                bevel1 = true,
                bevel2 = true,
                anchor = BOT
            );
    }
}

// Complete track + offset arm + clamp solid
module track_with_clamp() {
    union() {
        brio_straight_track();
        shelf_clamp();
    }
}

// Printable thumbscrew with fluted knob and smooth flat pressure pad (base at Z = 0)
module thumbscrew() {
    union() {
        // Fluted knob with chamfered bottom & top edges
        difference() {
            cyl(d = knob_d, h = knob_h, chamfer1 = 0.8, chamfer2 = 1.0, anchor = BOT);
            for (i = [0 : knob_flutes - 1]) {
                rotate([0, 0, i * 360 / knob_flutes])
                    translate([knob_d / 2 + knob_flute_d * 0.22, 0, -0.5])
                        cyl(d = knob_flute_d, h = knob_h + 1, anchor = BOT);
            }
        }

        // Short reinforced neck collar between knob and threads
        translate([0, 0, knob_h - 0.2])
            cyl(d = screw_d - 2 * screw_depth + 0.6, h = 1.2, chamfer2 = 0.3, anchor = BOT);

        // Trapezoidal threaded shaft
        translate([0, 0, knob_h])
            trapezoidal_threaded_rod(
                d = screw_d,
                l = screw_shaft_len,
                pitch = screw_pitch,
                flank_angle = screw_flank_angle,
                thread_depth = screw_depth,
                bevel1 = false,
                bevel2 = true,
                anchor = BOT
            );

        // Smooth flat pressure tip (passes through threaded bore when inserted from below)
        translate([0, 0, knob_h + screw_shaft_len - 0.3])
            cyl(d = screw_tip_d, h = screw_tip_h + 0.3, chamfer2 = 0.6, anchor = BOT);
    }
}
