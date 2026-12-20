# frozen_string_literal: true

require "liquid"
require "minitest/autorun"

Warning[:deprecated] = false

# Covers the footer "Latest posts" include rendered with plain Liquid.
class LatestPostsIncludeTest < Minitest::Test
  INCLUDE_PATH = File.expand_path("../../_includes/latest-posts.html", __dir__)

  def render(posts, include_options = {})
    site = { "url" => "https://www.johnsy.com", "posts" => posts }
    Liquid::Template.parse(File.read(INCLUDE_PATH)).render("site" => site, "include" => include_options)
  end

  def post(title, url, noindex: nil, date: "2026-12-12")
    { "title" => title, "url" => url, "noindex" => noindex, "date" => date }
  end

  def numbered_posts(count)
    (1..count).map { |number| post("Post #{number}", "/blog/post-#{number}/") }
  end

  def test_lists_latest_posts_in_order_as_absolute_links
    html = render([post("Newest", "/blog/newest/"), post("Older", "/blog/older/")])

    assert_operator html.index("Newest"), :<, html.index("Older")
    assert_includes html, 'href="https://www.johnsy.com/blog/newest/"'
  end

  def test_shows_each_post_date_in_machine_and_readable_form
    html = render([post("Dated", "/blog/dated/", date: "2026-11-07")])

    assert_includes html, '<time datetime="2026-11-07">7 Nov 2026</time>'
  end

  def test_limits_to_five_posts_by_default
    assert_equal 5, render(numbered_posts(8)).scan("<li>").size
  end

  def test_limit_can_be_overridden
    assert_equal 2, render(numbered_posts(8), "limit" => 2).scan("<li>").size
  end

  def test_skips_noindex_posts_without_using_up_the_limit
    posts = [post("Hidden", "/blog/hidden/", noindex: true)] + numbered_posts(5)
    html = render(posts)

    refute_includes html, "Hidden"
    assert_equal 5, html.scan("<li>").size
  end

  def test_escapes_titles
    assert_includes render([post("Tom & <Jerry>", "/blog/tom/")]), "Tom &amp; &lt;Jerry&gt;"
  end

  def test_is_a_labelled_navigation_landmark
    html = render(numbered_posts(1))

    assert_includes html, 'aria-labelledby="latest-posts-heading"'
    assert_includes html, 'id="latest-posts-heading"'
  end
end
