# frozen_string_literal: true

module Sonus
  class Error < StandardError; end
  class InvalidSignalError < Error; end
  class InvalidFeatureError < Error; end
  class WAVFormatError < Error; end
  class FFTBackendError < Error; end
end
