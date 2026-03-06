# frozen_string_literal: true

RSpec.describe Sonus::DSP::FFT do
  around do |example|
    original = described_class.backend
    described_class.backend = :ruby
    example.run
  ensure
    described_class.backend = original
  end

  describe ".fft" do
    it "computes FFT for a DC signal" do
      signal = Array.new(8, 1.0)
      spectrum = described_class.fft(signal)

      expect(spectrum.first.real).to be_within(1e-9).of(8.0)
      expect(spectrum.drop(1).map(&:abs).max).to be < 1e-9
    end

    it "pads non power-of-two input" do
      signal = [1.0, 0.0, 0.0]
      spectrum = described_class.fft(signal)
      expect(spectrum.length).to eq(4)
    end

    it "returns zero spectrum for a zero signal" do
      signal = Array.new(16, 0.0)
      spectrum = described_class.fft(signal)
      expect(spectrum.map(&:abs).max).to eq(0.0)
    end
  end

  describe ".amplitude_spectrum" do
    it "returns half spectrum magnitudes" do
      signal = Array.new(8, 1.0)
      amplitudes = described_class.amplitude_spectrum(signal)

      expect(amplitudes.length).to eq(5)
      expect(amplitudes.first).to be_within(1e-9).of(8.0)
    end
  end
end
