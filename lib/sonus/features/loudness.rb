# frozen_string_literal: true

module Sonus
  module Features
    class Loudness < Base
      BARK_BANDS = 24

      feature :loudness, dependencies: [:power_spectrum]

      def self.extract(context)
        powers = context[:cache].fetch(:power_spectrum)
        fft_size = [(powers.length - 1) * 2, 1].max
        sample_rate = context.fetch(:sample_rate).to_f

        bands = Array.new(BARK_BANDS, 0.0)

        powers.each_with_index do |power, index|
          frequency = (index * sample_rate) / fft_size
          bark = bark_scale(frequency)
          bark_index = [[bark.floor, 0].max, BARK_BANDS - 1].min
          bands[bark_index] += power
        end

        specific = bands.map { |value| value.positive? ? value**0.23 : 0.0 }
        total = specific.sum

        { specific: specific, total: total }
      end

      def self.bark_scale(frequency)
        (13.0 * Math.atan(0.00076 * frequency)) + (3.5 * Math.atan((frequency / 7500.0)**2))
      end
      private_class_method :bark_scale
    end
  end
end
