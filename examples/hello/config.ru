# frozen_string_literal: true

require "usuba"

run Usuba::App.new(slices: File.join(__dir__, "contexts"))
