const std = @import("std");
const raylib = @import("raylib");
const Brush = @import("brush.zig").Brush;
const Config = @import("config.zig").Config;
const Player = @import("player.zig").Player;
const Tree = @import("tree.zig").Tree;
const world = @import("world.zig");

const Renderable = union(enum) {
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

    const player_texture = try raylib.loadTexture("src/assets/images/Player.png");
    defer raylib.unloadTexture(player_texture);
    raylib.setTextureFilter(player_texture, .point);

    const tree_texture = try raylib.loadTexture("src/assets/images/Tree.png");
    defer raylib.unloadTexture(tree_texture);
    raylib.setTextureFilter(tree_texture, .point);

    const brushes = [_]Brush{
        Brush.init(80, 100),
        Brush.init(180, 450),
        Brush.init(280, 160),
        Brush.init(500, 100),
        Brush.init(620, 420),
        Brush.init(720, 220),
    };

    const trees = [_]Tree{
        Tree.init(120, 180),
        Tree.init(330, 80),
        Tree.init(540, 260),
        Tree.init(680, 480),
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
        const velocity = player.update(
            config.screen_width,
            config.screen_height,
            &colliders,
        );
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
            brush.draw(brush_texture);
        }

        var render_items: [trees.len + 1]RenderItem = undefined;
        for (trees, 0..) |tree, index| {
            render_items[index] = .{
                .sort_y = tree.sortY(tree_texture),
                .renderable = .{ .tree = index },
            };
        }
        render_items[trees.len] = .{
            .sort_y = player.sortY(),
            .renderable = .player,
        };
        sortRenderItems(&render_items);

        for (render_items) |item| {
            switch (item.renderable) {
                .player => player.draw(player_texture),
                .tree => |index| trees[index].draw(tree_texture),
            }
        }

        if (config.debug_collisions) {
            for (brushes) |brush| {
                raylib.drawRectangleLinesEx(brush.bounds(brush_texture), 2, .yellow);
            }
            for (trees) |tree| {
                raylib.drawRectangleLinesEx(tree.bounds(tree_texture), 2, .green);
            }
            raylib.drawRectangleLinesEx(player.bounds(), 2, .red);
            raylib.drawText("COLISOES: ON", 10, 34, 16, .yellow);
        }

        raylib.drawText(velocity_text, 10, 10, 20, .white);
    }
}
