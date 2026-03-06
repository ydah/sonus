# frozen_string_literal: true

module Sonus
  module Features
    class WindowedSignal < Base
      feature :windowed_signal, dependencies: [:buffer], public_feature: false

      def self.extract(context)
        Sonus::DSP::Windowing.apply(
          context[:cache].fetch(:buffer),
          context.fetch(:windowing_function)
        )
      end
    end
  end
end
