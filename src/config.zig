pub const Config = struct {
    screen_width: i32 = 800,
    screen_height: i32 = 600,
    target_fps: u32 = 60,
    window_title: [:0]const u8 = "Action RPG!",
    debug_collisions: bool = false,
};
