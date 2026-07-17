const raylib = @import("raylib");

pub const Brush = struct {
    position: raylib.Vector2,

    pub fn init(x: f32, y: f32) Brush {
        return .{
            .position = .{ .x = x, .y = y },
        };
    }

    pub fn draw(self: Brush, texture: raylib.Texture2D) void {
        raylib.drawTextureV(texture, self.position, .white);
    }
};
