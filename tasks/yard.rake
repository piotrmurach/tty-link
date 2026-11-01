# frozen_string_literal: true

desc "Generate and inspect documentation"
task yard: %w[yard:doc yard:stat yard:cov]

namespace :yard do
  desc "Measure documentation coverage"
  task :cov do
    abort if yardstick_missing?

    measurements = Yardstick::CLI.run("lib/**/*.rb")
    abort if measurements.failed.nonzero?
  end

  desc "Generate documentation"
  task :doc do
    abort if yard_missing?

    YARD::CLI::Yardoc.run(
      "--fail-on-warning",
      "--no-private",
      "--no-stats",
      "lib/**/*.rb"
    )
  end

  desc "Report documentation statistics"
  task :stat do
    abort if yard_missing?

    YARD::CLI::Stats.run(
      "--compact",
      "--fail-on-warning",
      "--list-undoc",
      "--private",
      "--protected",
      "lib/**/*.rb"
    )
  end
end

def yard_missing?
  require_or_inform("yard").nil?
end

def yardstick_missing?
  require_or_inform("yardstick", "yardstick/cli").nil?
end

def require_or_inform(*dependencies)
  dependencies.each do |dependency|
    require dependency
  end
rescue LoadError
  warn "In order to run the yard tasks, do `bundle install`."
end
