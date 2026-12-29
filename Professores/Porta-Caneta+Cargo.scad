// ==========================================
// Customizable 3D Name Organizer (Embedded Letter Edition - 1.5mm)
// Fixed 55mm Width Edition | Anti-Swelling Body Clearance & Lift Controls
// ==========================================

/* [Text Settings] */
// Top line of text
line1 = "Alessandra";

// Bottom line of text (Set to "" for single-line organizer)
line2 = "";

// Choose which part to view/export
part = "text"; // [all:Complete Assembly, body:Main Organizer Body (Recessed), text:Inlay Text Inserts]

/* [Subtitle / Cargo Settings] */
// Texto do cargo no espaço extra inferior (deixe "" para desativar)
subtitle_text = "Professora";

// Tamanho da fonte do cargo (mm)
subtitle_size = 10;

// Fonte do cargo (pode usar a mesma ou uma mais limpa, ex: "Arial:style=Bold")
subtitle_font = "Chewy:style=Regular";

// Ajuste fino vertical do cargo (mm) - positivo sobe, negativo desce
subtitle_y_offset = 0;

/* [Font & Typography] */
// Font name (Check OpenSCAD > Help > Font List for available system fonts)
font_name = "Chewy:style=Regular"; 

// Height of Line 1 text (mm) - 54mm yields ~186mm length for 5-letter names
text_size = 20;

// Height of Line 2 text (mm) - Set to 0 to match Line 1 size automatically
text_size_line2 = 0;

// Vertical distance between line baselines (multiplier of text size)
line_spacing = 1.25;

/* [Auto Lift & Base Settings] */
// Auto-lift the name so tails (g, j, y, p, q) clear the base
auto_lift = true;

// Extra gap under the letters, in mm. Negative lowers the white base.
lift_extra = 0.0;

// Manual name lift if auto-lift is off, in mm.
manual_lift = 12.0;

/* [Anti-Swelling Tolerance / Fit Settings] */
// Clearance gap added ONLY to the body recessed pockets (mm) to compensate for FDM plastic swelling.
// Increase to 0.25 or 0.30 if your printer has heavy elephant's foot or over-extrusion.
body_pocket_clearance = 0.20;

/* [Signature Settings] */
// Text to appear on the back wall
signature_text = "Escola Cidade Nova";

// Font size for the back signature text (5mm = 0.5cm)
signature_size = 8;

// Depth of the embedded/carved signature into the exterior back wall (mm)
signature_carve_depth = 1.5;

// Vertical manual adjustments if needed (mm)
signature_y_offset = 0;

/* [Cloud Outline Settings] */
// Outer border / wall padding around the text cloud (mm)
padding = 10;

// Cloud puffiness radius for bridging letter gaps with smooth curves (mm)
cloud_radius = 12;

/* [Dimensions] */
// Altura extra adicionada à caixa (mm) - 35mm eleva a altura total para ~90mm (9cm)
extra_height = 30;

// Exact Front-to-Back Width of the organizer box (mm) - GUARANTEED FIXED AT 55MM
box_depth = 55;

// Thickness of the outer walls and bottom (mm)
wall_thickness = 2.5;

// Depth of embedded/recessed letters (1.5 mm)
text_embed_depth = 1.5;

/* [Dividers] */
// Number of inner dividers
num_dividers = 3;

// Distance between each divider (mm)
divider_spacing = 35;

// Thickness of the dividers (mm)
divider_thickness = 1.5;

/* [Advanced / Fine Tuning] */
// Amount to trim off the bottom curves to create a stable flat base (mm)
flat_base_trim = 3;

// Colors (for OpenSCAD preview)
body_color = "white";
text_color = "darkgreen";

/* [Hidden] */
$fn = 64;

// Helper function to check if string contains descending letters (g, j, p, q, y)
function has_descender(str, i=0) = 
    (i >= len(str)) ? false : 
    (
        str[i] == "g" || str[i] == "j" || str[i] == "p" || str[i] == "q" || str[i] == "y" ||
        str[i] == "G" || str[i] == "J" || str[i] == "P" || str[i] == "Q" || str[i] == "Y" ||
        has_descender(str, i+1)
    );

// Check if descenders exist in text lines
descender_detected = has_descender(line1) || (line2 != "" && line2 != undef && has_descender(line2));

// Calculate name lift amount based on settings (sobe o texto junto com a altura extra)
base_lift_val = auto_lift ? (descender_detected ? 14.0 : 0.0) : manual_lift;
total_name_lift = base_lift_val + lift_extra + extra_height;

// Calculate effective text size for Line 2
s2_eff = (text_size_line2 > 0) ? text_size_line2 : text_size;

// Calculate exact flat bottom coordinate
bottom_y = -padding + flat_base_trim;

// --- Helper Modules ---

// 2D Text elements (Whole name shifted upwards by total_name_lift)
module text_line1_2d() {
    translate([0, (line2 != "" && line2 != undef) ? s2_eff * line_spacing : 0])
        text(line1, size = text_size, font = font_name, halign = "center", valign = "baseline");
}

