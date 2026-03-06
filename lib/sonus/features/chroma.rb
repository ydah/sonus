# frozen_string_literal: true

module Sonus
  module Features
    class Chroma < Base
      feature :chroma, dependencies: [:amplitude_spectrum]

      def self.extract(context)
        amplitudes = context[:cache].fetch(:amplitude_spectrum)
        chroma_bands = Integer(context.fetch(:number_of_chroma_bands, 12))
        return Array.new(chroma_bands, 0.0) if amplitudes.empty?

        fft_size = [(amplitudes.length - 1) * 2, 1].max
        sample_rate = context.fetch(:sample_rate).to_f

        chroma = Array.new(chroma_bands, 0.0)

        amplitudes.each_with_index do |amplitude, index|
          frequency = (index * sample_rate) / fft_size
          next if frequency <= 0.0

          midi_note = 69.0 + (12.0 * Math.log2(frequency / 440.0))
          base_chroma = midi_note.round % 12
          band_index = ((base_chroma / 12.0) * chroma_bands).floor % chroma_bands
          chroma[band_index] += amplitude
        end

        total = chroma.sum
        return chroma if total.zero?

        chroma.map { |value| value / total }
      end
    end
  end
end
