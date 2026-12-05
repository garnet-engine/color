# Stores floating-point red, green, blue, and alpha components.
#
# Channels are **linear** (not gamma-encoded) values, normally in `0..1`,
# which is what renderers blend and light with. Alpha is straight
# (not premultiplied) coverage in `0..1`.
#
# Colors picked in a paint program or written as CSS are sRGB-encoded. Use
# `Color.hex`, `Color.rgb`/`Color.rgba` (0–255 bytes) or `Color.srgb`
# (0–1 floats) to convert them; `Color.new` takes linear channels as-is.
#
# ```
# Garnet::Color.hex("#ff8800")       # sRGB orange, converted to linear
# Garnet::Color.hex(0xff8800)        # the same
# Garnet::Color.rgb(255, 136, 0)     # the same
# Garnet::Color.new(1, 0.25, 0)      # linear channels, used directly
# Garnet::Color::RED.with_alpha(0.5) # half-transparent red
# ```
struct Garnet::Color
  # Linear red channel.
  getter red : Float32
  # Linear green channel.
  getter green : Float32
  # Linear blue channel.
  getter blue : Float32
  # Straight alpha (coverage), 0 transparent to 1 opaque.
  getter alpha : Float32

  # Creates a color from linear channels.
  def initialize(@red : Float32, @green : Float32, @blue : Float32, @alpha : Float32)
  end

  # Creates a color from linear channels given as any `Number`. Alpha defaults to opaque.
  def self.new(red : Number, green : Number, blue : Number, alpha : Number = 1) : self
    new(red.to_f32, green.to_f32, blue.to_f32, alpha.to_f32)
  end

  # Converts one sRGB-encoded channel in `0..1` to linear light.
  def self.srgb_to_linear(value : Number) : Float32
    v = value.to_f64
    (v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4).to_f32
  end

  # Converts one linear channel in `0..1` to sRGB encoding.
  def self.linear_to_srgb(value : Number) : Float32
    v = value.to_f64.clamp(0.0, 1.0)
    (v <= 0.0031308 ? v * 12.92 : 1.055 * v ** (1.0 / 2.4) - 0.055).to_f32
  end

  # Creates a color from sRGB-encoded channels in `0..1`, converting to linear.
  # *alpha* is not gamma-encoded and is used as-is.
  def self.srgb(red : Number, green : Number, blue : Number, alpha : Number = 1) : self
    new(srgb_to_linear(red), srgb_to_linear(green), srgb_to_linear(blue), alpha.to_f32)
  end

  # Creates an opaque color from sRGB bytes in `0..255`, converting to linear.
  #
  # ```
  # Garnet::Color.rgb(255, 136, 0) # == Color.hex("#ff8800")
  # ```
  def self.rgb(red : Int, green : Int, blue : Int) : self
    rgba(red, green, blue, 255)
  end

  # Creates a color from sRGB bytes in `0..255`, converting the color
  # channels to linear. *alpha* is also a byte (`255` is opaque) and is
  # scaled to `0..1` without gamma conversion.
  def self.rgba(red : Int, green : Int, blue : Int, alpha : Int) : self
    {red, green, blue, alpha}.each do |channel|
      raise ArgumentError.new("Color bytes must be in 0..255, got #{channel}") unless 0 <= channel <= 255
    end
    srgb(red / 255.0, green / 255.0, blue / 255.0, alpha / 255.0)
  end

  # Parses a CSS-style sRGB hex color and converts it to linear.
  #
  # Accepts `rgb`, `rgba`, `rrggbb` and `rrggbbaa` digits, with or without a
  # leading `#`. Alpha digits are used without gamma conversion.
  # Raises `ArgumentError` for anything else.
  #
  # ```
  # Garnet::Color.hex("#ff8800")
  # Garnet::Color.hex("f80")
  # Garnet::Color.hex("#ff880080") # about half transparent
  # ```
  def self.hex(value : String) : self
    digits = value.lchop('#')
    unless digits.each_char.all?(&.hex?) && {3, 4, 6, 8}.includes?(digits.size)
      raise ArgumentError.new("Expected a #rgb, #rgba, #rrggbb or #rrggbbaa color, got #{value.inspect}")
    end
    digits = digits.each_char.map { |char| "#{char}#{char}" }.join if digits.size <= 4
    channels = (0...digits.size // 2).map { |index| digits[index * 2, 2].to_i(16) }
    rgba(channels[0], channels[1], channels[2], channels[3]? || 255)
  end

  # Converts a `0xRRGGBB` sRGB integer to linear, with *alpha* in `0..1`.
  #
  # ```
  # Garnet::Color.hex(0xff8800)
  # Garnet::Color.hex(0xff8800, alpha: 0.5)
  # ```
  def self.hex(value : Int, alpha : Number = 1) : self
    raise ArgumentError.new("Expected a 0xRRGGBB color, got #{value}") unless 0 <= value <= 0xFFFFFF
    value = value.to_i32
    srgb(((value >> 16) & 0xFF) / 255.0, ((value >> 8) & 0xFF) / 255.0, (value & 0xFF) / 255.0, alpha)
  end

  # Fully opaque white.
  WHITE = new(1.0_f32, 1.0_f32, 1.0_f32, 1.0_f32)
  # Fully opaque black.
  BLACK = new(0.0_f32, 0.0_f32, 0.0_f32, 1.0_f32)
  # Transparent black.
  TRANSPARENT = new(0.0_f32, 0.0_f32, 0.0_f32, 0.0_f32)
  # Pure red (`#ff0000`).
  RED = new(1.0_f32, 0.0_f32, 0.0_f32, 1.0_f32)
  # Pure green (`#00ff00`).
  GREEN = new(0.0_f32, 1.0_f32, 0.0_f32, 1.0_f32)
  # Pure blue (`#0000ff`).
  BLUE = new(0.0_f32, 0.0_f32, 1.0_f32, 1.0_f32)
  # Yellow (`#ffff00`).
  YELLOW = new(1.0_f32, 1.0_f32, 0.0_f32, 1.0_f32)
  # Cyan (`#00ffff`).
  CYAN = new(0.0_f32, 1.0_f32, 1.0_f32, 1.0_f32)
  # Magenta (`#ff00ff`).
  MAGENTA = new(1.0_f32, 0.0_f32, 1.0_f32, 1.0_f32)
  # Mid gray (sRGB `#808080`).
  GRAY = hex(0x808080)
  # Orange (sRGB `#ffa500`).
  ORANGE = hex(0xffa500)
  # Purple (sRGB `#800080`).
  PURPLE = hex(0x800080)
  # Pink (sRGB `#ffc0cb`).
  PINK = hex(0xffc0cb)

  # Returns this color with *alpha* replaced.
  def with_alpha(alpha : Number) : self
    self.class.new(red, green, blue, alpha.to_f32)
  end

  # Returns the color with RGB scaled by *factor* (alpha unchanged), in linear light.
  def scale(factor : Number) : self
    f = factor.to_f32
    self.class.new(red * f, green * f, blue * f, alpha)
  end

  # Interpolates each channel toward *other*, clamping *t* to the range zero to one.
  #
  # Interpolation happens in linear light.
  def lerp(other : self, t : Number)
    t = t.to_f32.clamp(0_f32, 1_f32)
    tn = 1.0_f32 - t

    self.class.new(
      tn * red + t * other.red,
      tn * green + t * other.green,
      tn * blue + t * other.blue,
      tn * alpha + t * other.alpha,
    )
  end

  # Returns the sRGB-encoded bytes `{red, green, blue, alpha}`, clamping to `0..255`.
  def to_rgba8 : Tuple(UInt8, UInt8, UInt8, UInt8)
    {byte(self.class.linear_to_srgb(red)), byte(self.class.linear_to_srgb(green)),
     byte(self.class.linear_to_srgb(blue)), byte(alpha)}
  end

  # Returns the sRGB hex form, `#rrggbb` when opaque and `#rrggbbaa` otherwise.
  def to_hex : String
    r, g, b, a = to_rgba8
    String.build do |io|
      io << '#'
      {r, g, b}.each { |channel| io << channel.to_s(16).rjust(2, '0') }
      io << a.to_s(16).rjust(2, '0') unless a == 255
    end
  end

  private def byte(value : Float32) : UInt8
    (value.clamp(0_f32, 1_f32) * 255).round.to_u8
  end
end

require "./garnet-color/reflect"
