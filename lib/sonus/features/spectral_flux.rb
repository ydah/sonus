# frozen_string_literal: true

module Sonus
  module Features
    class SpectralFlux < Base
      feature :spectral_flux, dependencies: [:amplitude_spectrum]

      def self.extract(context)
        current = context[:cache].fetch(:amplitude_spectrum)
        previous = context[:prev_amplitude_spectrum]
        return 0.0 unless previous

        length = [current.length, previous.length].max

        length.times.sum do |index|
          current_value = current[index] || 0.0
          previous_value = previous[index] || 0.0
          delta = current_value - previous_value
          delta * delta
        end
      end
    end
  end
end
