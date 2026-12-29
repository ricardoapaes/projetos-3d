// =========================================================
// Minimalist Boy Angel Baptism Keepsake / Ornament
// MakerWorld Parametric Model Maker Ready (Self-Contained)
// =========================================================

/* [Personalization] */
// Name displayed inside the ribbon banner
child_name = "Name";

// Date or short subtitle below the banner (leave empty to hide)
event_date = "01/01/2026";

// Font for the name (MakerWorld server-safe fonts)
name_font = "Liberation Sans:style=Bold"; // [Liberation Sans:style=Bold, DejaVu Sans:style=Bold, Liberation Serif:style=Bold, DejaVu Serif:style=Bold, Liberation Mono:style=Bold]

// Font for the date
date_font = "Liberation Sans:style=Bold"; // [Liberation Sans:style=Bold, DejaVu Sans:style=Bold, Liberation Serif:style=Bold, DejaVu Serif:style=Bold, Liberation Mono:style=Bold]

/* [Text Adjustment] */
// Name font size (mm)
name_size = 7.4; // [4.5:0.1:10.5]

// Name character spacing along the banner curve
name_spacing = 5.0; // [3.2:0.1:7.0]

// Vertical offset for the name (mm)
name_y_offset = 0.0; // [-3.0:0.2:3.0]

// Connect all name letters with a thin support bar at the base
name_support_bar = true;

// Date font size (mm)
date_size = 4.5; // [3.0:0.1:6.5]

// Date character spacing along the lower curve
date_spacing = 3.2; // [2.2:0.1:4.8]

// Vertical offset for the date (mm)
date_y_offset = 0.0; // [-2.5:0.2:2.5]

// Connect all date digits with a support bar to prevent loose parts
date_support_bar = true;

/* [Dimensions & Print Settings] */
// Outer medallion diameter (mm)
medallion_diameter = 75.0; // [55.0:1.0:110.0]

// Total part thickness in Z (mm)
thickness_z = 3.4; // [2.0:0.2:6.0]

// Line width for inner outlines (mm) - 2.0 mm = 5 perimeters with 0.4 mm nozzle
line_thickness = 2.0; // [1.6:0.1:2.8]

// Include top hanging loop
include_hanging_loop = true;

// Hanging loop hole diameter (mm)
loop_hole_diameter = 4.6; // [2.5:0.2:7.0]

// Curve smoothness
$fn = 48; // [32:Low (Fast), 48:Medium, 64:High]

// =========================================================
// Internal Scaling & Math Helpers
// =========================================================

base_diameter = 76.0;
scale_xy      = medallion_diameter / base_diameter;

r_ext         = base_diameter / 2; // 38.0 mm in base coordinates
ring_width    = 3.5;
r_int         = r_ext - ring_width;  // 34.5 mm

function chaikin_step(pts) =
    concat(
        [pts[0]],
        [for (i = [0 : len(pts) - 2])
            each [
                0.75 * pts[i] + 0.25 * pts[i + 1],
                0.25 * pts[i] + 0.75 * pts[i + 1]
            ]
        ],
        [pts[len(pts) - 1]]
    );

function chaikin(pts, n = 2) =
    n <= 0 ? pts : chaikin(chaikin_step(pts), n - 1);

module stroke(pts, w = line_thickness) {
    if (len(pts) >= 2) {
        for (i = [0 : len(pts) - 2]) {
            hull() {
                translate(pts[i])     circle(d = w);
                translate(pts[i + 1]) circle(d = w);
            }
        }
    }
}

module smooth_curve(pts, w = line_thickness, subdiv = 2) {
    stroke(chaikin(pts, subdiv), w);
}

// Banner curves matching the lower ring
function y_banner_bot(x) = -29.2 + 0.0155 * x * x;
function y_banner_top(x) = -18.6 + 0.0155 * x * x;
function ang_banner(x)   = atan(2 * 0.0155 * x);

// Proportional character width weights for curved text
function char_weight(c) =
    (c == "/" || c == "." || c == "-" || c == "i" || c == "l" || c == "I" || c == "1") ? 0.68 :
    (c == "m" || c == "w" || c == "M" || c == "W") ? 1.25 : 1.0;

