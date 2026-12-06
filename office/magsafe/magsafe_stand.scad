// Desk stand that holds a MagSafe charging puck up in the air so an iPhone
// hangs off it by the magnet alone. Nothing touches the phone except the puck.
//
// Side view (phone side on the left):
//
//        __
//   |O)_/  |   cup on an arm that slopes down and forward from the top
//          |   of a round post at the back of the base
//          |
//   _______|__
//
// Coordinates: X = width, Y = depth (+Y is toward the back), Z = up.
// The puck faces -Y (toward the user); its centre is at (0, 0, puck_z).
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
//
// Printing: base down. The cup hangs in the air, so it needs supports under
// its lower rim (tree supports work); everything else is self-supporting.

/* [Puck] */
puck_d = 54.8;        // puck diameter (pixel estimate)
puck_t = 6.0;         // puck thickness (guess; only used by the preview ghost)
puck_clear = 0.4;     // radial clearance in the pocket
pocket_depth = 3.0;   // how deep the puck sits; the rest sticks out to meet the phone
cable_exit_w = 7.0;   // slot in the rim where the cable leaves the puck edge
cable_exit_angle = 90; // where the slot is, degrees round the rim seen from the
                       // front (90 = top, toward the arm; 270 = bottom)

/* [Cable] */
cable_w = 4.5;        // groove width for the cable (press-in)
cable_depth = 4.5;    // groove depth

/* [Stand] */
puck_z = 100;         // puck centre above the base top. The phone's bottom
                      // sits ~79 mm below it in portrait: ~20 mm clearance.
cup_tilt = 10;        // cup leans back this much (deg)
cup_wall = 3.0;       // ring around the puck
cup_floor = 3.0;      // material behind the puck

pole_d = 18;
arm_d = 18;
arm_reach = 35;       // horizontal distance from the cup's back to the pole axis
arm_angle = 45;       // arm slope (deg above horizontal, rising toward the pole)
pole_fillet = 8;      // flare where the pole meets the base
flare_r = 20;         // radius where the arm's root meets the cup's back
flare_len = 28;       // how far along the arm the root eases into the arm
cup_back_r = 2.5;     // round on the cup's back edge
crotch_arm = 30;      // fillet under the pole/arm joint: reach along the arm
crotch_pole = 55;     //   and down the pole

base_w = 90;
base_front = -40;     // Y of the base's front edge
base_behind = 30;     // how far the base runs behind the pole axis
base_t = 8;
base_r = 20;          // corner radius

part = "stand";

$fn = 64;
eps = 0.01;

pocket_r = puck_d / 2 + puck_clear;
cup_r = pocket_r + cup_wall;
cup_depth = pocket_depth + cup_floor;

// Cup frame: origin at the puck centre on the cup's front face, cup axis +Y.
module cup_frame() { translate([0, 0, puck_z]) rotate([-cup_tilt, 0, 0]) children(); }

// Arm runs from A (the cup's back centre) to B (the top of the pole).
u = [0, cos(arm_angle), sin(arm_angle)];   // arm direction, A -> B
n = [0, -u[2], u[1]];                      // arm's top-side normal
A = [0, cup_depth * cos(cup_tilt), puck_z + cup_depth * sin(cup_tilt)];
pole_y = A[1] + arm_reach;
B = [0, pole_y, A[2] + arm_reach * tan(arm_angle)];
base_back = pole_y + base_behind;

module capsule(p, q, d) { hull() { translate(p) sphere(d = d); translate(q) sphere(d = d); } }

module rounded_rect(w, y0, y1, r) {
    hull() for (x = [-w/2 + r, w/2 - r], y = [y0 + r, y1 - r])
        translate([x, y]) circle(r = r);
}

module base() {
    translate([0, 0, -base_t])
        linear_extrude(base_t) rounded_rect(base_w, base_front, base_back, base_r);
}

// Cup with a softly rounded rim: 1 mm round on the front edge, cup_back_r
// on the back edge.
module cup_solid() {
    cup_frame() rotate([-90, 0, 0]) rotate_extrude($fn = 128)
        hull() {
            square([1, cup_depth]);
            translate([cup_r - 1, 1]) circle(r = 1, $fn = 24);
            translate([cup_r - cup_back_r, cup_depth - cup_back_r]) circle(r = cup_back_r, $fn = 24);
        }
}

// Flared root where the arm grows out of the cup's back: a run of balls
// along the arm whose radius eases from flare_r down to the arm's, hulled
// pairwise, starting from a disc on the cup's back. Clipped so nothing
// pokes through the front of the cup.
module arm_flare() {
    steps = 16;
    ra = arm_d / 2;
    function r(k) = ra + (flare_r - ra) * pow(1 - k / steps, 2);
    function p(k) = A + u * (flare_len * k / steps);
    intersection() {
        union() {
            hull() {
                cup_frame() translate([0, cup_depth - 0.5, 0]) rotate([-90, 0, 0])
                    cylinder(r = flare_r, h = 0.5);
                translate(p(1)) sphere(r = r(1));
            }
            for (k = [1 : steps - 1]) hull() {
                translate(p(k)) sphere(r = r(k));
                translate(p(k + 1)) sphere(r = r(k + 1));
            }
        }
        cup_frame() translate([-100, cup_depth - 1, -100]) cube([200, 200, 200]);
    }
}

