const std = @import("std");
const raylib = @import("raylib");
const Config = @import("config.zig").Config;
const Player = @import("player.zig").Player;
const world = @import("world.zig");

pub fn main() !void {
    const config = Config{};

    raylib.initWindow(config.screen_width, config.screen_height, config.window_title);
    defer raylib.closeWindow();
    raylib.setTargetFPS(config.target_fps);

    const grass = try raylib.loadTexture("src/assets/images/GrassBackground.png");
    defer raylib.unloadTexture(grass);
    raylib.setTextureFilter(grass, .point);

    const player_texture = try raylib.loadTexture("src/assets/images/Player.png");
    defer raylib.unloadTexture(player_texture);
    raylib.setTextureFilter(player_texture, .point);

    var player = Player.init(400, 300);

    while (!raylib.windowShouldClose()) {
        const velocity = player.update(config.screen_width, config.screen_height);
        var velocity_text_buffer: [64]u8 = undefined;
        const velocity_text = std.fmt.bufPrintZ(
            &velocity_text_buffer,
            "Velocidade: ({d:.1}, {d:.1})",
            .{ velocity.x, velocity.y },
        ) catch unreachable;

        raylib.beginDrawing();
        defer raylib.endDrawing();
        raylib.clearBackground(.black);
        world.drawTiledBackground(grass, config.screen_width, config.screen_height);
        player.draw(player_texture);
        raylib.drawText(velocity_text, 10, 10, 20, .white);
    }
}
