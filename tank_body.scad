// Tank body, open frame, narrow enough to sit between the tracks.
//   - The battery lies along the chassis in a tunnel under the deck and slides out the back.
//   - The deck carries four boards in two columns: power at the back (MDD3A, buck),
//     logic at the front (main board, ESP32). The servo stands in the middle.
//   - The four receivers are small boards cut from a 2x8 cm board, one at each side of
//     the deck. Each TSOP38238 stands on its long legs so its lens sits a little below
//     the gun: a level gun then hits the other tank and passes over our own receivers.
//   - No screws for the boards: each drops into a cup at each corner, which lifts it and
//     keeps it from sliding. The servo is screwed down by its tabs.
// Sizes are in mm. x points forward, y to the left, z up from the floor.

/* [View] */
show_chassis = true;
show_parts = true;     // battery and electronics, for reference only
show_printed = true;
show_labels = false;
show_sweep = false;    // the space the gun sweeps through
show_beam = false;     // the IR beam, +-10 degrees around the barrel axis
beam_len = 400;
pair_gap = 0;          // > 0 adds a second tank this far in front of the first
explode = 0;           // lift each layer by this much to look inside

$fn = 40;

// ---------------------------------------------------------------------------
// Sizes from the parts' own documents. Do not change these.
// ---------------------------------------------------------------------------

// DFRobot Black Gladiator ROB0153: 193 x 163 x 60 mm assembled, 2 mm aluminium base.
// The photos show 193 is across both tracks and 163 is along them.
chassis_wid = 193;
chassis_len = 163;
chassis_h = 60;
plate_thk = 2;

// Tenergy 11401-01, 9.6 V 2000 mAh flat pack. Shops list 101.6-104 x 58-59 x 13-16 mm
// and a ruler gives 100 x 60 x 15 mm; each side uses the larger value.
battery = [104, 60, 16];

// Waveshare ESP32-S3-DEV-KIT-N8R8: 63.30 x 25.40 mm, 2.0 mm holes 1.80 mm from the
// edges, pin rows 22.86 mm apart.
esp32_size = [63.3, 25.4, 1.6];
esp32_holes = [for (x = [-1, 1], y = [-1, 1]) [x * (63.3 / 2 - 1.8), y * (25.4 / 2 - 1.8)]];
esp32_hole_d = 2;

// ELEGOO perfboards, 1.6 mm thick, 2.54 mm pitch. 4x6 cm is 20 x 14 holes with a 2 mm
// hole in each corner. 2x8 cm is 28 x 6 holes, cut into receiver pieces 20 mm wide;
// rx_lens below gives the length of each piece as cut.
main_size = [60, 40, 1.6];
main_holes = [for (x = [-1, 1], y = [-1, 1]) [x * (60 / 2 - 2.5), y * (40 / 2 - 2.5)]];
main_hole_d = 2;
rx_size = [27, 20, 1.6];  // the longest piece; each spot uses its own length from rx_lens

// Cytron MDD3A: 48.26 x 41.66 mm, four 3 mm holes 43.18 x 36.58 mm apart.
mdd3a_size = [48.26, 41.66, 1.6];
mdd3a_holes = [for (x = [-1, 1], y = [-1, 1]) [x * 43.18 / 2, y * 36.58 / 2]];
mdd3a_hole_d = 3;

// DFRobot DFR0831: 43.5 x 20.3 x 5.5 mm, no mounting holes.
buck_size = [43.5, 20.3, 1.6];

// Tower Pro MG90S body: 22.8 x 12.2 x 28.5 mm.
servo_body = [22.8, 12.2, 28.5];

// Vishay TSOP38238 (Minicast): 5 x 4.8 x 6.95 mm. Vishay TSAL6100: 5 mm LED.
tsop = [5, 4.8, 6.95];
led_d = 5;

// Panasonic ECA-1CM471 (C3): 8 x 11.5 mm.
c3 = [8, 11.5];

// 2.54 mm pin header (2.5 mm plastic, about 6 mm pin) with a Dupont plug (about 14 mm).
header_h = 8.5;
plug_h = 2.5 + 14;

// ---------------------------------------------------------------------------
// Sizes measured with a ruler
// ---------------------------------------------------------------------------

plate_len = 139;
plate_wid = 80;
track_gap = 16;        // from each long edge of the plate to the inside of the track
track_wid = (chassis_wid - plate_wid) / 2 - track_gap;

