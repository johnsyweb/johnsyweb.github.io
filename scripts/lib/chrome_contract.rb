# frozen_string_literal: true

require 'yaml'

# Audit the site chrome fragments that other sites fetch when they deploy, so that a change here that would break
# them fails this site's build instead of theirs.
module ChromeContract
  SITE_URL = 'https://www.johnsy.com'
  VERSION_PATH = 'chrome/v1'
  REQUIRED_MARKERS = {
    'header' => ['class="site-title"', 'class="header-tagline"'],
    'nav' => ['aria-label="Main navigation"'],
    'footer' => ['<footer id="footer">']
  }.freeze
  DOCUMENT_TAGS = /<(html|head|body)[\s>]/
  HREF = /href="([^"]*)"/
  ABSOLUTE_URL = %r{\Ahttps?://}

  module_function

  def offences(site_dir, navigation)
    REQUIRED_MARKERS.flat_map do |name, markers|
      file = File.join(site_dir, VERSION_PATH, "#{name}.html")
      next ["#{VERSION_PATH}/#{name}.html is missing"] unless File.file?(file)

      html = File.read(file)
      fragment_offences(name, html, markers) + (name == 'nav' ? navigation_offences(html, navigation) : [])
    end
  end

  def navigation_from(path)
    YAML.safe_load_file(path)
  end

  def fragment_offences(name, html, markers)
    label = "#{VERSION_PATH}/#{name}.html"
    return ["#{label} is empty"] if html.strip.empty?

    offences = markers.reject { |marker| html.include?(marker) }.map { |marker| "#{label} lacks #{marker}" }
    offences << "#{label} is a whole document, not a fragment" if html.match?(DOCUMENT_TAGS)
    offences + relative_link_offences(label, html)
  end

  def relative_link_offences(label, html)
    html.scan(HREF).flatten.grep_v(ABSOLUTE_URL)
        .map { |href| "#{label} has a link that is not absolute: #{href}" }
  end

  def navigation_offences(html, navigation)
    missing = navigation.reject { |item| html.include?(%(href="#{SITE_URL}#{item.fetch('url')}")) }
    offences = missing.map { |item| "#{VERSION_PATH}/nav.html lacks a link to #{item.fetch('title')}" }
    offences << "#{VERSION_PATH}/nav.html marks a page as current" if html.include?('aria-current')
    offences
  end
end
