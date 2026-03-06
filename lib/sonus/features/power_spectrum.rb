# frozen_string_literal: true

module Sonus
  module Features
    class PowerSpectrum < Base
      feature :power_spectrum, dependencies: [:amplitude_spectrum]

      def self.extract(context)
        context[:cache].fetch(:amplitude_spectrum).map { |value| value * value }
      end
    end
  end
end
