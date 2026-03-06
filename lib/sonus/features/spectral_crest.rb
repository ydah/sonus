# frozen_string_literal: true

module Sonus
  module Features
    class SpectralCrest < Base
      feature :spectral_crest, dependencies: [:amplitude_spectrum]

      def self.extract(context)
        amplitudes = context[:cache].fetch(:amplitude_spectrum)
        return 0.0 if amplitudes.empty?

        rms = Math.sqrt(amplitudes.sum { |value| value * value } / amplitudes.length.to_f)
        return 0.0 if rms.zero?

        amplitudes.max / rms
      end
    end
  end
end
