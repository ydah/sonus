# Sonus

Sonus is a Ruby audio feature extraction library.
It provides time-domain, spectral, and perceptual features with a pure Ruby implementation and an optional FFTW backend.

## Highlights

- Ruby `>= 3.1`
- In-memory single-frame extraction with `Sonus.extract`
- Frame-based WAV analysis with `Sonus::Analyzer`
- WAV decoding with `Sonus::WAV::Reader`
- Pure Ruby FFT by default, optional FFTW acceleration when available

## Installation

Install the gem:

```bash
gem install sonus
```

Or add it to your Gemfile:

```ruby
gem "sonus"
```

### Optional FFTW acceleration

Sonus auto-detects FFTW when both the native FFTW library and the `ffi` gem are available.
Otherwise it falls back to the pure Ruby backend.

```bash
# macOS
brew install fftw
gem install ffi

# Debian / Ubuntu
sudo apt-get install libfftw3-dev
gem install ffi
```

If you use Bundler, add `gem "ffi"` to the same Gemfile as `gem "sonus"`.

You can inspect or force the backend at runtime:

```ruby
require "sonus"

Sonus::DSP::FFT.backend
# => :ruby or :fftw

Sonus::DSP::FFT.backend = :ruby
```

## Usage

Runnable scripts are available in `examples/`:

- `examples/extract_basic.rb`
- `examples/extract_spectral_flux.rb`
- `examples/analyze_wav.rb`
- `examples/read_wav.rb`

### `Sonus.extract`

Use `Sonus.extract` for a single analysis frame.

```ruby
require "sonus"

signal = Array.new(512) { |i| Math.sin((2.0 * Math::PI * 440.0 * i) / 44_100.0) }

features = Sonus.extract(
  signal,
  %i[rms spectral_centroid mfcc],
  buffer_size: 512,
  sample_rate: 44_100
)

puts features[:rms]
puts features[:spectral_centroid]
puts features[:mfcc].length
```

Important behavior:

- `signal` must be an `Array` or respond to `#to_a`
- signal values must be finite numeric values
- shorter frames are zero-padded to `buffer_size`
- longer input is truncated to the first `buffer_size` samples
- one feature or multiple features can be requested
- feature dependencies are resolved automatically

For features that depend on a previous frame, such as `:spectral_flux`, you can pass either `previous_signal` or `prev_amplitude_spectrum`:

```ruby
previous = Array.new(512, 0.0)
current = Array.new(512) { |i| Math.sin((2.0 * Math::PI * 440.0 * i) / 44_100.0) }

flux = Sonus.extract(
  current,
  :spectral_flux,
  buffer_size: 512,
  sample_rate: 44_100,
  previous_signal: previous
)

puts flux[:spectral_flux]
```

### `Sonus::Analyzer`

Use `Sonus::Analyzer` to analyze a WAV file frame by frame.

```ruby
analyzer = Sonus::Analyzer.new(
  buffer_size: 1024,
  hop_size: 512,
  sample_rate: 44_100,
  features: %i[rms spectral_flux mfcc]
)

analyzer.each_frame("audio.wav") do |frame_features|
  puts frame_features[:rms]
end
```

You can also collect the full result set at once:

```ruby
results = analyzer.analyze_file("audio.wav")
puts results.length
```

Important behavior:

- `sample_rate` must match the WAV file sample rate
- `hop_size` defaults to `buffer_size`
- overlapping analysis is supported by setting `hop_size < buffer_size`
- the last frame is zero-padded when needed
- `analyze(signal)` is available for single in-memory buffers

### `Sonus::WAV::Reader`

Use `Sonus::WAV::Reader` to inspect or decode WAV data.

```ruby
reader = Sonus::WAV::Reader.new("audio.wav")

puts reader.sample_rate
puts reader.channels
puts reader.bit_depth
puts reader.duration

samples = reader.frames
reader.close
```

It also accepts IO objects:

```ruby
File.open("audio.wav", "rb") do |io|
  reader = Sonus::WAV::Reader.new(io)
  puts reader.sample_rate
end
```

Supported WAV input:

- PCM: 8-bit, 16-bit, 24-bit, 32-bit
- IEEE float: 32-bit, 64-bit
- mono and multi-channel files

Current channel handling:

- `frames` returns normalized floats
- for multi-channel files, Sonus decodes the first channel of each frame
- `each_buffer(size)` yields zero-padded buffers

## Available Features

You can inspect the current public feature set at runtime:

```ruby
Sonus.available_features
# alias: Sonus.list_available_feature_extractors
```

Current public features:

### Time-domain and raw outputs

- `:buffer`
- `:rms`
- `:zcr`
- `:energy`
- `:complex_spectrum`
- `:amplitude_spectrum`
- `:power_spectrum`

### Spectral features

- `:spectral_centroid`
- `:spectral_flatness`
- `:spectral_flux`
- `:spectral_slope`
- `:spectral_rolloff`
- `:spectral_spread`
- `:spectral_skewness`
- `:spectral_kurtosis`
- `:spectral_crest`
- `:chroma`
- `:mel_bands`
- `:mfcc`

### Perceptual features

- `:loudness`
- `:perceptual_spread`
- `:perceptual_sharpness`

## Configuration

Default values:

- `buffer_size = 512`
- `sample_rate = 44_100`
- `windowing_function = :hanning`
- `number_of_mfcc_coefficients = 13`
- `number_of_mel_filters = 26`
- `number_of_chroma_bands = 12`
- `number_of_bark_bands = 24`

Supported windowing functions:

- `:rect`
- `:hann`
- `:hanning`
- `:hamming`
- `:blackman`
- `:sine`

The following aliases are also supported:

- `mel_bands:` for `number_of_mel_filters:`
- `chroma_bands:` for `number_of_chroma_bands:`

## Errors

Sonus raises domain-specific errors for common failure cases:

- `Sonus::InvalidSignalError`
- `Sonus::InvalidFeatureError`
- `Sonus::WAVFormatError`
- `Sonus::FFTBackendError`

## Development

Install dependencies:

```bash
bundle install
```

Run the test suite:

```bash
bundle exec rspec
bundle exec rake
```

`bundle exec rake` runs the default spec task.

Run benchmarks:

```bash
bundle exec ruby benchmark/extract_all_features.rb
```

## Contributing

Pull requests and issue reports are welcome.

## License

MIT License.
