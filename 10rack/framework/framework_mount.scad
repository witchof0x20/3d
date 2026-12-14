// 1U 10" rack mount for four Framework Laptop 13 mainboards: two side by
// side, two layers stacked.
//
// The boards lie flat with their long edge front to back, so the expansion
// card ports face the front and back of the rack and the edge with the fan
// exhaust faces a side. The two boards in a layer are turned 180 degrees from
// each other (yin-yang): each exhausts out its own side of the rack, the left
// board's fan is at the front and the right board's at the back, and their
// fin stacks never share a cross-section. The upper layer is a copy of the
// lower one.
//
// The fin stacks stick 6.7 mm out past the board edge, so a layer is wider
// than the gap between the posts and cannot go in from the front. Instead
// the boards sit between the front and rear posts with the fins out in the
// open sides of the rack, and each layer slides in from the side:
//
//  - Two end frames, one bolted to the front posts and one (the same part
//    turned around) to the rear posts. Each is a ladder of rungs between its
//    ears, so the board ends and their ports stay open, with a ledge behind
//    the bottom and middle rungs.
//  - Two sleds, one per layer. A sled is an open frame that carries two
//    boards on bosses. It slides in sideways onto a pair of ledges and bolts
//    down at both ends, which also ties the two end frames together.
//
// Fit the lower sled first: its screws are reached through holes in the
// middle ledge, which the upper sled then covers. Each sled has holes for
// both ledges' screw patterns, so both sleds are the same part.
//
// The boards screw to the bosses with M2 screws, like Framework's own tray.
// The sleds bolt to the ledges with M3x8 screws into nuts pressed into
// pockets under the ledges.
//
// WiFi: the M.2 2230 card lies off the +bx end of the board, where the laptop
// chassis would hold its screw. Here that end sticks out through an end
// frame, next to the expansion cards (the right board's card at the front,
// the left board's at the back), so a card cannot ride in on the sled past
// the posts. It goes in last instead:
//
//  - Four WiFi tabs, one per board. A tab bolts onto the outside of an end
//    frame with two M3x8 screws that cut their own thread in the rung, and
//    stands in for the laptop's M.2 standoff.
//  - The rungs are cut away over each card so that it can go into its socket
//    tilted up, then swing down onto its tab. The top rung is cut right
//    through there; two mullions tie the cut ends down to the middle rung.
//
// The upper tab bridges the path of the lower card, so the cards can be
// fitted and pulled in any order with all four tabs in place.
//
// Mainboard outline, hole positions and keepouts come from Framework's
// published drawings and tray.scad (github.com/FrameworkComputer/
// Framework-Laptop-13, Mainboard/, CC BY 4.0). Board coordinates follow
// those files: bx along the long edge, by across it, the fan at -bx and its
// exhaust on the +by edge.
//
// Coordinates: x across the rack (centered), y front to back (y = 0 is the
// front face of the front posts), z up (z = 0 is the bottom of the 1U slot).
//
// Print the end frames lying on their front faces, the sleds flat, and the
// WiFi tabs on the face that meets the frame.

/* [Output] */
part = "assembly"; // [assembly, frame, sled, wifi_tab]

/* [Rack - measure yours] */
opening_w = 212;            // clear width between the posts
rack_depth = 250;           // front face of the front posts to rear face of the rear posts
post_t = 3;                 // post flange thickness, front to back; the sled slides in between the flanges
post_clr = 0.5;             // between a sled end and a post flange
panel_w = 250;              // 254 is nominal; 250 fits a 256 mm bed
rail_hole_pitch = 236.525;  // 10" rack rail hole center-to-center
rack_hole_d = 6.6;          // M6 clearance
rack_hole_slot = 1.5;       // extra horizontal travel in the ear holes
hole_z = [6.35, 22.225, 38.1]; // hole heights within the U (EIA-310)
u_clear = 0.8;              // total vertical gap to neighbouring gear

