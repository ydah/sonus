# frozen_string_literal: true

module Sonus
  module Features
    class ComplexSpectrum < Base
      feature :complex_spectrum, dependencies: [:windowed_signal], public_feature: false

      def self.extract(context)
        Sonus::DSP::FFT.fft(context[:cache].fetch(:windowed_signal))
      end
    end
  end
end
