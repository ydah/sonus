# frozen_string_literal: true

RSpec.describe Sonus::DSP::FFTBackend::FFTW do
  before do
    described_class.reset!
  end

  after do
    described_class.reset!
  end

  describe ".available?" do
    it "returns true when fftw3-ruby exposes double precision FFTW" do
      stub_const("FFTW3", Module.new)
      allow(FFTW3).to receive(:double_available?).and_return(true)

      expect(described_class.available?).to be(true)
    end

    it "returns false when fftw3-ruby cannot use double precision FFTW" do
      stub_const("FFTW3", Module.new)
      allow(FFTW3).to receive(:double_available?).and_return(false)

      expect(described_class.available?).to be(false)
    end
  end

  describe ".fft" do
    let(:input_buffer) { double("FFTW3::AlignedMemory", write: nil, free!: nil) }
    let(:output_buffer) { double("FFTW3::AlignedMemory", read: half_spectrum, free!: nil) }
    let(:plan) { double("FFTW3::Plan", execute: nil, destroy!: nil) }
    let(:half_spectrum) do
      [
        Complex(15.0, 0.0),
        Complex(-2.0, 1.5),
        Complex(0.5, 0.0),
        Complex(3.0, -4.0),
        Complex(1.0, 0.0)
      ]
    end

    before do
      stub_const("FFTW3", Module.new)
      stub_const("FFTW3::AlignedMemory", Class.new)
      stub_const("FFTW3::Plan", Class.new)

      allow(FFTW3).to receive(:double_available?).and_return(true)
      allow(FFTW3::AlignedMemory).to receive(:new).with(8, type: :real, precision: :double).and_return(input_buffer)
      allow(FFTW3::AlignedMemory).to receive(:new).with(5, type: :complex, precision: :double).and_return(output_buffer)
      allow(FFTW3::Plan).to receive(:dft_r2c_1d).with(
        8,
        input_buffer,
        output_buffer,
        flags: [:estimate],
        precision: :double
      ).and_return(plan)
    end

    it "pads input, executes the plan, and expands the mirrored spectrum" do
      spectrum = described_class.fft([1.0, 2.0, 3.0, 4.0, 5.0])

      expect(input_buffer).to have_received(:write).with([1.0, 2.0, 3.0, 4.0, 5.0, 0.0, 0.0, 0.0])
      expect(plan).to have_received(:execute).once
      expect(spectrum).to eq([
        Complex(15.0, 0.0),
        Complex(-2.0, 1.5),
        Complex(0.5, 0.0),
        Complex(3.0, -4.0),
        Complex(1.0, 0.0),
        Complex(3.0, 4.0),
        Complex(0.5, 0.0),
        Complex(-2.0, -1.5)
      ])
    end

    it "reuses cached buffers and plans for matching sizes" do
      2.times { described_class.fft([1.0, 2.0, 3.0, 4.0, 5.0]) }

      expect(FFTW3::AlignedMemory).to have_received(:new).with(8, type: :real, precision: :double).once
      expect(FFTW3::AlignedMemory).to have_received(:new).with(5, type: :complex, precision: :double).once
      expect(FFTW3::Plan).to have_received(:dft_r2c_1d).once
      expect(plan).to have_received(:execute).twice
    end

    it "releases cached plan resources on reset" do
      described_class.fft([1.0, 2.0, 3.0, 4.0, 5.0])

      described_class.reset!

      expect(plan).to have_received(:destroy!).once
      expect(input_buffer).to have_received(:free!).once
      expect(output_buffer).to have_received(:free!).once
    end

    it "raises when the FFTW backend is unavailable" do
      allow(FFTW3).to receive(:double_available?).and_return(false)

      expect { described_class.fft([1.0]) }
        .to raise_error(Sonus::FFTBackendError, "FFTW backend is not available")
    end
  end
end
