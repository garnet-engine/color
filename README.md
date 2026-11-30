# garnet-color

Garnet engine color helper

## Installation

1. Add the dependency to your `shard.yml`:

   ```yaml
   dependencies:
     garnet-color:
       github: garnet-engine/color
   ```

2. Run `shards install`

## Usage

```crystal
require "garnet-color"
```

`Garnet::Color` channels are **linear** light in `0..1`, with straight
(non-premultiplied) alpha. Colors from design tools and CSS are
sRGB-encoded; convert them with the sRGB constructors rather than writing a
local helper:

```crystal
Garnet::Color.hex("#ff8800")        # also "f80", "#ff880080" (alpha digits are linear)
Garnet::Color.hex(0xff8800)         # 0xRRGGBB, optional alpha: 0.5
Garnet::Color.rgb(255, 136, 0)      # sRGB bytes; rgba(r, g, b, a) takes an alpha byte
Garnet::Color.srgb(1.0, 0.53, 0.0)  # sRGB floats in 0..1
Garnet::Color.new(1, 0.25, 0)       # linear channels, any Number, alpha defaults to 1
```

`#with_alpha(a)`, `#scale(factor)` (RGB only) and `#lerp(other, t)` (clamped,
in linear light) derive new colors. `#to_rgba8` and `#to_hex` encode back to
sRGB. `Color.srgb_to_linear` and `Color.linear_to_srgb` convert single
channels. Named constants: `WHITE`, `BLACK`, `TRANSPARENT`, `RED`, `GREEN`,
`BLUE`, `YELLOW`, `CYAN`, `MAGENTA` (pure primaries) and `GRAY`, `ORANGE`,
`PURPLE`, `PINK` (their CSS sRGB values).

## Contributing

1. Fork it (<https://github.com/garnet-engine/color/fork>)
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create a new Pull Request

## Contributors

- [Stephen Belanger](https://github.com/qard) - creator and maintainer