// Length of the receiver piece at each spot, as cut. The shortest go front and back,
// where the space is tightest.
rx_lens = [["rx_front", 25], ["rx_back", 26], ["rx_left", 27], ["rx_right", 27]];
function rx_size_of(name) = [[for (p = rx_lens) if (p[0] == name) p[1]][0], rx_size.y, rx_size.z];

// ---------------------------------------------------------------------------
// Sizes from photos and guesses, some checked with a ruler
// ---------------------------------------------------------------------------

plate_top = 48;        // guess, top of the metal plate above the floor; only moves the picture

// Holes in the chassis plate, estimated from an oblique photo, good to about 2 mm. The
// end with the big round hole is the front; the motor wires come up through that hole.
plate_holes = [        // [x, y, diameter]
    [-12.6, 30.5, 3.7], [-12.6, -30.5, 3.7], [6.4, 0, 3.7], [26.4, 0, 3.7], [42.9, 0, 15],
    [-61.7, 22.5, 2.5], [-61.7, -22.5, 2.5], [-58, 23.2, 2.5], [-58, -23.2, 2.5],
    [-42.3, 22.5, 2.5], [-42.3, -22.5, 2.5], [-29.3, 22.5, 2.5],
    [41, 22.6, 2.5], [41, -22.6, 2.5], [60.4, 22.4, 2.5], [60.4, -22.4, 2.5],
];
plate_slots = [        // [x from, x to, y, width]
    [-62.5, -31.5, 30.5, 3.5], [-62.5, -31.5, -30.5, 3.5],
    [28.8, 60.8, 30.5, 3.5], [28.8, 60.8, -30.5, 3.5],
    [24.8, 61.5, 14.1, 3.5], [24.8, 61.5, -14.1, 3.5],
];

// Guessed, then checked with a ruler: about right
servo_tab_z = 18;      // underside of the MG90S tabs above its bottom: about 18 with a caliper
servo_tab_len = 32.5;  // tab to tab
servo_shaft_x = 5.9;   // shaft centre to the near end of the body
servo_hole_dist = 27.8; // centre to centre of the two tab screw holes

// MG90S double-arm horn and output shaft, measured with a caliper (hub width from a photo).
// Each arm narrows from the hub to a round tip.
horn_len = 31.2;       // tip to tip
horn_hub_d = 6.7;
horn_root_w = 4.8;     // arm width where it meets the hub
horn_tip_d = 3.8;      // arm width at the outermost hole
horn_thk = 2;          // thickness of the arms
horn_hub_h = 4.6;      // the hub, top to bottom; it sticks out below the arms and a little above
horn_hub_rise = 1;     // how far the hub sticks out above the arms: under 1 mm
horn_top_d = horn_hub_d; // width of the part of the hub above the arms
horn_ramp_r = 0;       // some horns' arms thicken into the hub top out to this radius; 0 for none
shaft_top_h = 32.2;    // bottom of the servo to the top of the shaft
horn_top_h = 34.1;     // bottom of the servo to the top of the hub, pressed on

// TSAL6100 flange and length, typical for a 5 mm LED; check against the part
led_flange_d = 5.8;
led_len = 8.6;

// TSOP38238 legs, from the bottom of the body to the tips: 23 mm with a ruler. They go
// through the board and keep about 1 mm below it for the solder.
tsop_leg_len = 23;
tsop_leg_max = tsop_leg_len - rx_size.z - 1;

// ---------------------------------------------------------------------------
// Design choices
// ---------------------------------------------------------------------------

post_d = 8;            // posts that hold the deck up over the battery
deck_len = 158;
deck_wid = 106;
deck_thk = 3;
deck_gap = 3;          // space between the top of the battery and the deck
standoff = 4;          // boards sit on corner pads this tall, clear of their solder joints
gun_reach = 60;        // from the servo shaft to the muzzle
barrel_od = 10;
barrel_bore = 7;       // the LED with two Dupont sockets on its legs, taped, slides through it
muzzle_d = 5.2;        // the LED body fits; its flange stops here
shroud_len = 6;        // tube in front of the LED that narrows the beam
gun_above_horn = 4.6;  // barrel axis above the top of the horn, leaving a floor over the horn pocket
horn_gap = 0.4;        // play around the horn in its pocket, for hot glue and print error
barrel_depression = 0; // degrees the gun points down
rx_below_gun = 12;     // receiver lenses sit this far below the barrel axis

