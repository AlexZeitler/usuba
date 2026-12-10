# frozen_string_literal: true

require "erubi"

module Usuba
  # Renders the ERB template next to the slice file, escaping output by default.
  module Rendering
    def render(status: 200, **locals)
      [status, { "content-type" => "text/html; charset=utf-8" }, [evaluate(template_path, locals)]]
    end

    private

    def evaluate(path, locals)
      context = binding
      locals.each { |name, value| context.local_variable_set(name, value) }
      context.eval(Erubi::Engine.new(File.read(path), escape: true).src, path, 1)
    end

    def template_path
      file, = Object.const_source_location(self.class.name)
      file.sub(/\.rb\z/, ".html.erb")
    end
  end
end
