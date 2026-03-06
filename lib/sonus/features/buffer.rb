# frozen_string_literal: true

module Sonus
  module Features
    class Buffer < Base
      feature :buffer, public_feature: false

      def self.extract(context)
        context.fetch(:buffer)
      end
    end
  end
end
