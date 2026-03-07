# frozen_string_literal: true

require "tempfile"

begin
  require "bundler/setup"
rescue LoadError
  nil
end

begin
  require "sonus"
rescue LoadError
  require_relative "../lib/sonus"
end

module ExampleHelper
  module_function

  TEMPFILES = []

  def fixture_path(name)
    File.expand_path("../spec/fixtures/#{name}", __dir__)
  end

  def mono_wav_path
    wav_path("sine_440hz_16bit.wav", channels: 1)
  end

  def stereo_wav_path
    wav_path("stereo_16bit.wav", channels: 2)
  end

  def wav_path(name, channels:)
    path = fixture_path(name)
    return path if File.exist?(path)

    generate_wav(name, channels: channels)
  end

  def generate_wav(name, channels:, sample_rate: 44_100, frame_count: 44_100, frequency: 440.0)
    tempfile = Tempfile.new([File.basename(name, ".wav"), ".wav"])
    tempfile.binmode

    data = Array.new(frame_count) do |index|
      sample = Math.sin((2.0 * Math::PI * frequency * index) / sample_rate)
      frame_bytes(sample, channels)
    end.join

    tempfile.write(wav_bytes(data, channels: channels, sample_rate: sample_rate))
    tempfile.flush
    TEMPFILES << tempfile
    tempfile.path
  end

  def frame_bytes(sample, channels)
    left = pcm16_bytes(sample)
    return left if channels == 1

    right = pcm16_bytes(sample * 0.5)
    left + right
  end

  def pcm16_bytes(sample)
    clipped = [[sample, -1.0].max, 1.0].min
    [(clipped * 32_767).round].pack("s<")
  end

  def wav_bytes(data, channels:, sample_rate:)
    bits_per_sample = 16
    block_align = channels * (bits_per_sample / 8)
    byte_rate = sample_rate * block_align
    riff_size = 36 + data.bytesize

    +"RIFF" \
      << [riff_size].pack("V") \
      << "WAVE" \
      << "fmt " \
      << [16, 1, channels, sample_rate, byte_rate, block_align, bits_per_sample].pack("VvvVVvv") \
      << "data" \
      << [data.bytesize].pack("V") \
      << data
  end
end