/* [Mainboard - Framework drawings] */
board_bx = [-113.45, 113.45];
board_by = [-27, 77.83];
// fastener holes [bx, by], from Framework's tray.scad
board_holes = [[28.5, -24.7], [-111.15, 67.05], [-111.15, 3.05], [110.5, 71.85], [111.0, 4.15]];
fin_bx = [-89.5, -23.5];    // fin stack span along the exhaust edge
fin_out = 6.7;              // how far the fins stand past the board edge
fan_c = [-56.5, 33.33];     // fan center
fan_r = 33;
pcb_t = 1.0;
top_h = 8;                  // tallest part above the PCB (fan and heat pipe are 4.2); measure yours, RAM included
under_h = 1.1;              // the fan hangs this far below the PCB
port_by = [16.1, 56.4];     // expansion card port centers, both ends (approximate)
card_w = 30;                // expansion card width
card_t = 6.8;               // expansion card thickness
card_dz = 1.3;              // card centerline above the PCB top (estimated)

/* [WiFi card - Framework's tray.scad] */
wifi_boss = [138.65, -15.08]; // M.2 screw center [bx, by]
wifi_dz = 1.49;             // card underside above the PCB underside
wifi_l = 30;                // M.2 2230: socket end of the card to the screw center
wifi_w = 22;
wifi_t = 2.5;               // card with the parts on its top side
wifi_angle = 20;            // tilt the card needs to go into its socket
wifi_clr = 0.5;             // over the tilted card
wifi_side_clr = 1;          // each side of the card

/* [Layout] */
board_gap = 1.2;            // between the two boards in a layer
side_clr = 0.3;             // sled and ledge edges to the post's inner edge

/* [End frame] */
ear_t = 5;
ledge_d = 11;               // ledge depth behind the post's front face
ledge_t = 4;
rung_bot = 6;               // rung heights in the panel plane
rung_mid = 6;
rung_top = 4;
fillet = 2;

/* [Sled] */
sled_t = 4;
boss_h = 3;                 // PCB bottom above the sled top; must clear under_h
boss_d = 6;
boss_tip_d = 4.2;           // the top 1 mm, inside the board's 4.4 mm pad keepout
use_insert = false;         // M2 heat-sets in the bosses instead of self-tapping
m2_pilot = 1.7;
m2_insert_d = 3.2;
end_bar = 7;                // sled end bar, inward past the board end
spine_w = 14;
side_rail_w = 16;
mid_rail_x = 31.2;          // under the bosses at by ~ 4
mid_rail_w = 13;
cross_w = 12;
// sled-to-ledge screws: the bottom ledge takes pattern A, the middle ledge
// pattern B (and has access holes at A for the bottom sled's screws)
screws_a = [-75, -25, 25, 75];
screws_b = [-100, -50, 50, 100];

/* [WiFi tab] */
tab_t = 4.5;                // foot thickness, against the frame's outer face
tab_under = 1.5;            // tab below the card's underside, away from the screw pad
tab_beam_h = 4;
tab_pad = 6;                // screw pad, square
tab_screw_dx = 15.5;        // tab screws, either side of the card center
tab_screw_dz = 1;           // tab screws below the ledge top
m3_pilot = 2.6;             // M3 cutting its own thread in the rung

/* [Fasteners] */
m3_clear = 3.4;
m3_head_d = 6.0;
access_d = 6.8;             // through the middle ledge, for an M3 head and driver
nut_af = 5.7;               // M3 nut across flats, plus press-fit slack
nut_t = 2.6;

/* [Hidden] */
$fn = 40;
eps = 0.01;
U = 44.45;

H = U - u_clear;
cage_w = opening_w - 2 * side_clr;
board_l = board_bx[1] - board_bx[0];
board_w = board_by[1] - board_by[0];
y_mid = rack_depth / 2;
board_y0 = y_mid - board_l / 2;             // board ends, rack y
board_y1 = y_mid + board_l / 2;
sled_y0 = post_t + post_clr;
sled_y1 = rack_depth - post_t - post_clr;
screw_y = (sled_y0 + ledge_d) / 2;

