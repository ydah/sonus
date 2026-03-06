# Sonus

Sonus is a Ruby audio feature extraction library inspired by Meyda.
It provides time-domain, spectral, and perceptual features with a pure Ruby implementation and an optional FFTW backend.

## Installation

```bash
gem install sonus
```

Or add it to your Gemfile:

```ruby
gem "sonus"
```

## Optional FFTW acceleration

Install FFTW and `ffi` if you want native acceleration.

```bash
# macOS
brew install fftw
bundle add ffi

# Debian / Ubuntu
sudo apt-get install libfftw3-dev
bundle add ffi
```

Sonus automatically falls back to pure Ruby FFT when FFTW is unavailable.

## Quick start

### Single-frame extraction

```ruby
require "sonus"

signal = Array.new(512) { |i| Math.sin((2.0 * Math::PI * 440.0 * i) / 44_100.0) }

features = Sonus.extract(signal, [:rms, :spectral_centroid, :mfcc])
# => { rms: 0.70..., spectral_centroid: 4xx.x, mfcc: [...] }
```

### Analyze WAV file frame by frame

```ruby
analyzer = Sonus::Analyzer.new(
  buffer_size: 1024,
  hop_size: 512,
  sample_rate: 44_100,
  features: [:rms, :spectral_flux, :mfcc]
)

analyzer.each_frame("audio.wav") do |frame_features|
  puts frame_features[:rms]
end
```

### Read WAV samples directly

```ruby
reader = Sonus::WAV::Reader.new("audio.wav")
puts reader.sample_rate
puts reader.duration
samples = reader.frames
reader.close
```

## Available features

- `:rms`
- `:zcr`
- `:energy`
- `:buffer`
- `:complex_spectrum`
- `:amplitude_spectrum`
- `:power_spectrum`
- `:mel_bands`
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
- `:loudness`
- `:perceptual_spread`
- `:perceptual_sharpness`
- `:mfcc`

## Development

```bash
bundle install
bundle exec rspec
bundle exec rake
```

Benchmarks:

```bash
bundle exec ruby benchmark/extract_all_features.rb
```

## Meyda compatibility

Sonus follows Meyda-style defaults:

- `buffer_size = 512`
- `sample_rate = 44_100`
- `windowing_function = :hanning`
- `number_of_mel_filters = 26` (`mel_bands:` alias available)
- `number_of_chroma_bands = 12` (`chroma_bands:` alias available)
- `number_of_bark_bands = 24`

## Contributing

Pull requests and issue reports are welcome.

## License

MIT License.
