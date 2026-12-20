# frozen_string_literal: true

require "pathname"
require "uri"

# Audit a built site for pages that should not be offered to search engines.
module IndexabilityAudit
  SITE_URL = "https://www.johnsy.com"
  STUB_SNIPPET_BYTES = 1024

  module_function

  def offences(site_dir)
    sitemap_offences(site_dir) + stub_link_offences(site_dir)
  end

  def sitemap_paths(xml)
    xml.scan(%r{<loc>#{Regexp.escape(SITE_URL)}([^<]*)</loc>}).flatten.map { |path| URI.decode_uri_component(path) }
  end

  def noindex?(html)
    html.match?(/<meta name="robots" content="[^"]*noindex/)
  end

  def redirect_stub?(html)
    html.include?('http-equiv="refresh"')
  end

  def internal_paths(html)
    html.scan(/href="([^"#?]+)/).flatten.filter_map { |href| internal_path(href) }
  end

  def internal_path(href)
    path = href.delete_prefix(SITE_URL)
    return unless path.start_with?("/") && !path.start_with?("//")

    path = URI.decode_uri_component(path)
    File.extname(path).empty? ? "#{path.chomp('/')}/" : path
  end

  def page_file(site_dir, url_path)
    file = File.join(site_dir, url_path)
    file = File.join(file, "index.html") if url_path.end_with?("/")
    file if File.file?(file)
  end

  def url_path(site_dir, file)
    relative = Pathname(File.dirname(file)).relative_path_from(Pathname(site_dir)).to_s
    relative == "." ? "/" : "/#{relative}/"
  end

  def redirect_stub_paths(site_dir)
    stubs = Dir.glob(File.join(site_dir, "**", "index.html")).select do |file|
      redirect_stub?(File.read(file, STUB_SNIPPET_BYTES))
    end
    stubs.map { |file| url_path(site_dir, file) }
  end

  def sitemap_offences(site_dir)
    sitemap_paths(File.read(File.join(site_dir, "sitemap.xml"))).flat_map do |path|
      file = page_file(site_dir, path)
      file ? sitemap_entry_offences(path, File.read(file)) : []
    end
  end

  def sitemap_entry_offences(path, html)
    offences = []
    offences << "#{path} is in the sitemap but is a redirect stub" if redirect_stub?(html)
    offences << "#{path} is in the sitemap but carries noindex" if noindex?(html)
    offences
  end

  def stub_link_offences(site_dir)
    stubs = redirect_stub_paths(site_dir)
    Dir.glob(File.join(site_dir, "**", "*.html")).flat_map do |file|
      html = File.read(file)
      next [] if redirect_stub?(html[0, STUB_SNIPPET_BYTES])

      (internal_paths(html) & stubs).map { |target| "#{url_path(site_dir, file)} links to redirect stub #{target}" }
    end
  end
end
