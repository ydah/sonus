# frozen_string_literal: true

require_relative "sonus/version"
require_relative "sonus/error"
require_relative "sonus/dsp/windowing"
require_relative "sonus/dsp/fft_backend/ruby"
require_relative "sonus/dsp/fft_backend/fftw"
require_relative "sonus/dsp/fft"
require_relative "sonus/dsp/mel_filter_bank"
require_relative "sonus/wav/format"
require_relative "sonus/wav/reader"
require_relative "sonus/features"
require_relative "sonus/analyzer"

module Sonus
  DEFAULT_BUFFER_SIZE = 512
  DEFAULT_SAMPLE_RATE = 44_100
  DEFAULT_WINDOWING_FUNCTION = :hanning
  DEFAULT_MFCC_COEFFICIENTS = 13
  DEFAULT_MEL_FILTERS = 26
  DEFAULT_CHROMA_BANDS = 12
  DEFAULT_BARK_BANDS = 24

  class << self
    def extract(
      signal,
      features,
      buffer_size: DEFAULT_BUFFER_SIZE,
      sample_rate: DEFAULT_SAMPLE_RATE,
      windowing_function: DEFAULT_WINDOWING_FUNCTION,
      number_of_mfcc_coefficients: DEFAULT_MFCC_COEFFICIENTS,
      number_of_mel_filters: DEFAULT_MEL_FILTERS,
      mel_bands: nil,
      number_of_chroma_bands: DEFAULT_CHROMA_BANDS,
      chroma_bands: nil,
      number_of_bark_bands: DEFAULT_BARK_BANDS,
      previous_signal: nil,
      prev_amplitude_spectrum: nil
    )
      result, = extract_with_cache(
        signal,
        features,
        buffer_size: buffer_size,
        sample_rate: sample_rate,
        windowing_function: windowing_function,
        number_of_mfcc_coefficients: number_of_mfcc_coefficients,
        number_of_mel_filters: number_of_mel_filters,
        mel_bands: mel_bands,
        number_of_chroma_bands: number_of_chroma_bands,
        chroma_bands: chroma_bands,
        number_of_bark_bands: number_of_bark_bands,
        previous_signal: previous_signal,
        prev_amplitude_spectrum: prev_amplitude_spectrum
      )
      result
    end

    def extract_with_cache(
      signal,
      features,
      buffer_size: DEFAULT_BUFFER_SIZE,
      sample_rate: DEFAULT_SAMPLE_RATE,
      windowing_function: DEFAULT_WINDOWING_FUNCTION,
      number_of_mfcc_coefficients: DEFAULT_MFCC_COEFFICIENTS,
      number_of_mel_filters: DEFAULT_MEL_FILTERS,
      mel_bands: nil,
      number_of_chroma_bands: DEFAULT_CHROMA_BANDS,
      chroma_bands: nil,
      number_of_bark_bands: DEFAULT_BARK_BANDS,
      previous_signal: nil,
      prev_amplitude_spectrum: nil
    )
      normalized_features = normalize_features(features)
      normalized_buffer_size = Integer(buffer_size)
      normalized_sample_rate = Float(sample_rate)
      normalized_mel_filters = normalize_or_default(mel_bands, number_of_mel_filters)
      normalized_chroma_bands = normalize_or_default(chroma_bands, number_of_chroma_bands)

      validate_options!(
        buffer_size: normalized_buffer_size,
        sample_rate: normalized_sample_rate,
        number_of_mfcc_coefficients: number_of_mfcc_coefficients,
        number_of_mel_filters: normalized_mel_filters,
        number_of_chroma_bands: normalized_chroma_bands,
        number_of_bark_bands: number_of_bark_bands
      )

      validated_signal = validate_signal!(signal)
      frame = normalize_signal_to_frame(validated_signal, normalized_buffer_size)
      normalized_previous_signal = normalize_previous_signal(previous_signal, normalized_buffer_size)
      previous_amplitude = resolve_previous_amplitude_spectrum(
        prev_amplitude_spectrum: prev_amplitude_spectrum,
        previous_signal: normalized_previous_signal,
        windowing_function: windowing_function
      )

      context = {
        buffer: frame,
        buffer_size: normalized_buffer_size,
        sample_rate: normalized_sample_rate,
        windowing_function: windowing_function.to_sym,
        number_of_mfcc_coefficients: Integer(number_of_mfcc_coefficients),
        number_of_mel_filters: Integer(normalized_mel_filters),
        number_of_chroma_bands: Integer(normalized_chroma_bands),
        number_of_bark_bands: Integer(number_of_bark_bands),
        previous_signal: normalized_previous_signal,
        prev_amplitude_spectrum: previous_amplitude
      }

      Features.compute(normalized_features, context, return_cache: true)
    end

    def available_features
      Features.public_feature_keys
    end

    def list_available_feature_extractors
      available_features
    end

    def windowing(signal, function_name)
      DSP::Windowing.apply(validate_signal!(signal), function_name)
    end

    private

    def validate_options!(
      buffer_size:,
      sample_rate:,
      number_of_mfcc_coefficients:,
      number_of_mel_filters:,
      number_of_chroma_bands:,
      number_of_bark_bands:
    )
      raise ArgumentError, "buffer_size must be positive" unless buffer_size.positive?
      raise ArgumentError, "sample_rate must be positive" unless sample_rate.positive?
      raise ArgumentError, "number_of_mfcc_coefficients must be positive" unless Integer(number_of_mfcc_coefficients).positive?
      raise ArgumentError, "number_of_mel_filters must be positive" unless Integer(number_of_mel_filters).positive?
      raise ArgumentError, "number_of_chroma_bands must be positive" unless Integer(number_of_chroma_bands).positive?
      raise ArgumentError, "number_of_bark_bands must be positive" unless Integer(number_of_bark_bands).positive?
    end

    def normalize_features(features)
      feature_list = Array(features)
      raise InvalidFeatureError, "At least one feature must be provided" if feature_list.empty?

      feature_list.map do |feature|
        feature.to_sym
      rescue NoMethodError
        raise InvalidFeatureError, "Feature names must be symbols or strings"
      end.uniq
    end

    def validate_signal!(signal)
      unless signal.is_a?(Array) || signal.respond_to?(:to_a)
        raise InvalidSignalError, "Signal must be an Array of Numeric values"
      end

      signal_values = signal.to_a

      if signal_values.empty?
        raise InvalidSignalError, "Signal cannot be empty"
      end

      signal_values.each do |value|
        unless value.is_a?(Numeric)
          raise InvalidSignalError, "Signal contains a non-numeric value"
        end

        next if value.finite?

        raise InvalidSignalError, "Signal contains NaN or Infinity"
      end

      signal_values.map(&:to_f)
    end

    def normalize_signal_to_frame(signal, buffer_size)
      frame = signal.first(buffer_size)
      return frame if frame.length == buffer_size

      frame + Array.new(buffer_size - frame.length, 0.0)
    end

    def normalize_previous_signal(signal, buffer_size)
      return nil if signal.nil?

      normalized = validate_signal!(signal)
      normalize_signal_to_frame(normalized, buffer_size)
    end

    def resolve_previous_amplitude_spectrum(prev_amplitude_spectrum:, previous_signal:, windowing_function:)
      return prev_amplitude_spectrum.map(&:to_f) if prev_amplitude_spectrum
      return nil unless previous_signal

      windowed = DSP::Windowing.apply(previous_signal, windowing_function)
      DSP::FFT.amplitude_spectrum(windowed)
    end

    def normalize_or_default(alias_value, default_value)
      alias_value.nil? ? default_value : alias_value
    end
  end
end
