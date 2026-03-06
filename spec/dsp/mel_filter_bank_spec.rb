# frozen_string_literal: true

RSpec.describe Sonus::DSP::MelFilterBank do
  describe ".hz_to_mel and .mel_to_hz" do
    it "approximately round-trips frequencies" do
      hz = 440.0
      mel = described_class.hz_to_mel(hz)
      restored = described_class.mel_to_hz(mel)

      expect(restored).to be_within(1e-6).of(hz)
    end
  end

  describe ".create" do
    it "creates [num_filters, fft_size/2+1] filter bank" do
      bank = described_class.create(num_filters: 26, fft_size: 512, sample_rate: 44_100)

      expect(bank.length).to eq(26)
      expect(bank.first.length).to eq(257)
      expect(bank.map(&:sum).all? { |value| value.positive? }).to eq(true)
    end

    it "uses sample_rate/2 when freq_max is omitted" do
      default_bank = described_class.create(num_filters: 10, fft_size: 256, sample_rate: 16_000)
      explicit_bank = described_class.create(
        num_filters: 10,
        fft_size: 256,
        sample_rate: 16_000,
        freq_max: 8000
      )

      expect(default_bank).to eq(explicit_bank)
    end
  end
end
