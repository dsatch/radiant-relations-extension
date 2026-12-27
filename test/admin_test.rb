require "test_helper"

class AdminTest < ActionDispatch::IntegrationTest
  setup do
    @home = page("Home")
    @trees = page("Trees", parent: @home)
    @rimu = page("Rimu", parent: @trees)
    @news = page("News", parent: @home)
    @home.parts.create!(name: "Relations", page_part_type: "RelationPagePart")
    @home.related_pages = [@rimu]
    admin_sign_in
  end

  def options(select) = css_select(select, "option").map(&:text)

  # The rows shown, and the one kept for adding.
  def selects = css_select(".relations select")

  def edit(page = @home)
    get "/admin/pages/#{page.id}/edit"
    assert_response :success
  end

  test "choosing pages" do
    edit
    assert_select ".relations[data-controller=relations]"
    assert_select ".relations > p select", 2
    assert_equal "Rimu", css_select(selects.first, "option[selected]").text.strip.delete_prefix("--").strip
    assert_equal ["Please choose", " Home", "- News", "- Trees", "-- Rimu"], options(selects.last).then { |all| [all[0], all[1], *all[2..].sort_by { _1.delete("- ") == "News" ? 0 : 1 }] }
    part = @home.part("Relations")
    patch "/admin/pages/#{@home.id}", params: { page: { parts_attributes: { "0" => { id: part.id, page_part_type: "RelationPagePart", related_page_ids: ["", @news.id] } } } }
    assert_equal [@news], Page.find(@home.id).related_pages.to_a
    assert_equal [@home], Page.find(@news.id).related_pages.to_a
  end

  test "adding the part" do
    post "/admin/page_parts", params: { index: 2, page_part: { name: "rel", page_part_type: "RelationPagePart" } }
    assert_response :success
    assert_select ".relations > p select[name='page[parts_attributes][2][related_page_ids][]']", 1
  end

  test "which pages are offered" do
    @trees.fields.create!(name: "exclude_children_from_relations_target", content: "1")
    edit
    assert_equal 4, options(selects.last).size
    assert_equal 5, options(selects.first).size, "Rimu is still there, where it's chosen"
    PageField.delete_all
    @home.fields.create!(name: "relations_target_parent_id", content: @trees.id)
    edit
    assert_equal ["Please choose", " Trees", "- Rimu"], options(selects.last)
    PageField.update_all(content: "999")
    edit
    assert_equal 5, options(selects.last).size
  end

  test "leaving out what's below archive pages" do
    @trees.update_column(:class_name, "ArchivePage")
    Object.const_set(:ArchivePage, Class.new(Page))
    edit
    assert_equal 5, options(selects.last).size
    Radiant::Config["relations.exclude_archive_children"] = true
    edit
    assert_equal 4, options(selects.last).size
  ensure
    Object.send(:remove_const, :ArchivePage)
  end

  test "the setting is on Radiant's settings page" do
    get "/admin/configuration/edit"
    assert_select "#relations_settings input[type=checkbox][name='config[relations.exclude_archive_children]']:not([checked])"
    assert_select "#relations_settings label", "Leave Out Pages Below An Archive"
    put "/admin/configuration", params: { config: { "relations.exclude_archive_children" => "1" } }
    follow_redirect!
    assert_select "span#relations_exclude_archive_children", "Yes"
    assert_equal true, Radiant::Config["relations.exclude_archive_children"]
  end

  test "the admin loads its script" do
    edit
    assert_match %r{"controllers/relations_controller": "/assets/controllers/relations_controller}, response.body
  end
end
