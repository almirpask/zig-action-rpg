const raylib = @import("raylib");

const Direction = enum {
    down,
    up,
    left,
    right,

    fn fromMovement(direction: raylib.Vector2) ?Direction {
        if (direction.x == 0 and direction.y == 0) return null;

        if (@abs(direction.x) > @abs(direction.y)) {
            return if (direction.x < 0) .left else .right;
        }
        return if (direction.y < 0) .up else .down;
    }

    fn walkStartFrame(self: Direction) i32 {
        return switch (self) {
            .down => 18,
            .up => 6,
            .left => 12,
            .right => 0,
        };
    }
};

pub const Player = struct {
    const walk_frames = 6;
    const anim_fps: f32 = 10;

    position: raylib.Vector2,
    speed: f32 = 200,
    frame_width: f32 = 64,
    frame_height: f32 = 64,
    facing: Direction = .down,
    anim_frame: i32 = 0,
    anim_timer: f32 = 0,

    pub fn init(x: f32, y: f32) Player {
        return .{
            .position = .{ .x = x, .y = y },
        };
    }

    pub fn update(self: *Player, screen_width: i32, screen_height: i32) raylib.Vector2 {
        var direction = raylib.Vector2{ .x = 0, .y = 0 };

        if (raylib.isKeyDown(.w) or raylib.isKeyDown(.up)) direction.y -= 1;
        if (raylib.isKeyDown(.s) or raylib.isKeyDown(.down)) direction.y += 1;
        if (raylib.isKeyDown(.a) or raylib.isKeyDown(.left)) direction.x -= 1;
        if (raylib.isKeyDown(.d) or raylib.isKeyDown(.right)) direction.x += 1;

        const is_moving = direction.x != 0 or direction.y != 0;

        if (is_moving) {
            const length = @sqrt(direction.x * direction.x + direction.y * direction.y);
            direction.x /= length;
            direction.y /= length;

            if (Direction.fromMovement(direction)) |facing| {
                self.facing = facing;
            }

            const delta = raylib.getFrameTime() * self.speed;
            self.position.x += direction.x * delta;
            self.position.y += direction.y * delta;

            self.anim_timer += raylib.getFrameTime();
            if (self.anim_timer >= 1.0 / anim_fps) {
                self.anim_timer = 0;
                self.anim_frame = @rem(self.anim_frame + 1, walk_frames);
            }
        } else {
            self.anim_frame = 0;
            self.anim_timer = 0;
        }

        const max_x = @as(f32, @floatFromInt(screen_width)) - self.frame_width;
        const max_y = @as(f32, @floatFromInt(screen_height)) - self.frame_height;
        self.position.x = @max(0, @min(self.position.x, max_x));
        self.position.y = @max(0, @min(self.position.y, max_y));

        return .{
            .x = direction.x * self.speed,
            .y = direction.y * self.speed,
        };
    }

    fn frameIndex(self: Player) i32 {
        return self.facing.walkStartFrame() + self.anim_frame;
    }

    fn sourceRect(self: Player) raylib.Rectangle {
        const frame_index = self.frameIndex();
        return .{
            .x = @as(f32, @floatFromInt(frame_index)) * self.frame_width,
            .y = 0,
            .width = self.frame_width,
            .height = self.frame_height,
        };
    }

    pub fn draw(self: Player, texture: raylib.Texture2D) void {
        raylib.drawTextureRec(texture, self.sourceRect(), self.position, .white);
    }
};
