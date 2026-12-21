# frozen_string_literal: true

require 'fileutils'
require 'minitest/autorun'
require 'tmpdir'
require_relative 'chrome_contract'

# Covers the checks on the published chrome fragments, on a small built site.
class ChromeContractTest < Minitest::Test
  NAVIGATION = [{ 'title' => 'Home', 'url' => '/' }, { 'title' => 'Search', 'url' => '/search/' }].freeze
  HEADER = '<p class="site-title"><a href="https://www.johnsy.com/">johnsy.com</a></p><p class="header-tagline">Hi</p>'
  NAV = '<nav aria-label="Main navigation"><a href="https://www.johnsy.com/">Home</a>' \
        '<a href="https://www.johnsy.com/search/">Search</a></nav>'
  FOOTER = '<footer id="footer"><a href="https://www.johnsy.com/about/">paj</a></footer>'

  def setup
    @site_dir = Dir.mktmpdir('chrome')
    write_fragments('header' => HEADER, 'nav' => NAV, 'footer' => FOOTER)
  end

  def teardown
    FileUtils.remove_entry(@site_dir)
  end

  def write_fragments(fragments)
    fragments.each do |name, html|
      file = File.join(@site_dir, 'chrome', 'v1', "#{name}.html")
      FileUtils.mkdir_p(File.dirname(file))
      File.write(file, html)
    end
  end

  def offences
    ChromeContract.offences(@site_dir, NAVIGATION)
  end

  def test_accepts_fragments_that_keep_the_contract
    assert_empty offences
  end

  def test_reports_a_missing_fragment
    File.delete(File.join(@site_dir, 'chrome', 'v1', 'footer.html'))

    assert_equal ['chrome/v1/footer.html is missing'], offences
  end

  def test_reports_an_empty_fragment
    write_fragments('footer' => "\n")

    assert_includes offences, 'chrome/v1/footer.html is empty'
  end

  def test_reports_a_header_without_the_site_title
    write_fragments('header' => '<p class="header-tagline">Hi</p>')

    assert_equal ['chrome/v1/header.html lacks class="site-title"'], offences
  end

  def test_reports_a_navigation_item_that_is_not_linked
    write_fragments('nav' => NAV.sub('<a href="https://www.johnsy.com/search/">Search</a>', ''))

    assert_equal ['chrome/v1/nav.html lacks a link to Search'], offences
  end

  def test_reports_a_page_marked_current_in_the_navigation
    write_fragments('nav' => NAV.sub('<a ', '<a aria-current="page" '))

    assert_equal ['chrome/v1/nav.html marks a page as current'], offences
  end

  def test_reports_a_fragment_that_is_a_whole_document
    write_fragments('footer' => "<html><body>#{FOOTER}</body></html>")

    assert_equal ['chrome/v1/footer.html is a whole document, not a fragment'], offences
  end

  def test_reports_a_link_that_is_not_absolute
    write_fragments('footer' => FOOTER.sub('https://www.johnsy.com/about/', '/about/'))

    assert_equal ['chrome/v1/footer.html has a link that is not absolute: /about/'], offences
  end

  def test_reads_the_navigation_from_the_data_file
    path = File.join(@site_dir, 'navigation.yml')
    File.write(path, "- title: Home\n  url: /\n")

    assert_equal [{ 'title' => 'Home', 'url' => '/' }], ChromeContract.navigation_from(path)
  end
end
