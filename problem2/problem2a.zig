// problem 2a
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
    var map = std.AutoHashMap(u8, i32).init(allocator);
    defer map.deinit();

    try map.put('r', 0);
    try map.put('o', 1);
    try map.put('y', 2);
    try map.put('g', 3);
    try map.put('b', 4);
    try map.put('v', 5);

    var prev: u8 = 'r';
    var result: i32 = 0;

    for (0..content.len) |i| {
        const c: u8 = content[i];

        if (c == '\n') {
            continue;
        }

        if (c == prev) {
            result += 6;
        } else {
            result += @mod(map.get(c).? - map.get(prev).? + 6, 6);
        }
        prev = c;
    }

    print("Result {}\n", .{result});
}
