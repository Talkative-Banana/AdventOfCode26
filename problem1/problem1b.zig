// problem 1b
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

    var min1: ?[]const u8 = null;
    var min2: ?[]const u8 = null;
    var min3: ?[]const u8 = null;

    var itr = map.iterator();
    while (itr.next()) |entry| {
        const key = entry.key_ptr.*;
        const value = entry.value_ptr.*;

        if (min1 == null) {
            min1 = key;
        } else if (min2 == null) {
            min2 = key;
        } else if (min3 == null) {
            min3 = key;
        } else if (value < map.get(min1.?).?) {
            min3 = min2;
            min2 = min1;
            min1 = key;
        } else if (value < map.get(min2.?).?) {
            min3 = min2;
            min2 = key;
        } else if (value < map.get(min3.?).?) {
            min3 = key;
        }
    }

    var result: u32 = 1;
    if (min1) |key| {
        result *= try std.fmt.parseInt(u32, key, 10);
    }
    if (min2) |key| {
        result *= try std.fmt.parseInt(u32, key, 10);
    }
    if (min3) |key| {
        result *= try std.fmt.parseInt(u32, key, 10);
    }
    std.debug.print("Result: {}\n", .{result});
}
