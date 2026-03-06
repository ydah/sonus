# frozen_string_literal: true

module Sonus
  module Features
    class Base
      class << self
        attr_reader :feature_key, :dependencies

        def feature(key, dependencies: [], public_feature: true)
          @feature_key = key.to_sym
          @dependencies = dependencies.map(&:to_sym)
          @public_feature = public_feature

          Sonus::Features.register(self)
        end

        def public_feature?
          @public_feature != false
        end

        def extract(_context)
          raise NotImplementedError, "Feature extract must be implemented"
        end
      end
    end
  end
end
