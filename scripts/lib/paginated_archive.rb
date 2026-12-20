# frozen_string_literal: true

# Identify archive pages beyond the first, which are served with noindex.
module PaginatedArchive
  module_function

  def later_page?(page)
    return false unless page.respond_to?(:pager)

    page.pager.respond_to?(:page) && page.pager.page.to_i > 1
  end
end
