// problem 5b
const std = @import("std");
const mvzr = @import("mvzr.zig");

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
    // [*A] ops
    var opsMul = std.ArrayList(usize).empty;
    // [/A] ops
    var opsDiv = std.ArrayList(usize).empty;
    // [A] ops
    var opsNum = std.ArrayList(usize).empty;
    // num -> num ops
    var opsTo = std.ArrayList(usize).empty;
    var opsFrom = std.ArrayList(usize).empty;
    defer map.deinit();
    defer opsMul.deinit(allocator);
    defer opsDiv.deinit(allocator);
    defer opsNum.deinit(allocator);
    defer opsFrom.deinit(allocator);
    defer opsTo.deinit(allocator);

    // split by newline chars
    var it = std.mem.tokenizeAny(u8, content, " ");
    var result: usize = 0;

    const regmul = mvzr.compile("^\\[\\*[0-9]+\\]$") orelse unreachable;
    const regdiv = mvzr.compile("^\\[/[0-9]+\\]$") orelse unreachable;
    const regnum = mvzr.compile("^\\[[0-9]+\\]$") orelse unreachable;
    const regbksp = mvzr.compile("^\\[bksp\\]$") orelse unreachable;
    const regoct = mvzr.compile("^\\[oct\\]$") orelse unreachable;
    const regchange = mvzr.compile("^\\[[0-9]+->[0-9]+\\]$") orelse unreachable;

    // Insert 0 as possible number reachable in zero steps
    try map.put(0, 0);

    var oct: bool = false;
    var backSpace: bool = false;

    while (it.next()) |raw_button| {
        const button = std.mem.trim(u8, raw_button, " \t\r\n");

        if (regmul.match(button)) |match| {
            // "[*123]" → "123"
            const num = try std.fmt.parseInt(
                u64,
                match.slice[2 .. match.slice.len - 1],
                10,
            );
            try opsMul.append(allocator, num);
        } else if (regdiv.match(button)) |match| {
            // "[/12]" → "12"
            const num = try std.fmt.parseInt(
                u64,
                match.slice[2 .. match.slice.len - 1],
                10,
            );
            try opsDiv.append(allocator, num);
        } else if (regnum.match(button)) |match| {
            // "[123]" → "123"
            const num = try std.fmt.parseInt(
                u64,
                match.slice[1 .. match.slice.len - 1],
                10,
            );
            try opsNum.append(allocator, num);
        } else if (regbksp.isMatch(button)) {
            backSpace = true;
        } else if (regoct.isMatch(button)) {
            oct = true;
        } else if (regchange.match(button)) |match| {
            // "[12->345]" → "12->345"
            const inner = match.slice[1 .. match.slice.len - 1];
            var parts = std.mem.splitSequence(u8, inner, "->");
            const from = try std.fmt.parseInt(u64, parts.next().?, 10);
            const to = try std.fmt.parseInt(u64, parts.next().?, 10);
            try opsFrom.append(allocator, from);
            try opsTo.append(allocator, to);
        } else {
            print("Invalid: {s}\n", .{button});
            return error.InvalidButton;
        }
    }

    // Iterate over all possible values from last pass three times
    for (0..100) |i| {
        var itr = map.iterator();
        var noNewAddtion: bool = true;
        while (itr.next()) |ptr| {
            const key = ptr.key_ptr.*;
            const value = ptr.value_ptr.*;

            // skip keys not belonging to this iteration
            if (value != i) {
                continue;
            }

            /////////////////////////////////////////////////////////
            // Perform each operation and if key not present add back
            /////////////////////////////////////////////////////////

            // Append
            for (opsNum.items) |item| {
                const newNum = 10 * key + item;
                if (!map.contains(newNum) and (newNum <= 9999)) {
                    noNewAddtion = false;
                    try map.put(newNum, value + 1);
                }
            }

            // Multiply
            for (opsMul.items) |item| {
                const newNum = key * item;
                if (!map.contains(newNum) and (newNum <= 9999)) {
                    noNewAddtion = false;
                    try map.put(newNum, value + 1);
                }
            }

            // Division
            for (opsDiv.items) |item| {
                const newNum = key / item;
                if (!map.contains(newNum) and (newNum <= 9999)) {
                    noNewAddtion = false;
                    try map.put(newNum, value + 1);
                }
            }

            // BackSpace
            if (backSpace) {
                const newNum = key / 10;
                if (!map.contains(newNum) and (newNum <= 9999)) {
                    noNewAddtion = false;
                    try map.put(newNum, value + 1);
                }
            }

            var key_buf: [32]u8 = undefined;
            const digits = try std.fmt.bufPrint(&key_buf, "{d}", .{key});

            // Oct
            if (oct) {
                var buf: [32]u8 = undefined;
                const octal_digits = try std.fmt.bufPrint(&buf, "{o}", .{key});

                const converted: ?usize =
                    std.fmt.parseInt(usize, octal_digits, 10) catch null;

                if (converted) |newNum| {
                    if (!map.contains(newNum) and (newNum <= 9999)) {
                        noNewAddtion = false;
                        try map.put(newNum, value + 1);
                    }
                }
            }

            // From->To: replacing 1 with 9 turns 121 into 929.
            for (opsFrom.items, opsTo.items) |from, to| {
                var from_buf: [32]u8 = undefined;
                var to_buf: [32]u8 = undefined;

                const from_text = try std.fmt.bufPrint(&from_buf, "{d}", .{from});
                const to_text = try std.fmt.bufPrint(&to_buf, "{d}", .{to});

                var res: std.ArrayList(u8) = .empty;
                defer res.deinit(allocator);

                var _i: usize = 0;
                while (_i < digits.len) {
                    if (std.mem.startsWith(u8, digits[_i..], from_text)) {
                        try res.appendSlice(allocator, to_text);
                        _i += from_text.len;
                    } else {
                        try res.append(allocator, digits[_i]);
                        _i += 1;
                    }
                }

                // Skip results that overflow usize.
                const newNum = std.fmt.parseInt(usize, res.items, 10) catch continue;
                if (!map.contains(newNum) and (newNum <= 9999)) {
                    noNewAddtion = false;
                    try map.put(newNum, value + 1);
                }
            }
        }
        if (noNewAddtion) {
            print("No new Addition on iteration {}\n", .{i});
            break;
        }
    }

    var itr = map.iterator();
    while (itr.next()) |ptr| {
        const key = ptr.key_ptr.*;
        result += key;
    }

    print("Result: {}\n", .{result});
}
