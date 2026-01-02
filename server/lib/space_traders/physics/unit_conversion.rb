module SpaceTraders
  module Physics
    # Unit conversion helpers for distance measurements
    # Extends Numeric with convenience methods for converting between meters and kilometers
    module UnitConversion
      # Conversion factor: 1 kilometer = 1000 meters
      METERS_PER_KILOMETER = 1000.0

      # Convert meters to kilometers
      # @return [Float] distance in kilometers
      def m_to_km
        self / METERS_PER_KILOMETER
      end

      # Convert kilometers to meters
      # @return [Float] distance in meters
      def km_to_m
        self * METERS_PER_KILOMETER
      end
    end
  end
end

# Extend Numeric with the conversion methods
class Numeric
  include SpaceTraders::Physics::UnitConversion
end
