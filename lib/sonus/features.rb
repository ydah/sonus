# frozen_string_literal: true

module Sonus
  module Features
    @registry = {}

    class << self
      attr_reader :registry

      def register(klass)
        key = klass.feature_key
        return if key.nil?

        @registry[key] = klass
      end

      def public_feature_keys
        @registry.each_with_object([]) do |(key, klass), features|
          features << key if klass.public_feature?
        end.sort
      end

      def compute(feature_keys, context, return_cache: false)
        requested = normalize_feature_keys(feature_keys)
        order = resolve_order(requested)

        cache = {}
        order.each do |key|
          cache[key] = @registry.fetch(key).extract(context.merge(cache: cache))
        end

        result = requested.each_with_object({}) { |key, hash| hash[key] = cache[key] }
        return [result, cache] if return_cache

        result
      end

      def resolve_order(feature_keys)
        state = {}
        order = []

        feature_keys.each do |key|
          dfs_visit(key, state, order)
        end

        order
      end

      private

      def normalize_feature_keys(feature_keys)
        feature_keys.map do |feature_key|
          normalized = feature_key.to_sym
          next normalized if @registry.key?(normalized)

          raise Sonus::InvalidFeatureError, "Unsupported feature: #{feature_key}"
        end
      end

      def dfs_visit(feature_key, state, order)
        case state[feature_key]
        when :done
          return
        when :visiting
          raise Sonus::InvalidFeatureError, "Circular dependency detected at #{feature_key}"
        end

        state[feature_key] = :visiting

        klass = @registry[feature_key]
        unless klass
          raise Sonus::InvalidFeatureError, "Unsupported feature: #{feature_key}"
        end

        klass.dependencies.each do |dependency|
          dfs_visit(dependency, state, order)
        end

        state[feature_key] = :done
        order << feature_key
      end
    end
  end
end

require_relative "features/base"
require_relative "features/buffer"
require_relative "features/windowed_signal"
require_relative "features/complex_spectrum"
require_relative "features/rms"
require_relative "features/zcr"
require_relative "features/energy"
require_relative "features/amplitude_spectrum"
require_relative "features/power_spectrum"
require_relative "features/spectral_centroid"
require_relative "features/spectral_flatness"
require_relative "features/spectral_flux"
require_relative "features/spectral_slope"
require_relative "features/spectral_rolloff"
require_relative "features/spectral_spread"
require_relative "features/spectral_skewness"
require_relative "features/spectral_kurtosis"
require_relative "features/spectral_crest"
require_relative "features/chroma"
require_relative "features/loudness"
require_relative "features/perceptual_spread"
require_relative "features/perceptual_sharpness"
require_relative "features/mfcc"
require_relative "features/mel_bands"
