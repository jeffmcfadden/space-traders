require "test_helper"
require_relative "../../../../lib/space_traders/physics/unit_conversion"

class UnitConversionTest < ActiveSupport::TestCase
  test "converts meters to kilometers" do
    assert_equal 1.0, 1000.m_to_km
    assert_equal 0.5, 500.m_to_km
    assert_equal 0.001, 1.m_to_km
    assert_equal 0, 0.m_to_km
  end

  test "converts kilometers to meters" do
    assert_equal 1000.0, 1.km_to_m
    assert_equal 500.0, 0.5.km_to_m
    assert_equal 1.0, 0.001.km_to_m
    assert_equal 0, 0.km_to_m
  end

  test "converts negative meters to kilometers" do
    assert_equal(-1.0, -1000.m_to_km)
    assert_equal(-0.5, -500.m_to_km)
  end

  test "converts negative kilometers to meters" do
    assert_equal(-1000.0, -1.km_to_m)
    assert_equal(-500.0, -0.5.km_to_m)
  end

  test "works with floats" do
    assert_in_delta 1.234, 1234.0.m_to_km, 0.001
    assert_in_delta 1234.0, 1.234.km_to_m, 0.001
  end

  test "works with integers" do
    assert_equal 1.0, 1000.m_to_km
    assert_equal 1000.0, 1.km_to_m
  end

  test "round trip conversion preserves value" do
    original = 1234.5
    assert_in_delta original, original.m_to_km.km_to_m, 0.001
    assert_in_delta original, original.km_to_m.m_to_km, 0.001
  end

  test "works with large values" do
    assert_equal 1_000_000.0, 1_000_000_000.m_to_km
    assert_equal 1_000_000_000.0, 1_000_000.km_to_m
  end

  test "works with very small values" do
    assert_in_delta 0.000001, 0.001.m_to_km, 0.0000001
    assert_in_delta 0.001, 0.000001.km_to_m, 0.0000001
  end
end
