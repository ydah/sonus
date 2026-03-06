# frozen_string_literal: true

module Sonus
  module Features
    class SpectralCentroid < Base
      feature :spectral_centroid, dependencies: [:amplitude_spectrum]

      def self.extract(context)
        amplitudes = context[:cache].fetch(:amplitude_spectrum)
        total_amplitude = amplitudes.sum
        return 0.0 if total_amplitude.zero?

        frequency_step = frequency_step_for(amplitudes.length, context.fetch(:sample_rate))
        weighted_sum = amplitudes.each_with_index.sum do |amplitude, index|
          amplitude * index * frequency_step
        end

        weighted_sum / total_amplitude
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
