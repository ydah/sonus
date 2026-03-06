# frozen_string_literal: true

module Sonus
  module DSP
    module FFTBackend
      module Ruby
        module_function

        def fft(signal)
          padded = pad_to_power_of_two(signal)
          size = padded.length
          return [] if size.zero?

          spectrum = padded.map { |value| Complex(value.to_f, 0.0) }
          bit_reversal_permute!(spectrum)

          half_size = 1
          while half_size < size
            phase_shift_step = Complex.polar(1.0, -Math::PI / half_size)
            step = half_size * 2

            (0...size).step(step) do |start|
              phase_shift = Complex(1.0, 0.0)

              half_size.times do |index|
                even_index = start + index
                odd_index = even_index + half_size

                odd_value = phase_shift * spectrum[odd_index]
                even_value = spectrum[even_index]

                spectrum[even_index] = even_value + odd_value
                spectrum[odd_index] = even_value - odd_value

                phase_shift *= phase_shift_step
              end
            end

            half_size = step
          end

          spectrum
        end

        def next_power_of_two(value)
          return 1 if value <= 1

          power = 1
          power <<= 1 while power < value
          power
        end

        def pad_to_power_of_two(signal)
          return [] if signal.empty?

          target_size = next_power_of_two(signal.length)
          padded = signal.first(target_size).map(&:to_f)
          padded.fill(0.0, padded.length...target_size)
          padded
        end

        def bit_reversal_permute!(array)
          size = array.length
          j = 0

          (1...(size - 1)).each do |index|
            bit = size >> 1
            while j >= bit
              j -= bit
              bit >>= 1
            end
            j += bit

            array[index], array[j] = array[j], array[index] if index < j
          end
        end
      end
    end
  end
end
