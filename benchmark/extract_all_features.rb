# frozen_string_literal: true

require "bundler/setup"
require "benchmark/ips"
require "sonus"

sample_rate = 44_100
buffer = Array.new(1024) { |i| Math.sin((2.0 * Math::PI * 440.0 * i) / sample_rate) }
features = Sonus.available_features

Benchmark.ips do |x|
  x.report("extract_all_features") do
    Sonus.extract(buffer, features, buffer_size: 1024, sample_rate: sample_rate)
  end

  x.compare!
end