stack = sled_t + boss_h + pcb_t + top_h;    // sled bottom to the top of the board's parts
free_z = H - (ledge_t + 2 * stack + ledge_t);
b0 = ledge_t;                               // lower sled bottom
b1 = b0 + stack + free_z / 2 + ledge_t;     // upper sled bottom (middle ledge top)
function pcb_z(b) = b + sled_t + boss_h;    // PCB bottom
function card_z(b) = let(c = pcb_z(b) + pcb_t + card_dz) [c - card_t / 2, c + card_t / 2];

// WiFi card, in an end frame's own coordinates (the front frame's are the
// rack's): both frames see their card at the same place.
wifi_x = board_gap / 2 + wifi_boss[1] - board_by[0];    // card centerline
wifi_y = y_mid - wifi_boss[0];                          // screw center; negative is outside the posts
wifi_yp = wifi_y + wifi_l;                              // socket end, which the card tilts about
function wifi_z(b) = pcb_z(b) + wifi_dz;                // card underside
// top of the tilted card, plus clearance, at y
function wifi_swing_z(b, y) = wifi_z(b) + (wifi_yp - y) * tan(wifi_angle) + (wifi_t + wifi_clr) / cos(wifi_angle);
notch_hw = wifi_w / 2 + wifi_side_clr;
rung_lip = rung_bot - ledge_t;                          // both tab rungs stand this far above their ledge
mid_top = b1 + rung_lip;
tab_seat = sled_t + boss_h + wifi_dz;                   // tab heights are from the sled bottom, so one tab fits both layers
tab_beam = [tab_seat - tab_under - tab_beam_h, tab_seat - tab_under];
tab_u = -wifi_y - ear_t;                                // screw center out from the frame's outer face
tab_foot_x = [notch_hw + 0.5, tab_screw_dx + m3_head_d / 2 + 0.5];
mullion_w = 2.5;

assert(2 * board_w + board_gap <= cage_w,
       str("two boards (", 2 * board_w + board_gap, " mm) do not fit between the posts (", cage_w, " mm)"));
assert(board_l + 2 * (ledge_d + 0.5) <= rack_depth, "rack too shallow: the board ends would run over the ledges");
assert(free_z >= 1, str("layers do not fit in 1U: ", -free_z, " mm over; reduce top_h, boss_h or sled_t"));
assert(boss_h >= under_h + 1, "bosses too short for the fan under the board");
assert(screw_y + m3_head_d / 2 + 0.5 <= board_y0, "sled screw heads under the board end");
assert(screw_y + nut_af / cos(30) / 2 + 0.3 <= ledge_d && screw_y - nut_af / cos(30) / 2 >= 0.3, "nut pocket breaks out of the ledge");
assert(screw_y + access_d / 2 + 0.3 <= ledge_d, "access hole breaks out of the middle ledge");
assert(nut_t + 1.2 <= ledge_t, "ledge too thin over the nut");
assert(card_z(b0)[0] >= rung_bot + 0.5 && card_z(b0)[1] <= b1 - rung_mid - 0.5, "middle rung blocks the lower expansion cards");
assert(card_z(b1)[0] >= mid_top + 0.5 && card_z(b1)[1] <= H - rung_top - 0.5, "a rung blocks the upper expansion cards");
assert(b1 - ledge_t >= b0 + stack + 0.3, "middle ledge sits on the lower boards");
assert(sled_y1 - sled_y0 <= 256 && panel_w <= 256, "parts do not fit a 256 mm bed");
assert(panel_w > rail_hole_pitch + rack_hole_d + rack_hole_slot + 4, "ears too narrow for the rail holes");
for (x = concat(screws_a, screws_b)) assert(abs(x) + nut_af / cos(30) / 2 + 0.5 <= cage_w / 2, "ledge screw too close to the edge");
assert(rung_lip >= 0, "bottom rung lower than its ledge");
assert(wifi_x - notch_hw - mullion_w >= -spine_w / 2, "WiFi cutout runs into the other board's end");
assert(tab_u - tab_pad / 2 - tab_under >= 0, "rack too deep: the WiFi screw lands inside the end frame");
assert(wifi_swing_z(b0, -ear_t) <= mid_top - 2.5, "WiFi cutout leaves too little of the middle rung");
assert(wifi_swing_z(b0, 0) <= b1 - ledge_t + 1, "WiFi cutout runs into the middle ledge");
// the lower card, tilted and 4 mm short of home, under the upper tab
assert(wifi_z(b0) + (wifi_l + 4) * sin(wifi_angle) + wifi_t * cos(wifi_angle) + 0.5 <= b1 + tab_beam[0],
       "upper WiFi tab in the way of the lower card");
