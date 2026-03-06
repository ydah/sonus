# frozen_string_literal: true

module Sonus
  module Features
    class RMS < Base
      feature :rms, dependencies: [:buffer]

      def self.extract(context)
        buffer = context[:cache].fetch(:buffer)
        return 0.0 if buffer.empty?

        Math.sqrt(buffer.sum { |sample| sample * sample } / buffer.length.to_f)
      end
    end
  end
end
