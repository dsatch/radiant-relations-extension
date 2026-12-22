require "test_helper"

class RelationsTest < ActiveSupport::TestCase
  setup do
    @home = page("Home")
    @trees = page("Trees", parent: @home)
    @rimu = page("Rimu", parent: @trees, published_at: Time.zone.local(2026, 1, 3))
    @kauri = page("Kauri", parent: @trees, published_at: Time.zone.local(2026, 1, 2))
    @birds = page("birds", parent: @home, published_at: Time.zone.local(2026, 1, 1))
  end

  def related(page) = Page.find(page.id).related_pages.map(&:title).sort

  def shows(expected, text, on = @home) = assert_equal(expected, render_tags(on, text), text)

  test "a relation goes both ways, and so does removing it" do
    @rimu.related_pages << @birds
    @rimu.related_pages << @kauri
    assert_equal [%w[Kauri birds], %w[Rimu], %w[Rimu]], [@rimu, @birds, @kauri].map { related(_1) }
    Page.find(@birds.id).related_pages = []
    assert_equal [%w[Kauri], [], %w[Rimu]], [@rimu, @birds, @kauri].map { related(_1) }
    assert_equal 2, Page.connection.select_value("SELECT COUNT(*) FROM related_pages")
  end

  test "of a new page" do
    new = Page.new(title: "Totara", slug: "totara", breadcrumb: "Totara", parent_id: @trees.id, status_id: 100, related_pages: [@rimu])
    assert_empty related(@rimu)
    new.save!
    assert_equal [%w[Rimu], %w[Totara]], [related(new), related(@rimu)]
  end

  test "through its page part" do
    @rimu.update!(parts_attributes: [{ name: "rel", page_part_type: "RelationPagePart", related_page_ids: ["", @birds.id.to_s, "999", @rimu.id.to_s] }])
    assert_equal [%w[birds], %w[Rimu]], [related(@rimu), related(@birds)]
    part = Page.find(@rimu.id).part("rel")
    part.update!(name: "relations")
    assert_equal %w[birds], related(@rimu), "saved without the ids"
    Page.find(@rimu.id).update!(parts_attributes: [{ id: part.id, related_page_ids: [@kauri.id.to_s] }])
    assert_equal [%w[Kauri], [], %w[Rimu]], [related(@rimu), related(@birds), related(@kauri)]
    Page.find(@rimu.id).update!(parts_attributes: [{ id: part.id, related_page_ids: [""] }])
    assert_empty related(@rimu)
    assert_equal "", render_tags(@rimu, '<r:content part="relations" />')
  end

  test "the tags" do
    tags = '<r:if_related_pages>yes</r:if_related_pages><r:unless_related_pages>no</r:unless_related_pages><r:related_pages>x</r:related_pages>'
    shows "no", tags
    [@rimu, @kauri, @birds].each { @home.related_pages << _1 }
    shows "yesx", tags
    each = ->(attributes, inside = "<r:title /> ") { "<r:related_pages #{attributes}><r:each>#{inside}</r:each></r:related_pages>" }
    shows "birds Kauri Rimu ", each['order="title"']
    shows "Rimu Kauri birds ", each['order="title desc"']
    shows "birds Kauri Rimu ", each['order="published_at"']
    shows "Rimu Kauri birds ", each['order="published_at DESC"']
    shows "Kauri Rimu ", each[%(order="title" from_ancestor="#{@trees.id}")]
    shows "birds;Rimu", '<r:related_pages order="title"><r:first><r:title /></r:first>;<r:last><r:title /></r:last></r:related_pages>'
    shows "birds. Kauri, Rimu, ", each['order="title"', "<r:title /><r:if_first>.</r:if_first><r:unless_first>,</r:unless_first> "]
    shows "birds, Kauri, Rimu.", each['order="title"', "<r:title /><r:if_last>.</r:if_last><r:unless_last>, </r:unless_last>"]
    from = ->(id) { %(<r:if_related_pages from_ancestor="#{id}">yes</r:if_related_pages><r:unless_related_pages from_ancestor="#{id}">no</r:unless_related_pages>) }
    shows "yes", from[@trees.id]
    shows "no", from[@rimu.id], @rimu
    assert_match(/not a valid attribute/, assert_raises(StandardTags::TagError) { render_tags(@home, each['order="secret"']) }.message)
    assert_match(/can't find the page with the id `999'/, assert_raises(StandardTags::TagError) { render_tags(@home, each['from_ancestor="999"']) }.message)
  end

  test "headers" do
    [@rimu, @kauri, @birds].each { @home.related_pages << _1 }
    shows "[Home]birds [Trees]Kauri Rimu ",
          '<r:related_pages order="title"><r:each><r:header>[<r:parent><r:title /></r:parent>]</r:header><r:title /> </r:each></r:related_pages>'
    # A new parent starts the year again.
    shows "[Home](2026)birds [Trees](2026)Kauri Rimu ",
          '<r:related_pages order="title"><r:each><r:header name="in" restart="year">[<r:parent><r:title /></r:parent>]</r:header>' \
          '<r:header name="year">(<r:date format="%Y" />)</r:header><r:title /> </r:each></r:related_pages>'
  end
end
