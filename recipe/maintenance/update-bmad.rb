# Read the Anaconda package API response on stdin. Print the new version only
# when the recipe changed, so the caller can skip creating a PR on a no-op.
require "json"

platforms = %w[linux-64 osx-64 osx-arm64]
builds = JSON.parse(STDIN.read).fetch("files").select do |file|
  file.fetch("labels").include?("main") &&
    file.fetch("attrs").fetch("build").start_with?("nompi_") &&
    file.fetch("version").match?(/\A\d{8}\.\d+\z/)
end
version_key = ->(version) { version.split(".").map(&:to_i) }
common = builds.group_by { |file| file.fetch("version") }.select do |_, files|
  (platforms - files.map { |file| file.fetch("attrs").fetch("subdir") }).empty?
end
latest = common.keys.max_by(&version_key) or abort "No common published nompi Bmad release"

path = "recipe/recipe.yaml"
recipe = File.read(path)
pin = /^  bmad_version: "(\d{8}\.\d+)"$/
build = /^  build: (\d+)$/
abort "Expected one Bmad pin and one build number" unless
  recipe.scan(pin).size == 1 && recipe.scan(build).size == 1
exit if (version_key.call(latest) <=> version_key.call(recipe[pin, 1])) <= 0

File.write(path, recipe.sub(pin, %(  bmad_version: "#{latest}"))
                       .sub(build, "  build: #{Integer(recipe[build, 1]) + 1}"))
puts latest
