# frozen_string_literal: true

require "zeitwerk"

module Usuba
  # Loads slices from a directory with Zeitwerk, once per directory.
  module SliceLoader
    PARTS = %i[Endpoint Projection Processor].freeze

    @slices = {}

    def self.load(dir)
      @slices[dir] ||= discover(dir)
    end

    def self.discover(dir)
      found = []
      loader = build_loader(dir)
      loader.on_load do |_cpath, value, _abspath|
        found << value if slice?(value)
      end
      loader.setup
      loader.eager_load
      found
    end

    def self.slice?(value)
      value.is_a?(Module) && PARTS.any? { |part| value.const_defined?(part, false) }
    end

    def self.build_loader(dir)
      Zeitwerk::Loader.new.tap do |loader|
        loader.push_dir(dir)
        loader.ignore("#{dir}/**/*_test.rb", "#{dir}/**/migrate")
        loader.collapse("#{dir}/*/features")
        loader.collapse("#{dir}/*/features/*")
      end
    end
    private_class_method :discover, :slice?, :build_loader
  end
end
