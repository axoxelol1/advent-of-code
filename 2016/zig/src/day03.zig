const std = @import("std");
const expectEqual = std.testing.expectEqual;
const expectEqualSlices = std.testing.expectEqualSlices;
const assert = std.debug.assert;

pub fn main() !void {
    const input = @embedFile("inputs/day03.txt");
    var buf: [2000][3]u32 = undefined;
    const triangles = try parse_triangles(input, &buf);
    const p1 = try part1(triangles);
    const p2 = try part2(triangles);
    std.debug.print("Part 1: {}\n", .{p1});
    std.debug.print("Part 2: {}\n", .{p2});
}

fn part1(triangles: []const [3]u32) !u32 {
    var valid: u32 = 0;
    for (triangles) |t| {
        if (t[0] + t[1] > t[2] and
            t[0] + t[2] > t[1] and
            t[1] + t[2] > t[0])
        {
            valid += 1;
        }
    }
    return valid;
}

fn part2(rows: []const [3]u32) !u32 {
    var valid: u32 = 0;
    assert(rows.len % 3 == 0);
    for (0..rows.len / 3) |i| {
        for (0..3) |j| {
            const t: [3]u32 = .{ rows[i * 3][j], rows[i * 3 + 1][j], rows[i * 3 + 2][j] };
            if (t[0] + t[1] > t[2] and
                t[0] + t[2] > t[1] and
                t[1] + t[2] > t[0])
            {
                valid += 1;
            }
        }
    }
    return valid;
}

fn parse_triangles(input: []const u8, buf: [][3]u32) ![]const [3]u32 {
    var it = std.mem.tokenizeAny(u8, input, " \r\n");
    var i: u32 = 0;
    while (it.next()) |num| {
        buf[i / 3][i % 3] = try std.fmt.parseInt(u32, num, 10);
        i += 1;
    }
    assert(i % 3 == 0);
    return buf[0 .. i / 3];
}

test "parse" {
    const input =
        \\ 10 20 30
        \\ 40 20 50
    ;
    var buf: [5][3]u32 = undefined;
    const triangles = try parse_triangles(input, &buf);
    try expectEqualSlices(u32, &triangles[0], &[3]u32{ 10, 20, 30 });
    try expectEqualSlices(u32, &triangles[1], &[3]u32{ 40, 20, 50 });
    try expectEqual(2, triangles.len);
}

test "p1" {
    const input = "5 10 20";
    var buf: [1][3]u32 = undefined;
    const triangles = try parse_triangles(input, &buf);
    try expectEqual(1, triangles.len);
    try expectEqual(0, part1(triangles));
}

test "p1_2" {
    const input = "5 5 5 10 10 10 5 10 20";
    var buf: [3][3]u32 = undefined;
    const triangles = try parse_triangles(input, &buf);
    try expectEqual(3, triangles.len);
    try expectEqual(2, part1(triangles));
}

test "p2" {
    const input =
        \\101 301 501
        \\102 302 502
        \\103 303 503
        \\201 401 601
        \\202 402 602
        \\203 403 603
    ;
    var buf: [10][3]u32 = undefined;
    const triangles = try parse_triangles(input, &buf);
    try expectEqual(6, triangles.len);
    try expectEqual(6, part2(triangles));
}
