const std = @import("std");
const print = std.debug.print;

const Io = std.Io;
const allocator = std.heap.page_allocator; // page allocator

const Pair = struct {
    i32,
    i32,
};

fn getDistanceFromNode(queue: *std.Deque(usize), distFromNode: *std.AutoHashMap(usize, usize), links: std.AutoHashMap(usize, std.ArrayList(usize))) !void {
    while (queue.popFront()) |key| {
        const value = distFromNode.get(key).?;
        for (links.get(key).?.items) |num| {
            if (distFromNode.get(num)) |dist| {
                if (dist > value + 1) {
                    try queue.pushBack(allocator, num);
                    try distFromNode.put(num, value + 1);
                }
            } else {
                try distFromNode.put(num, value + 1);
                try queue.pushBack(std.heap.page_allocator, num);
            }
        }
    }

    return;
}

fn distance(cord1: Pair, cord2: Pair) usize {
    return @abs(cord1[0] - cord2[0]) + @abs(cord1[1] - cord2[1]);
}

fn getCords(dist1: usize, dist2: usize, dist3: usize, cord1: Pair, cord2: Pair, cord3: Pair) !Pair {
    for (0..500) |i| {
        for (0..500) |j| {
            const cord: Pair = .{ @intCast(i), @intCast(j) };
            const res1: bool = distance(cord, cord1) == dist1;
            const res2: bool = distance(cord, cord2) == dist2;
            const res3: bool = distance(cord, cord3) == dist3;
            if (res1 and res2 and res3) {
                return cord;
            }
        }
    }
    return error.NoNodeFound;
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

    // center will be equidistante from all the corners

    // flood fill from all corners
    var distFromNode = std.AutoHashMap(usize, usize).init(allocator);
    defer distFromNode.deinit();

    var queue = std.Deque(usize).empty;
    defer queue.deinit(allocator);

    try queue.pushBack(allocator, 2026);
    try distFromNode.put(2026, 0);
    _ = try getDistanceFromNode(&queue, &distFromNode, links);

    const dist1 = distFromNode.get(1).?;
    const dist2 = distFromNode.get(2).?;
    const dist3 = distFromNode.get(3).?;

    print("Manhattan distance of node 1 from node {}\n", .{dist1});
    print("Manhattan distance of node 2 from node {}\n", .{dist2});
    print("Manhattan distance of node 3 from node {}\n", .{dist3});

    const cord = try getCords(dist1, dist2, dist3, .{ 47, 30 }, .{ 29, 59 }, .{ 56, 35 });

    print("Result {} {}\n", .{ cord[0], cord[1] });
}
