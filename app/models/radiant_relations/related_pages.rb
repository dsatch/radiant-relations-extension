module RadiantRelations
  # In ::Page. A relation goes both ways, so it's kept as two rows, one from
  # each page.
  module RelatedPages
    extend ActiveSupport::Concern

    included do
      has_and_belongs_to_many :related_pages, class_name: "Page", join_table: "related_pages",
                              foreign_key: "page_id", association_foreign_key: "related_page_id",
                              after_add: :add_self_to_related, after_remove: :remove_self_from_related
      after_create :add_self_to_all_related
    end

    protected

    # A new page is added once it's saved.
    def add_self_to_related(related_page)
      related_page.related_pages << self if persisted? && !related_page.related_pages.include?(self)
    end

    def remove_self_from_related(related_page)
      related_page.related_pages.delete(self) if related_page.related_pages.include?(self)
    end

    def add_self_to_all_related
      related_pages.each { add_self_to_related(_1) }
    end
  end
end
