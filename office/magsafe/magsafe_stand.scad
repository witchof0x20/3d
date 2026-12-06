// Desk stand that holds a MagSafe charging puck up in the air so an iPhone
// hangs off it by the magnet alone. Nothing touches the phone except the puck.
//
// Coordinates: X = width, Y = depth (+Y is toward the back), Z = up.
// The puck faces -Y (toward the user). The post leans back by `tilt`.
//
// The puck is a third-party one, sized from a photo of it on an iPhone 17
// Pro Max (78.0 x 163.4 x 8.75 mm). The model was picked by lens proportions
// against a Pro/Pro Max comparison image: top-left lens ring / body width is
// 0.233 on the Pro, 0.209 on the Pro Max, 0.201 in the photo. In the photo
// the body is 249 px wide and the puck 175 px, so the puck is ~54.8 mm
// across (+-1 mm). Its thickness can't be seen face-on; print
// part="fit_test" first and adjust puck_d.
//
// The magnet pulls the puck toward the phone, so lifting the phone off would
// drag a loose puck out of the pocket. Stick the puck to the pocket floor
// with a disc of VHB / double-sided foam tape.

/* [Puck] */
puck_d = 54.8;        // puck diameter (pixel estimate)
puck_t = 6.0;         // puck thickness (guess; only used by the preview ghost)
puck_clear = 0.4;     // radial clearance in the pocket
pocket_depth = 3.0;   // how deep the puck sits; the rest sticks out to meet the phone
cable_exit_w = 7.0;   // slot in the rim where the cable leaves the puck edge

/* [Cable] */
cable_w = 4.5;        // groove width for the cable (press-in)
cable_depth = 4.5;    // groove depth

/* [Stand] */
tilt = 10;            // post leans back by this much (deg)
puck_height = 95;     // puck centre above the base top, measured along the post.
                      // The phone's bottom sits ~79 mm below the puck centre in
                      // portrait, so 95 leaves ~15 mm clearance.
post_w = 30;
post_t = 8;
cup_wall = 3.0;       // ring around the puck
cup_floor = 3.0;      // material behind the puck
standoff = 15;        // gap between the cup's back and the post's front
neck_d = 24;          // round neck joining the cup to the post

base_w = 100;
base_front = -30;     // Y of base front edge
base_back = 75;       // Y of base back edge
base_t = 8;
base_r = 8;           // corner radius

gusset_h = 40;        // how far up the post's back the gusset reaches
gusset_len = 35;      // how far back along the base it reaches
gusset_w = 10;

part = "stand";

$fn = 128;
eps = 0.01;

pocket_r = puck_d / 2 + puck_clear;
cup_r = pocket_r + cup_wall;
cup_depth = pocket_depth + cup_floor;
puck_z = puck_height;
post_y = cup_depth + standoff;  // post front, in the leaning frame

// Place children in the post's leaning frame.
module leaning() { rotate([-tilt, 0, 0]) children(); }

module rounded_rect(w, y0, y1, r) {
    hull() for (x = [-w/2 + r, w/2 - r], y = [y0 + r, y1 - r])
        translate([x, y]) circle(r = r);
}

module base() {
    translate([0, 0, -base_t])
        linear_extrude(base_t) rounded_rect(base_w, base_front, base_back, base_r);
}

// Cup disk, front face at y = 0, in the leaning frame.
module cup_solid() {
    translate([0, 0, puck_z]) rotate([-90, 0, 0])
        cylinder(r = cup_r, h = cup_depth);
}

// Cup, neck and post in the leaning frame, before cutting. The cup stands
// off the post on the neck, so there is air above and below the joint.
module upper_solid() {
    cup_solid();
    translate([0, cup_depth - eps, puck_z]) rotate([-90, 0, 0])
        cylinder(d = neck_d, h = standoff + 2 * eps);
    // post: from below the base top to a rounded end behind the cup centre
    hull() {
        translate([-post_w/2, post_y, -base_t - 10])
            cube([post_w, post_t, puck_z + base_t + 10]);
        translate([0, post_y, puck_z]) rotate([-90, 0, 0])
            cylinder(d = post_w, h = post_t);
    }
}

module upper_cuts() {
    // puck pocket, with a 0.6 mm lead-in chamfer
    translate([0, -eps, puck_z]) rotate([-90, 0, 0]) {
        cylinder(r = pocket_r, h = pocket_depth + eps);
        cylinder(r1 = pocket_r + 0.6, r2 = pocket_r, h = 0.6);
    }
    // cable exit slot through the bottom of the rim
    translate([-cable_exit_w/2, -eps, puck_z - cup_r - 1])
        cube([cable_exit_w, pocket_depth + eps, cup_r + 1]);
    // cable groove down the post's front face, stopping below the neck
    translate([-cable_w/2, post_y - eps, -base_t])
        cube([cable_w, cable_depth + eps, puck_z - neck_d/2 - 3 + base_t]);
}

// Open-topped groove in the base top: forward out of the post, sideways
// past the post, then straight to the back edge.
module base_groove() {
    side_x = post_w/2 + 6;
    fwd_y = post_y - cable_w/2 - 2;
    pts = [[0, post_y + cable_depth/2], [0, fwd_y], [side_x, fwd_y], [side_x, base_back + 5]];
    for (i = [0 : len(pts) - 2])
        hull() for (p = [pts[i], pts[i + 1]])
            translate([p[0], p[1], -cable_depth]) cylinder(d = cable_w, h = cable_depth + eps, $fn = 32);
}

module gusset() {
    hull() {
        translate([-gusset_w/2, (post_y + post_t) * cos(tilt) - 1, -1])
            cube([gusset_w, gusset_len, 1]);
        leaning() translate([-gusset_w/2, post_y + post_t - 1, 0])
            cube([gusset_w, 1, gusset_h]);
    }
}

module stand() {
    difference() {
        union() {
            base();
            gusset();
            intersection() {
                leaning() difference() { upper_solid(); upper_cuts(); }
                // trim anything that dips below the base
                translate([-200, -200, -base_t]) cube([400, 400, 400]);
            }
        }
        base_groove();
    }
}

// Phone (Pro Max) hanging on the puck, for checking clearances.
module ghost_phone() {
    leaning() translate([0, -(puck_t - pocket_depth) - 8.75, puck_z])
        translate([-78/2, 0, -163.4 * 0.48]) cube([78, 8.75, 163.4]);
}

// Just the pocket with a 1 mm floor, printed pocket-up: a quick puck fit check.
module fit_test() {
    t = pocket_depth + 1;
    intersection() {
        translate([0, 0, t]) rotate([-90, 0, 0]) translate([0, 0, -puck_z])
            difference() { cup_solid(); upper_cuts(); }
        translate([-50, -50, 0]) cube([100, 100, t]);
    }
}

if (part == "stand") stand();
if (part == "fit_test") fit_test();
if (part == "preview") { stand(); %ghost_phone(); }
