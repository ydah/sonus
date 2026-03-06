# frozen_string_literal: true

module Sonus
  module WAV
    Format = Struct.new(
      :audio_format,
      :channels,
      :sample_rate,
      :byte_rate,
      :block_align,
      :bit_depth,
      keyword_init: true
    )
  end
end
