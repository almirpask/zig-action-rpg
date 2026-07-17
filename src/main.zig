const std = @import("std");
const raylib = @import("raylib");
const Bat = @import("bat.zig").Bat;
const Brush = @import("brush.zig").Brush;
const Config = @import("config.zig").Config;
const Player = @import("player.zig").Player;
const Tree = @import("tree.zig").Tree;
const world = @import("world.zig");

const Renderable = union(enum) {
    bat: usize,
    player,
    tree: usize,
};

const RenderItem = struct {
    sort_y: f32,
    renderable: Renderable,
};

fn sortRenderItems(items: []RenderItem) void {
    var index: usize = 1;
    while (index < items.len) : (index += 1) {
        const item = items[index];
        var insertion_index = index;

        while (insertion_index > 0 and
            items[insertion_index - 1].sort_y > item.sort_y)
        {
            items[insertion_index] = items[insertion_index - 1];
            insertion_index -= 1;
        }

        items[insertion_index] = item;
    }
}

fn drawHealth(
    player: Player,
    full_heart: raylib.Texture2D,
    empty_heart: raylib.Texture2D,
    screen_width: i32,
) void {
    const spacing: i32 = 3;
    const total_width = Player.max_health * @as(
        usize,
        @intCast(full_heart.width + spacing),
    ) - spacing;
    const start_x = screen_width - @as(i32, @intCast(total_width)) - 10;

    for (0..Player.max_health) |index| {
        const texture = if (index < player.health) full_heart else empty_heart;
        const x = start_x + @as(i32, @intCast(index)) * (full_heart.width + spacing);
        raylib.drawTexture(texture, x, 10, .white);
    }
}

