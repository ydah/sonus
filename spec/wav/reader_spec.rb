# frozen_string_literal: true

require "stringio"
require "tempfile"

RSpec.describe Sonus::WAV::Reader do
  def fixture_path(name)
    File.expand_path("../fixtures/#{name}", __dir__)
  end

  describe "metadata" do
    it "reads sample rate, channel count, and bit depth" do
      reader = described_class.new(fixture_path("sine_440hz_16bit.wav"))

      expect(reader.sample_rate).to eq(44_100)
      expect(reader.channels).to eq(1)
      expect(reader.bit_depth).to eq(16)
      expect(reader.duration).to be_within(0.001).of(1.0)
    ensure
      reader&.close
    end
  end

  describe "decoding" do
    %w[
      sine_440hz_8bit.wav
      sine_440hz_16bit.wav
      sine_440hz_24bit.wav
      sine_440hz_32bit.wav
      sine_440hz_float32.wav
      sine_440hz_float64.wav
    ].each do |file|
      it "decodes #{file} into normalized float frames" do
        reader = described_class.new(fixture_path(file))
        frames = reader.frames

        expect(frames.length).to eq(44_100)
        expect(frames.min).to be >= -1.0
        expect(frames.max).to be <= 1.0
      ensure
        reader&.close
      end
    end

    it "extracts first channel from stereo data" do
      reader = described_class.new(fixture_path("stereo_16bit.wav"))
      frames = reader.frames

      expect(frames.length).to eq(44_100)
      expect(frames.max).to be > 0.3
    ensure
      reader&.close
    end
  end

  describe "#each_buffer" do
    it "zero-pads the final frame" do
      reader = described_class.new(fixture_path("sine_440hz_16bit.wav"))
      buffers = reader.each_buffer(1000).to_a
      last = buffers.last

      expect(last.length).to eq(1000)
      expect(last[-1]).to eq(0.0)
    ensure
      reader&.close
    end
  end

  describe "input modes" do
    it "supports IO objects" do
      path = fixture_path("sine_440hz_16bit.wav")

      File.open(path, "rb") do |file|
        reader = described_class.new(file)
        expect(reader.sample_rate).to eq(44_100)
      end
    end
  end

  describe "validation" do
    it "raises for invalid WAV header" do
      Tempfile.create("bad.wav") do |temp|
        temp.write("not_wav")
        temp.flush

        expect do
          described_class.new(temp.path)
        end.to raise_error(Sonus::WAVFormatError)
      end
    end
  end
end
