# frozen_string_literal: true

require "thread"

module Sonus
  module DSP
    module FFTBackend
      module FFTW
        FFTW_ESTIMATE = 64
        COMPLEX_COMPONENTS = 2
        DOUBLE_SIZE = 8

        Context = Struct.new(:input_ptr, :output_ptr, :plan, keyword_init: true)

        @mutex = Mutex.new
        @contexts = {}

        module_function

        def available?
          bindings
          true
        rescue LoadError, StandardError
          false
        end

        def fft(signal)
          raise Sonus::FFTBackendError, "FFTW backend is not available" unless available?

          size = Sonus::DSP::FFTBackend::Ruby.next_power_of_two(signal.length)
          return [] if size.zero?

          context = context_for(size)
          write_input(context.input_ptr, signal, size)
          bindings.fftw_execute(context.plan)
          read_output(context.output_ptr, size)
        rescue Sonus::FFTBackendError
          raise
        rescue StandardError => error
          raise Sonus::FFTBackendError, "FFTW execution failed: #{error.message}"
        end

        def reset!
          @mutex.synchronize do
            @contexts.each_value do |context|
              bindings.fftw_destroy_plan(context.plan) unless context.plan.null?
              bindings.fftw_free(context.input_ptr) unless context.input_ptr.null?
              bindings.fftw_free(context.output_ptr) unless context.output_ptr.null?
            end
            @contexts.clear
          end
        end

        def bindings
          return @bindings if defined?(@bindings) && @bindings

          require "ffi"

          @bindings = Module.new do
            extend FFI::Library

            ffi_lib "fftw3"

            typedef :pointer, :fftw_plan

            attach_function :fftw_plan_dft_r2c_1d, %i[int pointer pointer uint], :fftw_plan
            attach_function :fftw_execute, [:fftw_plan], :void
            attach_function :fftw_destroy_plan, [:fftw_plan], :void
            attach_function :fftw_malloc, [:size_t], :pointer
            attach_function :fftw_free, [:pointer], :void
          end
        rescue LoadError, StandardError => error
          raise LoadError, "Unable to load FFTW bindings: #{error.message}"
        end

        def context_for(size)
          @mutex.synchronize do
            @contexts[size] ||= build_context(size)
          end
        end

        def build_context(size)
          input_ptr = bindings.fftw_malloc(size * DOUBLE_SIZE)
          output_length = (size / 2) + 1
          output_ptr = bindings.fftw_malloc(output_length * COMPLEX_COMPONENTS * DOUBLE_SIZE)

          if input_ptr.null? || output_ptr.null?
            raise Sonus::FFTBackendError, "Failed to allocate FFTW buffers"
          end

          plan = bindings.fftw_plan_dft_r2c_1d(size, input_ptr, output_ptr, FFTW_ESTIMATE)
          raise Sonus::FFTBackendError, "Failed to create FFTW plan" if plan.null?

          Context.new(input_ptr: input_ptr, output_ptr: output_ptr, plan: plan)
        end

        def write_input(pointer, signal, size)
          size.times do |index|
            value = index < signal.length ? signal[index].to_f : 0.0
            pointer.put_double(index * DOUBLE_SIZE, value)
          end
        end

        def read_output(pointer, size)
          output_length = (size / 2) + 1
          spectrum = Array.new(size) { Complex(0.0, 0.0) }

          output_length.times do |index|
            offset = index * COMPLEX_COMPONENTS * DOUBLE_SIZE
            real = pointer.get_double(offset)
            imaginary = pointer.get_double(offset + DOUBLE_SIZE)
            spectrum[index] = Complex(real, imaginary)
          end

          (1...(output_length - 1)).each do |index|
            spectrum[size - index] = spectrum[index].conjugate
          end

          spectrum
        end
      end
    end
  end
end
