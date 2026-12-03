// problem 3b
const std = @import("std");
const Io = std.Io;
const print = std.debug.print;

fn isHash(i: usize, j: usize, k: usize, l: usize, content: []const u8, n: u32) bool {
    // Both remaining corners must land on grid points.
    if ((i + k) % 2 != (j + l) % 2) return false;

    const centerx = @as(f64, @floatFromInt(i + k)) / 2.0;
    const centery = @as(f64, @floatFromInt(j + l)) / 2.0;

    const dx = @as(f64, @floatFromInt(k)) - centerx;
    const dy = @as(f64, @floatFromInt(l)) - centery;

    const angle = std.math.atan2(dy, dx);
    const perpendicularAngle = angle + std.math.pi / 2.0;
    const radius = @sqrt(dx * dx + dy * dy);

    const offsetx = radius * @cos(perpendicularAngle);
    const offsety = radius * @sin(perpendicularAngle);
    const p2x = @round(centerx + offsetx);
    const p2y = @round(centery + offsety);
    const p4x = @round(centerx - offsetx);
    const p4y = @round(centery - offsety);

    const size: f64 = @floatFromInt(n);
    for ([_]f64{ p2x, p2y, p4x, p4y }) |coord| {
        if (coord < 0 or coord >= size) return false;
    }
    const p2 = @as(usize, @intFromFloat(p2x)) * n + @as(usize, @intFromFloat(p2y));
    const p4 = @as(usize, @intFromFloat(p4x)) * n + @as(usize, @intFromFloat(p4y));
    return content[p2] == '#' and content[p4] == '#';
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

    for (0..n) |i| {
        for (0..n) |j| {
            const idx = n * i + j;
            const c: u8 = filteredContent[idx];
            // considering c as a top left and bottom right corner how many squares can be there in grid
            if (c == '#') {
                for (0..n) |k| {
                    for (0..n) |l| {
                        const idx_ = n * k + l;
                        const d: u8 = filteredContent[idx_];
                        if (d == '#' and idx != idx_ and isHash(i, j, k, l, &filteredContent, n)) {
                            result += 1;
                        }
                    }
                }
            }
        }
    }

    print("Result {}\n", .{result / 4});
}
