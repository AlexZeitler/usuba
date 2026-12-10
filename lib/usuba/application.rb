# frozen_string_literal: true

module Usuba
  # Builds a Usuba app from its root directory by convention.
  class Application
    def initialize(root:)
      @root = root
    end

    def build(**dependencies)
      load_translations
      App.new(slices: File.join(@root, "contexts"), **dependencies)
    end

    private

    def load_translations
      I18n.load_path |= Dir[File.join(@root, "config", "locales", "*.yml")]
    end
  end
end
