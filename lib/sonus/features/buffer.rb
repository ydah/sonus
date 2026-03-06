# frozen_string_literal: true

module Sonus
  module Features
    class Buffer < Base
      feature :buffer

      def self.extract(context)
        context.fetch(:buffer)
      end
    end
  end
end
