# frozen_string_literal: true

RSpec.describe Sonus::Analyzer do
  def fixture_path(name)
    File.expand_path("fixtures/#{name}", __dir__)
  end

  let(:file_path) { fixture_path("sine_440hz_16bit.wav") }

  describe "#analyze_file and #each_frame" do
    it "returns frame features for the whole file" do
      analyzer = described_class.new(
        buffer_size: 1024,
        hop_size: 512,
        sample_rate: 44_100,
        features: %i[rms spectral_centroid mfcc]
      )

      results = analyzer.analyze_file(file_path)

      expected_frames = ((44_100 - 1024).fdiv(512).ceil + 1)
      expect(results.length).to eq(expected_frames)
      expect(results.first.keys).to contain_exactly(:rms, :spectral_centroid, :mfcc)
    end

    it "matches each_frame output with analyze_file" do
      analyzer = described_class.new(
        buffer_size: 1024,
        hop_size: 512,
        sample_rate: 44_100,
        features: %i[rms spectral_flux]
      )

      all = analyzer.analyze_file(file_path)

      streamed = []
      analyzer.each_frame(file_path) { |frame| streamed << frame }

      expect(streamed).to eq(all)
    end

    it "supports overlapping analysis" do
      analyzer = described_class.new(
        buffer_size: 1024,
        hop_size: 256,
        sample_rate: 44_100,
        features: [:rms]
      )

      results = analyzer.analyze_file(file_path)
      expected_frames = ((44_100 - 1024).fdiv(256).ceil + 1)

      expect(results.length).to eq(expected_frames)
    end

    it "raises when analyzer sample_rate differs from WAV sample_rate" do
      analyzer = described_class.new(
        buffer_size: 1024,
        hop_size: 512,
        sample_rate: 48_000,
        features: [:rms]
      )

      expect do
        analyzer.analyze_file(file_path)
      end.to raise_error(ArgumentError)
    end
  end

  describe "#analyze" do
    it "analyzes a single in-memory buffer" do
      analyzer = described_class.new(
        buffer_size: 8,
        sample_rate: 44_100,
        features: %i[rms energy mel_bands],
        mel_bands: 8,
        chroma_bands: 6,
        number_of_bark_bands: 12
      )
      signal = [1.0] * 8

      result = analyzer.analyze(signal)

      expect(result[:rms]).to eq(1.0)
      expect(result[:energy]).to eq(8.0)
      expect(result[:mel_bands].length).to eq(8)
    end
  end
end
