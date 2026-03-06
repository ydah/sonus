# frozen_string_literal: true

module Sonus
  module Features
    class PerceptualSpread < Base
      feature :perceptual_spread, dependencies: [:loudness]

      def self.extract(context)
        loudness = context[:cache].fetch(:loudness)
        total = loudness.fetch(:total)
        return 0.0 if total.zero?

        1.0 - (loudness.fetch(:specific).max / total)
      end
    end
  end
end
