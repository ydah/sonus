# frozen_string_literal: true

require_relative "example_helper"

wav_path = ExampleHelper.mono_wav_path

analyzer = Sonus::Analyzer.new(
  buffer_size: 1024,
  hop_size: 512,
  sample_rate: 44_100,
  features: %i[rms spectral_centroid spectral_flux]
)

results = analyzer.analyze_file(wav_path)
first_frame = results.first

puts "analyze_file_frame_count: #{results.length}"
puts "first_frame_rms: #{format("%.6f", first_frame[:rms])}"
puts "first_frame_centroid_hz: #{format("%.2f", first_frame[:spectral_centroid])}"
puts "first_frame_flux: #{format("%.6f", first_frame[:spectral_flux])}"

puts "first_three_rms_from_each_frame:"
analyzer.each_frame(wav_path).first(3).each_with_index do |frame, index|
  puts "  frame_#{index}: #{format("%.6f", frame[:rms])}"
end
