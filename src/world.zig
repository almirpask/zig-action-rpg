const raylib = @import("raylib");

pub fn drawTiledBackground(
    texture: raylib.Texture2D,
    screen_width: i32,
    screen_height: i32,
) void {
    const tile_width = texture.width;
    const tile_height = texture.height;

    var y: i32 = 0;
    while (y < screen_height) : (y += tile_height) {
        var x: i32 = 0;
        while (x < screen_width) : (x += tile_width) {
            raylib.drawTexture(texture, x, y, .white);
        }
    }
}
