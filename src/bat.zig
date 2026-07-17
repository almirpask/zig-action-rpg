const raylib = @import("raylib");

pub const Bat = struct {
    const frame_count = 5;
    const anim_fps: f32 = 10;
    const stop_distance: f32 = 8;
    const shadow_offset = raylib.Vector2{ .x = 3, .y = 18 };
    const shadow_width: f32 = 10;
    const shadow_height: f32 = 8;
    const hit_effect_frames = 2;
    const hit_effect_fps: f32 = 12;
    const hit_effect_frame_size: f32 = 24;
    const hit_effect_duration: f32 = hit_effect_frames / hit_effect_fps;

    position: raylib.Vector2,
    speed: f32 = 80,
    frame_width: f32 = 16,
    frame_height: f32 = 24,
    anim_frame: i32 = 0,
    anim_timer: f32 = 0,
    health: usize = 1,
    hit_effect_frame: i32 = 0,
    hit_effect_timer: f32 = 0,
    hit_effect_anim_timer: f32 = 0,

    pub fn init(x: f32, y: f32) Bat {
        return .{
            .position = .{ .x = x, .y = y },
        };
    }

    pub fn update(self: *Bat, target: raylib.Vector2) void {
        const frame_time = raylib.getFrameTime();
        if (self.hit_effect_timer > 0) {
            self.hit_effect_timer = @max(0, self.hit_effect_timer - frame_time);
            self.hit_effect_anim_timer += frame_time;
            if (self.hit_effect_anim_timer >= 1.0 / hit_effect_fps) {
                self.hit_effect_anim_timer = 0;
                self.hit_effect_frame = @min(
                    self.hit_effect_frame + 1,
                    hit_effect_frames - 1,
                );
            }
        }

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
        self.hit_effect_frame = 0;
        self.hit_effect_timer = hit_effect_duration;
        self.hit_effect_anim_timer = 0;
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
        hit_effect_texture: raylib.Texture2D,
    ) void {
        if (self.isAlive()) {
            const shadow_position = raylib.Vector2{
                .x = self.position.x + shadow_offset.x,
                .y = self.position.y + shadow_offset.y,
            };
            raylib.drawTextureV(shadow_texture, shadow_position, .white);
            raylib.drawTextureRec(texture, self.sourceRect(), self.position, .white);
        }

        if (self.hit_effect_timer > 0) {
            const source = raylib.Rectangle{
                .x = @as(f32, @floatFromInt(self.hit_effect_frame)) *
                    hit_effect_frame_size,
                .y = 0,
                .width = hit_effect_frame_size,
                .height = hit_effect_frame_size,
            };
            const effect_position = raylib.Vector2{
                .x = self.position.x + (self.frame_width - hit_effect_frame_size) / 2,
                .y = self.position.y,
            };
            raylib.drawTextureRec(hit_effect_texture, source, effect_position, .white);
        }
    }
};
