const std = @import("std");
const expectEqual = std.testing.expectEqual;
const expectEqualSlices = std.testing.expectEqualSlices;
const assert = std.debug.assert;
const md5 = std.crypto.hash.Md5;

pub fn main() !void {
    const door_id = std.mem.trimEnd(u8, @embedFile("inputs/day05.txt"), "\n\r");
    const p1 = try part1(door_id);
    const p2 = try part2(door_id);
    std.debug.print("Part 1: {s}\n", .{p1});
    std.debug.print("Part 2: {s}\n", .{p2});
}

fn part1(door_id: []const u8) ![8]u8 {
    const hex_chars = "0123456789abcdef";
    var buf: [100]u8 = undefined;
    var password: [8]u8 = undefined;
    var pass_idx: usize = 0;
    var i: u32 = 0;
    while (pass_idx < 8) : (i += 1) {
        const hash_input = try std.fmt.bufPrint(&buf, "{s}{d}", .{ door_id, i });
        const hash = md5.hashResult(hash_input);
        if (hash[0] == 0 and hash[1] == 0 and hash[2] & 0xf0 == 0) {
            password[pass_idx] = hex_chars[hash[2] & 0xf];
            pass_idx += 1;
        }
    }
    return password;
}

fn part2(door_id: []const u8) ![8]u8 {
    const hex_chars = "0123456789abcdef";
    var buf: [100]u8 = undefined;
    var password: [8]u8 = @splat(0);
    var i: u32 = 0;
    while (true) : (i += 1) {
        const hash_input = try std.fmt.bufPrint(&buf, "{s}{d}", .{ door_id, i });
        const hash = md5.hashResult(hash_input);
        if (hash[0] == 0 and hash[1] == 0 and hash[2] & 0xf0 == 0 and
            hash[2] & 0xf <= 7 and password[hash[2] & 0xf] == 0)
        {
            password[hash[2] & 0xf] = hex_chars[hash[3] >> 4];
            const has_zero = for (password) |c| {
                if (c == 0) break true;
            } else false;
            if (!has_zero) {
                break;
            }
        }
    }
    return password;
}

test "part1" {
    const door_id = "abc";
    const password = try part1(door_id);
    try expectEqualSlices(u8, "18f47a30", &password);
}

test "part2" {
    const door_id = "abc";
    const password = try part2(door_id);
    try expectEqualSlices(u8, "05ace8e3", &password);
}
