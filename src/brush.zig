const raylib = @import("raylib");

pub const Brush = struct {
    position: raylib.Vector2,

    pub fn init(x: f32, y: f32) Brush {
        return .{
            .position = .{ .x = x, .y = y },
        };
    }

    pub fn bounds(self: Brush, texture: raylib.Texture2D) raylib.Rectangle {
        return .{
            .x = self.position.x + @as(f32, @floatFromInt(texture.width)) / 4,
            .y = self.position.y + @as(f32, @floatFromInt(texture.height)) / 4,
            .width = @as(f32, @floatFromInt(texture.width)) / 2,
            .height = @as(f32, @floatFromInt(texture.height)) / 2,
        };
    }

    pub fn draw(self: Brush, texture: raylib.Texture2D) void {
        raylib.drawTextureV(texture, self.position, .white);
    }
};
