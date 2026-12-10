# frozen_string_literal: true

require "active_support/core_ext/string/inflections"
require "i18n"
require_relative "types"

module Usuba
  # Translates validation failures into localized messages via I18n.
  module Messages
    def self.translate(command, attribute, error)
      key, args = identify(error)
      I18n.t(
        :"usuba.commands.#{command.name.underscore}.#{attribute}.#{key}",
        default: :"usuba.errors.#{key}",
        **args
      )
    end

    def self.identify(error)
      return [:missing, {}] if error == :missing
      return [:coercion, {}] unless error.is_a?(Dry::Types::ConstraintError)

      name, args = find_predicate(error.result.to_ast) || [:invalid, []]
      [name.to_s.delete_suffix("?").to_sym, args.to_h.except(:input)]
    end

    def self.find_predicate(ast)
      return ast[1] if ast.first == :predicate

      ast.each do |node|
        found = find_predicate(node) if node.is_a?(Array)
        return found if found
      end
      nil
    end
    private_class_method :identify, :find_predicate
  end
end