function char_x_positions(s, sp, i = 0, acc = 0) =
    i >= len(s) ? [] :
    let(w = char_weight(s[i]) * sp)
    concat([acc + w / 2], char_x_positions(s, sp, i + 1, acc + w));

module curved_text_2d(s, sz, fnt, y_base, curv, sp, y_off = 0, v_align = "center") {
    if (len(s) > 0) {
        pos     = char_x_positions(s, sp);
        total_w = pos[len(s) - 1] + char_weight(s[len(s) - 1]) * sp / 2;

        for (i = [0 : len(s) - 1]) {
            x   = pos[i] - total_w / 2;
            y   = y_base + curv * x * x + y_off;
            ang = atan(2 * curv * x);

            translate([x, y])
                rotate(ang)
                    text(
                        s[i],
                        size   = sz,
                        font   = fnt,
                        halign = "center",
                        valign = v_align
                    );
        }
    }
}

module support_arc_2d(half_w, y_base, curv, w = 1.2) {
    pts = [for (x = [-half_w : 1.0 : half_w]) [x, y_base + curv * x * x]];
    stroke(pts, w);
}

// =========================================================
// Angel Medallion 2D Geometry
// =========================================================

module outer_ring_and_loop_2d() {
    r_hole = (loop_hole_diameter / scale_xy) / 2;
    r_loop = r_hole + 2.7;

    difference() {
        union() {
            circle(r = r_ext);
            if (include_hanging_loop) {
                translate([0, r_ext + r_loop - 2.3]) circle(r = r_loop);
            }
        }
        circle(r = r_int);
        if (include_hanging_loop) {
            translate([0, r_ext + r_loop - 2.3]) circle(r = r_hole);
        }
    }
}

module head_and_hair_2d() {
    // Lower face contour (cheeks and chin)
    smooth_curve([
        [-11.0, 16.8], [-11.0, 12.2], [-8.5, 8.2],
        [-3.8,   6.4], [  0.0,  6.1], [ 3.8, 6.4],
        [ 8.5,   8.2], [ 11.0, 12.2], [11.0, 16.8]
    ], w = line_thickness);

    // Ears
    for (s = [-1, 1]) {
        scale([s, 1])
            smooth_curve([
                [11.0, 17.5], [13.5, 17.4], [14.2, 15.0],
                [13.2, 12.9], [10.8, 12.8]
            ], w = line_thickness - 0.1);
    }

    // Boy bangs (4 clean locks)
    stroke([
        [-11.0, 16.8], [-8.2, 21.8], [-6.8, 18.2],
        [-2.2,  23.5], [-1.5, 18.8], [ 3.5, 23.6],
        [ 3.8,  18.8], [ 8.5, 22.0], [11.0, 16.8]
    ], w = line_thickness - 0.1);

    // Left hair side with tousled lock
    smooth_curve([[-11.0, 16.8], [-12.8, 20.5], [-13.0, 23.2]], w = line_thickness);
    stroke([[-13.0, 23.2], [-15.0, 24.4], [-12.5, 26.2]], w = line_thickness);

    // Top and right hair outline anchored to upper ring
    smooth_curve([
        [-12.5, 26.2], [-10.0, 31.5], [-4.5, 34.8],
        [  1.5, 35.0], [  7.5, 32.5], [12.0, 29.0],
        [ 13.2, 24.5], [ 12.6, 20.2], [11.0, 16.8]
    ], w = line_thickness);
}

module wings_2d() {
    for (s = [-1, 1]) {
        scale([s, 1]) {
            // Upper wing edge connecting shoulder to outer ring
            smooth_curve([
                [8.8, 4.8], [16.5, 8.4], [25.0, 12.8], [32.4, 15.2]
            ], w = line_thickness);

            // Feather 1 (top)
            smooth_curve([
                [32.4, 15.2], [33.2, 11.2], [29.8, 7.6], [22.2, 6.8]
            ], w = line_thickness);

            // Feather 2 (middle)
            smooth_curve([
                [22.2, 6.8], [28.6, 5.4], [29.2, 1.8], [26.0, -0.8], [19.8, -0.8]
            ], w = line_thickness);

            // Feather 3 (bottom, reconnecting to tunic)
            smooth_curve([
                [19.8, -0.8], [24.8, -2.2], [24.6, -6.0], [20.2, -8.0], [13.2, -7.8]
            ], w = line_thickness);
        }
    }
}

