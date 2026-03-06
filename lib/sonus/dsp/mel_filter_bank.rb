# frozen_string_literal: true

module Sonus
  module DSP
    module MelFilterBank
      @cache = {}

      module_function

      def hz_to_mel(hz)
        2595.0 * Math.log10(1.0 + (hz.to_f / 700.0))
      end

      def mel_to_hz(mel)
        700.0 * ((10**(mel.to_f / 2595.0)) - 1.0)
      end

      def create(num_filters:, fft_size:, sample_rate:, freq_min: 0.0, freq_max: nil)
        normalized_num_filters = Integer(num_filters)
        normalized_fft_size = Integer(fft_size)
        normalized_sample_rate = Float(sample_rate)
        normalized_freq_min = Float(freq_min)
        normalized_freq_max = freq_max.nil? ? normalized_sample_rate / 2.0 : Float(freq_max)

        if normalized_num_filters <= 0
          raise ArgumentError, "num_filters must be positive"
        end

        if normalized_fft_size <= 0
          raise ArgumentError, "fft_size must be positive"
        end

        key = [
          normalized_num_filters,
          normalized_fft_size,
          normalized_sample_rate,
          normalized_freq_min,
          normalized_freq_max
        ]

        @cache[key] ||= build_filter_bank(
          num_filters: normalized_num_filters,
          fft_size: normalized_fft_size,
          sample_rate: normalized_sample_rate,
          freq_min: normalized_freq_min,
          freq_max: normalized_freq_max
        )
      end

      def build_filter_bank(num_filters:, fft_size:, sample_rate:, freq_min:, freq_max:)
        mel_min = hz_to_mel(freq_min)
        mel_max = hz_to_mel(freq_max)
        mel_points = Array.new(num_filters + 2) do |index|
          mel_min + ((mel_max - mel_min) * index / (num_filters + 1.0))
        end
        hz_points = mel_points.map { |mel| mel_to_hz(mel) }

        max_bin = (fft_size / 2)
        bin_points = hz_points.map do |hz|
          bin = ((fft_size + 1) * hz / sample_rate).floor
          [[bin, 0].max, max_bin].min
        end

        filters = Array.new(num_filters) { Array.new(max_bin + 1, 0.0) }

        num_filters.times do |filter_index|
          left = bin_points[filter_index]
          center = bin_points[filter_index + 1]
          right = bin_points[filter_index + 2]

          fill_rising_slope(filters[filter_index], left, center)
          fill_falling_slope(filters[filter_index], center, right)
        end

        filters
      end
      private_class_method :build_filter_bank

      def fill_rising_slope(filter, left, center)
        return if center <= left

        (left...center).each do |bin|
          filter[bin] = (bin - left).to_f / (center - left)
        end
      end
      private_class_method :fill_rising_slope

      def fill_falling_slope(filter, center, right)
        return if right <= center

        (center...right).each do |bin|
          filter[bin] = (right - bin).to_f / (right - center)
        end
      end
      private_class_method :fill_falling_slope
    end
  end
end
