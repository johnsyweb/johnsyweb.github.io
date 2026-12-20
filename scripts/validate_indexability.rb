#!/usr/bin/env ruby
# frozen_string_literal: true

# Fail when the built site offers non-indexable pages to search engines.
# Usage: ruby scripts/validate_indexability.rb [site_dir]   (defaults to _site)

require_relative "lib/indexability_audit"

site_dir = ARGV.fetch(0, "_site")
offences = IndexabilityAudit.offences(site_dir)

if offences.empty?
  puts "Indexability OK (#{site_dir})"
  exit 0
end

warn offences.sort
warn "\n#{offences.size} indexability problem(s) found"
exit 1
