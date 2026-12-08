const std = @import("std");

fn letterAt(seed: []const u8, pos: u64) u8 {
  var p = pos;

  while (p >= seed.len) {
    const d = p - seed.len;
    const n: u64 = (std.math.sqrt(8 * d + 1) + 1) / 2;
    const k = d - n * (n - 1) / 2;
    p = 2 * n - 2 - k;
  }

  return seed[p];
}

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

  const offset: u64 = 100000000000000;
  var i: u64 = 0;
  while (i < length) : (i += 1) {
    std.debug.print("{c}", .{letterAt(seed, start - 1 + offset + i)});
  }
  std.debug.print("\n", .{});
}