// Corner cups hold every board and the servo, with no screws
corner_gap = 0.4;      // play around a part in its cups, loose on purpose
corner_wall = 1.2;     // wall thickness of a cup
corner_arm = 5;        // how far each wall runs along the edge from the corner
corner_rise = 1.5;     // how far the walls rise above the top of a board
corner_pad = 4;        // size of the square pad that lifts each board corner
corner_room = corner_gap + corner_wall;  // space a cup takes outside an edge
servo_cable_w = 9.5;   // notch in the servo blocks; the 7.5 x 2.6 mm plug passes through flat
servo_cable_h = 8.5;   // the cable leaves the servo up to about 5.3 mm above its bottom (photo)
servo_gap = 0.5;       // play at each end of the servo between its blocks
servo_block_w = 14;    // wider than the servo, so the legs beside the notch stay solid

// Heights derived from the values above
deck_z = plate_top + battery.z + deck_gap;
deck_top = deck_z + deck_thk;
board_z = deck_top + standoff;
battery_rear = -plate_len / 2;
battery_front = battery_rear + battery.x;
horn_top = deck_top + horn_top_h - horn_hub_rise;  // top of the arms
gun_z = horn_top + gun_above_horn;
rx_lens_z = gun_z - rx_below_gun;
tsop_leg = rx_lens_z - tsop.z / 2 - (board_z + rx_size.z);  // leg left above the board

echo(str("gun axis ", gun_z, " mm, receiver lens ", rx_lens_z, " mm, TSOP legs ",
         tsop_leg, " mm above the board, TSOP top ", rx_lens_z + tsop.z / 2,
         " mm vs barrel bottom ", gun_z - barrel_od / 2, " mm"));
assert(tsop_leg <= tsop_leg_max, "the TSOP legs are not long enough");

printed_color = "#e8a23a";
gun_color = "#d9822b";

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

// A box centered in x and y, from z = 0 up, with rounded vertical edges.
module rounded_box(size, r) {
    linear_extrude(size.z)
        offset(r) square([size.x - 2 * r, size.y - 2 * r], center = true);
}

// A bare board centered in x and y, from z = 0 up.
module board(size, c) {
    color(c) translate([-size.x / 2, -size.y / 2, 0]) cube(size);
}

module label(txt, z, size = 5) {
    if (show_labels)
        color("black") translate([0, 0, z])
            linear_extrude(0.5) text(txt, size = size, halign = "center", valign = "center");
}

// Where each board sits on the deck, as a transform on its children. The board's
// centre goes to the given point. Boards at the deck edges sit just far enough in for
// their corner cups.
module at(name) {
    in = corner_room + 0.8;  // also clears the rounded corners of the deck
    // ESP32 on the MDD3A side and the main board on the buck side, so their wires are short
    if (name == "esp32")
        translate([deck_len / 2 - in - esp32_size.x / 2, deck_wid / 2 - in - esp32_size.y / 2, 0])
            rotate([0, 0, 180]) children();
    if (name == "main")
        translate([deck_len / 2 - in - main_size.x / 2, -deck_wid / 2 + in + main_size.y / 2, 0]) children();
    if (name == "mdd3a")
        translate([-deck_len / 2 + in + mdd3a_size.x / 2, deck_wid / 2 - in - mdd3a_size.y / 2, 0]) children();
    if (name == "buck")
        translate([-deck_len / 2 + in + buck_size.x / 2, -deck_wid / 2 + in + buck_size.y / 2, 0]) children();
    if (name == "rx_front") translate([deck_len / 2 - in - rx_size.y / 2, 7.3, 0]) rotate([0, 0, -90]) children();
    if (name == "rx_back") translate([-deck_len / 2 + in + rx_size.y / 2, -10.7, 0]) rotate([0, 0, 90]) children();
    if (name == "rx_left") translate([-6.5, deck_wid / 2 - in - rx_size.y / 2, 0]) children();
    if (name == "rx_right") translate([-6.5, -deck_wid / 2 + in + rx_size.y / 2, 0]) rotate([0, 0, 180]) children();
}

rx_names = ["rx_front", "rx_back", "rx_left", "rx_right"];
board_names = concat(["esp32", "main", "mdd3a", "buck"], rx_names);
function is_rx(name) = len([for (n = rx_names) if (n == name) n]) > 0;

// ---------------------------------------------------------------------------
// Reference parts (not printed)
// ---------------------------------------------------------------------------

