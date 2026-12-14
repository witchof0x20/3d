// Under-desk mount for the female end of a 3.5 mm headphone extension cable.
// The top sticks to the underside of the desk with a Command / Velcro strip;
// the jack points at the user from the front end.
//
// End view as installed, looking into the jack:
//
//   =========================  desk + strip
//   |  ___                  |
//   | /   \     ||||        |  body: trough open at the bottom, with a
//   | | O |     ||||        |  threaded hole beside it
//   |_|   |_____||||________|
//   v  \_/      ||||           v = fulcrum rib
//   [====V======||||===]       jaw: a lever under the barrel
//              [||||]          thumbscrew
//
// The jaw rests on a rib at one edge and the thumbscrew pulls its other edge
// up, so the barrel in between is squeezed into the trough with about 2.7x
// the screw's force. A V groove takes a range of barrel sizes.
//
// The barrel can't move along its axis either way, clamp or no clamp:
//   - plugging in pushes its back shoulder against the end of the pocket,
//     where the trough narrows to the cable;
//   - unplugging pulls its front face against a thin lip at the front. The
//     body's lip only covers the top half (the trough is open below), so
//     the jaw carries a stop that stands up in front of the bottom half;
//     together they make a hole just big enough for the plug.
//
// To load: back the screw off about one turn, swing the jaw's front end out
// forward round the screw, push the barrel and cable up into the trough, swing the jaw back
// under it and tighten.
//
// Coordinates: the parts are modelled the way they print. For the body that
// is upside down: Z = 0 is the face that sticks to the desk, +Z is toward
// the floor. X = width, Y = along the cable, Y = 0 is the front (user) end.
//
// The jack sizes below are guesses at a typical moulded extension socket.
// Measure yours and set barrel_d, barrel_len and relief_d; part="fit_test"
// prints just the front end to check them.
//
// Printing: no supports. Body desk-face down, jaw groove up, screw head down.

/* [Jack] */
barrel_d = 10.0;      // diameter of the moulded barrel round the socket
barrel_len = 28.0;    // front face to where it steps down to the strain relief / cable
relief_d = 6.0;       // widest thing behind the barrel (strain relief or cable)
barrel_clear = 0.3;   // radial clearance round the barrel and the cable
front_lip = 0.9;      // how far the front lip overlaps the barrel's face (radially).
                      // A plug body wider than barrel_d - 2*front_lip stops on the
                      // lip instead of the socket; 0 removes the lip.
lip_t = 1.2;          // lip thickness: the socket sits this far behind the front face

/* [Body] */
body_len = 80;        // about an index finger; Command large strips are 19 x 92,
                      // medium 19 x 70
top_t = 6.0;          // material between the desk face and the barrel
wall_l = 5.5;         // wall on the fulcrum side of the trough
wall_mid = 3.0;       // wall between the trough and the screw hole
wall_r = 3.0;         // wall outside the screw hole
corner_r = 3.0;       // plan-view corner radius
edge_chamfer = 1.0;   // chamfer on the edges facing the room
foot_chamfer = 0.5;   // chamfer on the desk-face edge (hides elephant's foot)

/* [Clamp] */
jaw_gap = 2.0;        // air between body and jaw with the nominal barrel clamped:
                      // the range the clamp can close up for a thinner barrel
jaw_t = 6.0;          // jaw thickness
jaw_r = 8.0;          // jaw half-width (along the cable)
rib_r = 1.5;          // fulcrum rib radius
rib_seat = 0.8;       // how far the rib sits into its notch in the jaw
stop_lip = 1.0;       // how far the jaw's front stop overlaps the barrel's face
                      // (radially). Same trade-off as front_lip.
stop_fwd = 1.2;       // how far the stop stands out in front of the body
stop_w = 14.0;        // stop and arm width

/* [Screw] */
screw_d = 10.0;       // thread outer diameter
screw_pitch = 2.5;
thread_depth = 1.2;
thread_clear = 0.4;   // radial clearance in the body's threaded hole
head_d = 16.0;
head_h = 8.0;
hole_skin = 1.5;      // material left between the threaded hole and the desk face

/* [Output] */
part = "assembly";    // assembly | plate | body | jaw | screw | fit_test