pub fn main() !void {
    const config = Config{};

    raylib.initWindow(config.screen_width, config.screen_height, config.window_title);
    defer raylib.closeWindow();
    raylib.setTargetFPS(config.target_fps);

    const grass = try raylib.loadTexture("src/assets/images/GrassBackground.png");
    defer raylib.unloadTexture(grass);
    raylib.setTextureFilter(grass, .point);

    const brush_texture = try raylib.loadTexture("src/assets/images/Grass.png");
    defer raylib.unloadTexture(brush_texture);
    raylib.setTextureFilter(brush_texture, .point);

    const grass_effect_texture = try raylib.loadTexture("src/assets/images/GrassEffect.png");
    defer raylib.unloadTexture(grass_effect_texture);
    raylib.setTextureFilter(grass_effect_texture, .point);

    const player_texture = try raylib.loadTexture("src/assets/images/Player.png");
    defer raylib.unloadTexture(player_texture);
    raylib.setTextureFilter(player_texture, .point);

    const tree_texture = try raylib.loadTexture("src/assets/images/Tree.png");
    defer raylib.unloadTexture(tree_texture);
    raylib.setTextureFilter(tree_texture, .point);

    const bat_texture = try raylib.loadTexture("src/assets/images/Bat.png");
    defer raylib.unloadTexture(bat_texture);
    raylib.setTextureFilter(bat_texture, .point);

    const hit_effect_texture = try raylib.loadTexture("src/assets/images/HitEffect.png");
    defer raylib.unloadTexture(hit_effect_texture);
    raylib.setTextureFilter(hit_effect_texture, .point);

    const small_shadow_texture = try raylib.loadTexture("src/assets/images/SmallShadow.png");
    defer raylib.unloadTexture(small_shadow_texture);
    raylib.setTextureFilter(small_shadow_texture, .point);

    const full_heart_texture = try raylib.loadTexture("src/assets/images/HeartUIFull.png");
    defer raylib.unloadTexture(full_heart_texture);
    raylib.setTextureFilter(full_heart_texture, .point);

    const empty_heart_texture = try raylib.loadTexture("src/assets/images/HeartUIEmpty.png");
    defer raylib.unloadTexture(empty_heart_texture);
    raylib.setTextureFilter(empty_heart_texture, .point);

    var brushes = [_]Brush{
        Brush.init(40, 300),
        Brush.init(80, 100),
        Brush.init(150, 40),
        Brush.init(180, 450),
        Brush.init(280, 160),
        Brush.init(240, 520),
        Brush.init(380, 200),
        Brush.init(440, 500),
        Brush.init(500, 100),
        Brush.init(580, 40),
        Brush.init(650, 150),
        Brush.init(620, 420),
        Brush.init(720, 220),
        Brush.init(760, 360),
    };

    const trees = [_]Tree{
        Tree.init(120, 180),
        Tree.init(330, 80),
        Tree.init(540, 260),
        Tree.init(680, 480),
    };

    var bats = [_]Bat{
        Bat.init(60, 60),
        Bat.init(720, 80),
        Bat.init(700, 520),
    };

    var colliders: [brushes.len + trees.len]raylib.Rectangle = undefined;
    for (brushes, 0..) |brush, index| {
        colliders[index] = brush.bounds(brush_texture);
    }
    for (trees, 0..) |tree, index| {
        colliders[brushes.len + index] = tree.bounds(tree_texture);
    }

    var player = Player.init(400, 300);

    while (!raylib.windowShouldClose()) {
        for (&brushes) |*brush| {
            brush.update();
        }

        var velocity = raylib.Vector2{ .x = 0, .y = 0 };
        if (player.isAlive()) {
            velocity = player.update(
                config.screen_width,
                config.screen_height,
                &colliders,
            );
            const attack_bounds = player.attackBounds();
            if (attack_bounds) |attack| {
                for (&brushes, 0..) |*brush, index| {
                    if (brush.isAlive() and
                        raylib.checkCollisionRecs(attack, brush.bounds(brush_texture)))
                    {
                        brush.cut();
                        colliders[index] = .{
                            .x = -100,
                            .y = -100,
                            .width = 0,
                            .height = 0,
                        };
                    }
                }
            }

            for (&bats) |*bat| {
                bat.update(player.position);
                if (!bat.isAlive()) continue;

                if (attack_bounds) |attack| {
                    if (raylib.checkCollisionRecs(attack, bat.bounds())) {
                        bat.takeDamage(1);
                    }
                }
                if (!bat.isAlive()) continue;

                if (raylib.checkCollisionRecs(player.bounds(), bat.bounds())) {
                    player.takeDamage(1);
                }
            }
        }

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
        for (brushes) |brush| {
            brush.draw(brush_texture, grass_effect_texture);
        }

        var render_items: [trees.len + bats.len + 1]RenderItem = undefined;
        for (trees, 0..) |tree, index| {
            render_items[index] = .{
                .sort_y = tree.sortY(tree_texture),
                .renderable = .{ .tree = index },
            };
        }
        for (bats, 0..) |bat, index| {
            render_items[trees.len + index] = .{
                .sort_y = bat.sortY(),
                .renderable = .{ .bat = index },
            };
        }
        render_items[trees.len + bats.len] = .{
            .sort_y = player.sortY(),
            .renderable = .player,
        };
        sortRenderItems(&render_items);

        for (render_items) |item| {
            switch (item.renderable) {
                .bat => |index| bats[index].draw(
                    bat_texture,
                    small_shadow_texture,
                    hit_effect_texture,
                ),
                .player => player.draw(player_texture),
                .tree => |index| trees[index].draw(tree_texture),
            }
        }

        if (config.debug_collisions) {
            for (brushes) |brush| {
                if (brush.isAlive()) {
                    raylib.drawRectangleLinesEx(brush.bounds(brush_texture), 2, .yellow);
                }
            }
            for (trees) |tree| {
                raylib.drawRectangleLinesEx(tree.bounds(tree_texture), 2, .green);
            }
            for (bats) |bat| {
                if (bat.isAlive()) {
                    raylib.drawRectangleLinesEx(bat.bounds(), 2, .purple);
                }
            }
            if (player.attackBounds()) |attack| {
                raylib.drawRectangleLinesEx(attack, 2, .orange);
            }
            raylib.drawRectangleLinesEx(player.bounds(), 2, .red);
            raylib.drawText("COLISOES: ON", 10, 34, 16, .yellow);
        }

        raylib.drawText(velocity_text, 10, 10, 20, .white);
        raylib.drawText("ESPACO: ATACAR | SHIFT: ROLAR", 10, 54, 16, .white);
        drawHealth(
            player,
            full_heart_texture,
            empty_heart_texture,
            config.screen_width,
        );

        if (!player.isAlive()) {
            const message = "VOCE MORREU";
            const font_size = 32;
            const message_width = raylib.measureText(message, font_size);
            raylib.drawText(
                message,
                @divTrunc(config.screen_width - message_width, 2),
                @divTrunc(config.screen_height - font_size, 2),
                font_size,
                .red,
            );
        }
    }
}
