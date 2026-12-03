// problem 1a
const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    // open the file
    const input = try Io.Dir.cwd().openFile(io, "./input.txt", .{});
    defer input.close(io);

    // setup reader
    var buffer: [1024 * 1024]u8 = undefined;
    var reader = input.reader(io, &buffer);

    // read the input
    const allocator = std.heap.page_allocator; // page allocator
    const content = try reader.interface.readAllocShort(allocator, 1024 * 1024);
    defer std.heap.page_allocator.free(content);

    // create a hashmap
    var map = std.StringHashMap(i32).init(allocator);
    defer map.deinit();

    // add key_value paris in it [number : count]
    var it = std.mem.tokenizeAny(u8, content, "\n");
    while (it.next()) |item| {
        if (map.get(item)) |value| {
            try map.put(item, value + 1);
        } else {
            try map.put(item, 1);
        }
    }

    var max1: ?[]const u8 = null;
    var max2: ?[]const u8 = null;
    var max3: ?[]const u8 = null;

    var itr = map.iterator();
    while (itr.next()) |entry| {
        const key = entry.key_ptr.*;
        const value = entry.value_ptr.*;

        if (max1 == null) {
            max1 = key;
        } else if (max2 == null) {
            max2 = key;
        } else if (max3 == null) {
            max3 = key;
        } else if (value > map.get(max1.?).?) {
            max3 = max2;
            max2 = max1;
            max1 = key;
        } else if (value > map.get(max2.?).?) {
            max3 = max2;
            max2 = key;
        } else if (value > map.get(max3.?).?) {
            max3 = key;
        }
    }

    var result: u32 = 1;
    if (max1) |key| {
        result *= try std.fmt.parseInt(u32, key, 10);
    }
    if (max2) |key| {
        result *= try std.fmt.parseInt(u32, key, 10);
    }
    if (max3) |key| {
        result *= try std.fmt.parseInt(u32, key, 10);
    }
    std.debug.print("Result: {}\n", .{result});
}