$fn = 64;
eps = 0.01;

// --- derived -------------------------------------------------------------

barrel_r = barrel_d / 2;
pocket_r = barrel_r + barrel_clear;
hole_r = screw_d / 2 + thread_clear;

axis_z = top_t + pocket_r;                   // barrel axis below the desk face
jaw_face = axis_z + 0.8 * barrel_r;          // jaw's grooved face, nominal barrel
body_h = jaw_face - jaw_gap;
assert(body_h > axis_z, "jaw_gap too big: the trough must wrap past the barrel's middle");

axis_x = wall_l + pocket_r;
screw_x = axis_x + pocket_r + wall_mid + hole_r;
body_w = screw_x + hole_r + wall_r;
rib_x = wall_l - rib_r - 1.0;
rib_h = jaw_gap + rib_seat;

pocket_y0 = lip_t;
pocket_y1 = lip_t + barrel_len + 0.6;
screw_y = (pocket_y0 + pocket_y1) / 2;       // clamp on the middle of the barrel
assert(screw_y - jaw_r > corner_r, "barrel too short for this jaw");

hole_depth = body_h - hole_skin;
screw_len = jaw_t + jaw_gap + hole_depth - 2.5;

// V groove with walls 30 degrees off the jaw face: the nominal barrel touches
// it at +-30 degrees from its lowest point.
v_depth = barrel_r / sin(60) - 0.8 * barrel_r;

stop_r = barrel_r - stop_lip;                // opening left for the plug
stop_h = 0.8 * barrel_r;                     // stop reaches up to the barrel's axis
// The part of the stop behind the body's front face has to fit up the lip
// opening, and stops short of where its corners would thin to nothing.
stop_in_w = 2 * (pocket_r - front_lip) - 0.6;
stop_in_h = stop_h - stop_r / 2;

// --- helpers -------------------------------------------------------------

// Rounded-crest thread: a circle set off-centre and twisted as it rises.
// d is the outer diameter. Right-handed.
module thread(d, h) {
    ecc = thread_depth / 2;
    linear_extrude(height = h, twist = -360 * h / screw_pitch,
                   slices = ceil(h / 0.15), convexity = 4)
        translate([ecc, 0]) circle(d = d - 2 * ecc);
}

module plan(inset) {
    offset(r = corner_r - inset) offset(delta = -corner_r)
        square([body_w, body_len]);
}

// Trough section: round at the desk end, straight walls out to the open face.
module trough(r, y0, y1) {
    hull() {
        translate([axis_x, y0, axis_z]) rotate([-90, 0, 0])
            cylinder(r = r, h = y1 - y0);
        translate([axis_x - r, y0, axis_z])
            cube([2 * r, y1 - y0, body_h - axis_z + rib_h + 1]);
    }
}

// --- parts ---------------------------------------------------------------

module body() {
    difference() {
        union() {
            hull() {
                linear_extrude(eps) plan(foot_chamfer);
                translate([0, 0, foot_chamfer])
                    linear_extrude(body_h - foot_chamfer - edge_chamfer) plan(0);
                translate([0, 0, body_h - eps])
                    linear_extrude(eps) plan(edge_chamfer);
            }
            // fulcrum rib
            hull() {
                translate([rib_x, screw_y - jaw_r, body_h + rib_h - rib_r])
                    rotate([-90, 0, 0]) cylinder(r = rib_r, h = 2 * jaw_r);
                translate([rib_x - rib_r, screw_y - jaw_r, body_h - 1])
                    cube([2 * rib_r, 2 * jaw_r, 1]);
            }
        }
        // front lip opening, barrel pocket, cable channel
        trough(pocket_r - front_lip, -1, pocket_y0 + eps);
        trough(pocket_r, pocket_y0, pocket_y1);
        trough(relief_d / 2 + barrel_clear, pocket_y1 - eps, body_len + 1);
        // threaded hole, with a lead-in
        translate([screw_x, screw_y, hole_skin])
            thread(2 * hole_r, hole_depth + eps);
        translate([screw_x, screw_y, body_h - 1.2])
            cylinder(r1 = hole_r - thread_depth, r2 = hole_r + 0.3, h = 1.2 + eps);
    }
}

