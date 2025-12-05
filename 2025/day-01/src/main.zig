const std = @import("std");
const day_01 = @import("day_01");

const Turn = struct { direction: u8, count: i8 };

pub fn main() !void {
    // Prints to stderr, ignoring potential errors.
    const filepath = "./data.txt";

    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    var lines = try std.ArrayList(u8).initCapacity(allocator, 10);
    defer lines.deinit(allocator);
    try read_file(
        filepath,
        allocator,
        &lines,
    );
    std.debug.print("{s}\n", .{lines.items});
    p1(
        &lines,
    );
    p2(
        &lines,
    );
}

fn read_file(filepath: []const u8, allocator: std.mem.Allocator, lines: *std.ArrayList(u8)) !void {
    const file = try std.fs.cwd().openFile(filepath, .{});
    defer file.close();

    var reader_buf: [1024]u8 = undefined;
    var reader = file.reader(&reader_buf);

    var allocating_writer = std.io.Writer.Allocating.init(allocator);
    _ = try reader.interface.streamRemaining(&allocating_writer.writer);
    const line_buf = allocating_writer.written();
    try lines.appendSlice(allocator, line_buf);
}

fn p1(lines: *std.ArrayList(u8)) void {
    var dial: i32 = 50;
    var twist: i32 = 0;
    var counter: u16 = 0;
    var splitIterator = std.mem.splitScalar(u8, lines.items, '\n');
    var next_line = splitIterator.next();
    std.debug.print("The dial starts by pointing at {d}.\n", .{dial});
    while (true) {
        if (next_line) |next_line_val| {
            twist = std.fmt.parseInt(i32, next_line_val[1..], 10) catch @panic("Cannot parse int from string");
            switch (next_line_val[0]) {
                'L' => dial -= twist,
                'R' => dial += twist,
                else => @panic("bad turn direction"),
            }
            dial = @mod(dial, 100);
            std.debug.print("The dial is rotated {s} to point at {d}.\n", .{ next_line_val, dial });
            if (dial == 0) {
                counter += 1;
            }
            next_line = splitIterator.next();
        } else {
            break;
        }
    }
    std.debug.print("Number of times at 0: {d}\n\n", .{counter});
}

// ~6059~
//

fn p2(lines: *std.ArrayList(u8)) void {
    var dial: i32 = 50;
    var twist: i32 = 0;
    var counter: i32 = 0;
    var splitIterator = std.mem.splitScalar(u8, lines.items, '\n');
    var next_line = splitIterator.next();

    var max_twist: i32 = 0;
    while (true) {
        if (next_line) |next_line_val| {
            twist = std.fmt.parseInt(i32, next_line_val[1..], 10) catch @panic("Cannot parse int from string");
            max_twist = @max(twist, max_twist);
            if (next_line_val[0] == 'R') {
                dial += twist;
                counter += @divFloor(dial, 100);
                dial = @mod(dial, 100);
            } else {
                if (dial == 0) {
                    dial -= twist;
                    // could also use divTrunc
                    counter += @bitCast(@abs(@divFloor(dial, 100) + 1));
                    dial = @bitCast(@abs(@mod(dial, 100)));
                } else {
                    dial -= twist;
                    if (dial == 0) {
                        counter += 1;
                    } else {
                        counter += @bitCast(@abs(@divFloor(dial, 100)));
                        dial = @bitCast(@abs(@mod(dial, 100)));
                        if (dial == 0) {
                            counter += 1;
                        }
                    }
                }
            }
            next_line = splitIterator.next();
        } else {
            break;
        }
    }
    std.debug.print("\n\nNumber of times at 0: {d}\n", .{counter});
    std.debug.print("max_twist: {d}\n", .{max_twist});
}

test "p1 data_test.txt" {
    const filepath = "./data-test.txt";

    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    var lines = try std.ArrayList(u8).initCapacity(allocator, 10);
    defer lines.deinit(allocator);
    try read_file(
        filepath,
        allocator,
        &lines,
    );
    std.debug.print("{s}\n", .{lines.items});
    p1(
        &lines,
    );
    p2(
        &lines,
    );
}
