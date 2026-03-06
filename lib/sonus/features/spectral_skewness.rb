# frozen_string_literal: true

module Sonus
  module Features
    class SpectralSkewness < Base
      feature :spectral_skewness, dependencies: [:amplitude_spectrum, :spectral_centroid, :spectral_spread]

      def self.extract(context)
        amplitudes = context[:cache].fetch(:amplitude_spectrum)
        centroid = context[:cache].fetch(:spectral_centroid)
        spread = context[:cache].fetch(:spectral_spread)
        total_amplitude = amplitudes.sum
        return 0.0 if total_amplitude.zero? || spread.zero?

        frequency_step = frequency_step_for(amplitudes.length, context.fetch(:sample_rate))

        numerator = amplitudes.each_with_index.sum do |amplitude, index|
          frequency = index * frequency_step
          amplitude * ((frequency - centroid)**3)
        end

        numerator / (total_amplitude * (spread**3))
      end

      def self.frequency_step_for(length, sample_rate)
        return 0.0 if length <= 1

        fft_size = (length - 1) * 2
        sample_rate.to_f / fft_size
      end
      private_class_method :frequency_step_for
    end
  end
end
