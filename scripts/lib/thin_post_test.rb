# frozen_string_literal: true

require "minitest/autorun"
require_relative "thin_post"

# Covers the thin-post word-count rule.
class ThinPostTest < Minitest::Test
  def test_counts_words_outside_html_tags
    assert_equal 3, ThinPost.word_count("one <em>two</em> three")
  end

  def test_short_body_is_thin
    assert ThinPost.thin?("word " * (ThinPost::WORD_LIMIT - 1))
  end

  def test_body_at_the_limit_is_not_thin
    refute ThinPost.thin?("word " * ThinPost::WORD_LIMIT)
  end

  def test_nil_body_is_thin
    assert ThinPost.thin?(nil)
  end

  def test_explicit_noindex_false_is_exempt
    assert ThinPost.exempt?({ "noindex" => false })
  end

  def test_missing_noindex_is_not_exempt
    refute ThinPost.exempt?({})
  end
end
