module RelationsHelper
  # The pages to choose from, in tree order: the whole site, or the pages from
  # the one in the field relations_target_parent_id of the page being edited.
  # One that's already chosen is always there, so saving doesn't lose it.
  def relation_options(selected = nil)
    @relation_choices ||= relation_choices
    choices = @relation_choices
    if selected && choices.none? { |_, id| id == selected.id }
      choices = [[selected.title, selected.id]] + choices
    end
    options_for_select([[t("page_parts.relation_page_part.prompt"), nil]] + choices, selected&.id)
  end

  private

  def relation_choices
    target = @page&.field("relations_target_parent_id")&.content
    top = (Page.find_by(id: target) if target.present?) || Page.root
    return [] unless top

    pages = Page.order(Page.admin_child_order => :asc).pluck(:id, :title, :parent_id, :class_name)
    add_relation_choices(pages.find { |id, *| id == top.id }, pages.group_by { |page| page[2] }, childless_relation_targets(pages), [])
  end

  def add_relation_choices(page, children, childless, list, level = 0)
    id, title = page
    list << ["#{'-' * level} #{title}", id]
    children.fetch(id, []).each { add_relation_choices(_1, children, childless, list, level + 1) } unless childless.include?(id)
    list
  end

  # The pages whose children aren't offered.
  def childless_relation_targets(pages)
    ids = PageField.where(name: "exclude_children_from_relations_target").pluck(:page_id)
    ids += pages.select { |page| page[3].to_s.include?("ArchivePage") }.map(&:first) if Radiant::Config["relations.exclude_archive_children"]
    ids.to_set
  end
end
