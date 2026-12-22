# A part whose field is a list of related pages. They're kept as the page's
# own related pages; the part itself has no content.
class RelationPagePart < PagePart
  part_name "Relations"
  show_filters false

  attr_accessor :related_page_ids

  before_save :update_related_pages

  # So it's saved with its page, though none of its columns change.
  def changed_for_autosave? = super || !related_page_ids.nil?

  private

  # Only when they've been given: saved without them, the relations stay.
  # A page removed since the form was opened is left out.
  def update_related_pages
    return if related_page_ids.nil?

    page.related_pages = Page.where(id: related_page_ids).where.not(id: page.id)
  end
end
