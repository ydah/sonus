# frozen_string_literal: true

require_relative "example_helper"

wav_path = ExampleHelper.stereo_wav_path
reader = Sonus::WAV::Reader.new(wav_path)

begin
  first_buffer = reader.each_buffer(2048).first

  puts "sample_rate: #{reader.sample_rate}"
  puts "channels: #{reader.channels}"
  puts "bit_depth: #{reader.bit_depth}"
  puts "duration_seconds: #{format("%.3f", reader.duration)}"
  puts "decoded_frame_count: #{reader.frames.length}"
  puts "first_buffer_first_5: #{first_buffer.first(5).map { |value| format("%.4f", value) }.join(", ")}"
ensure
  reader.close
end
