const std = @import("std");
const expectEqual = std.testing.expectEqual;
const expectEqualSlices = std.testing.expectEqualSlices;
const assert = std.debug.assert;

pub fn main() !void {
    const input = @embedFile("inputs/day06.txt");
    const p1 = find_password(8, input, .most_common);
    const p2 = find_password(8, input, .least_common);
    std.debug.print("Part 1: {s}\n", .{p1});
    std.debug.print("Part 2: {s}\n", .{p2});
}

const Method = enum { most_common, least_common };

fn find_password(comptime cols: usize, input: []const u8, method: Method) [cols]u8 {
    var password: [cols]u8 = undefined;
    var it = std.mem.tokenizeAny(u8, input, "\n\r");
    var col_counts: [cols][26]u32 = @splat(@splat(0));
    while (it.next()) |line| {
        for (0..cols, line) |i, c| {
            col_counts[i][c - 'a'] += 1;
        }
    }
    for (0..cols) |i| {
        var cur_letter: u8 = 0;
        var cur_count: u32 = if (method == .most_common) 0 else 9999999;
        for (0..26, col_counts[i]) |l, count| {
            if ((method == .most_common and count >= cur_count) or
                (method == .least_common and count <= cur_count and count > 0))
            {
                cur_count = count;
                cur_letter = @as(u8, @intCast(l)) + 'a';
            }
        }
        assert(cur_letter != 0);
        password[i] = cur_letter;
    }
    return password;
}

const test_input =
    \\eedadn
    \\drvtee
    \\eandsr
    \\raavrd
    \\atevrs
    \\tsrnev
    \\sdttsa
    \\rasrtv
    \\nssdts
    \\ntnada
    \\svetve
    \\tesnvt
    \\vntsnd
    \\vrdear
    \\dvrsen
    \\enarar
;

test "p1" {
    const result = find_password(6, test_input, .most_common);
    try expectEqualSlices(u8, "easter", &result);
}

test "p2" {
    const result = find_password(6, test_input, .least_common);
    try expectEqualSlices(u8, "advent", &result);
}
