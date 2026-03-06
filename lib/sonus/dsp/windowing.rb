# frozen_string_literal: true

module Sonus
  module DSP
    module Windowing
      module_function

      def apply(signal, type = :hanning)
        signal = signal.map(&:to_f)
        size = signal.length
        return signal.dup if size <= 1

        case type.to_sym
        when :rect
          signal.dup
        when :hanning, :hann
          signal.each_with_index.map { |value, index| value * hanning(size, index) }
        when :hamming
          signal.each_with_index.map { |value, index| value * hamming(size, index) }
        when :blackman
          signal.each_with_index.map { |value, index| value * blackman(size, index) }
        when :sine
          signal.each_with_index.map { |value, index| value * sine(size, index) }
        else
          raise ArgumentError, "Unsupported windowing function: #{type}"
        end
      end

      def hanning(size, index)
        0.5 * (1.0 - Math.cos((2.0 * Math::PI * index) / (size - 1)))
      end

      def hamming(size, index)
        0.54 - (0.46 * Math.cos((2.0 * Math::PI * index) / (size - 1)))
      end

      def blackman(size, index)
        ratio = (2.0 * Math::PI * index) / (size - 1)
        0.42 - (0.5 * Math.cos(ratio)) + (0.08 * Math.cos(2.0 * ratio))
      end

      def sine(size, index)
        Math.sin((Math::PI * index) / (size - 1))
      end
    end
  end
end
