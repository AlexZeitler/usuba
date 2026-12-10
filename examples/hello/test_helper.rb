# frozen_string_literal: true

require "minitest/autorun"
require "usuba"
require "usuba/testing"

Usuba::SliceLoader.load(File.join(__dir__, "contexts"))
