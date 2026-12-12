# frozen_string_literal: true

require("tulirb")
require("active_support/core_ext/string")

output = ["class << self\n"]

Tulirb::INDICATORS_INFO.each do |k, v|
  kwargs = v[:options].map { |o| "#{o}:" }.join(", ")
  kwargs = kwargs.empty? ? "" : ", #{kwargs}"
  options_doc = v[:options].map { |o| "# @param #{o} [Numeric] #{o.titleize}" }
  options_doc = options_doc.empty? ? "" : "\n#{options_doc.join(".\n")}."
  func = <<~RUBY
    # #{v[:full_name]}.
    # @param inputs [Array<Array<Numeric>>] 2d array of inputs. #{options_doc}
    # @return [Array<Array<Float>>, nil] 2d array of results. nil if the inputs are too short for the options.
    # @see Official TulipIndicators docs for detailed explanation and formular for this indicator function: (https://tulipindicators.org/#{k})
    def #{k}(inputs#{kwargs})
      super(inputs, [#{v[:options].join(", ")}])
    end

  RUBY
  output << func
end

output << "end"
File.open("code_output.rb", "a+") { |file| file.write(output.join) }
