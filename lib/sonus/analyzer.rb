# frozen_string_literal: true

module Sonus
  class Analyzer
    attr_reader :buffer_size, :sample_rate, :features, :hop_size, :windowing_function

    def initialize(
      buffer_size: Sonus::DEFAULT_BUFFER_SIZE,
      sample_rate: Sonus::DEFAULT_SAMPLE_RATE,
      features: [:rms],
      hop_size: nil,
      windowing_function: Sonus::DEFAULT_WINDOWING_FUNCTION,
      number_of_mfcc_coefficients: Sonus::DEFAULT_MFCC_COEFFICIENTS,
      number_of_mel_filters: Sonus::DEFAULT_MEL_FILTERS,
      mel_bands: nil,
      number_of_chroma_bands: Sonus::DEFAULT_CHROMA_BANDS,
      chroma_bands: nil,
      number_of_bark_bands: Sonus::DEFAULT_BARK_BANDS
    )
      @buffer_size = Integer(buffer_size)
      @sample_rate = Float(sample_rate)
      @features = Array(features).map(&:to_sym)
      @hop_size = hop_size ? Integer(hop_size) : @buffer_size
      @windowing_function = windowing_function.to_sym
      @number_of_mfcc_coefficients = Integer(number_of_mfcc_coefficients)
      @number_of_mel_filters = Integer(mel_bands || number_of_mel_filters)
      @number_of_chroma_bands = Integer(chroma_bands || number_of_chroma_bands)
      @number_of_bark_bands = Integer(number_of_bark_bands)
      @prev_amplitude_spectrum = nil

      raise ArgumentError, "buffer_size must be positive" unless @buffer_size.positive?
      raise ArgumentError, "hop_size must be positive" unless @hop_size.positive?

      preload_mel_filter_bank
    end

    def analyze(buffer)
      result, cache = Sonus.extract_with_cache(
        buffer,
        @features,
        buffer_size: @buffer_size,
        sample_rate: @sample_rate,
        windowing_function: @windowing_function,
        number_of_mfcc_coefficients: @number_of_mfcc_coefficients,
        number_of_mel_filters: @number_of_mel_filters,
        number_of_chroma_bands: @number_of_chroma_bands,
        number_of_bark_bands: @number_of_bark_bands,
        prev_amplitude_spectrum: @prev_amplitude_spectrum
      )

      @prev_amplitude_spectrum = cache[:amplitude_spectrum] if cache.key?(:amplitude_spectrum)
      result
    end

    def analyze_file(path)
      frames = []
      each_frame(path) { |features| frames << features }
      frames
    end

    def each_frame(path)
      return enum_for(:each_frame, path) unless block_given?

      reader = Sonus::WAV::Reader.new(path)
      begin
        @prev_amplitude_spectrum = nil
        validate_reader_sample_rate!(reader)
        signal = reader.frames
        each_signal_frame(signal) { |buffer| yield analyze(buffer) }
      ensure
        reader.close
      end

      nil
    end

    private

    def each_signal_frame(signal)
      total_samples = signal.length
      frame_count = if total_samples <= @buffer_size
                      1
                    else
                      ((total_samples - @buffer_size).fdiv(@hop_size).ceil) + 1
                    end

      frame_count.times do |frame_index|
        start_index = frame_index * @hop_size
        frame = signal.slice(start_index, @buffer_size) || []
        frame += Array.new(@buffer_size - frame.length, 0.0) if frame.length < @buffer_size
        yield frame
      end
    end

    def validate_reader_sample_rate!(reader)
      return if reader.sample_rate.to_f == @sample_rate

      raise ArgumentError, "Analyzer sample_rate (#{@sample_rate}) does not match WAV sample_rate (#{reader.sample_rate})"
    end

    def preload_mel_filter_bank
      Sonus::DSP::MelFilterBank.create(
        num_filters: @number_of_mel_filters,
        fft_size: @buffer_size,
        sample_rate: @sample_rate
      )
    end
  end
end
