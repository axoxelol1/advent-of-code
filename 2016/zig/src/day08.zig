const std = @import("std");
const expectEqual = std.testing.expectEqual;
const expectEqualSlices = std.testing.expectEqualSlices;
const assert = std.debug.assert;

pub fn main() !void {
    const input = @embedFile("inputs/day08.txt");
    const p1 = part1(input, false);
    // const p2 = solve(input, true);
    std.debug.print("Part 1: {d}\n", .{p1});
    // std.debug.print("Part 2: {d}\n", .{p2});
}

fn part1(input: []const u8) u32 {
    var lines = std.mem.tokenizeAny(u8, input, "\n\r");
    while (lines.next()) |line| {
        var words = std.mem.tokenizeAny(u8, line, " ");
    }
}

test "p1" {
    const input =
        \\rect 3x2
        \\rotate column x=1 by 1
        \\rotate row y=0 by 4
        \\rotate column x=1 by 1
    ;
}

test "p2" {}
