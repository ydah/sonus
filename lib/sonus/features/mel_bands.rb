# frozen_string_literal: true

module Sonus
  module Features
    class MelBands < Base
      feature :mel_bands, dependencies: [:power_spectrum]

      def self.extract(context)
        power_spectrum = context[:cache].fetch(:power_spectrum)
        return [] if power_spectrum.empty?

        mel_filters = Sonus::DSP::MelFilterBank.create(
          num_filters: context.fetch(:number_of_mel_filters, Sonus::DEFAULT_MEL_FILTERS),
          fft_size: [(power_spectrum.length - 1) * 2, 1].max,
          sample_rate: context.fetch(:sample_rate)
        )

        mel_filters.map do |filter|
          energy = power_spectrum.each_with_index.sum do |value, index|
            value * (filter[index] || 0.0)
          end
          Math.log(energy + 1.0)
        end
      end
    end
  end
end
