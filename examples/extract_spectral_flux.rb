# frozen_string_literal: true

require_relative "example_helper"

sample_rate = 44_100
buffer_size = 512

previous_signal = Array.new(buffer_size, 0.0)
current_signal = Array.new(buffer_size) do |index|
  Math.sin((2.0 * Math::PI * 440.0 * index) / sample_rate)
end

from_previous_signal = Sonus.extract(
  current_signal,
  :spectral_flux,
  buffer_size: buffer_size,
  sample_rate: sample_rate,
  previous_signal: previous_signal
)

previous_spectrum = Sonus.extract(
  previous_signal,
  :amplitude_spectrum,
  buffer_size: buffer_size,
  sample_rate: sample_rate
)

from_previous_spectrum = Sonus.extract(
  current_signal,
  :spectral_flux,
  buffer_size: buffer_size,
  sample_rate: sample_rate,
  prev_amplitude_spectrum: previous_spectrum[:amplitude_spectrum]
)

puts "spectral_flux_from_previous_signal: #{format("%.6f", from_previous_signal[:spectral_flux])}"
puts "spectral_flux_from_previous_spectrum: #{format("%.6f", from_previous_spectrum[:spectral_flux])}"
