# frozen_string_literal: true

module Sonus
  module Features
    class SpectralRolloff < Base
      feature :spectral_rolloff, dependencies: [:amplitude_spectrum]

      def self.extract(context)
        amplitudes = context[:cache].fetch(:amplitude_spectrum)
        total_amplitude = amplitudes.sum
        return 0.0 if total_amplitude.zero?

        threshold = total_amplitude * 0.99
        cumulative = 0.0

        rolloff_index = amplitudes.each_with_index.find do |amplitude, _index|
          cumulative += amplitude
          cumulative >= threshold
        end&.last || 0

        fft_size = [(amplitudes.length - 1) * 2, 1].max
        (rolloff_index * context.fetch(:sample_rate).to_f) / fft_size
      end
    end
  end
end
