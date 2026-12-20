# frozen_string_literal: true

# Archive pages beyond the first carry noindex, so keep them out of the sitemap.
Jekyll::Hooks.register :site, :pre_render do |site|
  site.pages.each do |page|
    page.data["sitemap"] = false if page.respond_to?(:pager) && page.pager&.page.to_i > 1
  end
end
