require "garnet-reflect"

module Garnet::Reflect
  module Codec
    def self.kind(type : Garnet::Color.class) : FieldKind
      FieldKind::Color
    end

    def self.lane_index(type : Garnet::Color.class, name : String) : Int32?
      case name
      when "r", "red", "0"   then 0
      when "g", "green", "1" then 1
      when "b", "blue", "2"  then 2
      when "a", "alpha", "3" then 3
      end
    end

    def self.read_scalar(value : Garnet::Color, lane : Int32 = -1) : ScalarValue
      case lane
      when 0 then value.red.to_f64
      when 1 then value.green.to_f64
      when 2 then value.blue.to_f64
      when 3 then value.alpha.to_f64
      end
    end

    def self.with_scalar(current : Garnet::Color, scalar : Float64, lane : Int32 = -1) : Garnet::Color
      case lane
      when 0 then Garnet::Color.new(scalar.to_f32, current.green, current.blue, current.alpha)
      when 1 then Garnet::Color.new(current.red, scalar.to_f32, current.blue, current.alpha)
      when 2 then Garnet::Color.new(current.red, current.green, scalar.to_f32, current.alpha)
      when 3 then Garnet::Color.new(current.red, current.green, current.blue, scalar.to_f32)
      else        current
      end
    end

    def self.write_binary(writer : BinaryWriter, value : Garnet::Color, quant : Quantization? = nil) : Nil
      if q = quant
        writer.write_quantized(value.red.to_f64, q)
        writer.write_quantized(value.green.to_f64, q)
        writer.write_quantized(value.blue.to_f64, q)
        writer.write_quantized(value.alpha.to_f64, q)
      else
        writer.write_f32(value.red)
        writer.write_f32(value.green)
        writer.write_f32(value.blue)
        writer.write_f32(value.alpha)
      end
    end

    def self.read_binary(reader : BinaryReader, type : Garnet::Color.class, quant : Quantization? = nil) : Garnet::Color
      if q = quant
        Garnet::Color.new(
          reader.read_quantized(q).to_f32,
          reader.read_quantized(q).to_f32,
          reader.read_quantized(q).to_f32,
          reader.read_quantized(q).to_f32
        )
      else
        Garnet::Color.new(reader.read_f32, reader.read_f32, reader.read_f32, reader.read_f32)
      end
    end

    def self.write_json(builder : JSON::Builder, value : Garnet::Color) : Nil
      builder.array do
        builder.number(value.red)
        builder.number(value.green)
        builder.number(value.blue)
        builder.number(value.alpha)
      end
    end

    def self.read_json(parser : JSON::PullParser, type : Garnet::Color.class) : Garnet::Color
      if parser.kind.string?
        Garnet::Color.hex(parser.read_string)
      elsif parser.kind.begin_array?
        read_color_array(parser)
      else
        read_color_object(parser)
      end
    end

    private def self.read_color_array(parser : JSON::PullParser) : Garnet::Color
      channels = StaticArray[0_f32, 0_f32, 0_f32, 1_f32]
      idx = 0
      parser.read_array do
        val = read_json(parser, Float32)
        channels[idx] = val if idx < 4
        idx += 1
      end
      raise Error.new("Expected 3 or 4 numbers for Color", code: "invalid_value") unless idx == 3 || idx == 4
      Garnet::Color.new(channels[0], channels[1], channels[2], channels[3])
    end

    private def self.read_color_object(parser : JSON::PullParser) : Garnet::Color
      r = g = b = 0_f32
      a = 1_f32
      parser.read_object do |key|
        case key
        when "r", "red"   then r = read_json(parser, Float32)
        when "g", "green" then g = read_json(parser, Float32)
        when "b", "blue"  then b = read_json(parser, Float32)
        when "a", "alpha" then a = read_json(parser, Float32)
        else                   parser.skip
        end
      end
      Garnet::Color.new(r, g, b, a)
    end
  end
end
