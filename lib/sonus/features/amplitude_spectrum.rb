# frozen_string_literal: true

module Sonus
  module Features
    class AmplitudeSpectrum < Base
      feature :amplitude_spectrum, dependencies: [:complex_spectrum]

      def self.extract(context)
        spectrum = context[:cache].fetch(:complex_spectrum)
        spectrum.first((spectrum.length / 2) + 1).map(&:abs)
      end
    end
  end
end
