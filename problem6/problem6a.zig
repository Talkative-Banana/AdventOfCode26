const std = @import("std");
const print = std.debug.print;

const Io = std.Io;
const allocator = std.heap.page_allocator; // page allocator

fn getCenter(queue: *std.Deque(usize), distFromCorner: *std.AutoHashMap(usize, usize), links: std.AutoHashMap(usize, std.ArrayList(usize))) !usize {
    var center: usize = 0;
    while (queue.popFront()) |key| {
        const value = distFromCorner.get(key).?;
        for (links.get(key).?.items) |num| {
            if (distFromCorner.get(num)) |dist| {
                if (dist > value + 1) {
                    try queue.pushBack(allocator, num);
                    try distFromCorner.put(num, value + 1);
                }
            } else {
                try distFromCorner.put(num, value + 1);
                try queue.pushBack(std.heap.page_allocator, num);
            }
        }
    }

    var itr = distFromCorner.iterator();
    var dist: usize = 0;
    while (itr.next()) |ptr| {
        const key = ptr.key_ptr.*;
        const value = ptr.value_ptr.*;

        if (value > dist) {
            center = key;
            dist = value;
        }
    }

    return center;
}

fn addLinks(content: []u8, links: *std.AutoHashMap(usize, std.ArrayList(usize)), indegree: *std.AutoHashMap(usize, u8)) !void {

    // split by newline chars
    var it = std.mem.tokenizeAny(u8, content, "\n");
    while (it.next()) |raw_entry| {
        const entry = std.mem.trim(u8, raw_entry, " \t\r\n");
        if (entry.len == 0) continue;

        var parts = std.mem.splitSequence(u8, entry, "-");
        const from = try std.fmt.parseInt(usize, parts.next().?, 10);
        var tos = std.mem.splitSequence(u8, parts.next().?, ",");
        while (tos.next()) |to_raw| {
            const to_str = std.mem.trim(u8, to_raw, " \t\r\n");
            const to = try std.fmt.parseInt(usize, to_str, 10);
            if (links.getPtr(from)) |elems| {
                try elems.append(allocator, to);
            } else {
                var list: std.ArrayList(usize) = .empty;
                errdefer list.deinit(allocator);

                try list.append(allocator, to);
                try links.put(from, list);
            }

            if (links.getPtr(to)) |elems| {
                try elems.append(allocator, from);
            } else {
                var list: std.ArrayList(usize) = .empty;
                errdefer list.deinit(allocator);

                try list.append(allocator, from);
                try links.put(to, list);
            }

            var Entry = try indegree.getOrPut(from);
            if (!Entry.found_existing) {
                Entry.value_ptr.* = 0;
            }
            Entry.value_ptr.* += 1;

            Entry = try indegree.getOrPut(to);
            if (!Entry.found_existing) {
                Entry.value_ptr.* = 0;
            }
            Entry.value_ptr.* += 1;
        }
    }
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    const input = try Io.Dir.cwd().openFile(io, "./input.txt", .{});
    defer input.close(io);

    var buffer: [1024 * 1024]u8 = undefined;
    var reader = input.reader(io, &buffer);

    // read the input
    const content = try reader.interface.readAllocShort(allocator, 1024 * 1024);
    defer std.heap.page_allocator.free(content);

    var result: usize = 0;
    var links = std.AutoHashMap(usize, std.ArrayList(usize)).init(allocator);
    var indegree = std.AutoHashMap(usize, u8).init(allocator);
    defer {
        var values = links.valueIterator();
        while (values.next()) |list| {
            list.deinit(allocator);
        }
        links.deinit();
    }
    defer indegree.deinit();

    // add the links from node to node
    try addLinks(content, &links, &indegree);

    var itrindegree = indegree.iterator();
    var corners = std.Deque(usize).empty;
    defer corners.deinit(allocator);

    // center will be equidistante from all the corners

    // flood fill from all corners
    var distFromCorner = std.AutoHashMap(usize, usize).init(allocator);
    defer distFromCorner.deinit();

    while (itrindegree.next()) |ptr| {
        const key = ptr.key_ptr.*;
        const value = ptr.value_ptr.*;

        if (value == 2) {
            print("Corner: {}\n", .{key});
            try corners.pushBack(allocator, key);
            try distFromCorner.put(key, 0);
        }
    }

    result = try getCenter(&corners, &distFromCorner, links);

    print("Result {}\n", .{result});
}
