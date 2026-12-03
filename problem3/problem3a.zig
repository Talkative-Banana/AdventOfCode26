// problem 3a
const std = @import("std");
const Io = std.Io;
const print = std.debug.print;

fn isHash(i: usize, j: usize, len: usize, content: []const u8, n: u32) bool {
    return (content[(i + len) * n + j] == '#') and (content[(i + len) * n + j + len] == '#');
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    // open the file
    const input = try Io.Dir.cwd().openFile(io, "./input.txt", .{});
    defer input.close(io);

    var buffer: [1024 * 1024]u8 = undefined;
    var reader = input.reader(io, &buffer);

    // read the input
    const allocator = std.heap.page_allocator; // page allocator
    const content = try reader.interface.readAllocShort(allocator, 1024 * 1024);
    defer std.heap.page_allocator.free(content);

    // /n removed from input
    var filteredContent: [1024 * 1024]u8 = undefined;
    var _i: u32 = 0;
    for (content) |c| {
        if (c != '\n') {
            filteredContent[_i] = c;
            _i += 1;
        }
    }

    const n = std.math.sqrt(_i);
    print("Grid Size: {}x{}\n", .{ n, n });
    var result: u32 = 0;

    for (0..n - 1) |i| {
        for (0..n - 1) |j| {
            const idx = n * i + j;
            const c: u8 = filteredContent[idx];
            // considering c as a top left corner how many squares can be there in grid
            if (c == '#') {
                for (j + 1..n) |k| {
                    const len = k - j;
                    const d: u8 = filteredContent[idx + len];

                    if (i + len >= n) break;
                    // considering d as a top right corner how many squares can be there in grid
                    if (d == '#' and isHash(i, j, len, &filteredContent, n)) {
                        result += 1;
                    }
                }
            }
        }
    }

    print("Result {}\n", .{result});
}
