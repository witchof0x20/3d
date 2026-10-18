// 1U 10" rack shelf for a Mean Well LRS-series power supply (defaults are the
// LRS-350: 215 x 115 x 30 mm, any output voltage), with a front panel that
// carries a C14 power entry module (inlet + fuse + rocker switch) and a
// panel-mount XT60 for the DC output.
//
// The PSU lies flat with its terminal block facing the front panel, off to
// the left, so its AC terminals (pins 1-3, the right-hand end of the block
// seen from the front) sit next to the inlet. The inlet and the XT60 go in
// the panel to the right of the PSU. The shelf is one part: the panel with
// its ears, a floor, low walls either side of the PSU and the outer edges,
// and gussets tying the walls into the panel. The PSU bolts down through the
// floor into its four M4 base holes; the heads sit in counterbores so the
// floor stays flat underneath.
//
// The panel is thinned from behind around the inlet so its snap-in tabs can
// catch (they want a 1-2 mm panel). The XT60 (Amass XT60E-F; use the female
// one on the supply side, so no live pins stick out) stands upright with its
// flange on the front face, held by two M3 screws into nuts pressed into
// pockets behind the panel.
//
// Mechanical data from Mean Well's LRS-350 datasheet (case 207A) and Amass's
// XT60E-M drawing (the E-F shares the flange). The inlet cutout varies by
// maker, from 46.5 x 27.5 to 47.5 x 28.3 mm; measure yours.
//
// Coordinates: x across the rack (centered), y front to back (y = 0 is the
// back face of the panel, which occupies -face_t..0), z up (z = 0 is the
// bottom of the shelf).
//
// Print standing on the floor.

/* [Output] */
part = "assembly"; // [assembly, shelf]

/* [Rack - measure yours] */
opening_w = 212;            // clear width between the posts
side_clr = 0.3;             // shelf edges to the posts
panel_w = 250;              // 254 is nominal; 250 fits a 256 mm bed
rail_hole_pitch = 236.525;  // 10" rack rail hole center-to-center
rack_hole_d = 6.6;          // M6 clearance
rack_hole_slot = 1.5;       // extra horizontal travel in the ear holes
hole_z = [6.35, 22.225, 38.1]; // hole heights within the U (EIA-310)
u_clear = 0.8;              // total vertical gap to neighbouring gear

/* [PSU - Mean Well datasheet] */
psu_l = 215;                // along the terminal end to the far end
psu_w = 115;
psu_h = 30;
// base holes [from the terminal end, across from one long side]
psu_holes = [[32.5, 32.5], [32.5, 82.5], [182.5, 32.5], [182.5, 82.5]];
psu_thread_max = 3;         // how far a screw may go into the case
fan_from_end = 47.45;       // fan center from the far end (ghost only)
fan_r = 30;
psu_clr = 0.5;              // per side, to the walls
wire_gap = 20;              // panel to the terminal end, for ring terminals

/* [Inlet - measure yours] */
inlet_cut = [47.5, 28];     // panel cutout, w x h
inlet_cut_r = 1;
inlet_flange = [52, 31];    // front flange, for clearance checks and the ghost
inlet_body_d = 40;          // body depth behind the panel, terminals included (ghost only)
inlet_panel_t = 1.8;        // panel left around the cutout for the snap tabs
inlet_pocket = 3;           // thinned margin around the cutout, behind the panel
inlet_gap = 6;              // flange edge to the inner PSU wall

/* [XT60 - Amass drawing] */
xt_flange = [8.1, 27];      // front flange, w x h
xt_body = [8.1, 15.5];      // housing through the panel, w x h
xt_cut_clr = 0.4;           // per side around the housing
xt_hole_pitch = 20;         // flange screw holes, vertical
xt_body_l = 12.7;           // housing behind the flange, solder cups included (ghost only)

/* [Structure] */
face_t = 5;
floor_t = 3.5;
wall_t = 4;
wall_h = 10;                // wall height above the floor
gusset_y = 40;              // gusset length behind the panel
pad_h = 3;                  // PSU bottom above the floor, on bars under its holes
pad_w = 12;                 // bar width, front to back
corner_r = 2;
vents = true;               // slots in the panel in front of the PSU
vent_w = 3;
vent_pitch = 7;

