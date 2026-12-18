const sdl = @import("sdl");

pub const Event = union(enum) {
    combo_pressed: Combo,
    combo_released: Combo,

    resized,
    rescaled,

    quit,

    pub fn fromSdl(event: sdl.events.Event) ?Event {
        return switch (event) {
            .key_down => |k| .{ .combo_pressed = Combo.fromSdl(k) orelse return null },
            .key_up => |k| .{ .combo_released = Combo.fromSdl(k) orelse return null },

            .window_resized => .resized,
            .window_display_scale_changed => .rescaled,

            .quit => .quit,

            else => null,
        };
    }
};

pub const Combo = struct {
    key: Key,
    mod: Modifiers,

    pub fn fromSdl(keyboard: sdl.events.Keyboard) ?Combo {
        const shift = keyboard.mod.left_shift or keyboard.mod.right_shift;

        const key = Key.fromSdl(keyboard.key orelse return null, shift) orelse return null;
        const mod: Modifiers = .fromSdl(keyboard.mod);

        return .{ .key = key, .mod = mod };
    }
};

pub const Modifiers = struct {
    alt: bool = false,
    ctrl: bool = false,
    gui: bool = false,

    pub fn fromSdl(modifiers: sdl.keycode.KeyModifier) Modifiers {
        return .{
            .alt = modifiers.left_alt or modifiers.right_alt,
            .ctrl = modifiers.left_control or modifiers.right_control,
            .gui = modifiers.left_gui or modifiers.right_gui,
        };
    }
};

pub const Key = enum(u8) {
    escape = 1,
    enter,
    /// Backspace on the keyboard. Performs backward delete in text editing,
    /// but retains delete semantics in other contexts.
    delete,

    // All the ASCII printable characters (32-126).
    space = 32,
    exclaim,
    quote,
    hash,
    dollar,
    percent,
    ampersand,
    apostrophe,
    lparen,
    rparen,
    asterisk,
    plus,
    comma,
    minus,
    period,
    slash,

    zero,
    one,
    two,
    three,
    four,
    five,
    six,
    seven,
    eight,
    nine,

    colon,
    semicolon,
    less,
    equal,
    greater,
    question,
    at,

    A,
    B,
    C,
    D,
    E,
    F,
    G,
    H,
    I,
    J,
    K,
    L,
    M,
    N,
    O,
    P,
    Q,
    R,
    S,
    T,
    U,
    V,
    W,
    X,
    Y,
    Z,

    lbracket,
    backslash,
    rbracket,
    caret,
    underscore,
    grave,

    a,
    b,
    c,
    d,
    e,
    f,
    g,
    h,
    i,
    j,
    k,
    l,
    m,
    n,
    o,
    p,
    q,
    r,
    s,
    t,
    u,
    v,
    w,
    x,
    y,
    z,

    lbrace,
    pipe,
    rbrace,
    tilde,

    pub fn fromSdl(key: sdl.keycode.Keycode, shift: bool) ?Key {
        return switch (key) {
            .escape => .escape,
            .return_key => .enter,
            .backspace => .delete,

            .space => .space,
            .exclaim => .exclaim,
            .dblapostrophe => .quote,
            .hash => .hash,
            .dollar => .dollar,
            .percent => .percent,
            .ampersand => .ampersand,
            .apostrophe => if (shift) .quote else .apostrophe,
            .left_paren => .lparen,
            .right_paren => .rparen,
            .asterisk => .asterisk,
            .plus => .plus,
            .comma => if (shift) .less else .comma,
            .minus => if (shift) .underscore else .minus,
            .period => if (shift) .greater else .period,
            .slash => if (shift) .question else .slash,
            .zero => if (shift) .rparen else .zero,
            .one => if (shift) .exclaim else .one,
            .two => if (shift) .at else .two,
            .three => if (shift) .hash else .three,
            .four => if (shift) .dollar else .four,
            .five => if (shift) .percent else .five,
            .six => if (shift) .caret else .six,
            .seven => if (shift) .ampersand else .seven,
            .eight => if (shift) .asterisk else .eight,
            .nine => if (shift) .lparen else .nine,
            .colon => .colon,
            .semicolon => if (shift) .colon else .semicolon,
            .less => .less,
            .equals => if (shift) .plus else .equal,
            .greater => .greater,
            .question => .question,
            .at => .at,
            .left_bracket => if (shift) .lbrace else .lbracket,
            .backslash => if (shift) .pipe else .backslash,
            .right_bracket => if (shift) .rbrace else .rbracket,
            .caret => .caret,
            .underscore => .underscore,
            .grave => if (shift) .tilde else .grave,
            .a => if (shift) .A else .a,
            .b => if (shift) .B else .b,
            .c => if (shift) .C else .c,
            .d => if (shift) .D else .d,
            .e => if (shift) .E else .e,
            .f => if (shift) .F else .f,
            .g => if (shift) .G else .g,
            .h => if (shift) .H else .h,
            .i => if (shift) .I else .i,
            .j => if (shift) .J else .j,
            .k => if (shift) .K else .k,
            .l => if (shift) .L else .l,
            .m => if (shift) .M else .m,
            .n => if (shift) .N else .n,
            .o => if (shift) .O else .o,
            .p => if (shift) .P else .p,
            .q => if (shift) .Q else .q,
            .r => if (shift) .R else .r,
            .s => if (shift) .S else .s,
            .t => if (shift) .T else .t,
            .u => if (shift) .U else .u,
            .v => if (shift) .V else .v,
            .w => if (shift) .W else .w,
            .x => if (shift) .X else .x,
            .y => if (shift) .Y else .y,
            .z => if (shift) .Z else .z,
            .left_brace => .lbrace,
            .pipe => .pipe,
            .right_brace => .rbrace,
            .tilde => .tilde,

            else => null,
        };
    }

    /// Returns the corresponding ASCII code for the key, or `null` if the
    /// key does not represent a printable character.
    pub fn toChar(self: Key) ?u8 {
        const code = @intFromEnum(self);
        return if (32 <= code and code <= 126) code else null;
    }
};
