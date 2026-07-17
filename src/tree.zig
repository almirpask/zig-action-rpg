const raylib = @import("raylib");

pub const Tree = struct {
    position: raylib.Vector2,

    pub fn init(x: f32, y: f32) Tree {
        return .{
            .position = .{ .x = x, .y = y },
        };
    }

    pub fn sortY(self: Tree, texture: raylib.Texture2D) f32 {
        return self.bounds(texture).y;
    }

    pub fn bounds(self: Tree, texture: raylib.Texture2D) raylib.Rectangle {
        const width: f32 = @floatFromInt(texture.width);
        const height: f32 = @floatFromInt(texture.height);

        return .{
            .x = self.position.x + width * 0.25,
            .y = self.position.y + height * 0.75,
            .width = width * 0.5,
            .height = height * 0.25,
        };
    }

    pub fn draw(self: Tree, texture: raylib.Texture2D) void {
        raylib.drawTextureV(texture, self.position, .white);
    }
};
