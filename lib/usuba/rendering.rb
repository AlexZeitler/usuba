# frozen_string_literal: true

require "erb"

module Usuba
  # Renders the ERB template that sits next to the slice file.
  module Rendering
    def render(**locals)
      html = ERB.new(File.read(template_path)).result_with_hash(locals)
      [200, { "content-type" => "text/html" }, [html]]
    end

    private

    def template_path
      file, = Object.const_source_location(self.class.name)
      file.sub(/\.rb\z/, ".html.erb")
    end
  end
end