module chassis() {
    for (s = [-1, 1])
        color("#2b2b2b")
            translate([0, s * (chassis_wid - track_wid) / 2, 0])
                rotate([90, 0, 0])
                    linear_extrude(track_wid, center = true)
                        hull() {
                            translate([-(chassis_len - chassis_h) / 2, chassis_h / 2])
                                circle(d = chassis_h);
                            translate([(chassis_len - chassis_h) / 2, chassis_h / 2])
                                circle(d = chassis_h);
                        }
    color("#4a4a4a")
        difference() {
            translate([0, 0, plate_top - plate_thk])
                rounded_box([plate_len, plate_wid, plate_thk], 3);
            for (h = plate_holes)
                translate([h.x, h.y, plate_top - plate_thk - 1]) cylinder(d = h[2], h = plate_thk + 2);
            for (s = plate_slots)
                translate([0, 0, plate_top - plate_thk - 1])
                    linear_extrude(plate_thk + 2)
                        hull() for (x = [s[0], s[1]]) translate([x, s[2]]) circle(d = s[3]);
        }
}

module esp32() {
    board(esp32_size, "#202020");
    // Module shield, USB-C on the -x end, pin headers pointing up
    color("silver") translate([esp32_size.x / 2 - 22, -9, 1.6]) cube([18, 18, 3.2]);
    color("silver") translate([-esp32_size.x / 2 - 1, -4.5, 1.6]) cube([7.5, 9, 3.2]);
    for (s = [-1, 1]) {
        color("#111")
            translate([-esp32_size.x / 2 + 3.8, s * 11.43 - 1.25, 1.6])
                cube([esp32_size.x - 7.6, 2.5, 2.5]);
        color("gold")
            for (i = [0:21])
                translate([-esp32_size.x / 2 + 5.05 + i * 2.54, s * 11.43, 1.6])
                    cylinder(d = 0.64, h = header_h, $fn = 6);
    }
    label("ESP32", 12);
}

module main_board() {
    board(main_size, "#1d6b34");
    color("#222") translate([-14, 8, 1.6]) cylinder(d = c3.x, h = c3.y);
    color("#111") translate([14, -14, 1.6]) cube([10, 5, header_h]);
    label("MAIN", 15);
}

module mdd3a() {
    board(mdd3a_size, "#151515");
    color("#333") translate([-mdd3a_size.x / 2 + 0.5, -15.25, 1.6])
        cube([7.5, 30.5, 10]);                                             // terminals
    color("#111") translate([mdd3a_size.x / 2 - 4, -7.62, 1.6]) cube([2.5, 15.24, header_h]);
    label("MDD3A", 13);
}

module buck() {
    board(buck_size, "#1f3f8f");
    color("#555") translate([-6, -4, 1.6]) cube([8, 8, 4]);
    label("BUCK", 7, 4);
}

// MG90S with the output shaft at the origin and the body toward -x.
module servo() {
    near = servo_shaft_x;
    far = servo_body.x - near;
    color("#2c2c2c") {
        translate([-far, -servo_body.y / 2, 0]) cube(servo_body);
        translate([-far - (servo_tab_len - servo_body.x) / 2, -servo_body.y / 2, servo_tab_z])
            cube([servo_tab_len, servo_body.y, 2.5]);
    }
    color("white") {
        translate([0, 0, servo_body.z]) cylinder(d = 4.8, h = shaft_top_h - servo_body.z);
        translate([0, 0, horn_top_h - horn_hub_rise - horn_thk]) linear_extrude(horn_thk) horn_shape();
        translate([0, 0, horn_top_h - horn_hub_h]) cylinder(d = horn_hub_d, h = horn_hub_h);
    }
}

// Receiver, long side along x. The TSOP38238 stands on its legs at the +y edge and
// looks out along +y. The 3-pin header sits at the inner edge.
module rx_board(size = rx_size) {
    board(size, "#1d6b34");
    translate([0, rx_size.y / 2 - 3.5, rx_size.z]) {
        color("silver")
            for (x = [-2.54, 0, 2.54]) translate([x, 0, 0]) cylinder(d = 0.5, h = tsop_leg, $fn = 6);
        translate([0, 0, tsop_leg]) {
            color("#111") translate([-tsop.x / 2, -tsop.y / 2, 0]) cube(tsop);
            color("#333") translate([0, tsop.y / 2, tsop.z / 2]) rotate([-90, 0, 0]) cylinder(d = 3.5, h = 1.2);
        }
    }
    color("#111") translate([-3.8, -rx_size.y / 2 + 1, rx_size.z]) cube([7.6, 2.5, header_h]);
    label("RX", 6, 4);
}

