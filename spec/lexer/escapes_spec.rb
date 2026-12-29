# frozen_string_literal: true

require 'spec_helper'

RSpec.describe('Escape lexing') do
  include_examples 'lex', '\u{62}',
    0 => [:escape,  :codepoint_list, '\u{62}',       0, 6,  0, 0, 0]

  include_examples 'lex', '\u{62 63 64}',
    0 => [:escape,  :codepoint_list, '\u{62 63 64}', 0, 12, 0, 0, 0]

  include_examples 'lex', '\u{62 63 64}+',
    0 => [:escape,     :codepoint_list, '\u{62 63}',  0,  9,  0, 0, 0],
    1 => [:escape,     :codepoint_list, '\u{64}',     9,  15, 0, 0, 0],
    2 => [:quantifier, :one_or_more,    '+',          15, 16, 0, 0, 0]

  # like Ruby, allow any amount of any whitespace around codepoints
  include_examples 'lex', '\u{ 62  63 }a',
    0 => [:escape,     :codepoint_list, '\u{ 62  63 }', 0,  12, 0, 0, 0],
    1 => [:literal,    :literal,        'a',            12, 13, 0, 0, 0]

  include_examples 'lex', "\\u{62\t63}+",
    0 => [:escape,     :codepoint_list, '\u{62}',       0,  6,  0, 0, 0],
    1 => [:escape,     :codepoint_list, '\u{63}',       6,  12, 0, 0, 0],
    2 => [:quantifier, :one_or_more,    '+',            12, 13, 0, 0, 0]

  include_examples 'lex', '\u{ 62  63 }+',
    0 => [:escape,     :codepoint_list, '\u{ 62}',      0,  7,  0, 0, 0],
    1 => [:escape,     :codepoint_list, '\u{63}',       7,  13, 0, 0, 0],
    2 => [:quantifier, :one_or_more,    '+',            13, 14, 0, 0, 0]
end
