# Relations

Relates the pages of a [Radiant CMS](https://github.com/radiant/radiant) site to
each other. This is radiant-relations-extension 1.2.8 for Radiant on Rails 8, as
the gem `radiant_relations`. The old code is in `legacy/`.

It needs the page parts gem:

    gem "radiant_page_parts", github: "dsatch/radiant-page-parts-extension", branch: "rails8"
    gem "radiant_relations", github: "dsatch/radiant-relations-extension", branch: "rails8"

Then copy and run both gems' migrations. On an upgraded site the table is there
already, with its relations.

## Usage

Add a part of the kind "Relations" to a page, and choose its related pages. A
relation goes both ways: each page is then related to the other.

    <r:related_pages order="title">
      <ul><r:each><li><r:link /></li></r:each></ul>
    </r:related_pages>

`from_ancestor="8"` keeps to page 8 and the pages below it. Inside
`r:related_pages` there are also `r:first` and `r:last`, and inside `r:each`,
`r:if_first`, `r:unless_first`, `r:if_last`, `r:unless_last` and `r:header`.
`r:if_related_pages` and `r:unless_related_pages` are for either case.

As before, every related page is shown, including one that isn't published.

### Which pages can be chosen

* A page field `relations_target_parent_id`, on the page being edited, holds the
  id of the page to choose from, with those below it.
* A page with a field `exclude_children_from_relations_target` is offered
  without the pages below it.
* The setting `relations.exclude_archive_children` does the same for archive
  pages. It's under Settings → General, in Related pages.

## Changes from the old extension

Tags, settings, fields and the part's class have their old names.

* `order` on `r:related_pages` sorts. The old one left the pages as they were,
  and only reversed them for `desc`.
* `relations_target_parent_id` works without the copy/move extension, whose code
  it had come to need.
* A page that's already related stays in the list when the choices don't include
  it, so saving the page doesn't lose it.
* Saving the part other than in the page editor leaves the relations as they
  are.

## Tests

    bundle install
    bundle exec rake

To work on the page parts gem beside this one:

    bundle config set --local local.radiant_page_parts ../radiant-page-parts-extension

## Acknowledgements

Jan De Poorter wrote the original. Benny Degezelle worked on it after that. Rails 8 version by Dean Satchell.

## Licence

MIT. See [LICENSE](LICENSE).
