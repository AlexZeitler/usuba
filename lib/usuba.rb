# frozen_string_literal: true

require "i18n"
require "rack"

require_relative "usuba/version"
require_relative "usuba/types"
require_relative "usuba/event"
require_relative "usuba/command"
require_relative "usuba/rendering"
require_relative "usuba/app"

module Usuba
  class Error < StandardError; end
  class DuplicateRouteError < Error; end
  class MissingDependencyError < Error; end
end

I18n.load_path += Dir[File.expand_path("usuba/locales/*.yml", __dir__)]
