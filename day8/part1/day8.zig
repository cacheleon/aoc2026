const std = @import("std");

pub fn main(init: std.process.Init) !void {
  const gpa = init.gpa;
  const io = init.io;

  const contents = try std.Io.Dir.cwd().readFileAlloc(io, "input.txt", gpa, .limited(1 << 20));
  defer gpa.free(contents);

  var seed: []const u8 = "";
  var start: usize = 0;
  var length: usize = 0;

  var lines = std.mem.tokenizeScalar(u8, contents, '\n');
  while (lines.next()) |raw| {
    const line = std.mem.trim(u8, raw, " \r");
    const colon = std.mem.indexOfScalar(u8, line, ':') orelse continue;
    const key = std.mem.trim(u8, line[0..colon], " ");
    const val = std.mem.trim(u8, line[colon + 1 ..], " ");

    if (std.mem.eql(u8, key, "Seed")) {
      seed = val;
    } else if (std.mem.eql(u8, key, "Password start")) {
      start = try std.fmt.parseInt(usize, val, 10);
    } else if (std.mem.eql(u8, key, "Password length")) {
      length = try std.fmt.parseInt(usize, val, 10);
    }
  }

  var buf: std.ArrayList(u8) = .empty;
  defer buf.deinit(gpa);
  try buf.appendSlice(gpa, seed);

  const lf = start - 1 + length;

  var n: usize = 1;
  while (buf.items.len < lf) : (n += 1) {
    var k: usize = 0;

    while (k < n) : (k += 1) {
      const c = buf.items[2 * n - 2 - k];
      try buf.append(gpa, c);
    }
  }

  std.debug.print("{s}\n", .{buf.items[start - 1 .. lf]});
}
