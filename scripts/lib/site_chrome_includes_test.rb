# frozen_string_literal: true

require 'liquid'
require 'minitest/autorun'

Warning[:deprecated] = false

# Covers the header, main navigation and footer includes that the layout renders, and that will be published
# for other sites to reuse, rendered with plain Liquid.
class SiteChromeIncludesTest < Minitest::Test
  INCLUDES_PATH = File.expand_path('../../_includes', __dir__)
  NAVIGATION = [
    { 'title' => 'Home', 'url' => '/' },
    { 'title' => 'Blog', 'url' => '/blog/' },
    { 'title' => 'parkrun utilities', 'url' => '/parkrun-utilities/' }
  ].freeze

  def render(name, include_options = {})
    site = {
      'url' => 'https://www.johnsy.com',
      'name' => 'johnsy.com',
      'description_html' => '<em>Human being</em>',
      'time' => Time.utc(2026, 12, 22),
      'data' => { 'navigation' => NAVIGATION }
    }
    template = Liquid::Template.parse(File.read(File.join(INCLUDES_PATH, name)))
    template.render({ 'site' => site, 'include' => include_options })
  end

  def test_header_links_the_site_title_home
    assert_includes render('site-header.html'),
                    '<p class="site-title"><a href="https://www.johnsy.com/" rel="home">johnsy.com</a></p>'
  end

  def test_header_shows_the_tagline_unescaped
    assert_includes render('site-header.html'), '<p class="header-tagline"><em>Human being</em></p>'
  end

  def test_navigation_is_a_labelled_landmark
    assert_includes render('site-nav.html'), '<nav aria-label="Main navigation">'
  end

  def test_navigation_lists_items_in_order_as_absolute_links
    html = render('site-nav.html')

    assert_operator html.index('href="https://www.johnsy.com/"'), :<, html.index('href="https://www.johnsy.com/blog/"')
    assert_operator html.index('href="https://www.johnsy.com/blog/"'), :<,
                    html.index('href="https://www.johnsy.com/parkrun-utilities/"')
  end

  def test_navigation_gives_each_item_an_access_key_from_its_first_letter
    html = render('site-nav.html')

    assert_includes html, 'accesskey="b"'
    assert_includes html, '<span class="accesskey-letter">p</span><span class="accesskey-rest">arkrun utilities</span>'
    assert_includes html, 'Blog (Access key: Alt+Shift+B on Windows, Control+Option+B on macOS)'
  end

  def test_navigation_marks_nothing_current_without_a_current_url
    refute_includes render('site-nav.html'), 'aria-current'
  end

  def test_navigation_marks_the_page_and_its_section_as_current
    html = render('site-nav.html', 'current_url' => '/blog/a-post/')

    assert_equal 1, html.scan('aria-current="page"').size
    assert_match(%r{href="https://www.johnsy.com/blog/"\s+accesskey="b"[^>]*aria-current="page"}m, html)
  end

  def test_navigation_marks_home_current_only_on_the_home_page
    assert_match(%r{href="https://www.johnsy.com/"\s+accesskey="h"[^>]*aria-current="page"}m,
                 render('site-nav.html', 'current_url' => '/'))
    refute_match(%r{href="https://www.johnsy.com/"\s+accesskey="h"[^>]*aria-current}m,
                 render('site-nav.html', 'current_url' => '/blog/'))
  end

  def test_footer_is_the_footer_landmark_with_the_build_year
    html = render('site-footer.html')

    assert_includes html, '<footer id="footer">'
    assert_includes html, 'Copyright &copy; 2000-2026'
  end

  def test_footer_links_the_author_on_the_site
    assert_includes render('site-footer.html'), 'rel="author" href="https://www.johnsy.com/about/"'
  end
end
