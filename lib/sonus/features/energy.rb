# frozen_string_literal: true

module Sonus
  module Features
    class Energy < Base
      feature :energy, dependencies: [:buffer]

      def self.extract(context)
        context[:cache].fetch(:buffer).sum { |sample| sample * sample }
      end
    end
  end
end
