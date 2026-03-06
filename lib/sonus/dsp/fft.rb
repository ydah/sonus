# frozen_string_literal: true

module Sonus
  module DSP
    module FFT
      module_function

      def fft(signal)
        case backend
        when :fftw
          FFTBackend::FFTW.fft(signal)
        when :ruby
          FFTBackend::Ruby.fft(signal)
        else
          raise Sonus::FFTBackendError, "Unknown FFT backend: #{backend}"
        end
      end

      def amplitude_spectrum(signal)
        complex = fft(signal)
        complex.first((complex.length / 2) + 1).map(&:abs)
      end

      def backend
        @backend ||= autodetect_backend
      end

      def backend=(value)
        normalized = value.to_sym

        case normalized
        when :ruby
          @backend = :ruby
        when :fftw
          unless FFTBackend::FFTW.available?
            raise Sonus::FFTBackendError, "FFTW backend requested but unavailable"
          end

          @backend = :fftw
        else
          raise ArgumentError, "Unsupported backend: #{value}"
        end
      end

      def reset_backend!
        remove_instance_variable(:@backend) if instance_variable_defined?(:@backend)
      end

      def autodetect_backend
        FFTBackend::FFTW.available? ? :fftw : :ruby
      end
      private_class_method :autodetect_backend
    end
  end
end
