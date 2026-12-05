const std = @import("std");
const Io = std.Io;

pub fn printMessage(w: *Io.Writer) Io.Writer.Error!void {
    try w.print("This is UnifIO.\n", .{});
}
