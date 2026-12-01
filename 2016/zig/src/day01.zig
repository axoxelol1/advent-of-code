const std = @import("std");
const expectEqual = std.testing.expectEqual;

pub fn main() !void {
    const input = @embedFile("inputs/day01.txt");
    const p1 = try part1(input);
    const p2 = try part2(input);
    std.debug.print("Part 1: {}\n", .{p1});
    std.debug.print("Part 2: {}\n", .{p2});
}

const Direction = enum(u4) { north, east, south, west };

fn part1(input: []const u8) !u32 {
    var x: i32 = 0;
    var y: i32 = 0;
    var curr_dir: Direction = .north;
    var it = std.mem.tokenizeAny(u8, input, ", \r\n");
    while (it.next()) |instruction| {
        const dir = instruction[0];
        const blocks = try std.fmt.parseInt(i32, instruction[1..], 10);
        if (dir == 'R') {
            curr_dir = @enumFromInt((@intFromEnum(curr_dir) + 1) % 4);
        } else {
            if (curr_dir == .north) {
                curr_dir = .west;
            } else {
                curr_dir = @enumFromInt((@intFromEnum(curr_dir) - 1) % 4);
            }
        }
        switch (curr_dir) {
            .north => y += blocks,
            .east => x += blocks,
            .south => y -= blocks,
            .west => x -= blocks,
        }
    }
    return @abs(x) + @abs(y);
}

fn part2(input: []const u8) !u32 {
    // Could probably bitset instead of an expensive hashset, but no real bounds ¯\_(ツ)_/¯
    var visited = std.AutoHashMap(struct { i32, i32 }, void).init(std.heap.page_allocator);
    defer visited.deinit();
    var x: i32 = 0;
    var y: i32 = 0;
    try visited.put(.{ x, y }, {});
    var curr_dir: Direction = .north;
    var it = std.mem.tokenizeAny(u8, input, ", \r\n");
    while (it.next()) |instruction| {
        const dir = instruction[0];
        const blocks = try std.fmt.parseInt(i32, instruction[1..], 10);
        if (dir == 'R') {
            curr_dir = @enumFromInt((@intFromEnum(curr_dir) + 1) % 4);
        } else {
            if (curr_dir == .north) {
                curr_dir = .west;
            } else {
                curr_dir = @enumFromInt((@intFromEnum(curr_dir) - 1) % 4);
            }
        }
        var i: u32 = 0;
        while (i < blocks) : (i += 1) {
            switch (curr_dir) {
                .north => y += 1,
                .east => x += 1,
                .south => y -= 1,
                .west => x -= 1,
            }
            if (visited.contains(.{ x, y })) {
                return @abs(x) + @abs(y);
            }
            try visited.put(.{ x, y }, {});
        }
    }
    if (visited.contains(.{ x, y })) {
        return @abs(x) + @abs(y);
    }
    unreachable;
}

test "example1" {
    const input = "R2, L3";
    try expectEqual(5, part1(input));
}

test "example2" {
    const input = "R2, R2, R2";
    try expectEqual(2, part1(input));
}

test "example3" {
    const input = "R5, L5, R5, R3";
    try expectEqual(12, part1(input));
}

test "example_p2" {
    const input = "R8, R4, R4, R8";
    try expectEqual(4, part2(input));
}
