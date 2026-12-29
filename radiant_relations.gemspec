require_relative "lib/radiant_relations/version"

Gem::Specification.new do |spec|
  spec.name        = "radiant_relations"
  spec.version     = RadiantRelations::VERSION
  spec.authors     = [ "Jan De Poorter", "Benny Degezelle", "Dean Satchell" ]
  spec.license     = "MIT"
  spec.homepage    = "https://github.com/dsatch/radiant-relations-extension"
  spec.summary     = "Related pages for Radiant CMS."
  spec.description = "Relates a Radiant site's pages to each other, on Rails 8."

  spec.required_ruby_version = ">= 3.3"

  spec.metadata["homepage_uri"]    = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.add_dependency "radiant"
  spec.add_dependency "radiant_page_parts"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db}/**/*", "lib/**/*", "LICENSE", "README.md"]
  end
end
