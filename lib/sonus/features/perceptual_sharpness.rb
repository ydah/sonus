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

        output = specific.each_index.sum do |index|
          if index < 15
            (index + 1) * (specific[index + 1] || 0.0)
          else
            0.066 * Math.exp(0.171 * (index + 1))
          end
        end

        output * (0.11 / total)
      end
    end
  end
end