assert(tab_screw_dx - m3_pilot / 2 >= notch_hw + 1.5, "WiFi tab screws in the card cutout");
assert(wifi_x + tab_screw_dx + m3_pilot / 2 + 1 <= cage_w / 2, "WiFi tab screw off the end of the rung");
// the tab stays under and beside the expansion card next to it
assert(b0 + rung_lip + 0.5 <= card_z(b0)[0], "WiFi tab foot under the expansion card is too tall");
assert(wifi_x + tab_foot_x[0] + 3 + 0.5 <= board_gap / 2 + port_by[0] - board_by[0] - card_w / 2, "WiFi tab reaches the expansion card next to it");
assert(tab_screw_dz + m3_head_d / 2 <= ledge_t && tab_screw_dz + m3_head_d / 2 <= rung_mid, "WiFi tab screws too low for the rungs");
assert(tab_t + ear_t - 0.8 >= 8 + 0.2 && tab_t <= 8 - 3, "WiFi tab foot does not suit an M3x8 screw");

// ---------------------------------------------------------------- helpers

module box(x0, x1, y0, y1, z0, z1) {
    translate([x0, y0, z0]) cube([x1 - x0, y1 - y0, z1 - z0]);
}

// Map board coordinates onto the left (side = -1) or right (side = 1) board.
// Both are rotations, so the boards keep their top side up: the left one
// exhausts to -x with its fan at the front, the right one is it turned 180
// degrees.
module at_board(side) {
    translate([side * board_gap / 2, y_mid, 0]) rotate(side < 0 ? 90 : -90) translate([0, -board_by[0]]) children();
}

// Vertical hole through a part that prints lying on its front face, so the
// hole runs sideways on the bed; the teardrop tip points to +y (print up).
module hole_z(d, x, y, z0, z1) {
    translate([x, y, z0]) linear_extrude(z1 - z0) hull() { circle(d = d); rotate(45) square(d / 2); }
}

// Hex nut pocket opening downward from z, with a corner pointing along y so
// it prints with a peak on top.
module nut_pocket(x, y, z) {
    translate([x, y, z - eps]) rotate(90) cylinder(d = nut_af / cos(30), h = nut_t + eps, $fn = 6);
}

// ---------------------------------------------------------------- end frame

// Ears and rungs in the plane of the panel, in (x, z).
module panel_2d() {
    offset(r = -fillet) offset(delta = fillet) offset(r = fillet) offset(delta = -fillet) difference() {
        union() {
            for (sx = [-1, 1]) mirror([sx < 0 ? 1 : 0, 0])
                translate([cage_w / 2, 0]) square([panel_w / 2 - cage_w / 2, H]);
            for (r = [[0, rung_bot], [b1 - rung_mid, mid_top], [H - rung_top, H]])
                translate([-panel_w / 2, r[0]]) square([panel_w, r[1] - r[0]]);
        }
    }
}

// Everything a WiFi card passes through between lying flat and tilted up
// in its socket, with clearance; cut out of the rungs.
module wifi_swing(b) {
    yf = -ear_t - 1;
    translate([wifi_x - notch_hw, 0, 0]) rotate([90, 0, 90]) linear_extrude(2 * notch_hw)
        polygon([[wifi_yp, wifi_z(b)], [yf, wifi_z(b)], [yf, wifi_swing_z(b, yf)], [wifi_yp, wifi_swing_z(b, wifi_yp)]]);
}

