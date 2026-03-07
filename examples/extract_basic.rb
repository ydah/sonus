# frozen_string_literal: true

require_relative "example_helper"

sample_rate = 44_100
buffer_size = 512

signal = Array.new(buffer_size) do |index|
  Math.sin((2.0 * Math::PI * 440.0 * index) / sample_rate)
end

features = Sonus.extract(
  signal,
  %i[rms spectral_centroid mfcc],
  buffer_size: buffer_size,
  sample_rate: sample_rate,
  number_of_mfcc_coefficients: 13
)

puts "rms: #{format("%.6f", features[:rms])}"
puts "spectral_centroid_hz: #{format("%.2f", features[:spectral_centroid])}"
puts "mfcc_count: #{features[:mfcc].length}"
puts "mfcc_first_3: #{features[:mfcc].first(3).map { |value| format("%.4f", value) }.join(", ")}"
