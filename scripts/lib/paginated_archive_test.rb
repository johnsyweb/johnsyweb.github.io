# frozen_string_literal: true

require "minitest/autorun"
require_relative "paginated_archive"

# Covers recognising archive pages beyond the first.
class PaginatedArchiveTest < Minitest::Test
  Pager = Struct.new(:page)
  PagerPage = Struct.new(:pager)

  def test_second_page_is_a_later_page
    assert PaginatedArchive.later_page?(PagerPage.new(Pager.new(2)))
  end

  def test_first_page_is_not_a_later_page
    refute PaginatedArchive.later_page?(PagerPage.new(Pager.new(1)))
  end

  def test_page_without_pager_is_not_a_later_page
    refute PaginatedArchive.later_page?(PagerPage.new(nil))
  end

  def test_object_without_pager_support_is_not_a_later_page
    refute PaginatedArchive.later_page?(Object.new)
  end
end
