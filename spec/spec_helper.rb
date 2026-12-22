# frozen_string_literal: true

SPEC_ROOT = Pathname(__FILE__).dirname
FIXTURES_PATH = SPEC_ROOT.join("fixtures")

require "slim"
require "hanami/view"

module TestNamespace
  def remove_constants
    constants.each(&method(:remove_const))
  end
end

module Test
  extend TestNamespace
end

RSpec.configure do |config|
  # Exclude the isolation specs from the main suite
  # They should be run via rake spec:isolation as they need separate Ruby processes
  config.exclude_pattern = "spec/isolation/**/*_spec.rb"

  config.after do
    Test.remove_constants
  end

  config.after do
    Hanami::View.cache.clear
  end
end

RSpec::Matchers.define :part_including do |data|
  match { |actual|
    data.all? { |(key, val)|
      actual._data[key] == val
    }
  }
end

SPEC_ROOT.glob("support/**/*.rb").each { |f| require(f) }