/* [Fasteners] */
m3_clear = 3.4;
nut_af = 5.7;               // M3 nut across flats, plus press-fit slack
nut_t = 2.6;
m4_clear = 4.5;
m4_head_d = 8.5;            // button or pan head, plus slack
m4_head_h = 3.2;            // counterbore depth
psu_screw_l = 6;

/* [Hidden] */
$fn = 48;
eps = 0.01;
U = 44.45;

H = U - u_clear;
cage_w = opening_w - 2 * side_clr;
x0 = -cage_w / 2;
psu_x0 = x0 + wall_t + psu_clr;
psu_x1 = psu_x0 + psu_w;
wall_in_x = psu_x1 + psu_clr;               // inner PSU wall, left face
zone_x0 = wall_in_x + wall_t;               // the panel to the right of the PSU
psu_y0 = wire_gap;
y_end = psu_y0 + psu_l;
psu_z0 = floor_t + pad_h;
inlet_x = zone_x0 + inlet_gap + inlet_flange[0] / 2;
inlet_z = (floor_t + H) / 2;
xt_x = (inlet_x + inlet_flange[0] / 2 + cage_w / 2 - wall_t) / 2;
xt_z = inlet_z;
xt_nut_r = nut_af / cos(30) / 2;
walls_x = [x0, wall_in_x, cage_w / 2 - wall_t];
thread_in = floor_t - m4_head_h + pad_h;    // screw length used up below the case

// PSU base coordinates (u from the terminal end, v across) to rack (x, y).
// The terminal end faces the front, and v runs right to left so pin 1 (AC)
// is on the right.
function psu_xy(h) = [psu_x1 - h[1], psu_y0 + h[0]];

assert(psu_z0 + psu_h <= H - 3, str("PSU top too close to the next unit for the fan: ", H - psu_z0 - psu_h, " mm"));
assert(inlet_x + inlet_flange[0] / 2 + 2 <= xt_x - max(xt_flange[0], 2 * xt_nut_r) / 2, "inlet and XT60 overlap; narrow inlet_gap");
assert(xt_x + max(xt_flange[0], 2 * xt_nut_r) / 2 + 1 <= cage_w / 2 - wall_t, "XT60 runs into the outer wall");
assert(xt_z + xt_flange[1] / 2 <= H - 1 && xt_z - xt_hole_pitch / 2 - xt_nut_r >= floor_t + 1, "XT60 does not fit the panel height");
assert(nut_t + 1.5 <= face_t, "panel too thin for the XT60 nut pockets");
assert(inlet_x - inlet_cut[0] / 2 - inlet_pocket >= zone_x0, "inlet pocket cuts into the PSU wall");
assert(inlet_z - inlet_cut[1] / 2 - inlet_pocket >= floor_t, "inlet pocket cuts into the floor");
assert(inlet_z + inlet_flange[1] / 2 <= H - 1, "inlet flange taller than the panel");
assert(psu_screw_l - thread_in <= psu_thread_max, str("M4x", psu_screw_l, " goes ", psu_screw_l - thread_in, " mm into the PSU; max is ", psu_thread_max));
assert(psu_screw_l - thread_in >= 2, "PSU screws too short");
assert(face_t + y_end <= 256 && panel_w <= 256, "shelf does not fit a 256 mm bed");
assert(panel_w > rail_hole_pitch + rack_hole_d + rack_hole_slot + 4, "ears too narrow for the rail holes");

// ---------------------------------------------------------------- helpers

module box(x0, x1, y0, y1, z0, z1) {
    translate([x0, y0, z0]) cube([x1 - x0, y1 - y0, z1 - z0]);
}

module rounded_rect(x0, z0, x1, z1, r) {
    translate([x0 + r, z0 + r]) offset(r) square([x1 - x0 - 2 * r, z1 - z0 - 2 * r]);
}

// Extrude a 2D shape drawn in (x, z) so it occupies y in [y0, y0 + t].
module xz_extrude(y0, t) {
    translate([0, y0 + t, 0]) rotate([90, 0, 0]) linear_extrude(t) children();
}

// ---------------------------------------------------------------- shelf

