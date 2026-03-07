# frozen_string_literal: true

require_relative "lib/sonus/version"

Gem::Specification.new do |spec|
  spec.name = "sonus"
  spec.version = Sonus::VERSION
  spec.authors = ["Yudai Takada"]
  spec.email = ["t.yudai92@gmail.com"]

  spec.summary = "Audio feature extraction library for Ruby"
  spec.description = "Sonus extracts time-domain, spectral, and perceptual audio features in pure Ruby with optional FFTW acceleration."
  spec.homepage = "https://github.com/ydah/sonus"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/ydah/sonus/tree/main"
  spec.metadata["changelog_uri"] = "https://github.com/ydah/sonus/blob/main/CHANGELOG.md"

  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |path|
      (path == gemspec) ||
        path.start_with?(*%w[bin/ Gemfile .gitignore .rspec spec/ .github/])
    end
  end

  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |path| File.basename(path) }
  spec.require_paths = ["lib"]

  spec.add_dependency "fftw3-ruby", "~> 0.1.0"

  spec.add_development_dependency "benchmark-ips", "~> 2.12"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "yard", "~> 0.9"
end
