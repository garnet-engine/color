require "spec"
require "../src/garnet-color"

describe Garnet::Color do
  it "converts sRGB hex strings and integers to linear" do
    orange = Garnet::Color.hex("#ff8800")
    orange.red.should eq(1_f32)
    orange.green.should be_close(0.2462_f32, 1e-4)
    orange.blue.should eq(0_f32)
    orange.alpha.should eq(1_f32)
    Garnet::Color.hex(0xff8800).should eq(orange)
    Garnet::Color.hex("f80").should eq(orange)
    Garnet::Color.rgb(255, 136, 0).should eq(orange)
  end

  it "reads alpha without gamma" do
    Garnet::Color.hex("#ff880080").alpha.should be_close(128 / 255.0, 1e-6)
    Garnet::Color.hex(0xff8800, alpha: 0.5).alpha.should eq(0.5_f32)
    Garnet::Color.rgba(0, 0, 0, 51).alpha.should be_close(0.2_f32, 1e-6)
  end

  it "rejects malformed input" do
    expect_raises(ArgumentError) { Garnet::Color.hex("#ff888") }
    expect_raises(ArgumentError) { Garnet::Color.hex("#gg8800") }
    expect_raises(ArgumentError) { Garnet::Color.hex(0x1000000) }
    expect_raises(ArgumentError) { Garnet::Color.rgb(256, 0, 0) }
  end

  it "accepts any Number and round-trips to sRGB" do
    Garnet::Color.new(1, 0.5, 0).should eq(Garnet::Color.new(1_f32, 0.5_f32, 0_f32, 1_f32))
    Garnet::Color.hex("#3a7bd5").to_hex.should eq("#3a7bd5")
    Garnet::Color.hex("#3a7bd580").to_hex.should eq("#3a7bd580")
    Garnet::Color.srgb(1, 0, 0).should eq(Garnet::Color::RED)
  end

  it "replaces alpha and interpolates with any Number" do
    Garnet::Color::RED.with_alpha(0.25).alpha.should eq(0.25_f32)
    Garnet::Color::BLACK.lerp(Garnet::Color::WHITE, 0.5).red.should eq(0.5_f32)
    Garnet::Color::TRANSPARENT.alpha.should eq(0_f32)
    Garnet::Color::GRAY.to_hex.should eq("#808080")
  end
end
