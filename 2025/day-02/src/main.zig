const std = @import("std");
const day_02 = @import("day_02");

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
    try p1(
        &lines,
    );
    try p2(
        &lines,
    );
}

fn p1(lines: *std.ArrayList(u8)) !void {
    var split_iterator = std.mem.splitScalar(u8, lines.items, ',');
    var range = split_iterator.next();
    var invalid_id_total: usize = 0;
    while (true) {
        if (range) |range_val| {
            var range_iter = std.mem.splitScalar(u8, range_val, '-');
            const range_start = try std.fmt.parseInt(usize, range_iter.next().?, 10);
            const range_end = try std.fmt.parseInt(usize, range_iter.next().?, 10);
            for (range_start..range_end + 1) |idx| {
                var buf: [20]u8 = undefined;
                const idx_str = try std.fmt.bufPrint(&buf, "{d}", .{idx});
                if (@mod(idx_str.len, 2) != 0) {
                    continue;
                }
                const midpoint = @divExact(idx_str.len, 2);
                if (std.mem.eql(u8, idx_str[0..midpoint], idx_str[midpoint..])) {
                    invalid_id_total += idx;
                }
            }
            range = split_iterator.next();
        } else {
            break;
        }
    }
    std.debug.print("Adding up all the invalid IDs in this example produces {d}.\n", .{invalid_id_total});
}

fn p2(lines: *std.ArrayList(u8)) !void {
    var split_iterator = std.mem.splitScalar(u8, lines.items, ',');
    var range = split_iterator.next();
    var invalid_id_total: usize = 0;
    while (true) {
        if (range) |range_val| {
            var range_iter = std.mem.splitScalar(u8, range_val, '-');
            const range_start = try std.fmt.parseInt(usize, range_iter.next().?, 10);
            const range_end = try std.fmt.parseInt(usize, range_iter.next().?, 10);
            range_loop: for (range_start..range_end + 1) |idx| {
                var buf: [20]u8 = undefined;
                // const idx_str = try std.fmt.printInt(&buf, idx, 10);
                const idx_str = try std.fmt.bufPrint(&buf, "{d}", .{idx});
                num_loop: for (1..idx_str.len) |str_divisor| {
                    const midpoint = std.math.divExact(usize, idx_str.len, str_divisor) catch |err| {
                        switch (err) {
                            error.UnexpectedRemainder => continue :num_loop,
                            else => return,
                        }
                    };
                    // std.debug.print("Checking divisor {d}\n", .{str_divisor});
                    for (1..midpoint) |str_idx| {
                        // std.debug.print("{s} <==> {s}\n", .{ idx_str[0..str_divisor], idx_str[str_idx * str_divisor .. (str_idx + 1) * str_divisor] });
                        if (!std.mem.eql(u8, idx_str[0..str_divisor], idx_str[str_idx * str_divisor .. (str_idx + 1) * str_divisor])) {
                            continue :num_loop;
                        }
                    }
                    std.debug.print("Range {s} has invalid ID {d}\n", .{ range_val, idx });
                    invalid_id_total += idx;
                    continue :range_loop;
                }
            }
            range = split_iterator.next();
        } else {
            break;
        }
    }
    std.debug.print("Adding up all the invalid IDs in this example produces {d}\n", .{invalid_id_total});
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

test "test p1" {
    // Prints to stderr, ignoring potential errors.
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
    try p1(
        &lines,
    );
}

test "test p2" {
    // Prints to stderr, ignoring potential errors.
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
    try p2(
        &lines,
    );
}
