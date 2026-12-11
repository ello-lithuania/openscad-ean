// EAN-13 and EAN-8 barcodes for OpenSCAD
// https://github.com/ello-lithuania/openscad-ean
// MIT license
//
//   use <ean.scad>
//   ean_tag("4006381333931");          // 3D printable tag
//   ean_bars("96385074", x = 1);       // bars only, 2D
//
// A code may be given with its check digit (13 or 8 digits, it is then
// verified) or without it (12 or 7 digits, it is then added).

_L = ["0001101", "0011001", "0010011", "0111101", "0100011",
      "0110001", "0101111", "0111011", "0110111", "0001011"];
_G = ["0100111", "0110011", "0011011", "0100001", "0011101",
      "0111001", "0000101", "0010001", "0001001", "0010111"];
_R = ["1110010", "1100110", "1101100", "1000010", "1011100",
      "1001110", "1010000", "1000100", "1001000", "1110100"];

// Which of L / G the left half of an EAN-13 uses, chosen by the first digit
_PARITY = ["LLLLLL", "LLGLGG", "LLGGLG", "LLGGGL", "LGLLGG",
           "LGGLLG", "LGGGLL", "LGLGLG", "LGLGGL", "LGGLGL"];

function _digit(c) = ord(c) - 48;

function _digits_only(s, i = 0) =
    i >= len(s) ? true :
    _digit(s[i]) >= 0 && _digit(s[i]) <= 9 && _digits_only(s, i + 1);

function _join(list, i = 0) = i >= len(list) ? "" : str(list[i], _join(list, i + 1));

// Weights 3, 1, 3, 1 ... counted from the last data digit
function _sum(s, n, i = 0) =
    i >= n ? 0 : _digit(s[i]) * ((n - i) % 2 == 1 ? 3 : 1) + _sum(s, n, i + 1);

// Check digit of a code that does not include it yet (12 or 7 digits)
function ean_check_digit(data) = (10 - _sum(data, len(data)) % 10) % 10;

// True when a full 13 or 8 digit code has the right check digit
function ean_is_valid(code) =
    (len(code) == 13 || len(code) == 8) && _digits_only(code) &&
    _digit(code[len(code) - 1]) ==
        (10 - _sum(code, len(code) - 1) % 10) % 10;

// The full code: adds a missing check digit, verifies a given one
function ean_full_code(code) =
    assert(is_string(code), "EAN: the code must be a string")
    assert(_digits_only(code), str("EAN: only digits are allowed: ", code))
    len(code) == 12 || len(code) == 7 ? str(code, ean_check_digit(code)) :
    assert(len(code) == 13 || len(code) == 8, str("EAN: 7, 8, 12 or 13 digits expected: ", code))
    assert(ean_is_valid(code), str("EAN: wrong check digit: ", code))
    code;

// The bar pattern as a string of 0 and 1: 95 modules for EAN-13, 67 for EAN-8
function ean_pattern(code) =
    let(c = ean_full_code(code))
    len(c) == 13
    ? str("101",
          _join([for (i = [1:6]) (_PARITY[_digit(c[0])][i - 1] == "L" ? _L : _G)[_digit(c[i])]]),
          "01010",
          _join([for (i = [7:12]) _R[_digit(c[i])]]),
          "101")
    : str("101",
          _join([for (i = [0:3]) _L[_digit(c[i])]]),
          "01010",
          _join([for (i = [4:7]) _R[_digit(c[i])]]),
          "101");

// Guard bars are drawn a little longer than the others
function _is_guard(i, n) =
    i < 3 || i >= n - 3 || (i >= (n - 5) / 2 && i < (n + 5) / 2);

// Width in modules including the quiet zones required by the standard
function ean_modules(code) =
    len(ean_full_code(code)) == 13 ? 11 + 95 + 7 : 7 + 67 + 7;

// The bars in 2D. The first bar starts at x = 0, the bars stand on y = 0.
//   x      width of one module in mm (standard size is 0.33, use 0.8+ for FDM printing)
//   height height of the normal bars
//   grow   widens (+) or narrows (-) every bar to compensate for the printer
module ean_bars(code, x = 0.8, height = 25, grow = 0) {
    p = ean_pattern(code);
    n = len(p);
    for (i = [0:n - 1])
        if (p[i] == "1") {
            guard = _is_guard(i, n);
            translate([i * x - grow / 2, guard ? -5 * x : 0])
                square([x + grow, guard ? height + 5 * x : height]);
        }
}

// The digits printed under the bars, in 2D
module ean_digits(code, x = 0.8, font = "Liberation Mono") {
    c = ean_full_code(code);
    long = len(c) == 13;
    half = long ? 6 : 4;
    left = long ? 1 : 0;
    module digit(d, at)
        translate([at * x, -2 * x])
            text(d, size = 8 * x, font = font, halign = "center", valign = "top");
    if (long) digit(c[0], -6);
    for (i = [0:half - 1]) {
        digit(c[left + i], 3 + 7 * i + 3.5);
        digit(c[left + half + i], 3 + 7 * half + 5 + 7 * i + 3.5);
    }
}

// A flat tag with raised bars and digits. Print the plate in a light colour and
// change to a dark filament at height `plate`. The corner is at [0, 0, 0].
module ean_tag(code, x = 0.8, height = 25, plate = 1.2, relief = 0.6, digits = true, grow = 0) {
    left = (len(ean_full_code(code)) == 13 ? 11 : 7) * x;
    bottom = (digits ? 13 : 8) * x;
    cube([ean_modules(code) * x, bottom + height + 3 * x, plate]);
    translate([left, bottom, plate])
        linear_extrude(relief) {
            ean_bars(code, x, height, grow);
            if (digits) ean_digits(code, x);
        }
}

// Preview when this file is opened on its own
ean_tag("4006381333931");
