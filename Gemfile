source "https://rubygems.org"

# TODO: unpin eventmachine once a release after 1.2.7, which does not build on Ruby 4.1, is out.
gem "eventmachine", git: "https://github.com/eventmachine/eventmachine.git",
                    ref: "e4f55083c576148e97c50cfdb6714b32eff224f6"
gem "jekyll", "~> 4.0"
gem "jekyll-paginate"
gem "jekyll-redirect-from"
gem "jekyll-sitemap"
gem "jemoji"
gem "kramdown-parser-gfm"
group :development do
  gem "rake"
  gem "rubocop", group: :development
  gem "webrick", group: :development
end

gem "html-proofer", "~> 5.2"

gem "bundler", "~> 4.0"