// Z = 0 is the face the screw head bears on; the grooved face is on top.
module jaw() {
    difference() {
        union() {
            linear_extrude(jaw_t) hull() {
                translate([screw_x, screw_y]) circle(r = jaw_r);
                translate([corner_r, screw_y]) {
                    translate([0, jaw_r - corner_r]) circle(r = corner_r);
                    translate([0, corner_r - jaw_r]) circle(r = corner_r);
                }
            }
            // arm forward under the barrel to the front stop
            translate([axis_x - stop_w / 2, -stop_fwd, 0])
                cube([stop_w, screw_y + stop_fwd, jaw_t]);
        }
        translate([screw_x, screw_y, -1])
            cylinder(d = screw_d + 0.8, h = jaw_t + 2);
        // V groove for the barrel
        translate([axis_x, pocket_y0, jaw_t]) rotate([-90, 0, 0])
            linear_extrude(screw_y + jaw_r + 1 - pocket_y0)
                polygon([[0, v_depth],
                         [-(v_depth + 1) / tan(30), -1],
                         [(v_depth + 1) / tan(30), -1]]);
        // notch the fulcrum rib sits in
        translate([rib_x, screw_y - jaw_r - 1, jaw_t - jaw_gap + rib_h - rib_r])
            rotate([-90, 0, 0]) cylinder(r = rib_r + 0.25, h = 2 * jaw_r + 2);
    }
    // front stop: stands in front of the lower half of the barrel's face
    difference() {
        union() {
            translate([axis_x - stop_w / 2, -stop_fwd, jaw_t - eps])
                cube([stop_w, stop_fwd, stop_h + eps]);
            translate([axis_x - stop_in_w / 2, -eps, jaw_t - eps])
                cube([stop_in_w, pocket_y0 + eps, stop_in_h + eps]);
        }
        translate([axis_x, -stop_fwd - 1, jaw_t + stop_h]) rotate([-90, 0, 0])
            cylinder(r = stop_r, h = stop_fwd + pocket_y0 + 2);
    }
}

// Head down at Z = 0, thread up.
module screw() {
    flutes = 12;
    difference() {
        hull() {
            cylinder(d = head_d - 2, h = head_h);
            translate([0, 0, 1]) cylinder(d = head_d, h = head_h - 2);
        }
        for (i = [0 : flutes - 1])
            rotate(i * 360 / flutes) translate([head_d / 2 + 0.6, 0, -1])
                cylinder(d = 3, h = head_h + 2, $fn = 24);
    }
    translate([0, 0, head_h - eps]) intersection() {
        thread(screw_d, screw_len);
        union() {
            cylinder(d = screw_d, h = screw_len - 1.2);
            translate([0, 0, screw_len - 1.2])
                cylinder(d1 = screw_d, d2 = screw_d - 2 * thread_depth, h = 1.2);
        }
    }
}

// Front end only: enough to check the barrel, lip, clamp and thread.
module fit_test() {
    intersection() {
        body();
        translate([-1, -1, -1])
            cube([body_w + 2, pocket_y1 + 6 + 1, body_h + rib_h + 2]);
    }
}

// As installed: desk face up, jack toward -Y.
module assembly() {
    translate([body_w, 0, 0]) rotate([0, 180, 0]) {
        body();
        color("orange") translate([0, 0, jaw_face + jaw_t]) mirror([0, 0, 1]) jaw();
        color("gray") translate([screw_x, screw_y, jaw_face + jaw_t + head_h])
            rotate([180, 0, 0]) screw();
        %translate([axis_x, pocket_y0, axis_z]) rotate([-90, 0, 0]) {
            cylinder(d = barrel_d, h = barrel_len);
            cylinder(d = relief_d - 2, h = body_len + 20);
        }
    }
}

if (part == "assembly") assembly();
else if (part == "body") body();
else if (part == "jaw") jaw();
else if (part == "screw") screw();
else if (part == "fit_test") fit_test();
else if (part == "plate") {
    body();
    translate([body_w + 5, 0, 0]) jaw();
    translate([body_w + 5 + screw_x, screw_y + jaw_r + 5 + head_d / 2, 0]) screw();
}
else assert(false, str("unknown part: ", part));
