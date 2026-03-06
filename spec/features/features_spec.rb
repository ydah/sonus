# frozen_string_literal: true

RSpec.describe "Sonus features" do
  let(:sample_rate) { 44_100 }
  let(:size) { 512 }
  let(:sine_440) do
    Array.new(size) { |i| Math.sin((2.0 * Math::PI * 440.0 * i) / sample_rate) }
  end

  it "finds centroid near 440Hz for a sine wave" do
    result = Sonus.extract(sine_440, :spectral_centroid, buffer_size: size, sample_rate: sample_rate)
    expect(result[:spectral_centroid]).to be_within(80.0).of(440.0)
  end

  it "has low flux for the same frame" do
    first = Sonus.extract(sine_440, :amplitude_spectrum, buffer_size: size, sample_rate: sample_rate)

    second = Sonus.extract(
      sine_440,
      :spectral_flux,
      buffer_size: size,
      sample_rate: sample_rate,
      prev_amplitude_spectrum: first[:amplitude_spectrum]
    )

    expect(second[:spectral_flux]).to be_within(1e-8).of(0.0)
  end

  it "computes loudness with 24 bark bands" do
    result = Sonus.extract(sine_440, :loudness, buffer_size: size, sample_rate: sample_rate)
    loudness = result[:loudness]

    expect(loudness[:specific].length).to eq(24)
    expect(loudness[:total]).to be_within(1e-9).of(loudness[:specific].sum)
  end

  it "supports configurable bark bands" do
    result = Sonus.extract(
      sine_440,
      :loudness,
      buffer_size: size,
      sample_rate: sample_rate,
      number_of_bark_bands: 12
    )

    expect(result[:loudness][:specific].length).to eq(12)
  end

  it "returns requested number of MFCC coefficients" do
    result = Sonus.extract(
      sine_440,
      :mfcc,
      buffer_size: size,
      sample_rate: sample_rate,
      number_of_mfcc_coefficients: 20
    )

    expect(result[:mfcc].length).to eq(20)
  end

  it "returns mel bands" do
    result = Sonus.extract(sine_440, :mel_bands, buffer_size: size, sample_rate: sample_rate)
    expect(result[:mel_bands].length).to eq(Sonus::DEFAULT_MEL_FILTERS)
  end

  it "returns raw buffer and complex spectrum" do
    result = Sonus.extract(sine_440, %i[buffer complex_spectrum], buffer_size: size, sample_rate: sample_rate)
    expect(result[:buffer].length).to eq(size)
    expect(result[:complex_spectrum].length).to eq(size)
    expect(result[:complex_spectrum].first).to be_a(Complex)
  end

  it "normalizes chroma" do
    result = Sonus.extract(sine_440, :chroma, buffer_size: size, sample_rate: sample_rate)
    chroma = result[:chroma]

    expect(chroma.length).to eq(12)
    expect(chroma.sum).to be_within(1e-8).of(1.0)
  end
end
