# frozen_string_literal: true

require_relative "../scripts/lib/paginated_archive"

# Archive pages beyond the first carry noindex, so keep them out of the sitemap.
Jekyll::Hooks.register :site, :pre_render do |site|
  site.pages.each do |page|
    page.data["sitemap"] = false if PaginatedArchive.later_page?(page)
  end
end
