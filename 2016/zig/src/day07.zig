const std = @import("std");
const expectEqual = std.testing.expectEqual;
const expectEqualSlices = std.testing.expectEqualSlices;
const assert = std.debug.assert;

pub fn main() !void {
    const input = @embedFile("inputs/day07.txt");
    const p1 = solve(input, false);
    const p2 = solve(input, true);
    std.debug.print("Part 1: {d}\n", .{p1});
    std.debug.print("Part 2: {d}\n", .{p2});
}

fn solve(input: []const u8, part2: bool) u32 {
    var it = std.mem.tokenizeAny(u8, input, "\n\r");
    var count: u32 = 0;
    while (it.next()) |ip| {
        if ((!part2 and supports_tls(ip)) or
            (part2 and supports_ssl(ip)))
        {
            count += 1;
        }
    }
    return count;
}

fn supports_tls(ip: []const u8) bool {
    var it = std.mem.splitAny(u8, ip, "[]");
    var hypernet = false;
    var abba_outside = false;
    while (it.next()) |part| {
        if (contains_abba(part)) {
            if (hypernet) {
                return false;
            } else {
                abba_outside = true;
            }
        }
        hypernet = !hypernet;
    }
    return abba_outside;
}

fn contains_abba(string: []const u8) bool {
    for (0..string.len - 3) |i| {
        if (string[i] == string[i + 3] and
            string[i + 1] == string[i + 2] and
            string[i] != string[i + 1])
        {
            return true;
        }
    }
    return false;
}

fn supports_ssl(ip: []const u8) bool {
    var abas: [26][26]bool = @splat(@splat(false));
    var it = std.mem.splitAny(u8, ip, "[]");
    var net_idx: u32 = 0;
    while (it.next()) |part| : (net_idx += 1) {
        if (net_idx % 2 == 1) { // skip hypernets
            continue;
        }
        for (0..part.len - 2) |i| {
            if (part[i] == part[i + 2] and part[i] != part[i + 1]) {
                abas[part[i] - 'a'][part[i + 1] - 'a'] = true;
            }
        }
    }
    it = std.mem.splitAny(u8, ip, "[]");
    net_idx = 0;
    while (it.next()) |part| : (net_idx += 1) {
        if (net_idx % 2 == 0) { // skip non-hypernets
            continue;
        }
        for (0..part.len - 2) |i| {
            if (part[i] == part[i + 2] and part[i] != part[i + 1] and
                abas[part[i + 1] - 'a'][part[i] - 'a'])
            {
                return true;
            }
        }
    }
    return false;
}

test "p1" {
    try expectEqual(true, supports_tls("abba[mnop]qrst"));
    try expectEqual(false, supports_tls("abcd[bddb]xyyx"));
    try expectEqual(false, supports_tls("aaaa[qwer]tyui"));
    try expectEqual(true, supports_tls("ioxxoj[asdfgh]zxcvbn"));
}

test "p2" {
    try expectEqual(true, supports_ssl("aba[bab]xyz"));
    try expectEqual(false, supports_ssl("xyx[xyx]xyx"));
    try expectEqual(true, supports_ssl("aaa[kek]eke"));
    try expectEqual(true, supports_ssl("zazbz[bzb]cdb"));
}
