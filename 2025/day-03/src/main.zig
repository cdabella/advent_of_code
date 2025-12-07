const std = @import("std");
const day_03 = @import("day_03");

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
    var split_iterator = std.mem.splitScalar(u8, lines.items, '\n');
    var bank = split_iterator.next();
    var joltage_total: usize = 0;
    while (true) {
        if (bank) |bank_val| {
            var tens_value: u8 = '0';
            var ones_value: u8 = '0';
            for (0..bank_val.len) |bank_idx| {
                const current_battery = bank_val[bank_idx];
                if (current_battery > tens_value and bank_idx + 1 != bank_val.len) {
                    tens_value = current_battery;
                    ones_value = 0;
                } else if (current_battery > ones_value) {
                    ones_value = current_battery;
                }
                //
            }
            std.debug.print("Tens={c}, ones={c}\n", .{ tens_value, ones_value });
            joltage_total += try std.fmt.charToDigit(tens_value, 10) * 10 + try std.fmt.charToDigit(ones_value, 10);
            bank = split_iterator.next();
        } else {
            break;
        }
    }
    std.debug.print("Adding up all the invalid IDs in this example produces {d}.\n", .{joltage_total});
}

fn p2(lines: *std.ArrayList(u8)) !void {
    const num_batters_selected: u4 = 12;

    var split_iterator = std.mem.splitScalar(u8, lines.items, '\n');
    var bank = split_iterator.next();
    var joltage_total: usize = 0;
    while (true) {
        if (bank) |bank_val| {
            var bat_selected = std.mem.zeroes([num_batters_selected]u8);
            outer: for (0..bank_val.len) |bank_idx| {
                const current_battery = bank_val[bank_idx];
                // const min_batter_selected_idx = if (bank_idx + num_batters_selected < bank_val.len) 0 else bank_val.len + bank_idx - num_batters_selected;
                const min_batter_selected_idx = if (num_batters_selected < bank_val.len - bank_idx) 0 else num_batters_selected - (bank_val.len - bank_idx);

                // std.debug.print("bank_idx={d}, num_batters_selected={d}, bank_val.len={d}\n", .{ bank_idx, num_batters_selected, bank_val.len });
                // std.debug.print("{d}..{d}\n", .{ min_batter_selected_idx, num_batters_selected });

                for (
                    min_batter_selected_idx..,
                    bat_selected[min_batter_selected_idx..],
                ) |bat_selected_idx, *bat_selected_elem| {
                    if (bat_selected_elem.* < current_battery) {
                        bat_selected_elem.* = current_battery;
                        for (bat_selected[bat_selected_idx + 1 .. num_batters_selected]) |*elem| {
                            elem.* = 0;
                        }
                        std.debug.print("{s}\n", .{bat_selected});

                        continue :outer;
                    }
                }
            }
            std.debug.print("{any}\n", .{bat_selected});
            for (0.., bat_selected) |bat_selected_idx, bat_selected_elem| {
                const bat_selected_digit = try std.fmt.charToDigit(bat_selected_elem, 10);
                joltage_total += std.math.pow(usize, 10, bat_selected.len - bat_selected_idx - 1) * bat_selected_digit;
            }
            // joltage_total += try std.fmt.charToDigit(, 10) * 10 + try std.fmt.charToDigit(ones_value, 10);
            bank = split_iterator.next();
        } else {
            break;
        }
    }
    std.debug.print("Adding up all the invalid IDs in this example produces {d}.\n", .{joltage_total});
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
