# frozen_string_literal: true

require "thread"

module Sonus
  module DSP
    module FFTBackend
      module FFTW
        DEFAULT_PRECISION = :double
        PLAN_FLAGS = [:estimate].freeze

        Context = Struct.new(:input, :output, :plan, keyword_init: true)

        @mutex = Mutex.new
        @contexts = {}

        module_function

        def available?
          fftw3
          ::FFTW3.double_available?
        rescue LoadError, StandardError
          false
        end

        def fft(signal)
          raise Sonus::FFTBackendError, "FFTW backend is not available" unless available?

          size = Sonus::DSP::FFTBackend::Ruby.next_power_of_two(signal.length)
          return [] if size.zero?

          context = context_for(size)
          write_input(context.input, signal, size)
          context.plan.execute
          read_output(context.output, size)
        rescue Sonus::FFTBackendError
          raise
        rescue StandardError => error
          raise Sonus::FFTBackendError, "FFTW execution failed: #{error.message}"
        end

        def reset!
          @mutex.synchronize do
            @contexts.each_value do |context|
              context.plan&.destroy!
              context.input&.free!
              context.output&.free!
            end
            @contexts.clear
          end
        end

        def fftw3
          require "fftw3" unless defined?(::FFTW3)
          ::FFTW3
        end

        def context_for(size)
          @mutex.synchronize do
            @contexts[size] ||= build_context(size)
          end
        end

        def build_context(size)
          library = fftw3
          input = library::AlignedMemory.new(size, type: :real, precision: DEFAULT_PRECISION)
          output = library::AlignedMemory.new((size / 2) + 1, type: :complex, precision: DEFAULT_PRECISION)
          plan = library::Plan.dft_r2c_1d(
            size,
            input,
            output,
            flags: PLAN_FLAGS,
            precision: DEFAULT_PRECISION
          )

          Context.new(input: input, output: output, plan: plan)
        rescue StandardError
          input&.free!
          output&.free!
          raise
        end

        def write_input(buffer, signal, size)
          padded = signal.first(size).map(&:to_f)
          padded.fill(0.0, padded.length...size)
          buffer.write(padded)
        end

        def read_output(buffer, size)
          output = buffer.read
          spectrum = Array.new(size) { Complex(0.0, 0.0) }
          spectrum[0, output.length] = output

          (1...(output.length - 1)).each do |index|
            spectrum[size - index] = spectrum[index].conjugate
          end

          spectrum
        end
      end
    end
  end
end