module battery_pack() {
    color("#c0392b")
        translate([battery_rear + battery.x / 2, 0, plate_top]) rounded_box(battery, 3);
}

// One electronic part in its place, picked by name. "rx" means all four receivers.
module placed(name) {
    if (name == "servo") translate([0, 0, deck_top]) servo();
    else if (name == "rx") for (n = rx_names) placed(n);
    else at(name) translate([0, 0, board_z]) {
        if (name == "esp32") esp32();
        if (name == "main") main_board();
        if (name == "mdd3a") mdd3a();
        if (name == "buck") buck();
        if (is_rx(name)) rx_board(rx_size_of(name));
    }
}

part_names = ["esp32", "main", "mdd3a", "buck", "servo", "rx"];

module electronics() {
    for (name = part_names) placed(name);
}

// ---------------------------------------------------------------------------
// Printed parts
// ---------------------------------------------------------------------------

// The deck, held up by six posts standing on the chassis plate in two rows beside the
// battery, evenly spaced along it, on the solid strip between the battery and the plate
// edge. The battery is taped to the plate between the rows. The deck and the posts are
// printed apart and glued together.
module deck() {
    deck_plate();
    deck_posts();
}

module deck_plate() {
    color(printed_color)
        difference() {
            translate([0, 0, deck_z]) rounded_box([deck_len, deck_wid, deck_thk], 2);
            // Slots for wires: over the big hole in the chassis plate, and beside the battery
            for (p = [[42.9, 0], [-24.6, 40], [-24.6, -40]])
                translate([p.x, p.y, deck_z - 1])
                    linear_extrude(deck_thk + 2) offset(1) square([2, 8], center = true);
        }
}

module deck_posts() {
    color(printed_color)
        for (x = [-60, 0, 60], y = [-36, 36])
            translate([x, y, plate_top]) cylinder(d = post_d, h = deck_z - plate_top);
}

// One corner cup in its own frame: the corner is at the origin with the part toward +x
// and +y, and z = 0 is the top of the deck. A pad z0 tall lifts the corner and two short
// walls h tall keep it from sliding. Nothing presses on the part: it just drops in.
module corner_cup(z0, h) {
    if (z0 > 0) cube([corner_pad, corner_pad, z0]);
    translate([-corner_room, -corner_room, 0]) {
        cube([corner_arm + corner_room, corner_wall, h]);
        cube([corner_wall, corner_arm + corner_room, h]);
    }
}

// A cup at each corner of a part of the given size, centered at the origin.
module corner_cups(size, z0, h) {
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * size.x / 2, sy * size.y / 2, deck_top])
            mirror([sx > 0 ? 1 : 0, 0, 0]) mirror([0, sy > 0 ? 1 : 0, 0])
                corner_cup(z0, h);
}

// What holds each board: a cup at each corner, with no screws.
module mount(name) {
    size = name == "esp32" ? esp32_size
         : name == "main" ? main_size
         : name == "mdd3a" ? mdd3a_size
         : name == "buck" ? buck_size
         : rx_size_of(name);
    color(printed_color) at(name) corner_cups(size, standoff, standoff + size.z + corner_rise);
}

// Two blocks under the servo tabs, each with a pilot hole for the screw that comes with
// the servo, and a notch at the bottom for the cable. The cable leaves the body near its
// bottom at one end; both blocks have the notch so the servo can face either way.
module servo_holder() {
    far = servo_body.x - servo_shaft_x;
    tab_out = (servo_tab_len - servo_body.x) / 2;
    center = servo_shaft_x - servo_body.x / 2;
    block_x = [-far - tab_out - servo_gap, servo_shaft_x + servo_gap];
    color(printed_color)
        difference() {
            for (x = block_x)
                translate([x, -servo_block_w / 2, deck_top]) cube([tab_out, servo_block_w, servo_tab_z]);
            // The screw goes about 6 mm into the block; a shorter hole leaves more over the notch
            for (s = [-1, 1])
                translate([center + s * servo_hole_dist / 2, 0, deck_top + servo_tab_z - 7])
                    cylinder(d = 1.6, h = 8);
            for (x = block_x)
                translate([x - 1, -servo_cable_w / 2, deck_top - 1])
                    cube([tab_out + 2, servo_cable_w, servo_cable_h + 1]);
        }
}

