const raylib = @import("raylib");

pub fn main() !void {
    const screen_width = 800;
    const screen_height: i32 = 600;

    raylib.initWindow(screen_width, screen_height, "Action RPG!");
    defer raylib.closeWindow();

    raylib.setTargetFPS(60);

    const grass = try raylib.loadTexture("src/assets/images/GrassBackground.png");
    defer raylib.unloadTexture(grass);
    raylib.setTextureFilter(grass, .point);

    const tile_w = grass.width;
    const tile_h = grass.height;

    while (!raylib.windowShouldClose()) {
        raylib.beginDrawing();
        defer raylib.endDrawing();

        raylib.clearBackground(.black);

        var y: i32 = 0;
        while (y < screen_height) : (y += tile_h) {
            var x: i32 = 0;
            while (x < screen_width) : (x += tile_w) {
                raylib.drawTexture(grass, x, y, .white);
            }
        }
    }
}
