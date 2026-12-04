// problem 4b
const std = @import("std");
const print = std.debug.print;

const Io = std.Io;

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

    // create a hashmap
    var map = std.AutoHashMap(usize, u8).init(allocator);
    defer map.deinit();

    // add key_value pairs in it [number : count]
    var it = std.mem.tokenizeAny(u8, content, "\n");
    var result: usize = 0;

    // remove all the \n and create a new string
    var seq: [1024 * 1024]u8 = undefined;
    var itr: usize = 0;
    while (it.next()) |token| {
        for (0..token.len) |i| {
            seq[itr + i] = token[i];
        }
        itr += token.len;
    }

    const n: usize = itr;
    var allequal: bool = true;
    var prev: u8 = '#';
    for (0..n) |i| {
        if (seq[i] != '?') {
            if (prev == '#') {
                prev = seq[i];
            } else if (prev != seq[i]) {
                allequal = false;
                break;
            } else {
                continue;
            }
        }
    }

    // all character are the same
    if (allequal) {
        result += 1;
        print("Seq {s} requires: {}\n", .{ seq, 1 });
    } else {
        var res: usize = 0;
        for (2..n + 1) |ans| {
            res = ans;
            var valid: bool = true;
            for (0..n) |i| {
                if (seq[i] != '?') {
                    const idx: usize = i % ans;
                    if (map.contains(idx)) {
                        if (map.get(idx).? != seq[i]) {
                            // this x cannot justify
                            valid = false;
                            break;
                        }
                    } else {
                        try map.put(idx, seq[i]);
                    }
                }
            }
            if (valid) {
                break;
            } else {
                map.clearRetainingCapacity();
            }
        }
        result += res;
    }

    print("Result: {}\n", .{result});
}