module body_hands_cross_2d() {
    // Collar below chin
    smooth_curve([[-4.2, 6.5], [-2.0, 4.6], [0.0, 4.2], [2.0, 4.6], [4.2, 6.5]],
                 w = line_thickness - 0.1);

    // Shoulders, tunic and sleeve folds
    for (s = [-1, 1]) {
        scale([s, 1]) {
            smooth_curve([
                [4.2, 6.5], [9.5, 4.2], [13.2, -1.5], [14.0, -8.5], [13.8, -16.0]
            ], w = line_thickness);

            stroke([[8.2, -0.8], [8.2, -5.5]], w = line_thickness - 0.2);
            smooth_curve([[13.6, -7.8], [8.5, -5.5], [3.9, -5.2]], w = line_thickness - 0.2);
        }
    }

    // Praying hands in center
    stroke([[0.0, 2.2], [0.0, -8.5]], w = line_thickness - 0.1);
    for (s = [-1, 1]) {
        scale([s, 1])
            smooth_curve([
                [0.0, 2.2], [2.6, -0.8], [4.2, -5.0], [3.5, -8.2], [0.0, -8.5]
            ], w = line_thickness - 0.1);
    }

    // Small cross connecting hands to banner top
    stroke([[ 0.0, -8.5], [0.0, -18.8]], w = line_thickness - 0.1);
    stroke([[-3.8, -13.1], [3.8, -13.1]], w = line_thickness - 0.1);
}

module ribbon_banner_2d() {
    // Curved top and bottom borders
    stroke([for (x = [-20.5 : 1.0 : 20.5]) [x, y_banner_top(x)]], w = line_thickness);
    stroke([for (x = [-20.5 : 1.0 : 20.5]) [x, y_banner_bot(x)]], w = line_thickness);

    // Side folds and forked ribbon tails anchored to the outer ring
    for (s = [-1, 1]) {
        scale([s, 1]) {
            stroke([[20.5, y_banner_top(20.5)], [20.5, y_banner_bot(20.5)]], w = line_thickness);
            stroke([
                [20.5, y_banner_top(20.5)],
                [34.2, -10.2],
                [26.8, -16.2],
                [30.0, -21.0],
                [20.5, y_banner_bot(20.5)]
            ], w = line_thickness);
        }
    }
}

module banner_texts_2d() {
    // Name inside the ribbon banner
    curved_text_2d(
        s       = child_name,
        sz      = name_size,
        fnt     = name_font,
        y_base  = -28.6,
        curv    = 0.0155,
        sp      = name_spacing,
        y_off   = name_y_offset,
        v_align = "bottom"
    );

    if (name_support_bar && len(child_name) > 0) {
        half_w = min(19.0, (len(child_name) * name_spacing) / 2);
        support_arc_2d(half_w, -28.4 + name_y_offset, 0.0155, w = 1.2);
    }

    // Date curved between banner and bottom ring
    if (len(event_date) > 0) {
        curved_text_2d(
            s       = event_date,
            sz      = date_size,
            fnt     = date_font,
            y_base  = -31.8,
            curv    = 0.0155,
            sp      = date_spacing,
            y_off   = date_y_offset,
            v_align = "center"
        );

        if (date_support_bar) {
            half_w = min(21.5, (len(event_date) * date_spacing) / 2);
            support_arc_2d(half_w, -33.2 + date_y_offset, 0.0155, w = 1.15);
        }
    }
}

// =========================================================
// Final 3D Assembly
// =========================================================

module baptism_medallion_3d() {
    linear_extrude(height = thickness_z)
        scale([scale_xy, scale_xy]) {
            outer_ring_and_loop_2d();

            intersection() {
                circle(r = r_ext - 0.3);
                union() {
                    head_and_hair_2d();
                    wings_2d();
                    body_hands_cross_2d();
                    ribbon_banner_2d();
                    banner_texts_2d();
                }
            }
        }
}

baptism_medallion_3d();