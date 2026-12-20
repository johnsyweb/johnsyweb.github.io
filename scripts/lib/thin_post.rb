# frozen_string_literal: true

# Decide whether a post body is too short to be worth indexing.
module ThinPost
  WORD_LIMIT = 100

  module_function

  def word_count(markdown)
    markdown.to_s.gsub(/<[^>]*>/, " ").split.size
  end

  def thin?(markdown)
    word_count(markdown) < WORD_LIMIT
  end

  def exempt?(front_matter)
    front_matter["noindex"] == false
  end
end
