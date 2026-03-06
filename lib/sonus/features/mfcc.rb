# frozen_string_literal: true

module Sonus
  module Features
    class MFCC < Base
      EPSILON = 1e-12

      feature :mfcc, dependencies: [:power_spectrum]

      def self.extract(context)
        powers = context[:cache].fetch(:power_spectrum)
        return [] if powers.empty?

        fft_size = [(powers.length - 1) * 2, 1].max
        mel_filters = Sonus::DSP::MelFilterBank.create(
          num_filters: context.fetch(:number_of_mel_filters, Sonus::DEFAULT_MEL_FILTERS),
          fft_size: fft_size,
          sample_rate: context.fetch(:sample_rate)
        )

        log_energies = mel_filters.map do |filter|
          energy = powers.each_with_index.sum do |power, index|
            power * (filter[index] || 0.0)
          end
          Math.log([energy, EPSILON].max)
        end

        coefficient_count = Integer(context.fetch(:number_of_mfcc_coefficients, Sonus::DEFAULT_MFCC_COEFFICIENTS))
        dct(log_energies, coefficient_count)
      end

      def self.dct(values, coefficient_count)
        length = values.length
        return [] if length.zero?

        Array.new(coefficient_count) do |k|
          values.each_with_index.sum do |value, index|
            value * Math.cos((Math::PI / length) * (index + 0.5) * k)
          end
        end
      end
      private_class_method :dct
    end
  end
end
