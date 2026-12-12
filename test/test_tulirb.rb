# frozen_string_literal: true

require("test_helper")

class TestTulirb < Minitest::Test
  def test_that_it_has_a_version_number
    refute_nil(::Tulirb::VERSION)
  end

  SAMPLE_DATA.each do |indicator|
    indicator_name = indicator[:name].to_sym
    define_method("test_#{indicator_name}") do
      expected = truncate(indicator[:outputs])
      actual = truncate(
        Tulirb::Ext.public_send(indicator_name, indicator[:inputs], indicator[:options])
      )
      assert_equal(expected, actual)

      options = Tulirb::INDICATORS_INFO[indicator_name][:options]
                .map(&:to_sym)
                .zip(indicator[:options])
                .to_h
      actual = truncate(
        Tulirb.public_send(indicator_name, indicator[:inputs], **options)
      )
      assert_equal(expected, actual)
    end
  end

  def test_indicators_info_hash_immutable
    assert_raises(FrozenError) do
      Tulirb::INDICATORS_INFO[:ema] = { foo: "bar" }
    end
  end

  def test_indicators_info_hash_deeply_immutable
    Tulirb::INDICATORS_INFO.each_value do |info|
      assert_predicate(info, :frozen?)
      info.each_value { |value| assert_predicate(value, :frozen?) }
      names = info.values_at(:options, :input_names, :output_names).flatten
      names.each { |name| assert_predicate(name, :frozen?) }
    end
  end

  def test_indicators_info_names_match_counts
    Tulirb::INDICATORS_INFO.each_value do |info|
      assert_equal(info[:inputs], info[:input_names].size)
      assert_equal(info[:outputs], info[:output_names].size)
    end
    assert_equal(%w[macd macd_signal macd_histogram], Tulirb::INDICATORS_INFO[:macd][:output_names])
  end

  def test_large_inputs
    input = Array.new(5_000) { |i| (i % 97) + 0.5 }
    expected = input.each_cons(20).map { |window| window.sum / 20 }

    assert_equal(truncate([expected]), truncate(Tulirb.sma([input], period: 20)))
  end

  def test_returns_nil_when_inputs_are_shorter_than_lookback
    assert_nil(Tulirb.sma([[1, 2]], period: 5))
    assert_nil(Tulirb.macd([[1, 2]], short_period: 12, long_period: 26, signal_period: 9))
  end

  def test_returns_empty_outputs_for_empty_inputs
    assert_equal([[]], Tulirb.sma([[]], period: 1))
  end

  def test_raises_when_inputs_is_not_a_2d_array
    assert_raises(TypeError) { Tulirb.sma(nil, period: 1) }
    assert_raises(TypeError) { Tulirb.sma([5], period: 1) }
    assert_raises(TypeError) { Tulirb.sma([nil], period: 1) }
    assert_raises(TypeError) { Tulirb.sma(["abc"], period: 1) }
    assert_raises(TypeError) { Tulirb.add([[1, 2, 3], nil]) }
  end

  def test_raises_when_inputs_have_different_sizes
    assert_raises(ArgumentError) { Tulirb.add([[1, 2, 3], [1, 2]]) }
    assert_raises(ArgumentError) { Tulirb.add([[1, 2], [1, 2, 3]]) }
  end

  def test_raises_when_inputs_count_is_wrong
    assert_raises(ArgumentError) { Tulirb.sma([1, 2, 3], period: 2) }
    assert_raises(ArgumentError) { Tulirb.add([[1, 2, 3]]) }
    assert_raises(ArgumentError) { Tulirb::Ext.sma([[1, 2, 3]], [2, 3]) }
  end

  def test_raises_when_values_are_not_numeric
    assert_raises(TypeError) { Tulirb.sma([[1, nil, 3]], period: 2) }
    assert_raises(TypeError) { Tulirb.sma([[1, "2", 3]], period: 2) }
    assert_raises(TypeError) { Tulirb.sma([Array.new(5_000, 1.0) + [nil]], period: 2) }
    assert_raises(TypeError) { Tulirb.sma([[1, 2, 3]], period: nil) }
    assert_raises(TypeError) { Tulirb.sma([[1, 2, 3]], period: "2") }
  end

  def test_raises_when_options_are_not_finite_or_out_of_range
    [Float::NAN, Float::INFINITY, -Float::INFINITY, 2**40, -(2**40)].each do |period|
      assert_raises(ArgumentError) { Tulirb.sma([[1, 2, 3]], period: period) }
    end
  end

  def test_raises_when_options_are_invalid
    assert_raises(ArgumentError) { Tulirb.sma([[1, 2, 3]], period: 0) }
    assert_raises(ArgumentError) { Tulirb.sma([[1, 2, 3]], period: -1) }
    assert_raises(ArgumentError) { Tulirb.macd([(1..40).to_a], short_period: 26, long_period: 12, signal_period: 9) }
  end

  def test_raises_when_options_give_a_negative_lookback
    assert_raises(ArgumentError) { Tulirb.zlema([[10, 11, 12]], period: 1) }
    assert_raises(ArgumentError) { Tulirb.zlema([[10, 11, 12]], period: 2) }
    assert_equal([[10.0, 11.0, 12.0]], Tulirb.zlema([[10, 11, 12]], period: 3))
  end

  private

  def truncate(arr)
    return nil unless arr

    arr.flatten.map { |element| element.truncate(6) }
  end
end
