# frozen_string_literal: true

require "rack/protection"

module Usuba
  # Resolves the keyword dependencies that actions, projections and processors declare.
  class Injector
    REQUEST_SCOPED = %i[principal authentication csrf_token].freeze

    def initialize(dependencies)
      @dependencies = dependencies
    end

    def for_handler(action)
      bind(action, keyword_names(action, :keyreq))
    end

    def for_request(action)
      scoped = keyword_names(action, :key, :keyreq) & REQUEST_SCOPED
      required = keyword_names(action, :keyreq) & scoped
      handler = bind(action, keyword_names(action, :keyreq) - scoped)
      return handler if scoped.empty?

      ->(env) { handler.call(env, **scoped.to_h { |name| [name, resolve(name, env, required.include?(name))] }) }
    end

    private

    def bind(action, names)
      missing = names - @dependencies.keys
      raise MissingDependencyError, "#{action.owner}##{action.name} requires #{missing.join(", ")}" if missing.any?

      injected = @dependencies.slice(*names)
      ->(input, **extra) { action.call(input, **injected, **extra) }
    end

    def keyword_names(action, *types)
      action.parameters.filter_map { |type, name| name if types.include?(type) }
    end

    def resolve(name, env, required)
      case name
      when :authentication then Authentication.new(env)
      when :csrf_token then Rack::Protection::AuthenticityToken.token(session(env))
      else principal(env, required)
      end
    end

    def principal(env, required)
      principal = warden(env).user
      throw(:warden) if required && principal.nil?
      principal
    end

    def warden(env)
      env.fetch("warden") { raise MissingDependencyError, "principal: requires the Warden::Manager middleware" }
    end

    def session(env)
      env.fetch("rack.session") { raise MissingDependencyError, "csrf_token: requires a session middleware" }
    end
  end
end
