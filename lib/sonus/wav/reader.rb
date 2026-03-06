# frozen_string_literal: true

module Sonus
  module WAV
    class Reader
      attr_reader :format, :data_size

      def initialize(path_or_io)
        @io, @close_io = io_for(path_or_io)
        @format, @data_offset, @data_size = parse_header
        @frames = nil
      rescue StandardError
        close
        raise
      end

      def sample_rate
        @format.sample_rate
      end

      def channels
        @format.channels
      end

      def bit_depth
        @format.bit_depth
      end

      def duration
        return 0.0 if sample_rate.zero?

        frames.length / sample_rate.to_f
      end

      def frames
        return @frames if @frames

        @io.seek(@data_offset, IO::SEEK_SET)
        data = @io.read(@data_size)
        @frames = decode_frames(data)
      end

      def each_buffer(size)
        raise ArgumentError, "size must be positive" unless size.to_i.positive?

        return enum_for(:each_buffer, size) unless block_given?

        current = 0
        data = frames

        while current < data.length
          buffer = data.slice(current, size)
          if buffer.length < size
            buffer = buffer + Array.new(size - buffer.length, 0.0)
          end

          yield buffer
          current += size
        end
      end

      def close
        return unless @close_io

        @io.close unless @io.closed?
      end

      private

      def io_for(path_or_io)
        if path_or_io.respond_to?(:read) && path_or_io.respond_to?(:seek)
          [path_or_io, false]
        else
          [File.open(path_or_io, "rb"), true]
        end
      end

      def parse_header
        @io.seek(0, IO::SEEK_SET)

        riff = @io.read(4)
        _riff_size = read_uint32
        wave = @io.read(4)

        unless riff == "RIFF" && wave == "WAVE"
          raise Sonus::WAVFormatError, "Invalid WAV header"
        end

        format = nil
        data_offset = nil
        data_size = nil

        until @io.eof?
          chunk_id = @io.read(4)
          break unless chunk_id && chunk_id.length == 4

          chunk_size = read_uint32
          chunk_start = @io.pos

          case chunk_id
          when "fmt "
            format = parse_fmt_chunk(chunk_size)
          when "data"
            data_offset = @io.pos
            data_size = chunk_size
          else
            @io.seek(chunk_size, IO::SEEK_CUR)
          end

          @io.seek(chunk_start + chunk_size + (chunk_size % 2), IO::SEEK_SET)
        end

        unless format
          raise Sonus::WAVFormatError, "Missing fmt chunk"
        end

        unless data_offset && data_size
          raise Sonus::WAVFormatError, "Missing data chunk"
        end

        [format, data_offset, data_size]
      end

      def parse_fmt_chunk(chunk_size)
        raw = @io.read(chunk_size)
        if raw.nil? || raw.length < 16
          raise Sonus::WAVFormatError, "fmt chunk is too short"
        end

        audio_format, channels, sample_rate, byte_rate, block_align, bit_depth = raw.unpack("v v V V v v")

        unless [1, 3].include?(audio_format)
          raise Sonus::WAVFormatError, "Unsupported WAV audio format: #{audio_format}"
        end

        validate_bit_depth!(audio_format, bit_depth)

        Sonus::WAV::Format.new(
          audio_format: audio_format,
          channels: channels,
          sample_rate: sample_rate,
          byte_rate: byte_rate,
          block_align: block_align,
          bit_depth: bit_depth
        )
      end

      def validate_bit_depth!(audio_format, bit_depth)
        supported = if audio_format == 1
                      [8, 16, 24, 32]
                    else
                      [32, 64]
                    end

        return if supported.include?(bit_depth)

        raise Sonus::WAVFormatError, "Unsupported bit depth #{bit_depth} for audio format #{audio_format}"
      end

      def decode_frames(data)
        bytes_per_sample = @format.bit_depth / 8
        frame_size = bytes_per_sample * @format.channels
        frame_count = data.length / frame_size

        Array.new(frame_count) do |index|
          sample_offset = index * frame_size
          sample_bytes = data.byteslice(sample_offset, bytes_per_sample)
          decode_sample(sample_bytes)
        end
      end

      def decode_sample(bytes)
        case @format.audio_format
        when 1
          decode_pcm_sample(bytes)
        when 3
          decode_float_sample(bytes)
        else
          raise Sonus::WAVFormatError, "Unsupported audio format #{@format.audio_format}"
        end
      end

      def decode_pcm_sample(bytes)
        case @format.bit_depth
        when 8
          (bytes.unpack1("C") - 128) / 128.0
        when 16
          bytes.unpack1("s<") / 32_768.0
        when 24
          decode_int24(bytes) / 8_388_608.0
        when 32
          bytes.unpack1("l<") / 2_147_483_648.0
        else
          raise Sonus::WAVFormatError, "Unsupported PCM bit depth #{@format.bit_depth}"
        end
      end

      def decode_float_sample(bytes)
        case @format.bit_depth
        when 32
          bytes.unpack1("e")
        when 64
          bytes.unpack1("E")
        else
          raise Sonus::WAVFormatError, "Unsupported float bit depth #{@format.bit_depth}"
        end
      end

      def decode_int24(bytes)
        byte0, byte1, byte2 = bytes.unpack("C3")
        value = byte0 | (byte1 << 8) | (byte2 << 16)
        value -= 1 << 24 if (value & (1 << 23)) != 0
        value
      end

      def read_uint32
        bytes = @io.read(4)
        raise Sonus::WAVFormatError, "Unexpected EOF while reading chunk size" unless bytes && bytes.length == 4

        bytes.unpack1("V")
      end
    end
  end
end
