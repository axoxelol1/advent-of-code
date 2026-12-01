const std = @import("std");
const expectEqual = std.testing.expectEqual;
const expectEqualSlices = std.testing.expectEqualSlices;
const expectEqualStrings = std.testing.expectEqualStrings;
const assert = std.debug.assert;

const Room = struct {
    name: []u8,
    checksum: []u8,
};

pub fn main() !void {
    const input = @embedFile("inputs/day04.txt");
    const p1 = try part1(input);
    std.debug.print("Part 1: {}\n", .{p1});
    try part2(input);
}

fn part1(input: []const u8) !u32 {
    var sector_sum: u32 = 0;
    var lines = std.mem.tokenizeAny(u8, input, "\n\r");
    while (lines.next()) |line| {
        var parts = std.mem.splitScalar(u8, line, '[');
        const name = parts.next() orelse return error.InvalidFormat;
        const checksum_with_bracket = parts.next() orelse return error.InvalidFormat;
        const checksum = checksum_with_bracket[0 .. checksum_with_bracket.len - 1];
        var counts: [26]u8 = @splat(0);
        for (name) |c| {
            if (!std.ascii.isAlphabetic(c)) {
                continue;
            }
            std.debug.assert(std.ascii.isAlphanumeric(c));
            counts[c - 'a'] += 1;
        }
        var most_common: [5][2]u32 = @splat(@splat(0));
        for (0..26) |i| {
            if (counts[i] <= most_common[0][0]) continue;
            most_common[0][0] = counts[i];
            most_common[0][1] = @intCast(i);
            var j: usize = 1;
            while (j < 5 and most_common[j - 1][0] > most_common[j][0]) : (j += 1) {
                std.mem.swap([2]u32, &most_common[j - 1], &most_common[j]);
            }
        }
        var most_common_str: [5]u8 = undefined;
        for (0..5) |i| {
            most_common_str[i] = @intCast(most_common[4 - i][1] + 'a');
        }
        if (std.mem.eql(u8, checksum, &most_common_str)) {
            sector_sum += try std.fmt.parseInt(u32, name[name.len - 3 ..], 10);
        }
    }
    return sector_sum;
}

fn part2(input: []const u8) !void {
    var lines = std.mem.tokenizeAny(u8, input, "\n\r");
    while (lines.next()) |line| {
        var parts = std.mem.splitScalar(u8, line, '[');
        const name_with_id = parts.next() orelse return error.InvalidFormat;
        var decrypted: [100]u8 = undefined;
        @memcpy(decrypted[0..name_with_id.len], name_with_id);
        try decrypt(decrypted[0..name_with_id.len]);
        if (std.mem.indexOf(u8, &decrypted, "north") != null) {
            std.debug.print("{s}", .{decrypted[0..name_with_id.len]});
        }
    }
}

fn decrypt(name_with_id: []u8) !void {
    const sector_id = try std.fmt.parseInt(u32, name_with_id[name_with_id.len - 3 ..], 10);
    for (name_with_id) |*c| {
        if (std.ascii.isAlphabetic(c.*)) {
            const inc = sector_id % 26;
            c.* = 'a' + (c.* - 'a' + @as(u8, @intCast(inc))) % 26;
        }
        if (c.* == '-') {
            c.* = ' ';
        }
    }
}

test "p1" {
    const input =
        \\aaaaa-bbb-z-y-x-123[abxyz]
        \\a-b-c-d-e-f-g-h-987[abcde]
        \\not-a-real-room-404[oarel]
        \\totally-real-room-200[decoy]
    ;
    try expectEqual(1514, part1(input));
}

test "decrypt" {
    var name_with_id = "qzmt-zixmtkozy-ivhz-343".*;
    try decrypt(&name_with_id);
    try expectEqualStrings("very encrypted name", name_with_id[0 .. name_with_id.len - 4]);
}
