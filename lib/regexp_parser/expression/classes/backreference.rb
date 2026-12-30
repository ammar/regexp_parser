# frozen_string_literal: true

module Regexp::Expression
  module Backreference
    class Base < Regexp::Expression::Base; end

    class Number < Backreference::Base
      def reference
        text[/-?\d+/].to_i
      end
      alias number reference
    end

    class Name < Backreference::Base
      def reference
        text[3..-2]
      end
      alias name reference
    end

    class NumberRelative     < Backreference::Number
      attr_accessor :effective_number
      alias reference effective_number
    end

    class NumberCall         < Backreference::Number; end
    class NameCall           < Backreference::Name; end
    class NumberCallRelative < Backreference::NumberRelative; end

    class NumberRecursionLevel < Backreference::NumberRelative
      def reference
        text[3..-2].split(/(?=[+-])/)[0].to_i
      end
      alias number reference

      def recursion_level
        text[3..-2].split(/(?=[+-])/)[1].to_i
      end
    end

    class NameRecursionLevel < Backreference::Name
      def reference
        text[3..-2].split(/(?=[+-])/)[0]
      end
      alias name reference

      def recursion_level
        text[3..-2].split(/(?=[+-])/)[1].to_i
      end
    end
  end

  # alias for symmetry between token symbol and Expression class name
  Backref = Backreference
end
