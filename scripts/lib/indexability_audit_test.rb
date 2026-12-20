# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require "tmpdir"
require_relative "indexability_audit"

# Covers sitemap and internal-link checks on a small built site.
class IndexabilityAuditTest < Minitest::Test
  STUB_HTML = '<meta http-equiv="refresh" content="0; url=https://www.johnsy.com/new/"><meta name="robots" content="noindex">'
  NOINDEX_HTML = '<meta name="robots" content="noindex,follow">'

  def setup
    @site_dir = Dir.mktmpdir("indexability")
  end

  def teardown
    FileUtils.remove_entry(@site_dir)
  end

  def write_page(url_path, html)
    file = File.join(@site_dir, url_path, "index.html")
    FileUtils.mkdir_p(File.dirname(file))
    File.write(file, html)
  end

  def write_sitemap(*paths)
    locs = paths.map { |path| "<loc>https://www.johnsy.com#{path}</loc>" }.join
    File.write(File.join(@site_dir, "sitemap.xml"), "<urlset>#{locs}</urlset>")
  end

  def test_clean_site_has_no_offences
    write_page("/new/", "<p>Hello</p>")
    write_page("/", '<a href="/new/">New</a>')
    write_sitemap("/", "/new/")

    assert_empty IndexabilityAudit.offences(@site_dir)
  end

  def test_noindex_page_in_sitemap_is_an_offence
    write_page("/blog/page2/", NOINDEX_HTML)
    write_sitemap("/blog/page2/")

    assert_equal ["/blog/page2/ is in the sitemap but carries noindex"], IndexabilityAudit.offences(@site_dir)
  end

  def test_redirect_stub_in_sitemap_is_an_offence
    write_page("/old/", STUB_HTML)
    write_sitemap("/old/")

    assert_includes IndexabilityAudit.offences(@site_dir), "/old/ is in the sitemap but is a redirect stub"
  end

  def test_link_to_redirect_stub_is_an_offence
    write_page("/old/", STUB_HTML)
    write_page("/post/", '<a href="/old">Old</a>')
    write_sitemap("/post/")

    assert_equal ["/post/ links to redirect stub /old/"], IndexabilityAudit.offences(@site_dir)
  end

  def test_absolute_link_to_redirect_stub_is_an_offence
    write_page("/old/", STUB_HTML)
    write_page("/post/", '<a href="https://www.johnsy.com/old/#top">Old</a>')
    write_sitemap("/post/")

    assert_equal ["/post/ links to redirect stub /old/"], IndexabilityAudit.offences(@site_dir)
  end

  def test_redirect_stub_linking_to_another_stub_is_ignored
    write_page("/old/", STUB_HTML)
    write_page("/older/", "#{STUB_HTML}<a href=\"/old/\">Old</a>")
    write_sitemap

    assert_empty IndexabilityAudit.offences(@site_dir)
  end

  def test_external_links_are_not_internal_paths
    assert_empty IndexabilityAudit.internal_paths('<a href="https://example.com/old/">x</a><a href="//cdn.example/x">y</a>')
  end

  def test_encoded_sitemap_paths_are_decoded
    xml = "<loc>https://www.johnsy.com/blog/world%27s-greatest/</loc>"

    assert_equal ["/blog/world's-greatest/"], IndexabilityAudit.sitemap_paths(xml)
  end

  def test_file_links_keep_their_extension
    assert_equal ["/atom.xml"], IndexabilityAudit.internal_paths('<a href="/atom.xml">Feed</a>')
  end
end
