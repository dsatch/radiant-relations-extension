module RadiantRelations
  module RelationsTags
    include Radiant::Taggable

    class TagError < StandardTags::TagError; end

    desc %{
      Gives access to the pages related to the current page, chosen in a page part of the kind
      "Relations". Use it around @<r:each>@, @<r:first>@ and @<r:last>@, or join their names to
      it, as in @<r:related_pages:each>@. Renders nothing if there are none. Every related page
      is included, even one that isn't published.

      * @from_ancestor@ is the id of a page; only that page and those below it are included
      * @order@ is the page field to sort by, such as @title@ or @published_at@. Add " desc" to reverse it

      Both go on this tag, not on the ones inside.

      *Usage:*

      <pre><code><r:related_pages [from_ancestor="8"] [order="title desc"]>
        <ul><r:each><li><r:link /></li></r:each></ul>
      </r:related_pages></code></pre>
    }
    tag "related_pages" do |tag|
      tag.locals.related_pages = in_order(tag, related_pages_for(tag))
      tag.expand unless tag.locals.related_pages.empty?
    end

    desc %{
      Cycles through the related pages. Inside this tag all page attribute tags refer to each
      related page in turn. To sort them or include only some, see @<r:related_pages>@.

      *Usage:*

      <pre><code><r:related_pages:each><r:link /></r:related_pages:each></code></pre>
    }
    tag "related_pages:each" do |tag|
      tag.locals.previous_headers = {}
      tag.locals.related_pages.map do |related_page|
        tag.locals.page = related_page
        tag.expand
      end.join
    end

    desc %{
      Renders the contained elements only if there are related pages. With @from_ancestor@, only
      related pages that are the page with that id, or are below it, count.

      *Usage:*

      <pre><code><r:if_related_pages [from_ancestor="8"]>...</r:if_related_pages></code></pre>
    }
    tag "if_related_pages" do |tag|
      tag.locals.related_pages = related_pages_for(tag)
      tag.expand unless tag.locals.related_pages.empty?
    end

    desc %{
      Renders the contained elements only if there are no related pages. With @from_ancestor@,
      only related pages that are the page with that id, or are below it, count.

      *Usage:*

      <pre><code><r:unless_related_pages [from_ancestor="8"]>...</r:unless_related_pages></code></pre>
    }
    tag "unless_related_pages" do |tag|
      tag.locals.related_pages = related_pages_for(tag)
      tag.expand if tag.locals.related_pages.empty?
    end

    desc %{
      Page attribute tags inside this tag refer to the first related page.

      *Usage:*

      <pre><code><r:related_pages:first><r:link /></r:related_pages:first></code></pre>
    }
    tag "related_pages:first" do |tag|
      tag.locals.page = tag.locals.related_pages.first
      tag.expand
    end

    desc %{
      Page attribute tags inside this tag refer to the last related page.

      *Usage:*

      <pre><code><r:related_pages:last><r:link /></r:related_pages:last></code></pre>
    }
    tag "related_pages:last" do |tag|
      tag.locals.page = tag.locals.related_pages.last
      tag.expand
    end

    desc %{
      Renders the contained elements only if the current page in @<r:related_pages:each>@ is the
      first one.

      *Usage:*

      <pre><code><r:related_pages:each><r:if_first>...</r:if_first></r:related_pages:each></code></pre>
    }
    tag "related_pages:each:if_first" do |tag|
      tag.expand if tag.locals.page == tag.locals.related_pages.first
    end

    desc %{
      Renders the contained elements unless the current page in @<r:related_pages:each>@ is the
      first one.

      *Usage:*

      <pre><code><r:related_pages:each><r:unless_first>...</r:unless_first></r:related_pages:each></code></pre>
    }
    tag "related_pages:each:unless_first" do |tag|
      tag.expand unless tag.locals.page == tag.locals.related_pages.first
    end

    desc %{
      Renders the contained elements only if the current page in @<r:related_pages:each>@ is the
      last one.

      *Usage:*

      <pre><code><r:related_pages:each><r:if_last>...</r:if_last></r:related_pages:each></code></pre>
    }
    tag "related_pages:each:if_last" do |tag|
      tag.expand if tag.locals.page == tag.locals.related_pages.last
    end

    desc %{
      Renders the contained elements unless the current page in @<r:related_pages:each>@ is the
      last one.

      *Usage:*

      <pre><code><r:related_pages:each><r:link /><r:unless_last>, </r:unless_last></r:related_pages:each></code></pre>
    }
    tag "related_pages:each:unless_last" do |tag|
      tag.expand unless tag.locals.page == tag.locals.related_pages.last
    end

    desc %{
      Renders the tag contents only if the contents do not match the previous header.

      If you would like to use several header blocks you may use the @name@ attribute to
      name the header. When a header is named it will not restart until another header of
      the same name is different.

      Using the @restart@ attribute you can cause other named headers to restart when the
      present header changes. Simply specify the names of the other headers in a semicolon
      separated list.

      *Usage:*

      <pre><code><r:related_pages:each>
        <r:header [name="header_name"] [restart="name1[;name2;...]"]>
          ...
        </r:header>
      </r:related_pages:each>
      </code></pre>
    }
    tag "related_pages:each:header" do |tag|
      previous_headers = tag.locals.previous_headers
      name = tag.attr["name"] || :unnamed
      header = tag.expand
      next if header == previous_headers[name]

      previous_headers[name] = header
      tag.attr["restart"].to_s.split(";").each { previous_headers[_1.strip] = nil }
      header
    end

    private

    # The page's related pages, or those of them from one page down.
    def related_pages_for(tag)
      pages = tag.locals.page.related_pages.to_a
      return pages unless tag.attr["from_ancestor"]

      ancestor = Page.find_by(id: tag.attr["from_ancestor"]) or
        raise TagError, "`#{tag.name}' can't find the page with the id `#{tag.attr["from_ancestor"]}'"
      pages.select { _1.path.start_with?(ancestor.path) }
    end

    # Sorted by a column, such as "title desc". Pages with nothing in it are
    # last, or first in reverse.
    def in_order(tag, pages)
      by, direction = tag.attr["order"].to_s.split
      return pages if by.nil?
      raise TagError, "Can not order related pages by #{by}: not a valid attribute." unless Page.column_names.include?(by)

      with, without = pages.partition { !_1[by].nil? }
      sorted = with.sort_by { |page| page[by].then { |value| value.is_a?(String) ? value.downcase : value } } + without
      direction&.downcase == "desc" ? sorted.reverse : sorted
    end
  end
end
