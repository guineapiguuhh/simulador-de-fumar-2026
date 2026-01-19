const std = @import("std");
const rl = @import("raylib");

pub const dir_path = "res/";

pub var font: rl.Font = undefined;
pub var mouse: rl.Texture2D = undefined;

pub var suor: rl.Texture2D = undefined;
pub var sprig: rl.Texture2D = undefined;
pub var fumaca: rl.Texture2D = undefined;
pub var fumaca_respirando: rl.Texture2D = undefined;

pub var game_over: rl.Texture2D = undefined;
pub var sad_music: rl.Music = undefined;

pub fn init() anyerror!void {
    font = try rl.getFontDefault();
    mouse = try rl.loadTexture(dir_path ++ "mouse.png");

    suor = try rl.loadTexture(dir_path ++ "suor.png");
    sprig = try rl.loadTexture(dir_path ++ "sprig.png");
    fumaca = try rl.loadTexture(dir_path ++ "fumaca.png");
    fumaca_respirando = try rl.loadTexture(dir_path ++ "fumaca_respirando.png");

    game_over = try rl.loadTexture(dir_path ++ "game_over.png");
    sad_music = try rl.loadMusicStream(dir_path ++ "sad.mp3");
}

pub fn deinit() void {
    font.unload();
    mouse.unload();

    suor.unload();
    sprig.unload();
    fumaca.unload();
    fumaca_respirando.unload();

    game_over.unload();
    sad_music.unload();
}
