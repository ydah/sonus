# frozen_string_literal: true

module Sonus
  module Features
    class MFCC < Base
      feature :mfcc, dependencies: [:mel_bands]

      def self.extract(context)
        mel_bands = context[:cache].fetch(:mel_bands)
        return [] if mel_bands.empty?

        requested = Integer(context.fetch(:number_of_mfcc_coefficients, Sonus::DEFAULT_MFCC_COEFFICIENTS))
        coefficient_count = [[requested, 1].max, 40].min
        dct(mel_bands, coefficient_count)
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
