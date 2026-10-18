// SPDX-License-Identifier: BSL-1.0
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const args = try init.minimal.args.toSlice(allocator);
    if (args.len != 3) return error.InvalidArguments;
    const source = try std.Io.Dir.cwd().readFileAlloc(init.io, args[1], allocator, .limited(8 << 20));
    var output: std.Io.Writer.Allocating = .init(allocator);
    const writer = &output.writer;
    var lines = std.mem.splitScalar(u8, source, '\n');
    var replaced: usize = 0;
    while (lines.next()) |line| {
        const prefix = "pub extern fn fxm_eval_";
        if (std.mem.startsWith(u8, line, prefix)) {
            const end = std.mem.indexOfScalarPos(u8, line, prefix.len, '(') orelse return error.InvalidTranslation;
            const name = line[prefix.len..end];
            try writer.print("pub const fxm_eval_{s} = @import(\"math_eval_builtins\").{s};\n", .{ name, name });
            replaced += 1;
        } else {
            try writer.writeAll(line);
            try writer.writeByte('\n');
        }
    }
    if (replaced != 9) return error.MissingCompilerPrimitives;
    try std.Io.Dir.cwd().writeFile(init.io, .{ .sub_path = args[2], .data = output.written() });
}
