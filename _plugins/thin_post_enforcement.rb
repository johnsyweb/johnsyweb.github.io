# frozen_string_literal: true

require_relative "../scripts/lib/thin_post"

# Posts too short to be worth indexing are noindexed and kept out of the sitemap.
Jekyll::Hooks.register :site, :post_read do |site|
  site.posts.docs.each do |document|
    next if ThinPost.exempt?(document.data)
    next unless ThinPost.thin?(document.content)

    document.data["noindex"] = true
    document.data["sitemap"] = false
  end
end