// The front frame, in place; the rear one is the same part turned around.
module end_frame() {
    difference() {
        union() {
            rotate([90, 0, 0]) linear_extrude(ear_t) panel_2d();
            for (z = [0, b1 - ledge_t])
                box(-cage_w / 2, cage_w / 2, -eps, ledge_d, z, z + ledge_t);
            // tie the top rung, cut for the upper WiFi card, down to the middle rung
            for (x = [wifi_x - notch_hw - mullion_w, wifi_x + notch_hw])
                box(x, x + mullion_w, -ear_t, 0, mid_top - 1, H - 1);
        }
        for (b = [b0, b1]) {
            wifi_swing(b);
            // WiFi tab screws: blind, from the outer face
            for (sx = [-1, 1])
                translate([wifi_x + sx * tab_screw_dx, -ear_t - eps, b - tab_screw_dz]) rotate([-90, 0, 0])
                    cylinder(d = m3_pilot, h = ear_t - 0.8 + eps);
        }
        for (sx = [-1, 1], hz = hole_z)
            translate([sx * rail_hole_pitch / 2, eps, hz - u_clear / 2]) rotate([90, 0, 0])
                hull() for (dx = [-1, 1]) translate([dx * rack_hole_slot / 2, 0, 0]) cylinder(d = rack_hole_d, h = ear_t + 2 * eps);
        // bottom ledge: the lower sled's screws
        for (x = screws_a) {
            hole_z(m3_clear, x, screw_y, -eps, ledge_t + eps);
            nut_pocket(x, screw_y, 0);
        }
        // middle ledge: the upper sled's screws, and a way down to the lower ones
        for (x = screws_b) {
            hole_z(m3_clear, x, screw_y, b1 - ledge_t - eps, b1 + eps);
            nut_pocket(x, screw_y, b1 - ledge_t);
        }
        // round, not teardrop: a tip would cut through the ledge's back edge
        for (x = screws_a)
            translate([x, screw_y, b1 - ledge_t - eps]) cylinder(d = access_d, h = ledge_t + 2 * eps);
    }
}

module rear() {
    translate([0, rack_depth, 0]) rotate(180) children();
}

// ---------------------------------------------------------------- sled

// The sled's open frame, in (x, y).
module sled_2d() {
    ye = [board_y0 + end_bar, board_y1 - end_bar];
    difference() {
        translate([-cage_w / 2, sled_y0]) square([cage_w, sled_y1 - sled_y0]);
        offset(r = fillet * 2) offset(delta = -fillet * 2) difference() {
            translate([-cage_w / 2, ye[0]]) square([cage_w, ye[1] - ye[0]]);
            translate([-spine_w / 2, 0]) square([spine_w, rack_depth]);
            for (sx = [-1, 1]) {
                translate([sx > 0 ? cage_w / 2 - side_rail_w : -cage_w / 2, 0]) square([side_rail_w, rack_depth]);
                translate([sx * mid_rail_x - mid_rail_w / 2, 0]) square([mid_rail_w, rack_depth]);
            }
            translate([-cage_w / 2, y_mid - cross_w / 2]) square([cage_w, cross_w]);
        }
        for (x = concat(screws_a, screws_b), y = [screw_y, rack_depth - screw_y])
            translate([x, y]) circle(d = m3_clear);
    }
}

// Built with its bottom at z = 0.
module sled() {
    difference() {
        union() {
            linear_extrude(sled_t) sled_2d();
            for (s = [-1, 1]) at_board(s) for (h = board_holes) translate([h[0], h[1], sled_t - eps]) {
                cylinder(d = boss_d, h = boss_h - 1 + eps);
                cylinder(d = boss_tip_d, h = boss_h + eps);
            }
        }
        for (s = [-1, 1]) at_board(s) for (h = board_holes)
            translate([h[0], h[1], use_insert ? sled_t + boss_h - 4 : -eps])
                cylinder(d = use_insert ? m2_insert_d : m2_pilot, h = sled_t + boss_h + 2 * eps);
    }
}

// ---------------------------------------------------------------- WiFi tab