// Fillet in the crotch under the pole/arm joint: chords from a point f of
// the way down the arm leg to a point 1 - f of the way down the pole leg.
// Their envelope is a smooth curve tangent to both rods (string-art style).
module crotch_fillet() {
    steps = 16;
    d = min(arm_d, pole_d) * 0.9;
    for (k = [0 : steps]) {
        f = k / steps;
        capsule(B - u * (crotch_arm * f), B - [0, 0, crotch_pole * (1 - f)], d);
    }
}

module cup_cuts() {
    cup_frame() {
        // puck pocket, with a 0.6 mm lead-in chamfer
        translate([0, -eps, 0]) rotate([-90, 0, 0]) {
            cylinder(r = pocket_r, h = pocket_depth + eps, $fn = 128);
            cylinder(r1 = pocket_r + 0.6, r2 = pocket_r, h = 0.6, $fn = 128);
        }
        // cable exit slot through the front of the rim, swung round the cup
        // axis; seen from the front, positive angles go counterclockwise
        rotate([0, cable_exit_angle - 90, 0])
            translate([-cable_exit_w/2, -eps, 0])
                cube([cable_exit_w, pocket_depth + eps, cup_r + 1]);
    }
}

module frame_solid() {
    // start the arm half its width back along itself so its rounded end
    // stays behind the cup's face
    capsule(A + u * (arm_d / 2), B, arm_d);
    capsule([0, pole_y, -base_t / 2], B, pole_d);
    arm_flare();
    crotch_fillet();
    translate([0, pole_y, 0])
        cylinder(r1 = pole_d/2 + pole_fillet, r2 = pole_d/2, h = pole_fillet);
}

// Groove along the top of the arm, over the pole's top and down its back,
// then along the base to its back edge. Every part is open, so the cable
// presses in with its plug still on.
module cable_groove() {
    // A groove is a ball of the cable's width swept along a path, hulled
    // with a copy pushed outward so the slot is open to the surface.
    // Each path point is [axis point, outward unit vector, rod radius].
    module slot(pts) {
        for (i = [0 : len(pts) - 2]) hull() for (p = [pts[i], pts[i + 1]]) {
            c = p[0] + p[1] * (p[2] - cable_depth + cable_w/2);
            translate(c) sphere(d = cable_w, $fn = 24);
            translate(c + p[1] * cable_depth) sphere(d = cable_w, $fn = 24);
        }
    }
    ra = arm_d / 2;
    rp = pole_d / 2;
    // start far enough along the arm that the cutter stays clear of the cup
    slot([[A + u * (ra + 12), n, ra], [B, n, ra]]);
    // over the pole top, from the arm's top side round to straight back (+Y)
    slot([for (a = [90 + arm_angle : -15 : 0]) [B, [0, cos(a), sin(a)], rp]]);
    // down the pole's back
    slot([[B, [0, 1, 0], rp], [[0, pole_y, 0], [0, 1, 0], rp]]);
    poff = rp - cable_depth + cable_w/2;
    // base: open-topped groove from the pole's back to the base's back edge,
    // cut through the fillet flare as well
    hull() for (y = [pole_y + poff, base_back + 5])
        translate([0, y, -cable_depth]) cylinder(d = cable_w, h = cable_depth + pole_fillet + 1, $fn = 32);
}

module stand() {
    difference() {
        union() {
            base();
            cup_solid();
            frame_solid();
        }
        cup_cuts();
        cable_groove();
        translate([-200, -200, -base_t - 50]) cube([400, 400, 50]);
    }
}

// Phone (Pro Max) hanging on the puck, for checking clearances.
module ghost_phone() {
    cup_frame() translate([0, -(puck_t - pocket_depth) - 8.75, 0])
        translate([-78/2, 0, -163.4 * 0.48]) cube([78, 8.75, 163.4]);
}

// Just the pocket with a 1 mm floor, printed pocket-up: a quick puck fit check.
module fit_test() {
    t = pocket_depth + 1;
    intersection() {
        translate([0, 0, t]) rotate([-90, 0, 0])
            rotate([cup_tilt, 0, 0]) translate([0, 0, -puck_z])
                difference() { cup_solid(); cup_cuts(); }
        translate([-50, -50, 0]) cube([100, 100, t]);
    }
}

if (part == "stand") stand();
if (part == "fit_test") fit_test();
if (part == "preview") { stand(); %ghost_phone(); }
