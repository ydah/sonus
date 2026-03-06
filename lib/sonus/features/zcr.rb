# frozen_string_literal: true

module Sonus
  module Features
    class ZCR < Base
      feature :zcr, dependencies: [:buffer]

      def self.extract(context)
        buffer = context[:cache].fetch(:buffer)

        buffer.each_cons(2).count do |left, right|
          (left >= 0.0 && right < 0.0) || (left < 0.0 && right >= 0.0)
        end
      end
    end
  end
end
