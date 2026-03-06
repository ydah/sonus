# frozen_string_literal: true

require "fileutils"

OUTPUT_DIR = File.expand_path(__dir__)
SAMPLE_RATE = 44_100
DURATION_SECONDS = 1.0
FRAME_COUNT = (SAMPLE_RATE * DURATION_SECONDS).to_i

FileUtils.mkdir_p(OUTPUT_DIR)

sine = Array.new(FRAME_COUNT) do |index|
  Math.sin((2.0 * Math::PI * 440.0 * index) / SAMPLE_RATE) * 0.5
end

silence = Array.new(FRAME_COUNT, 0.0)
noise = Array.new(FRAME_COUNT) { (rand * 2.0) - 1.0 }
stereo = Array.new(FRAME_COUNT) do |index|
  left = Math.sin((2.0 * Math::PI * 220.0 * index) / SAMPLE_RATE) * 0.5
  right = Math.sin((2.0 * Math::PI * 880.0 * index) / SAMPLE_RATE) * 0.25
  [left, right]
end

def write_wav(path, channels:, sample_rate:, bits_per_sample:, audio_format:, frames:, &encoder)
  bytes_per_sample = bits_per_sample / 8
  block_align = channels * bytes_per_sample
  byte_rate = sample_rate * block_align

  data = String.new(capacity: frames.length * block_align, encoding: Encoding::BINARY)

  frames.each do |frame|
    samples = channels == 1 ? [frame] : frame
    samples.each do |sample|
      data << encoder.call(sample)
    end
  end

  fmt_chunk_data = [
    audio_format,
    channels,
    sample_rate,
    byte_rate,
    block_align,
    bits_per_sample
  ].pack("v v V V v v")

  riff_size = 4 + (8 + fmt_chunk_data.bytesize) + (8 + data.bytesize)

  File.open(path, "wb") do |io|
    io << "RIFF"
    io << [riff_size].pack("V")
    io << "WAVE"
    io << "fmt "
    io << [fmt_chunk_data.bytesize].pack("V")
    io << fmt_chunk_data
    io << "data"
    io << [data.bytesize].pack("V")
    io << data
  end
end

def pcm_encoder(bits)
  lambda do |sample|
    clamped = [[sample.to_f, -1.0].max, 1.0].min

    case bits
    when 8
      [((clamped * 127.0) + 128).round.clamp(0, 255)].pack("C")
    when 16
      [Integer((clamped * 32_767.0).round).clamp(-32_768, 32_767)].pack("s<")
    when 24
      value = Integer((clamped * 8_388_607.0).round).clamp(-8_388_608, 8_388_607)
      value += 1 << 24 if value.negative?
      [value & 0xff, (value >> 8) & 0xff, (value >> 16) & 0xff].pack("C3")
    when 32
      [Integer((clamped * 2_147_483_647.0).round).clamp(-2_147_483_648, 2_147_483_647)].pack("l<")
    else
      raise "unsupported PCM bit depth: #{bits}"
    end
  end
end

def float_encoder(bits)
  lambda do |sample|
    clamped = [[sample.to_f, -1.0].max, 1.0].min

    case bits
    when 32
      [clamped].pack("e")
    when 64
      [clamped].pack("E")
    else
      raise "unsupported float bit depth: #{bits}"
    end
  end
end

write_wav(File.join(OUTPUT_DIR, "sine_440hz_8bit.wav"), channels: 1, sample_rate: SAMPLE_RATE, bits_per_sample: 8, audio_format: 1, frames: sine, &pcm_encoder(8))
write_wav(File.join(OUTPUT_DIR, "sine_440hz_16bit.wav"), channels: 1, sample_rate: SAMPLE_RATE, bits_per_sample: 16, audio_format: 1, frames: sine, &pcm_encoder(16))
write_wav(File.join(OUTPUT_DIR, "sine_440hz_24bit.wav"), channels: 1, sample_rate: SAMPLE_RATE, bits_per_sample: 24, audio_format: 1, frames: sine, &pcm_encoder(24))
write_wav(File.join(OUTPUT_DIR, "sine_440hz_32bit.wav"), channels: 1, sample_rate: SAMPLE_RATE, bits_per_sample: 32, audio_format: 1, frames: sine, &pcm_encoder(32))
write_wav(File.join(OUTPUT_DIR, "sine_440hz_float32.wav"), channels: 1, sample_rate: SAMPLE_RATE, bits_per_sample: 32, audio_format: 3, frames: sine, &float_encoder(32))
write_wav(File.join(OUTPUT_DIR, "sine_440hz_float64.wav"), channels: 1, sample_rate: SAMPLE_RATE, bits_per_sample: 64, audio_format: 3, frames: sine, &float_encoder(64))
write_wav(File.join(OUTPUT_DIR, "silence.wav"), channels: 1, sample_rate: SAMPLE_RATE, bits_per_sample: 16, audio_format: 1, frames: silence, &pcm_encoder(16))
write_wav(File.join(OUTPUT_DIR, "white_noise.wav"), channels: 1, sample_rate: SAMPLE_RATE, bits_per_sample: 16, audio_format: 1, frames: noise, &pcm_encoder(16))
write_wav(File.join(OUTPUT_DIR, "stereo_16bit.wav"), channels: 2, sample_rate: SAMPLE_RATE, bits_per_sample: 16, audio_format: 1, frames: stereo, &pcm_encoder(16))
