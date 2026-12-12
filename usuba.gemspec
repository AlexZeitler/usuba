# frozen_string_literal: true

require_relative "lib/usuba/version"

Gem::Specification.new do |spec|
  spec.name = "usuba"
  spec.version = Usuba::VERSION
  spec.authors = ["Alexander Zeitler"]
  spec.email = ["alexander.zeitler@pdmlab.com"]

  spec.summary = "Vertical slice web framework built on Rails components and Rails Event Store"
  spec.homepage = "https://github.com/usuba-rb/usuba"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.4.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["rubygems_mfa_required"] = "true"
  spec.add_dependency "activerecord", "~> 8.0"
  spec.add_dependency "ruby_event_store-active_record", "~> 3.3"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[assets/ bin/ examples/ Gemfile .gitignore test/ .github/ .rubocop.yml])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "activesupport", "~> 8.0"
  spec.add_dependency "dry-struct", "~> 1.8"
  spec.add_dependency "erubi", "~> 1.12"
  spec.add_dependency "rack", "~> 3.0"
  spec.add_dependency "rack-protection", "~> 4.2"
  spec.add_dependency "rack-session", "~> 2.1"
  spec.add_dependency "ruby_event_store", "~> 3.3"
  spec.add_dependency "ruby_event_store-browser", "~> 3.3"
  spec.add_dependency "warden", "~> 1.2"
  spec.add_dependency "zeitwerk", "~> 2.6"

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
end
