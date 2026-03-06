# frozen_string_literal: true

module Sonus
  module Features
    class SpectralSlope < Base
      feature :spectral_slope, dependencies: [:amplitude_spectrum]

      def self.extract(context)
        amplitudes = context[:cache].fetch(:amplitude_spectrum)
        sample_count = amplitudes.length
        return 0.0 if sample_count <= 1

        sum_x = (0...sample_count).sum
        sum_y = amplitudes.sum
        sum_xy = amplitudes.each_with_index.sum { |value, index| index * value }
        sum_x2 = (0...sample_count).sum { |index| index * index }

        denominator = (sample_count * sum_x2) - (sum_x * sum_x)
        return 0.0 if denominator.zero?

        ((sample_count * sum_xy) - (sum_x * sum_y)) / denominator.to_f
      end
    end
  end
end
