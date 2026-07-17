const raylib = @import("raylib");

pub const Brush = struct {
    const effect_frames = 5;
    const effect_fps: f32 = 12;
    const effect_frame_size: f32 = 32;
    const effect_duration: f32 = effect_frames / effect_fps;

    position: raylib.Vector2,
    alive: bool = true,
    effect_frame: i32 = 0,
    effect_timer: f32 = 0,
    effect_anim_timer: f32 = 0,

    pub fn init(x: f32, y: f32) Brush {
        return .{
            .position = .{ .x = x, .y = y },
        };
    }

    pub fn update(self: *Brush) void {
        if (self.effect_timer <= 0) return;

        const frame_time = raylib.getFrameTime();
        self.effect_timer = @max(0, self.effect_timer - frame_time);
        self.effect_anim_timer += frame_time;
        if (self.effect_anim_timer >= 1.0 / effect_fps) {
            self.effect_anim_timer = 0;
            self.effect_frame = @min(self.effect_frame + 1, effect_frames - 1);
        }
    }

    pub fn cut(self: *Brush) void {
        if (!self.alive) return;

        self.alive = false;
        self.effect_frame = 0;
        self.effect_timer = effect_duration;
        self.effect_anim_timer = 0;
    }

    pub fn isAlive(self: Brush) bool {
        return self.alive;
    }

    pub fn bounds(self: Brush, texture: raylib.Texture2D) raylib.Rectangle {
        return .{
            .x = self.position.x + @as(f32, @floatFromInt(texture.width)) / 4,
            .y = self.position.y + @as(f32, @floatFromInt(texture.height)) / 4,
            .width = @as(f32, @floatFromInt(texture.width)) / 2,
            .height = @as(f32, @floatFromInt(texture.height)) / 2,
        };
    }

    pub fn draw(
        self: Brush,
        texture: raylib.Texture2D,
        effect_texture: raylib.Texture2D,
    ) void {
        if (self.alive) {
            raylib.drawTextureV(texture, self.position, .white);
        }

        if (self.effect_timer > 0) {
            const source = raylib.Rectangle{
                .x = @as(f32, @floatFromInt(self.effect_frame)) * effect_frame_size,
                .y = 0,
                .width = effect_frame_size,
                .height = effect_frame_size,
            };
            raylib.drawTextureRec(effect_texture, source, self.position, .white);
        }
    }
};
