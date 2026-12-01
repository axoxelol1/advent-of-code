const std = @import("std");
const expectEqual = std.testing.expectEqual;
const expectEqualStrings = std.testing.expectEqualStrings;

pub fn main() !void {
    const input = @embedFile("inputs/day02.txt");
    const p1 = try part1(input);
    var buf: [16]u8 = undefined;
    const p2 = try part2(input, &buf);
    std.debug.print("Part 1: {}\n", .{p1});
    std.debug.print("Part 2: {s}\n", .{p2});
}

fn part1(input: []const u8) !u32 {
    var lines = std.mem.tokenizeScalar(u8, input, '\n');
    var result: u32 = 0;
    var x: i8 = 1;
    var y: i8 = 1;
    while (lines.next()) |line| {
        for (line) |button| {
            switch (button) {
                'U' => y = @max(0, y - 1),
                'R' => x = @min(2, x + 1),
                'D' => y = @min(2, y + 1),
                'L' => x = @max(0, x - 1),
                else => unreachable,
            }
        }
        result = result * 10 + get_key(x, y);
    }
    return result;
}

fn part2(input: []const u8, buf: []u8) ![]const u8 {
    var lines = std.mem.tokenizeScalar(u8, input, '\n');
    var x: i8 = -2;
    var y: i8 = 0;
    var i: u32 = 0;
    while (lines.next()) |line| {
        for (line) |button| {
            switch (button) {
                'U' => {
                    if (@abs(x) == 1 and y < 1 or @abs(x) == 0 and y < 2) {
                        y += 1;
                    }
                },
                'R' => {
                    if (@abs(y) == 1 and x < 1 or @abs(y) == 0 and x < 2) {
                        x += 1;
                    }
                },
                'D' => {
                    if (@abs(x) == 1 and -1 < y or @abs(x) == 0 and -2 < y) {
                        y -= 1;
                    }
                },
                'L' => {
                    if (@abs(y) == 1 and -1 < x or @abs(y) == 0 and -2 < x) {
                        x -= 1;
                    }
                },
                else => unreachable,
            }
        }
        buf[i] = get_key_p2(x, y);
        i += 1;
    }
    return buf[0..i];
}

fn get_key(x: i8, y: i8) u32 {
    return @as(u32, @intCast(y)) * 3 + @as(u32, @intCast(x)) + 1;
}

fn get_key_p2(x: i8, y: i8) u8 {
    const keys = [5][5]u8{
        .{ 0, 0, '1', 0, 0 },
        .{ 0, '2', '3', '4', 0 },
        .{ '5', '6', '7', '8', '9' },
        .{ 0, 'A', 'B', 'C', 0 },
        .{ 0, 0, 'D', 0, 0 },
    };
    const row: usize = @intCast(2 - y);
    const col: usize = @intCast(x + 2);
    return keys[row][col];
}

const example_input =
    \\ULL
    \\RRDDD
    \\LURDL
    \\UUUUD
;
test "example_p1" {
    try expectEqual(1985, part1(example_input));
}

test "example_p2" {
    var buf: [16]u8 = undefined;
    try expectEqualStrings("5DB3", try part2(example_input, &buf));
}
