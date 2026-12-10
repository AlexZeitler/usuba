# frozen_string_literal: true

require "usuba"

I18n.default_locale = :de

run Usuba.application(root: __dir__)
