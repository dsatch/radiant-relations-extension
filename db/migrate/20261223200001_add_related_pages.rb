# The table is there on a site that had the old extension.
class AddRelatedPages < ActiveRecord::Migration[8.0]
  def up
    create_table :related_pages, id: false do |t|
      t.integer :page_id
      t.integer :related_page_id
    end unless table_exists?(:related_pages)
    %i[page_id related_page_id].each { add_index :related_pages, _1 unless index_exists?(:related_pages, _1) }
  end

  # The site's relations stay.
  def down; end
end
