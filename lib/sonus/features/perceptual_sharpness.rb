# frozen_string_literal: true

module Sonus
  module Features
    class PerceptualSharpness < Base
      feature :perceptual_sharpness, dependencies: [:loudness]

      def self.extract(context)
        loudness = context[:cache].fetch(:loudness)
        specific = loudness.fetch(:specific)
        total = loudness.fetch(:total)
        return 0.0 if total.zero?

        weighted_sum = specific.each_with_index.sum do |value, index|
          value * sharpness_weight(index) * (index + 1)
        end

        weighted_sum / (total * specific.length)
      end

      def self.sharpness_weight(index)
        return 1.0 if index < 15

        0.066 * Math.exp(0.171 * (index - 15))
      end
      private_class_method :sharpness_weight
    end
  end
end