module panel_2d() {
    difference() {
        rounded_rect(-panel_w / 2, 0, panel_w / 2, H, corner_r);
        for (sx = [-1, 1], hz = hole_z)
            translate([sx * rail_hole_pitch / 2, hz - u_clear / 2])
                hull() for (dx = [-1, 1]) translate([dx * rack_hole_slot / 2, 0]) circle(d = rack_hole_d);
        translate([inlet_x, inlet_z])
            rounded_rect(-inlet_cut[0] / 2, -inlet_cut[1] / 2, inlet_cut[0] / 2, inlet_cut[1] / 2, inlet_cut_r);
        translate([xt_x, xt_z]) {
            let(w = xt_body[0] / 2 + xt_cut_clr, h = xt_body[1] / 2 + xt_cut_clr) rounded_rect(-w, -h, w, h, 0.5);
            for (dz = [-1, 1]) translate([0, dz * xt_hole_pitch / 2]) circle(d = m3_clear);
        }
        if (vents) {
            n = floor((psu_w - 20) / vent_pitch);
            for (i = [0 : n])
                translate([(psu_x0 + psu_x1) / 2 + (i - n / 2) * vent_pitch, 0])
                    rounded_rect(-vent_w / 2, floor_t + 6, vent_w / 2, H - 6, vent_w / 2 - eps);
        }
    }
}

module shelf() {
    difference() {
        union() {
            xz_extrude(-face_t, face_t) panel_2d();
            box(-cage_w / 2, cage_w / 2, -eps, y_end, 0, floor_t);
            for (x = walls_x) {
                box(x, x + wall_t, -eps, y_end, 0, floor_t + wall_h);
                translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(wall_t)
                    polygon([[-eps, 0], [-eps, H], [gusset_y, floor_t + wall_h], [gusset_y, 0]]);
            }
            for (u = [for (h = psu_holes) h[0]]) let(y = psu_xy([u, 0])[1])
                box(psu_x0, psu_x1, y - pad_w / 2, y + pad_w / 2, floor_t - eps, psu_z0);
        }
        // thin the panel from behind around the inlet
        translate([inlet_x, 0, inlet_z]) let(w = inlet_cut[0] / 2 + inlet_pocket, h = inlet_cut[1] / 2 + inlet_pocket)
            box(-w, w, -face_t + inlet_panel_t, eps, -h, h);
        // XT60 nuts, a corner up so the pocket roof prints
        for (dz = [-1, 1]) translate([xt_x, eps, xt_z + dz * xt_hole_pitch / 2]) rotate([90, 0, 0])
            rotate(90) cylinder(d = nut_af / cos(30), h = nut_t + eps, $fn = 6);
        for (h = psu_holes) let(p = psu_xy(h)) translate([p[0], p[1], 0]) {
            translate([0, 0, -eps]) cylinder(d = m4_clear, h = psu_z0 + 2 * eps);
            translate([0, 0, -eps]) cylinder(d = m4_head_d, h = m4_head_h + eps);
        }
    }
}

// ---------------------------------------------------------------- ghosts

module psu_ghost() {
    %box(psu_x0, psu_x1, psu_y0, y_end, psu_z0, psu_z0 + psu_h);
    %translate([(psu_x0 + psu_x1) / 2, y_end - fan_from_end, psu_z0 + psu_h]) cylinder(r = fan_r, h = 1);
}

module parts_ghost() {
    %translate([inlet_x, 0, inlet_z]) {
        box(-inlet_flange[0] / 2, inlet_flange[0] / 2, -face_t - 3, -face_t, -inlet_flange[1] / 2, inlet_flange[1] / 2);
        box(-inlet_cut[0] / 2, inlet_cut[0] / 2, -face_t, inlet_body_d - face_t, -inlet_cut[1] / 2, inlet_cut[1] / 2);
    }
    %translate([xt_x, 0, xt_z]) {
        box(-xt_flange[0] / 2, xt_flange[0] / 2, -face_t - 4, -face_t, -xt_flange[1] / 2, xt_flange[1] / 2);
        box(-xt_body[0] / 2, xt_body[0] / 2, -face_t, xt_body_l - face_t, -xt_body[1] / 2, xt_body[1] / 2);
    }
}

module rack_ghost() {
    for (sx = [-1, 1]) mirror([sx < 0 ? 1 : 0, 0, 0])
        %box(opening_w / 2, panel_w / 2 + 2, 0, 3, -10, H + 10);
}

// ---------------------------------------------------------------- output

if (part == "shelf") {
    shelf();
} else {
    color("steelblue") shelf();
    psu_ghost();
    parts_ghost();
    rack_ghost();
}
