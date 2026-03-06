# frozen_string_literal: true

module Sonus
  module Features
    class PerceptualSpread < Base
      feature :perceptual_spread, dependencies: [:loudness]

      def self.extract(context)
        loudness = context[:cache].fetch(:loudness)
        total = loudness.fetch(:total)
        return 0.0 if total.zero?

        spread = (total - loudness.fetch(:specific).max) / total
        spread * spread
      end
    end
  end
end
