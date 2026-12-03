// problem 2b
const std = @import("std");
const Io = std.Io;
const print = std.debug.print;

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

    // roybgv
    var count = std.AutoHashMap(u8, i32).init(allocator);
    var map = std.AutoHashMap(u8, i32).init(allocator);
    defer map.deinit();
    defer count.deinit();

    try map.put('r', 0);
    try map.put('o', 1);
    try map.put('y', 2);
    try map.put('g', 3);
    try map.put('b', 4);
    try map.put('v', 5);

    for (content) |c| {
        if (count.get(c)) |val| {
            try count.put(c, val + 1);
        } else {
            try count.put(c, 1);
        }
    }
    var result: i32 = 0;
    var prev: u8 = 'r';

    var keys = std.ArrayList(u8).empty;
    defer keys.deinit(allocator);

    try keys.append(allocator, 'r');
    try keys.append(allocator, 'v');
    try keys.append(allocator, 'b');
    try keys.append(allocator, 'g');
    try keys.append(allocator, 'y');
    try keys.append(allocator, 'o');

    for (keys.items) |key| {
        if (count.get(key)) |times| {
            if (key == 'r') {
                result += times * 6;
            } else {
                result += @mod(map.get(key).? - map.get(prev).? + 6, 6) + (times - 1) * 6;
            }
            prev = key;
        }
    }
    print("Result {}\n", .{result});
}
