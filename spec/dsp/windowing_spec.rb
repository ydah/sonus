# frozen_string_literal: true

RSpec.describe Sonus::DSP::Windowing do
  describe ".apply" do
    let(:signal) { [1.0, 1.0, 1.0, 1.0, 1.0] }

    it "keeps rectangular window unchanged" do
      expect(described_class.apply(signal, :rect)).to eq(signal)
    end

    it "returns symmetric coefficients for hanning" do
      windowed = described_class.apply(signal, :hanning)
      expect(windowed.first).to be_within(1e-12).of(windowed.last)
      expect(windowed[1]).to be_within(1e-12).of(windowed[-2])
    end

    it "raises on unknown window function" do
      expect do
        described_class.apply(signal, :unknown)
      end.to raise_error(ArgumentError)
    end
  end
end
