const std = @import("std");

pub fn main() !void {
    const cwd = std.fs.cwd();

    const input = try cwd.openFile("input.txt", .{ .mode = .read_only });
    defer input.close();

    var read_buf: [1024]u8 = undefined;
    var input_reader: std.fs.File.Reader = input.reader(&read_buf);

    const reader = &input_reader.interface;

    var dial: Dial = .{ .limit = 100, .current = 50 };

    while (true) {
        const cipher = try reader.takeDelimiter('\n') orelse break;

        std.debug.print("cipher: {s}\n", .{cipher});

        const direction = cipher[0];
        const number = try std.fmt.parseInt(u32, cipher[1..], 10);
        dial.rotate(direction, number);

        dial.dump();
    }

    dial.printPassword();
    dial.printRealPassword();
}

const Dial = struct {
    limit: u32,
    current: u32,
    password: u32 = 0,
    real_password: u32 = 0,

    pub fn rotate(self: *Dial, direction: u8, number: u32) void {
        var total: i64 = undefined;

        if (direction == 'R') {
            total = @as(i64, self.current) + number;
            if (total >= self.limit) {
                self.real_password += @intCast(@divFloor(total, self.limit));
            }
        } else {
            total = @as(i64, self.current) - number;
            if (total <= 0) {
                if (self.current != 0) {
                    self.real_password += 1;
                }

                self.real_password += @intCast(@divFloor(@abs(total), self.limit));
            }
        }

        self.current = @intCast(@mod(total, self.limit));

        if (self.current == 0)
            self.password += 1;
    }

    pub fn dump(self: *Dial) void {
        std.debug.print("current: {}, ", .{self.current});
        std.debug.print("password: {}, ", .{self.password});
        std.debug.print("real_password: {}\n", .{self.real_password});
    }

    pub fn printPassword(self: *Dial) void {
        std.debug.print("My password is: {}!\n", .{self.password});
    }

    pub fn printRealPassword(self: *Dial) void {
        std.debug.print("My real password is: {}!\n", .{self.real_password});
    }
};
