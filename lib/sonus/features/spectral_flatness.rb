# frozen_string_literal: true

module Sonus
  module Features
    class SpectralFlatness < Base
      EPSILON = 1e-12

      feature :spectral_flatness, dependencies: [:amplitude_spectrum]

      def self.extract(context)
        amplitudes = context[:cache].fetch(:amplitude_spectrum)
        return 0.0 if amplitudes.empty?

        arithmetic_mean = amplitudes.sum / amplitudes.length.to_f
        return 0.0 if arithmetic_mean.zero?

        geometric_mean = Math.exp(amplitudes.sum { |value| Math.log(value + EPSILON) } / amplitudes.length)
        geometric_mean / arithmetic_mean
      end
    end
  end
end