// In place on the front frame, for the layer whose sled bottom is at b. The
// card's screw pad stands on an arm, on a beam that spans the card cutout
// between two feet. Everything over the cutout stays above the beam's
// underside, out of the way of the card of the layer below.
module wifi_tab(b) {
    y0 = -ear_t - tab_t;
    p = tab_pad / 2;
    translate([wifi_x, 0, b]) difference() {
        union() {
            for (sx = [-1, 1]) mirror([sx < 0 ? 1 : 0, 0, 0]) {
                box(tab_foot_x[0], tab_foot_x[1], y0, -ear_t, -ledge_t, rung_lip);
                box(tab_foot_x[0], tab_foot_x[0] + 3, y0, -ear_t, -ledge_t, tab_beam[1]);
            }
            box(-tab_foot_x[0] - 3, tab_foot_x[0] + 3, y0, -ear_t, tab_beam[0], tab_beam[1]);
            // arm, in (distance out from the frame, z); it climbs to the pad
            // at 45 degrees so it prints without support
            translate([-p, -ear_t, 0]) rotate([90, 0, 90]) linear_extrude(tab_pad) mirror([1, 0])
                polygon([[0, tab_beam[0]], [0, tab_beam[1]], [tab_u - p - tab_under, tab_beam[1]], [tab_u - p, tab_seat],
                         [tab_u + p, tab_seat], [tab_u + p, tab_seat - tab_beam_h], [tab_t, tab_beam[0]]]);
        }
        translate([0, wifi_y, tab_seat - tab_beam_h - 2]) cylinder(d = use_insert ? m2_insert_d : m2_pilot, h = tab_beam_h + 2 + eps);
        for (sx = [-1, 1])
            translate([sx * tab_screw_dx, y0 - eps, -tab_screw_dz]) rotate([-90, 0, 0]) cylinder(d = m3_clear, h = tab_t + 2 * eps);
    }
}

// ---------------------------------------------------------------- ghosts

module board_ghost() {
    // PCB, fin stack, fan, and the space the parts on top take
    %translate([board_bx[0], board_by[0], 0]) cube([board_l, board_w, pcb_t]);
    %translate([fin_bx[0], board_by[1] - eps, 0]) cube([fin_bx[1] - fin_bx[0], fin_out, pcb_t + 4.2]);
    %translate([fan_c[0], fan_c[1], -under_h]) cylinder(r = fan_r, h = under_h + pcb_t + 4.2);
    %translate([board_bx[0] + 30, board_by[0] + 5, pcb_t]) cube([board_l - 60, board_w - 10, top_h * 0.999]);
    // WiFi card
    %translate([wifi_boss[0] - wifi_l, wifi_boss[1] - wifi_w / 2, wifi_dz]) cube([wifi_l, wifi_w, wifi_t]);
    // expansion cards, both ends
    for (e = [-1, 1], p = port_by)
        %translate([e > 0 ? board_bx[1] : board_bx[0] - 32, p - card_w / 2, pcb_t + card_dz - card_t / 2])
            cube([32, card_w, card_t]);
}

module rack_ghost() {
    for (sx = [-1, 1]) mirror([sx < 0 ? 1 : 0, 0, 0]) {
        %box(opening_w / 2, panel_w / 2 + 2, 0, post_t, -10, H + 10);
        %box(opening_w / 2, panel_w / 2 + 2, rack_depth - post_t, rack_depth, -10, H + 10);
    }
}

// ---------------------------------------------------------------- output

if (part == "frame") {
    // lying on its front face
    translate([0, 0, ear_t]) rotate([90, 0, 0]) end_frame();
} else if (part == "sled") {
    sled();
} else if (part == "wifi_tab") {
    // lying on the face that meets the frame
    rotate([-90, 0, 0]) translate([-wifi_x, ear_t, ledge_t]) wifi_tab(0);
} else if (part == "assembly") {
    color("steelblue") { end_frame(); rear() end_frame(); }
    color("seagreen") for (b = [b0, b1]) { wifi_tab(b); rear() wifi_tab(b); }
    for (b = [b0, b1]) translate([0, 0, b]) {
        color("orange") sled();
        for (s = [-1, 1]) translate([0, 0, sled_t + boss_h]) at_board(s) board_ghost();
    }
    rack_ghost();
}
