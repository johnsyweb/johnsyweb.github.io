#!/usr/bin/env ruby
# frozen_string_literal: true

# Fail when the built site's published chrome fragments break what other sites rely on.
# Usage: ruby scripts/validate_chrome_contract.rb [site_dir]   (defaults to _site)

require_relative 'lib/chrome_contract'

site_dir = ARGV.fetch(0, '_site')
navigation = ChromeContract.navigation_from(File.expand_path('../_data/navigation.yml', __dir__))
offences = ChromeContract.offences(site_dir, navigation)

if offences.empty?
  puts "Chrome contract OK (#{site_dir})"
  exit 0
end

warn offences
warn "\n#{offences.size} chrome contract problem(s) found"
exit 1
