# frozen_string_literal: true

RSpec.describe Sonus do
  describe ".available_features" do
    it "returns known public features" do
      expect(described_class.available_features).to include(:rms, :mfcc, :spectral_centroid, :mel_bands)
      expect(described_class.available_features).to include(:buffer, :complex_spectrum)
    end

    it "provides list_available_feature_extractors alias" do
      expect(described_class.list_available_feature_extractors).to eq(described_class.available_features)
    end
  end

  describe ".extract" do
    let(:signal) { [1.0, 1.0, 1.0, 1.0] }

    it "extracts a single feature" do
      result = described_class.extract(signal, :rms, buffer_size: 4)
      expect(result[:rms]).to eq(1.0)
    end

    it "extracts multiple features" do
      result = described_class.extract(signal, [:rms, :energy], buffer_size: 4)

      expect(result[:rms]).to eq(1.0)
      expect(result[:energy]).to eq(4.0)
    end

    it "supports previous_signal for spectral_flux" do
      current = [1.0, 0.5, -0.5, -1.0]
      previous = [0.0, 0.0, 0.0, 0.0]

      result = described_class.extract(
        current,
        :spectral_flux,
        buffer_size: 4,
        previous_signal: previous
      )

      expect(result[:spectral_flux]).to be > 0.0
    end

    it "supports Meyda-style option aliases" do
      result = described_class.extract(
        Array.new(8, 1.0),
        :mel_bands,
        buffer_size: 8,
        mel_bands: 10,
        chroma_bands: 6
      )

      expect(result[:mel_bands].length).to eq(10)
    end

    it "raises InvalidFeatureError for unknown features" do
      expect do
        described_class.extract(signal, [:unknown_feature], buffer_size: 4)
      end.to raise_error(Sonus::InvalidFeatureError)
    end

    it "raises InvalidSignalError for NaN" do
      expect do
        described_class.extract([0.0, Float::NAN], :rms)
      end.to raise_error(Sonus::InvalidSignalError)
    end

    it "raises InvalidSignalError for empty arrays" do
      expect do
        described_class.extract([], :rms)
      end.to raise_error(Sonus::InvalidSignalError)
    end
  end

  describe ".windowing" do
    it "delegates to DSP::Windowing" do
      signal = [1.0, 2.0, 3.0, 4.0]
      result = described_class.windowing(signal, :rect)
      expect(result).to eq(signal)
    end
  end
end
