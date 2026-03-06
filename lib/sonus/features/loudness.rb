# frozen_string_literal: true

module Sonus
  module Features
    class Loudness < Base
      feature :loudness, dependencies: [:amplitude_spectrum]

      def self.extract(context)
        amplitudes = context[:cache].fetch(:amplitude_spectrum)
        return { specific: [], total: 0.0 } if amplitudes.empty?

        bark_bands = Integer(context.fetch(:number_of_bark_bands, Sonus::DEFAULT_BARK_BANDS))
        bark_scale = create_bark_scale(amplitudes.length, context.fetch(:sample_rate))
        limits = bark_band_limits(bark_scale, bark_bands)

        specific = Array.new(bark_bands, 0.0)
        bark_bands.times do |index|
          sum = 0.0
          (limits[index]...limits[index + 1]).each { |bin| sum += amplitudes[bin] }
          specific[index] = sum**0.23
        end

        { specific: specific, total: specific.sum }
      end

      def self.create_bark_scale(length, sample_rate)
        fft_size = [(length - 1) * 2, 1].max
        frequency_step = sample_rate.to_f / fft_size

        Array.new(length) do |index|
          frequency = index * frequency_step
          (13.0 * Math.atan(0.00076 * frequency)) + (3.5 * Math.atan((frequency / 7500.0)**2))
        end
      end
      private_class_method :create_bark_scale

      def self.bark_band_limits(bark_scale, bark_bands)
        limits = Array.new(bark_bands + 1, 0)
        current_band = 1
        max_bark = bark_scale.last
        current_band_end = max_bark / bark_bands

        bark_scale.each_with_index do |value, index|
          while value > current_band_end && current_band < bark_bands
            limits[current_band] = index
            current_band += 1
            current_band_end = (current_band * max_bark) / bark_bands
          end
        end

        limits[bark_bands] = bark_scale.length - 1
        limits
      end
      private_class_method :bark_band_limits
    end
  end
end
