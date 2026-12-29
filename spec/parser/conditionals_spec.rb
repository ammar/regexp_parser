# frozen_string_literal: true

require 'spec_helper'

RSpec.describe('Conditional parsing') do
  include_examples 'parse', /(?<A>a)(?(<A>)T|F)/,
    [1]       => [:conditional, :open, RE::Conditional::Expression, to_s: '(?(<A>)T|F)', reference: 'A', ts: 7],
    [1, 0]    => [:conditional, :condition, RE::Conditional::Condition, to_s: '(<A>)', reference: 'A', ts: 9],
    [1, 1]    => [:expression,  :sequence,  RE::Conditional::Branch, to_s: 'T', ts: 14],
    [1, 1, 0] => [:literal, text: 'T', ts: 14],
    [1, 2]    => [:expression,  :sequence,  RE::Conditional::Branch, to_s: 'F', ts: 16],
    [1, 2, 0] => [:literal, text: 'F', ts: 16]

  include_examples 'parse', /(a)(?(1)T|F)/,
    [1]       => [:conditional, :open, RE::Conditional::Expression, to_s: '(?(1)T|F)', reference: 1, ts: 3],
    [1, 0]    => [:conditional, :condition, RE::Conditional::Condition, to_s: '(1)', reference: 1, ts: 5],
    [1, 1]    => [:expression,  :sequence,  RE::Conditional::Branch, to_s: 'T', ts: 8],
    [1, 1, 0] => [:literal, text: 'T', ts: 8],
    [1, 2]    => [:expression,  :sequence,  RE::Conditional::Branch, to_s: 'F', ts: 10],
    [1, 2, 0] => [:literal, text: 'F', ts: 10]

  include_examples 'parse', /(foo)(?(1)\d+|(\w)){42}/,
    [1]       => [RE::Conditional::Expression, quantified?: true, to_s: '(?(1)\d+|(\w)){42}'],
    [1, 0]    => [RE::Conditional::Condition, quantified?: false],
    [1, 1]    => [RE::Conditional::Branch, quantified?: false],
    [1, 1, 0] => [:digit, quantified?: true, to_s: '\d+'],
    [1, 2]    => [RE::Conditional::Branch, quantified?: false]

  # test nested and mixed with alternations
  include_examples 'parse', <<-EOS.gsub(/\s/, ''),
      (
        (a)
        |
        (b)
        |
        (
          (
            ?(2)
            (c(d|e)+)?
            |
            (
              ?(3)
              f
              |
              (
                ?(4)
                (g|(h)(i))
              )
            )
          )
        )
      )
    EOS
    [0]                         => [RE::Group::Capture, count: 1],
    [0, 0]                      => [RE::Alternation, count: 3],
    [0, 0, 2]                   => [RE::Alternative, count: 1],
    [0, 0, 2, 0]                => [RE::Group::Capture, count: 1],
    [0, 0, 2, 0, 0]             => [RE::Conditional::Expression, count: 3, conditional_level: 0],
    [0, 0, 2, 0, 0, 0]          => [RE::Conditional::Condition, to_s: '(2)', conditional_level: 1],
    [0, 0, 2, 0, 0, 1]          => [RE::Conditional::Branch, to_s: '(c(d|e)+)?', conditional_level: 1],
    [0, 0, 2, 0, 0, 2]          => [RE::Conditional::Branch, to_s: '(?(3)f|(?(4)(g|(h)(i))))', conditional_level: 1],
    [0, 0, 2, 0, 0, 2, 0]       => [RE::Conditional::Expression, count: 3, conditional_level: 1],
    [0, 0, 2, 0, 0, 2, 0, 0]    => [RE::Conditional::Condition, to_s: '(3)', conditional_level: 2],
    [0, 0, 2, 0, 0, 2, 0, 1]    => [RE::Conditional::Branch, count: 1, to_s: 'f', conditional_level: 2],
    [0, 0, 2, 0, 0, 2, 0, 1, 0] => [RE::Literal, text: 'f', conditional_level: 2]

  # test empty branch
  include_examples 'parse', /(?<A>a)(?(<A>)T|)/,
    [1]    => [RE::Conditional::Expression, count: 3, to_s: '(?(<A>)T|)'],
    [1, 2] => [RE::Conditional::Branch, to_s: '', ts: 16]

  # test insignificant leading zeros in the condition's group number ref
  include_examples 'parse', /(a)(?(001)T)/,
    [1, 0] => [RE::Conditional::Condition, to_s: '(001)', reference: 1]

  include_examples 'parse', /(a)(?(<1>)T|F)/,
    [1]    => [RE::Conditional::Expression, to_s: '(?(<1>)T|F)', reference: 1],
    [1, 0] => [RE::Conditional::Condition,  to_s: '(<1>)',       reference: 1]

  include_examples 'parse', /(a)(?('1')T|F)/,
    [1, 0] => [RE::Conditional::Condition,  to_s: "('1')",       reference: 1]

  # leading zeros do not make the reference octal
  include_examples 'parse', /#{'()' * 10}(?(010)T|F)/,
    [10]   => [RE::Conditional::Expression, to_s: '(?(010)T|F)', reference: 10]
end
