require "radiant/extension"

module RadiantRelations
  # The relations extension as a Radiant extension (Rails engine): a page part
  # that lists related pages, and the r:related_pages tags. RelationPagePart
  # keeps its name, which is in the database (page_part_type).
  class Engine < Rails::Engine
    include Radiant::Extension

    extension_name "Relations"
    description    "Relates pages to each other."
    version        RadiantRelations::VERSION
    url            "https://github.com/dsatch/radiant-relations-extension"

    initializer "radiant_relations.assets" do |app|
      app.config.assets.paths << root.join("app/javascript")
    end

    initializer "radiant_relations.importmap", before: "importmap" do |app|
      app.config.importmap.paths << root.join("config/importmap.rb")
      app.config.importmap.cache_sweepers << root.join("app/javascript")
    end

    config.to_prepare do
      [RelatedPages, RelationsTags].each { ::Page.include(_1) unless ::Page < _1 }
      [::Admin::PagesController, ::Admin::PagePartsController].each { _1.helper ::RelationsHelper }
      ::Radiant::Config.definitions["relations.exclude_archive_children"] =
        ::Radiant::Config::Definition.new(type: :boolean, default: false)
      RadiantRelations::Engine.add_admin_regions
    end

    # The setting, on Radiant's own settings page (Settings → General).
    ADMIN_REGIONS = [[:show, :config, "radiant_relations/show_settings"], [:edit, :form, "radiant_relations/edit_settings"]].freeze

    def self.add_admin_regions(admin = ::Radiant::AdminUI.instance)
      ADMIN_REGIONS.each do |view, region, partial|
        list = admin.configuration.public_send(view)
        list.add(region, partial) unless list[region].include?(partial)
      end
    end
  end
end
