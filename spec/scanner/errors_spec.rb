# frozen_string_literal: true

require 'spec_helper'

RSpec.describe(Regexp::Scanner) do
  RSpec.shared_examples 'scan error' do |error, issue, source|
    it "raises #{error} for #{issue} `#{source}`" do
      expect { RS.scan(source) }.to raise_error(error)
    end
  end

  include_examples 'scan error', RS::PrematureEndError, 'unbalanced set', '[a'
  include_examples 'scan error', RS::PrematureEndError, 'unbalanced set', '[a[b]'
  include_examples 'scan error', RS::PrematureEndError, 'unbalanced set', '[[:alpha:]'
  include_examples 'scan error', RS::PrematureEndError, 'unbalanced group', '(abc'
  include_examples 'scan error', RS::PrematureEndError, 'eof in property', '\p{'
  include_examples 'scan error', RS::PrematureEndError, 'eof in property', '\p{^'
  include_examples 'scan error', RS::PrematureEndError, 'eof in property', '\p{^asci'
  include_examples 'scan error', RS::PrematureEndError, 'eof in property', '\p{asci'
  include_examples 'scan error', RS::PrematureEndError, 'eof in property', '\p{ascii'
  include_examples 'scan error', RS::PrematureEndError, 'eof in property', '\p{ascii abc'
  include_examples 'scan error', RS::PrematureEndError, 'eof in property', '\P{'
  include_examples 'scan error', RS::PrematureEndError, 'eof in property', '\P{^'
  include_examples 'scan error', RS::PrematureEndError, 'eof in property', '\P{^asci'
  include_examples 'scan error', RS::PrematureEndError, 'eof in property', '\P{asci'
  include_examples 'scan error', RS::PrematureEndError, 'eof in property', '\P{ascii'
  include_examples 'scan error', RS::PrematureEndError, 'eof in property', '\P{ascii abc'
  include_examples 'scan error', RS::PrematureEndError, 'eof options', '(?mix'
  include_examples 'scan error', RS::PrematureEndError, 'eof escape', '\\'
  include_examples 'scan error', RS::PrematureEndError, 'eof in hex escape', '\x'
  include_examples 'scan error', RS::PrematureEndError, 'eof in cp escape', '\u'
  include_examples 'scan error', RS::PrematureEndError, 'eof in cp escape', '\u0'
  include_examples 'scan error', RS::PrematureEndError, 'eof in cp escape', '\u00'
  include_examples 'scan error', RS::PrematureEndError, 'eof in cp escape', '\u000'
  include_examples 'scan error', RS::PrematureEndError, 'eof in cp escape', '\u{'
  include_examples 'scan error', RS::PrematureEndError, 'eof in cp escape', '\u{00'
  include_examples 'scan error', RS::PrematureEndError, 'eof in cp escape', '\u{0000'
  include_examples 'scan error', RS::PrematureEndError, 'eof in cp escape', '\u{0000 '
  include_examples 'scan error', RS::PrematureEndError, 'eof in cp escape', '\u{0000 0000'
  include_examples 'scan error', RS::PrematureEndError, 'eof in c-seq', '\c'
  include_examples 'scan error', RS::PrematureEndError, 'eof in c-seq', '\c\M'
  include_examples 'scan error', RS::PrematureEndError, 'eof in c-seq', '\c\M-'
  include_examples 'scan error', RS::PrematureEndError, 'eof in c-seq', '\C'
  include_examples 'scan error', RS::PrematureEndError, 'eof in c-seq', '\C-'
  include_examples 'scan error', RS::PrematureEndError, 'eof in c-seq', '\C-\M'
  include_examples 'scan error', RS::PrematureEndError, 'eof in c-seq', '\C-\M-'
  include_examples 'scan error', RS::PrematureEndError, 'eof in m-seq', '\M'
  include_examples 'scan error', RS::PrematureEndError, 'eof in m-seq', '\M-'
  include_examples 'scan error', RS::PrematureEndError, 'eof in m-seq', '\M-\\'
  include_examples 'scan error', RS::PrematureEndError, 'eof in m-seq', '\M-\c'
  include_examples 'scan error', RS::PrematureEndError, 'eof in m-seq', '\M-\C'
  include_examples 'scan error', RS::PrematureEndError, 'eof in m-seq', '\M-\C-'
  include_examples 'scan error', RS::InvalidSequenceError, 'invalid hex', '\xZ'
  include_examples 'scan error', RS::InvalidSequenceError, 'invalid hex', '\xZ0'
  include_examples 'scan error', RS::InvalidSequenceError, 'invalid hex', '\x{'
  include_examples 'scan error', RS::InvalidSequenceError, 'invalid c-seq', '\cü'
  include_examples 'scan error', RS::InvalidSequenceError, 'invalid c-seq', '\c\M-ü'
  include_examples 'scan error', RS::InvalidSequenceError, 'invalid c-seq', '\C-ü'
  include_examples 'scan error', RS::InvalidSequenceError, 'invalid c-seq', '\C-üa'
  include_examples 'scan error', RS::InvalidSequenceError, 'invalid c-seq', '\C-\M-ü'
  include_examples 'scan error', RS::InvalidSequenceError, 'invalid m-seq', '\M-ü'
  include_examples 'scan error', RS::InvalidSequenceError, 'invalid m-seq', '\M-\cü'
  include_examples 'scan error', RS::InvalidSequenceError, 'invalid m-seq', '\M-\C-ü'
  include_examples 'scan error', RS::ScannerError, 'invalid c-seq', '\Ca'
  include_examples 'scan error', RS::ScannerError, 'invalid m-seq', '\Ma'
  include_examples 'scan error', RS::InvalidGroupError, 'invalid group', ")"
  include_examples 'scan error', RS::InvalidGroupError, 'invalid group', "())"
  include_examples 'scan error', RS::InvalidGroupError, 'invalid group', "(?'')"
  include_examples 'scan error', RS::InvalidGroupError, 'invalid group', "(?''empty-name)"
  include_examples 'scan error', RS::InvalidGroupError, 'invalid group', '(?<>)'
  include_examples 'scan error', RS::InvalidGroupError, 'invalid group', '(?<>empty-name)'
  include_examples 'scan error', RS::InvalidGroupOption, 'invalid option', '(?foo)'
  include_examples 'scan error', RS::InvalidGroupOption, 'invalid option', '(?mix abc)'
  include_examples 'scan error', RS::InvalidGroupOption, 'invalid option', '(?mix^bc'
  include_examples 'scan error', RS::InvalidGroupOption, 'invalid option', '(?)'
  include_examples 'scan error', RS::InvalidGroupOption, 'invalid neg option', '(?-foo)'
  include_examples 'scan error', RS::InvalidGroupOption, 'invalid neg option', '(?-u)'
  include_examples 'scan error', RS::InvalidGroupOption, 'invalid neg option', '(?-mixu)'
  include_examples 'scan error', RS::InvalidBackrefError, 'invalid backref', '\k<>'
  include_examples 'scan error', RS::InvalidBackrefError, 'invalid backref', '\k\'\''
  include_examples 'scan error', RS::InvalidBackrefError, 'invalid backref', '\k<0>'
  include_examples 'scan error', RS::InvalidBackrefError, 'invalid backref', '\k\'0\''
  include_examples 'scan error', RS::InvalidBackrefError, 'invalid backref', '\k<-0>'
  include_examples 'scan error', RS::InvalidBackrefError, 'invalid backref', '\k<000>'
  include_examples 'scan error', RS::InvalidBackrefError, 'invalid backref', '\k<-000>'
  include_examples 'scan error', RS::InvalidBackrefError, 'invalid refcall', '\g<>'
  include_examples 'scan error', RS::InvalidBackrefError, 'invalid refcall', '\g\'\''
  include_examples 'scan error', RS::InvalidBackrefError, 'invalid refcall', '\g<000>'
  include_examples 'scan error', RS::InvalidBackrefError, 'invalid refcall', '\g<-000>'
  include_examples 'scan error', RS::InvalidBackrefError, 'invalid condition', '(a)(?(0)b)'
  include_examples 'scan error', RS::InvalidBackrefError, 'invalid condition', '(a)(?(000)b)'
  include_examples 'scan error', RS::UnknownUnicodePropertyError, 'unknown property', '\p{foobar}'
  include_examples 'scan error', RS::UnknownPosixClassError, 'unknown POSIX class [::]', '[[::]]'
  include_examples 'scan error', RS::UnknownPosixClassError, 'unknown POSIX class [:^:]', '[[:^:]]'
  include_examples 'scan error', RS::UnknownPosixClassError, 'unknown POSIX class [:x:]', '[[:x:]]'
  include_examples 'scan error', RS::UnknownPosixClassError, 'unknown POSIX class', '[[:^x:]]'
  include_examples 'scan error', RS::UnknownPosixClassError, 'unknown POSIX class', '[[:WORD:]]'

  it 'includes the final character in error text' do
    expect { RS.scan('ä\xZ') }.to raise_error(RS::InvalidSequenceError, 'Invalid sequence at \xZ')
    expect { RS.scan('ä\xZy') }.to raise_error(RS::InvalidSequenceError, 'Invalid sequence at \xZ')
    expect { RS.scan('ä\x😀') }.to raise_error(RS::InvalidSequenceError, 'Invalid sequence at \x😀')
    expect { RS.scan('ä\x😀y') }.to raise_error(RS::InvalidSequenceError, 'Invalid sequence at \x😀')
    expect { RS.scan('😀\u') }.to raise_error(RS::PrematureEndError, 'Premature end of pattern at \u')
    expect { RS.scan('😀\uZy') }.to raise_error(RS::ScannerError, 'Scan error at \uZ')
    expect { RS.scan('\\') }.to raise_error(RS::PrematureEndError, 'Premature end of pattern at \\')
  end
end
