const raylib = @import("raylib");

pub const Bat = struct {
    const frame_count = 5;
    const anim_fps: f32 = 10;
    const stop_distance: f32 = 8;
    const shadow_offset = raylib.Vector2{ .x = 3, .y = 18 };
    const shadow_width: f32 = 10;
    const shadow_height: f32 = 8;

    position: raylib.Vector2,
    speed: f32 = 80,
    frame_width: f32 = 16,
    frame_height: f32 = 24,
    anim_frame: i32 = 0,
    anim_timer: f32 = 0,
    health: usize = 1,

    pub fn init(x: f32, y: f32) Bat {
        return .{
            .position = .{ .x = x, .y = y },
        };
    }

    pub fn update(self: *Bat, target: raylib.Vector2) void {
        if (!self.isAlive()) return;

        const target_center = raylib.Vector2{
            .x = target.x + 32,
            .y = target.y + 32,
        };
        const bat_center = raylib.Vector2{
            .x = self.position.x + self.frame_width / 2,
            .y = self.position.y + self.frame_height / 2,
        };
        const offset = raylib.Vector2{
            .x = target_center.x - bat_center.x,
            .y = target_center.y - bat_center.y,
        };
        const distance = @sqrt(offset.x * offset.x + offset.y * offset.y);
        const frame_time = raylib.getFrameTime();

        if (distance > stop_distance) {
            self.position.x += offset.x / distance * self.speed * frame_time;
            self.position.y += offset.y / distance * self.speed * frame_time;
        }

        self.anim_timer += frame_time;
        if (self.anim_timer >= 1.0 / anim_fps) {
            self.anim_timer = 0;
            self.anim_frame = @rem(self.anim_frame + 1, frame_count);
        }
    }

    pub fn takeDamage(self: *Bat, damage: usize) void {
        self.health -|= damage;
    }

    pub fn isAlive(self: Bat) bool {
        return self.health > 0;
    }

    pub fn sortY(self: Bat) f32 {
        return self.position.y + self.frame_height;
    }

    pub fn bounds(self: Bat) raylib.Rectangle {
        return .{
            .x = self.position.x + shadow_offset.x,
            .y = self.position.y + shadow_offset.y,
            .width = shadow_width,
            .height = shadow_height,
        };
    }

    fn sourceRect(self: Bat) raylib.Rectangle {
        return .{
            .x = @as(f32, @floatFromInt(self.anim_frame)) * self.frame_width,
            .y = 0,
            .width = self.frame_width,
            .height = self.frame_height,
        };
    }

    pub fn draw(
        self: Bat,
        texture: raylib.Texture2D,
        shadow_texture: raylib.Texture2D,
    ) void {
        if (!self.isAlive()) return;

        const shadow_position = raylib.Vector2{
            .x = self.position.x + shadow_offset.x,
            .y = self.position.y + shadow_offset.y,
        };
        raylib.drawTextureV(shadow_texture, shadow_position, .white);
        raylib.drawTextureRec(texture, self.sourceRect(), self.position, .white);
    }
};
