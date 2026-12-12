# frozen_string_literal: true

require "i18n"
require "rack"

require_relative "usuba/version"
require_relative "usuba/types"
require_relative "usuba/event"
require_relative "usuba/command"
require_relative "usuba/rendering"
require_relative "usuba/endpoint"
require_relative "usuba/app"
require_relative "usuba/application"
require_relative "usuba/authentication"

# Vertical slice web framework built on Rails components and Rails Event Store.
module Usuba
  class Error < StandardError; end
  class DuplicateRouteError < Error; end
  class MissingDependencyError < Error; end
  class NoActionsError < Error; end

  def self.application(root:, **dependencies)
    Application.new(root:).build(**dependencies)
  end
end

I18n.load_path += Dir[File.expand_path("usuba/locales/*.yml", __dir__)]
