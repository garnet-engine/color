require "spec"
require "../src/garnet-color"

@[Garnet::Reflect::Type(id: "spec.tint")]
struct SpecTint
  include Garnet::Reflect::Object

  @[Garnet::Reflect::Field(animate: true, replicate: true)]
  getter color : Garnet::Color = Garnet::Color::WHITE

  def initialize(@color : Garnet::Color = Garnet::Color::WHITE)
  end
end

describe "Garnet::Color::Reflect" do
  it "supports Color FieldKind, channel lanes, JSON (array/hex), and binary round-trips" do
    info = SpecTint.reflect_type_info
    (info.field?("color") || raise "missing").kind.should eq(Garnet::Reflect::FieldKind::Color)

    tint = SpecTint.new(Garnet::Color.new(0.25_f32, 0.5_f32, 0.75_f32, 0.9_f32))
    alpha_path = SpecTint.reflect_resolve_path("color.a") || raise "missing alpha lane"
    tint.reflect_read_scalar(alpha_path.field_index, alpha_path.lane).as(Float64).should be_close(0.9, 1e-5)

    faded = tint.reflect_with_scalar(alpha_path.field_index, 0.2, alpha_path.lane)
    faded.color.alpha.should be_close(0.2_f32, 1e-5_f32)

    restored = SpecTint.reflect_from_json(tint.reflect_to_json)
    restored.color.should eq(tint.color)

    from_hex = SpecTint.reflect_from_json(%({"color":"#ff8800"}))
    from_hex.color.should eq(Garnet::Color.hex("#ff8800"))

    writer = Garnet::Reflect::BinaryWriter.new
    tint.reflect_write_binary(writer)
    from_bin = SpecTint.reflect_read_binary(Garnet::Reflect::BinaryReader.new(writer.to_slice))
    from_bin.color.should eq(tint.color)
  end
end