module text_line2_2d() {
    if (line2 != "" && line2 != undef) {
        text(line2, size = s2_eff, font = font_name, halign = "center", valign = "baseline");
    }
}

module combined_text_2d() {
    translate([0, total_name_lift]) {
        text_line1_2d();
        text_line2_2d();
    }
}

// 2D Subtitle (Cargo) centralizado na faixa do extra_height
module subtitle_2d() {
    if (subtitle_text != "" && subtitle_text != undef) {
        sub_y = bottom_y + (extra_height + padding) / 2 + subtitle_y_offset;
        translate([0, sub_y])
            text(subtitle_text, size = subtitle_size, font = subtitle_font, halign = "center", valign = "center");
    }
}

// União do nome principal + cargo para o recorte e peças de encaixe
module all_front_text_2d() {
    combined_text_2d();
    subtitle_2d();
}

// 2D Signature Text element (Mirrored so it reads correctly from left-to-right when viewing the back surface)
module signature_text_2d() {
    mirror([1, 0, 0])
        text(signature_text, size = signature_size, font = font_name, halign = "center", valign = "center");
}

// 1. Full Bubbly Cloud Profile following the name contours of both lines
module raw_outline() {
    offset(r = padding, $fn = $fn)
        offset(r = -cloud_radius, $fn = $fn)
            offset(r = cloud_radius, $fn = $fn)
                combined_text_2d();
}

// 1.5 Estica o contorno da nuvem para baixo na medida exata de extra_height
module stretched_outline() {
    if (extra_height > 0) {
        minkowski() {
            raw_outline();
            translate([0, -extra_height]) square([0.01, extra_height]);
        }
    } else {
        raw_outline();
    }
}

// 2. Trimmed Outline (Creates a stable flat base at the very bottom)
module outline_2d() {
    drop_height = text_size * 3 + extra_height + 100;
    difference() {
        minkowski() {
            raw_outline();
            translate([0, -drop_height]) square([0.01, drop_height]);
        }
        translate([-500, -1000 + bottom_y]) square([1000, 1000]);
    }
}

// 3. Inner Shell Profile
module base_cutout() {
    offset(r = -wall_thickness, $fn = $fn) outline_2d();
}

// 4. Inner Cutout Profile (For hollowing out the top)
module cutout_2d() {
    hull() {
        base_cutout();
        translate([0, text_size * 6 + extra_height]) base_cutout();
    }
}

// 5. Solid Box Block (Extruded to EXACT box_depth = 55mm)
module text_box() {
    translate([0, box_depth, 0]) rotate([90, 0, 0])
        linear_extrude(box_depth) outline_2d();
}

// 6. Hollow Cut Block
module hollow_cut() {
    translate([0, box_depth - wall_thickness, 0]) rotate([90, 0, 0])
        linear_extrude(box_depth - 2 * wall_thickness) cutout_2d();
}

// 7. Dividers
module all_dividers() {
    if (num_dividers > 0) {
        intersection() {
            text_box();
            
            union() {
                start_x = - ((num_dividers - 1) * divider_spacing) / 2;
                for (i = [0 : num_dividers - 1]) {
                    translate([start_x + i * divider_spacing - divider_thickness/2, wall_thickness, -10])
                        cube([divider_thickness, box_depth - 2*wall_thickness, text_size * 6 + extra_height]);
                }
            }
        }
    }
}

// 8. 3D Text Volume for Carving Body Pockets (Expanded slightly with body_pocket_clearance to prevent swelling/tight fits)
module text_carve_3d() {
    translate([0, text_embed_depth, 0]) rotate([90, 0, 0])
        linear_extrude(text_embed_depth + 0.1)
            offset(r = body_pocket_clearance, $fn = $fn)
                all_front_text_2d();
}

// 9. 3D Signature Volume for Carving into the EXTERIOR Back Wall
module signature_carve_3d() {
    min_y = bottom_y;
    max_y = ((line2 != "" && line2 != undef) ? (s2_eff * line_spacing + text_size) : text_size) + extra_height;
    center_y = min_y + (max_y - min_y) / 2 + signature_y_offset;

    // Positioned relative to exact box_depth
    translate([0, box_depth + 0.1, center_y]) rotate([90, 0, 0])
        linear_extrude(signature_carve_depth + 0.1)
            signature_text_2d();
}

// --- Assembly ---
translate([0, 0, -bottom_y]) {
    
    // Render Main Body
    if (part == "all" || part == "body") {
        color(body_color) 
            difference() {
                union() {
                    difference() {
                        text_box();
                        hollow_cut();
                    }
                    all_dividers();
                }
                
                // Subtract anti-swelling recessed text pockets
                text_carve_3d();
                
                // Subtract signature 1.5mm deep into exterior back face
                signature_carve_3d();
            }
    }

    // Render Inlay Text Inserts (Exact nominal size so inner holes of 'e', 'a', etc. remain crisp and unchoked)
    if (part == "all" || part == "text") {
        color(text_color) 
            rotate([90, 0, 0])
                linear_extrude(text_embed_depth)
                    all_front_text_2d();
    }
}