module mounts() {
    for (n = board_names) mount(n);
    servo_holder();
}

// The double-arm servo horn seen from above, arms along x.
module horn_shape() {
    root_x = sqrt(pow(horn_hub_d / 2, 2) - pow(horn_root_w / 2, 2));  // where an arm meets the hub
    tip_x = (horn_len - horn_tip_d) / 2;
    circle(d = horn_hub_d);
    for (s = [-1, 1]) hull() {
        translate([s * root_x, 0]) square([0.01, horn_root_w], center = true);
        translate([s * tip_x, 0]) circle(d = horn_tip_d);
    }
}

// The gun, printed as one part: a hub over the servo horn and a hollow barrel.
//   - The horn presses into a pocket under the hub, held with a little glue. The horn
//     screw goes in through the hole in the top of the hub.
//   - The LED, with Dupont sockets pushed on its legs and taped, goes in from the back of
//     the hub and slides along the bore until its flange stops where the muzzle narrows.
//     The wires come out at the back of the hub.
//   - Print it upside down: the top of the hub and of the barrel is flat for the bed.
module gun() {
    hub_w = max(horn_hub_d, barrel_od) + 4;
    hub_len = horn_len + 4;
    hub_z = horn_top - horn_thk;        // level with the underside of the horn arms
    top_z = gun_z + barrel_od / 2 - 0.5;
    led_x = gun_reach - shroud_len - led_len + 1;  // the step the LED flange stops at
    module along_barrel() {
        translate([0, 0, gun_z]) rotate([0, 90 + barrel_depression, 0]) children();
    }
    color(gun_color) difference() {
        union() {
            translate([0, 0, hub_z]) linear_extrude(top_z - hub_z)
                hull() for (s = [-1, 1]) translate([s * (hub_len - hub_w) / 2, 0]) circle(d = hub_w);
            intersection() {
                along_barrel() cylinder(d = barrel_od, h = gun_reach);
                translate([-1, -barrel_od, 0]) cube([gun_reach + 2, 2 * barrel_od, top_z]);
            }
        }
        // Pocket for the horn and the hole for its screw
        translate([0, 0, hub_z - 1]) linear_extrude(horn_thk + 1.3) offset(horn_gap) horn_shape();
        translate([0, 0, hub_z - 1]) cylinder(d = horn_hub_d + 2 * horn_gap, h = horn_thk + horn_hub_rise + 1.3);
        translate([0, 0, hub_z]) cylinder(d = 5, h = top_z - hub_z + 1);
        // Bore from the back of the hub to the LED flange, then the narrow muzzle
        along_barrel() {
            translate([0, 0, -hub_len]) cylinder(d = barrel_bore, h = hub_len + led_x);
            cylinder(d = muzzle_d, h = gun_reach + 1);
        }
    }
    along_barrel() {
            if (show_parts) color("#7a5cff") {
                translate([0, 0, led_x - 1]) cylinder(d = led_flange_d, h = 1);
                translate([0, 0, led_x]) cylinder(d = led_d, h = led_len - 1);
            }
            if (show_beam && $beam_on)
                color("#ff3b3b", 0.25)
                    translate([0, 0, gun_reach])
                        cylinder(r1 = 2.5, r2 = beam_len * tan(10), h = beam_len);
        }
    if (show_sweep)
        color("#ffd84a", 0.3)
            translate([0, 0, gun_z - barrel_od / 2])
                intersection() {
                    cylinder(r = gun_reach + 2, h = barrel_od);
                    translate([0, -100, -1]) cube([200, 200, barrel_od + 2]);
                }
}

// ---------------------------------------------------------------------------
// Assembly
// ---------------------------------------------------------------------------

module tank() {
    if (show_chassis) chassis();
    if (show_parts) battery_pack();
    translate([0, 0, explode]) {
        if (show_printed) {
            deck();
            mounts();
        }
        if (show_parts) electronics();
    }
    if (show_printed) translate([0, 0, 2 * explode]) gun();
}

$beam_on = true;
tank();
// A second tank facing the first, to check that the beam reaches its receivers
if (pair_gap > 0)
    translate([chassis_len + pair_gap, 0, 0]) rotate([0, 0, 180]) let($beam_on = false) tank();
